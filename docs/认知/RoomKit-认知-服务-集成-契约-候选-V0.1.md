# RoomKit Cognition Service Integration Contract — Candidate V0.1

- Design ID: ROOMKIT-COGNITION-INTEGRATION-CONTRACT-CANDIDATE-V0.1
- Status: DRAFT / DESIGN CANDIDATE — independent review and Owner decisions required
- Parent Task: DEV-TASK-068
- Prepared: 2026-12-17
- Governing architecture: IV-COG-REWRITE-001
- Reconciliation decision: IV-COG-REWRITE-002
- CUT protocol: IVP-AI-PM-COGNITION-CUT-001 v1.0 (Proposed; wire-level details TBD)
- Implementation target: Idevance/congition
- Source baseline: congition/main@ade66d5584856921bcddedcc451f46615bea211a
- Legacy comparison only: ai-pm/master@991dec5d7e061f9b6b3e0c14d07c24738582cd1c

> This document proposes a domain-neutral integration seam. It does not approve a service API, wire protocol, database, runtime topology or implementation. All interface sketches are conceptual and non-normative until independently reviewed and explicitly accepted.

## 1. Executive summary

The RoomKit filesystem layer is a bounded file-operation component, not a cognition service runtime. The integration should place a thin, service-owned adapter and Worker above cognition-fs, with service-local Writer scheduling and a separate service-local Git adapter.

The recommended separation is:

1. cognition-fs owns safe operations within one trusted Workspace and returns immutable mutation evidence.
2. Each cognition service owns authentication/authorization, CUT intake, Workspace derivation, Writer scheduling, its own domain decisions, durable operational recovery and Git history.
3. AI-PM owns CUT creation/confirmation/dispatch tracking and Task lifecycle; it does not decide which service should absorb a CUT.
4. A repository-scoped Git coordinator serializes staging, Commit and Push within one service repository only. It is not a global coordinator.
5. KB, PC and ProjC share infrastructure interfaces only. They do not share domain state machines or confirmation authority.

No new filesystem API is required by the current evidence. The first integration layer should consume the existing public cognition-fs API rather than expanding it.

## 2. Verified implementation baseline

At congition main HEAD ade66d5584856921bcddedcc451f46615bea211a:

- The cognition-fs crate pins RoomKit Tools core and fs to audited upstream commit ad391b9e3bc5e54d919dd893a35ffa53def73f82.
- Public types include Workspace, TrustedRoot, WorkspaceKind, ProjectId, ReadPermit, MutationPermit, Revision, Relpath, FsError and MutationAuditEvent.
- The public tool surface includes read, list, glob, grep, write, edit, diff, move_file and delete.
- Workspace binds one trusted root and serializes mutations within that Workspace. Read permits are shared; mutation permits are exclusive and bound to the Workspace instance that issued them. Foreign permits fail before side effects.
- Paths are Workspace-relative and validated; the filesystem layer does not expose arbitrary root selection to LLM input.
- Mutation operations return immutable MutationAuditEvent values. The event carries operation, service label, Workspace ID, CUT ID if attached, Writer/run ID if attached, normalized path, related path for move, timestamp, pre-revision and post-revision/deleted outcome.
- Audit events are returned to the trusted caller; the crate has no Worker, durable audit store, Git coordinator, database or CUT lifecycle.
- Workspace audit context is supplied by trusted service code. The one-Writer-per-Workspace invariant is important: concurrent context switching by multiple Writers on one Workspace could misattribute operations and must not be introduced.

Relevant source evidence:
- crates/cognition-fs/Cargo.toml
- crates/cognition-fs/src/lib.rs
- crates/cognition-fs/src/workspace.rs
- crates/cognition-fs/src/audit.rs

Task 05 is merged into main. The exact source baseline must be refreshed again before any implementation Task.

## 3. Fixed topology and responsibility boundaries

### 3.1 Three independent content repositories

KB, PC and ProjC each own a separate cognition-content Git repository, working tree, Git history, Remote, credentials, Commit operations and Push schedule.

ProjC uses one repository containing all Project directories. It does not create one Git repository or Git branch per Project.

A shared Rust monorepo and a shared filesystem crate do not merge the three content repositories or cognition authorities.

### 3.2 Workspace and Writer topology

| Service | Workspace topology | Writer topology | Git serialization |
|---|---|---|---|
| KB | One stable service-owned Workspace rooted at KB repository | One service-local FIFO queue; at most one active Writer | One KB repository lock |
| PC | One stable service-owned Workspace rooted at PC repository | One service-local FIFO queue; at most one active Writer | One PC repository lock |
| ProjC | One stable Workspace per Project directory inside the single ProjC repository | One logical FIFO queue; at most one active Writer per Project; different Projects may mutate concurrently | One repository-wide ProjC Git lock |

A Workspace is a file-operation and authorization context, not a Git Worktree.

For ProjC, Project-level Writer isolation and repository-level Git serialization are different scopes. Project A and Project B may mutate their own directories concurrently, but staging/Commit/Push must serialize across the single ProjC repository.

### 3.3 Component responsibility matrix

| Component | Owns | Must not own |
|---|---|---|
| cognition-fs | Safe bounded file operations, path/revision checks, per-Workspace mutation serialization, immutable mutation evidence | Authentication, CUT decisions, queue, Git, persistence, approval, publication |
| Service adapter | Validate trusted execution context, derive service/Project Workspace, attach trusted CUT/Writer audit context, expose bounded service tools | Arbitrary caller-selected roots, cross-service routing, domain decision |
| Service Worker | Consume one service's CUT request, invoke its domain decision logic, coordinate file changes and recovery | Other services' domain facts, AI-PM Task lifecycle, global cognition decision |
| Service Writer queue | Enforce service-specific FIFO and one-active-Writer constraints | Git repository-wide serialization for other services |
| Service Git adapter | Verify actual diff, stage exact CUT changes, Commit, record commit evidence, scheduled Push | File path safety, LLM-facing file tools, other service repositories |
| Operational recovery ledger | Durable request/operation state and reconciliation metadata | Canonical cognition content or a competing domain authority |
| AI-PM | CUT identity/content/confirmation, dispatch and per-service request tracking, Task lifecycle | Domain relevance classification, cognition Markdown edits, service acceptance decision |

## 4. Trusted execution context and Workspace derivation

### 4.1 Trust rule

A Workspace root must be derived by trusted service code from authenticated service and domain context. The LLM may receive a bounded tool handle but cannot submit a root path, choose another service, or switch Project scope.

A proposed logical context contains:

- service identity: KB, PC or ProjC;
- authenticated principal/service identity and authorization decision reference;
- domain scope: service scope for KB/PC, explicit Project ID for ProjC;
- CUT ID and service-generated request ID;
- Writer/run identity;
- correlation/trace identity.

The exact identity provider, token claims, transport and authentication mechanism remain open and are not defined here.

### 4.2 Workspace resolution

The service adapter performs this sequence:

1. Authenticate the caller using the service's approved trust mechanism.
2. Authorize the caller for the requested service operation and exact domain scope.
3. Derive the Workspace key from server-side configuration and trusted domain identifiers.
4. Resolve or open the existing Workspace from a service-owned registry.
5. Bind the CUT and Writer context before dispatching the LLM work.
6. Pass only the context-bound tool surface to the LLM.

KB and PC resolve one service-owned Workspace each. ProjC requires an explicit authorized Project ID and resolves only that Project's fixed directory. No implicit first-Project selection, fan-out or cross-Project path is permitted.

A missing or unauthorized scope fails closed. The service must not create a Workspace from an arbitrary path supplied by a caller.

### 4.3 Workspace registry lifecycle

A registry may cache Workspace handles, but it must not become an alternate authorization source. Authorization is evaluated for each request/dispatch; cached handles do not preserve stale grants. ProjC Project directories persist when a Writer stops. The registry may lazily open a Workspace for an authorized Project and release idle runtime resources without deleting the directory.

## 5. Candidate adapter surface

The adapter should expose only the existing bounded operations:

| Operation | Adapter responsibility |
|---|---|
| read | One file per call; bounded result |
| list | Bounded, paginated directory entries |
| glob | Bounded, paginated matching |
| grep | Bounded, paginated search |
| write | Create or intentional whole-file replacement with expected revision |
| edit | Localized exact-text edit with expected revision |
| diff | Preview only; no mutation |
| move | Explicit source revision; destination must not exist |
| delete | Explicit target, valid revision and authorized Workspace |

Do not expose shell/process execution, Git, patch, copy or trash. Do not weaken the current revision checks, path checks, file-size caps, no-follow behavior, atomic write behavior or permit ownership checks.

The service adapter should not duplicate filesystem validation. It should translate trusted service context into the existing cognition-fs types and translate typed FsError values into service-owned errors without losing security distinctions.

## 6. Mutation evidence and durable audit

### 6.1 Existing evidence

MutationAuditEvent already carries:
- operation;
- service label and Workspace ID;
- CUT ID and Writer/run ID when trusted context is attached;
- normalized path and optional related source path;
- timestamp;
- pre-revision;
- revised post-revision or explicit deleted outcome.

This is a useful event seam. It is not a durable ledger, and the current event does not itself prove that a Git Commit contains exactly the intended CUT changes.

### 6.2 Proposed Worker-side manifest

For one service request, the Worker should assemble an immutable Mutation Manifest from the events returned by successful operations. The manifest is an operational correlation record, not canonical cognition content.

Candidate fields:
- service request ID and CUT ID;
- service and Workspace identity;
- Project ID where applicable;
- Writer/run identity;
- ordered mutation event references or serialized event values;
- unique normalized changed-path set;
- operation kind and move source/destination mapping;
- pre-revision and post-revision/deleted outcome;
- operation completion/failure state;
- later Git diff result, commit SHA and commit timestamp.

Do not assume a content hash can be derived from an opaque Revision token. If a cryptographic content digest is required, the Git adapter must compute it from actual bytes or Git blobs.

### 6.3 Required reconciliation

Before reporting accepted:

1. Freeze the request's expected changed-path set from the completed manifest.
2. Under the service repository Git lock, inspect the actual working-tree/index diff against the accepted base.
3. Prove that the staged changes attributed to this CUT are within the manifest's allowed path set and that no unrelated staged changes are swept into the Commit.
4. Verify move/delete/create/modify outcomes against actual Git status and diff.
5. Commit the complete CUT change as one coherent service-local Commit with the full CUT ID in the message/trailer.
6. Record the resulting commit SHA and changed paths in durable operational state.
7. Only after the final result is durably recorded may the service send the terminal callback.

A Git diff is authoritative for what changed in the repository. The mutation manifest is the expected operation evidence. A mismatch is a failure requiring diagnosis/recovery, not a reason to silently widen the manifest.

### 6.4 Open durability decision

A crash can occur after a file mutation but before its event/manifest is durably stored. The design must compare:
- a service-local append-only operation journal outside the canonical content tree;
- a rebuildable operational database/ledger;
- a repository-local recovery record with strict exclusion from cognition content and Git staging.

No option is selected in V0.1. The choice must preserve KB's ability to operate without PostgreSQL and must not make operational metadata a second content authority. The recovery design must also prevent uncommitted recovery records from being mistaken for canonical knowledge.

## 7. Writer queues and concurrency

### 7.1 Service queue contract

Each service accepts a durably submitted request and schedules it under its own queue policy. Queue implementation technology is not selected here.

- KB: one FIFO queue and one active Writer for the KB repository.
- PC: one FIFO queue and one active Writer for the PC repository.
- ProjC: one logical FIFO queue with per-Project ordering and at most one active Writer per Project. Independent Projects may execute file mutations concurrently.

The service must not share a global queue or Writer across KB, PC and ProjC.

### 7.2 Workspace mutation serialization

The cognition-fs Workspace mutation lock remains the final in-process serialization boundary for operations within that Workspace. Queue policy is not a replacement for the lock; the lock is not a replacement for durable queue ownership or restart recovery.

The current audit-context API assumes a single active Writer per Workspace. Do not allow two independent CUT Writers to concurrently set/clear audit context on the same Workspace. For V1, the service must enforce the one-Writer-per-Workspace invariant.

### 7.3 ProjC cross-Project behavior

ProjC may run file mutations for Project A and Project B concurrently because each has a distinct Workspace/root and per-Workspace lock. Git operations remain serialized at the single ProjC repository boundary. No per-Project Git Worktree or Git branch is introduced.

## 8. Git adapter and Push behavior

Git is outside cognition-fs and unavailable to the LLM.

Each service owns its own Git adapter and repository lock. The lock protects staging, Commit and Push for that repository only. No global Git coordinator or cross-service Commit/Push transaction is introduced.

The Git adapter must:
- identify the service repository from trusted service configuration, never from LLM input;
- stage only the current CUT's validated paths;
- reject or safely isolate pre-existing staged/untracked changes not owned by the CUT;
- compare actual Git diff to the Mutation Manifest;
- create one coherent Commit for accepted changes, including the complete CUT ID;
- preserve local changes and history after Push failure;
- never force-push, reset or discard unrelated work;
- attempt Push on the service's configured schedule (architecture baseline: once per minute);
- stop blind retries on remote divergence and surface a diagnosable condition.

For ProjC, the repository lock is shared across all Project Writers because they share one Git repository. A Project Writer's directory boundary does not narrow the Git index/Commit serialization boundary.

## 9. CUT lifecycle mapping

The service-local lifecycle must be consistent with CUT Protocol V1 and must not create a global cognition lifecycle.

| CUT/service condition | Service behavior |
|---|---|
| Reservation created | Service generates its own request UUID; reservation expiry policy remains service-owned |
| Submission accepted | Validate immutable payload/digest, persist request durably, then ACK |
| Same request ID and same payload | Return existing state; do not create duplicate processing |
| Same request ID and different payload | Reject idempotency conflict |
| Processing | Internal service state; AI-PM may continue to observe submitted |
| Domain decides no useful change | Return discarded as a normal terminal outcome |
| Domain update and Git Commit succeed | Persist final evidence, then return accepted |
| Irrecoverable service failure | Return failed with diagnosable reason |
| Network timeout / lost ACK or callback | Retry/reconcile using the same service request identity; timeout alone is not a domain failure |

The three services independently evaluate every confirmed CUT. No global deduplication, partial-acceptance state, cross-service vote, global commit or rollback is introduced.

Domain-specific decisions remain separate:
- KB's LLM autonomously curates or discards Documents; no second general human-confirmation gate is added after CUT confirmation.
- PC's protected approval/publication remains human-only. A CUT is not automatic publication approval.
- ProjC retains Project-scoped technical facts and its own authority over ProjC-owned relationships, including implements assertions.

## 10. Error and recovery model

The service adapter should preserve typed failure categories at minimum:
- authentication/authorization denied;
- invalid or unavailable Workspace scope;
- invalid path or unsupported filesystem object;
- stale/missing revision;
- foreign permit / serialization misuse;
- bounded input/size/pagination violation;
- mutation operation failed;
- mutation manifest mismatch;
- Git staging/Commit failure;
- ambiguous Commit outcome;
- durable ledger/journal unavailable;
- Push failure or remote divergence.

A transport timeout must not be interpreted as a terminal CUT failure. An ambiguous Commit outcome must be reconciled by searching Git history for the exact CUT ID and verifying the manifest/path/content evidence before retrying. Never create a second logical Commit merely because the client did not receive the first Commit response.

Recovery must preserve uncommitted canonical Markdown changes. It must not reset the worktree or discard unrelated changes. The exact journal/ledger authority, retention and reconciliation state machine remain open.

## 11. Contract alternatives

### Option A — Direct service-specific wrappers over cognition-fs

Each service owns a small adapter and Worker, while all three consume the same cognition-fs public API and shared neutral type sketches.

Advantages:
- minimal shared abstraction;
- preserves service autonomy;
- easy to test per service;
- no shared domain lifecycle.

Risks:
- duplicated small adapter logic;
- cross-service consistency depends on conformance tests.

### Option B — Shared cognition-runtime crate

Introduce a reusable crate containing trusted context, Workspace registry, queue abstraction, Mutation Manifest and Git adapter interfaces.

Advantages:
- reduces repeated infrastructure code;
- centralizes common contracts.

Risks:
- high risk of turning shared infrastructure into a hidden fourth authority;
- encourages a universal Worker lifecycle and queue policy despite different domain semantics;
- ProjC's per-Project concurrency and repository-wide Git lock may be obscured;
- increases coupling before service designs are mature.

### Recommendation

Prefer Option A for the first integration slice. Share only small domain-neutral value types and conformance tests after their contracts are accepted. Do not create a universal cognition-runtime crate or generic cognition Worker in V1. If duplication becomes material, extract a narrowly scoped crate later under a separate design decision.

## 12. Open decisions and unresolved protocol bindings

The following remain explicitly unresolved:
1. Trusted service identity source and authentication mechanism for AI-PM → each cognition service.
2. Exact reservation, submission, status and callback transport bindings for CUT V1.
3. Canonical payload byte serialization and digest representation.
4. Durable operational ledger/journal technology and crash-consistency boundary.
5. Exact Mutation Manifest serialization and whether operation IDs must be minted by cognition-fs or the Worker.
6. Git staging strategy for concurrent ProjC Project Writers sharing one worktree/index.
7. Whether service-local Push scheduling is implemented by each service process or an external scheduler.
8. Error-code namespace and mapping to transport responses.
9. Workspace registry cache invalidation and idle-handle lifecycle.
10. Exact audit retention and privacy policy.

These are not silently decided by this candidate. Any protocol-level item must be specified in the canonical protocol registry before cross-repository implementation, following the protocol authoring standard.

## 13. Required independent review focus

The reviewer should challenge:
- whether the adapter can derive Workspace roots without trusting LLM/caller paths;
- whether audit context can be misattributed under concurrent CUTs;
- whether manifest evidence is sufficient to reconcile actual Git diff;
- whether a crash between mutation and durable event recording can be recovered;
- whether ProjC concurrent Project mutations can stage/Commit without cross-CUT contamination;
- whether KB can operate without PostgreSQL;
- whether Git Commit/Push locks are repository-local and service-isolated;
- whether any shared abstraction accidentally transfers domain authority or creates a global lifecycle;
- whether the proposal improperly assumes the legacy ai-pm Worker/Queue/Git design.

## 14. Source evidence and provenance

Central design sources consulted:
- IV-COG-REWRITE-001, blob 8667edc6b681e5f0ddc73bb0b9fd8b973f03251e.
- IV-COG-REWRITE-002, blob 35db4058bc81e487ad68c423fac8dbb10705bc29.
- CUT Protocol V1, blob 8ad09c7ef54455652bf5aab6e584f4e1d362e4e4.
- KB V1 Service Design Baseline, blob 1437323ab3e65de83f909e5884354bdd852da9f0.
- PC V1 Service Design Candidate, blob b410a56df6d757593c3da24461b26c9cdcab0c91 (DRAFT).
- ProjC Data Model and Governance Baseline V1, blob fe8e33f05f3ddbe544545d7e3c5c1265fab43bac.
- Cognition loading indexes: KB blob c76324058b58e1adb2fda21b9ebe487b79e4dc9b; PC blob 9fd965619e9c0a8fb46a932c270a9876622acccf; ProjC blob 7443eeccb4acfce8663c327e9cfd34180245733.

Implementation source evidence:
- congition main HEAD ade66d5584856921bcddedcc451f46615bea211a.
- cognition-fs Cargo manifest blob bfd4b9db41fefd5c0a854f2bbf9a6c3d468bfb1d.
- cognition-fs public surface blob 3a34d708c68cd6944c51c968575080590e4e2147.
- Workspace implementation blob 895d74ffced66d73d9935c5c6a36c25170f7e375.
- Mutation audit implementation blob a471bc7107ea5c48ccd3e4127edf5193d55e90a.
- congition README blob bacf054f1ebd611d4caf968aab8274a18d832843 and AGENTS blob cecfaf9868a0f58012589dfaf5d7beb0d233ded4.

Legacy evidence:
- ai-pm master HEAD 991dec5d7e061f9b6b3e0c14d07c24738582cd1c. Legacy Worker/Queue/Git code is historical evidence only and is not a target architecture or porting instruction.

## 15. Status

DRAFT / DESIGN CANDIDATE V0.1. This candidate has not passed independent review and no Owner decisions in §12 are approved by its existence. It does not authorize implementation, database selection, API design freeze or protocol status promotion.
