# RoomKit Cognition Service Integration Contract — Candidate V0.2

- Design ID: ROOMKIT-COGNITION-INTEGRATION-CONTRACT-CANDIDATE-V0.2
- Status: DRAFT / REMEDIATED DESIGN CANDIDATE — review required; not approved for implementation
- Parent Task: DEV-TASK-068
- Supersedes: Candidate V0.1 (retained unchanged as historical review target)
- Prepared: 2026-12-17
- Governing architecture: IV-COG-REWRITE-001
- Reconciliation decision: IV-COG-REWRITE-002
- CUT protocol: IVP-AI-PM-COGNITION-CUT-001 v1.0 (Proposed; wire-level details TBD)
- Implementation target: Idevance/congition
- Source baseline: congition/main@ade66d5584856921bcddedcc451f46615bea211a
- Legacy comparison only: ai-pm/master@991dec5d7e061f9b6b3e0c14d07c24738582cd1c
- Remediation target: author self-review DEV-REVIEW-068 result; findings R068-01..R068-08

> V0.2 is a design proposal only. It does not approve a service API, transport, wire format, database, concrete journal implementation, runtime deployment or source implementation. It does not freeze CUT Protocol V1. The concrete mechanisms below are normative recommendations for review, not implementation authorization.

## 1. Executive summary

The integration remains service-owned: each cognition service owns its Worker, domain decision, durable request/operation recovery, and Git adapter. cognition-fs remains a bounded Workspace file-operation component.

V0.2 closes the major V0.1 design gaps with four explicit rules:

1. **A Project Writer owns its CUT through terminal persistence.** It acquires the Project lane before any mutation and retains that ownership until accepted/discarded/failed state and evidence are durably recorded. A failed or ambiguous CUT blocks later mutations in that Project until reconciliation.
2. **Every mutation is write-ahead journaled.** A durable intent with a monotonic per-request sequence is persisted before the filesystem side effect; a completion record is persisted after it. Recovery reconciles intent-only operations against preconditions and postconditions.
3. **ProjC Git commits use a private per-CUT index.** The repository-wide Git coordinator serializes only index construction/verification, Commit/ref update and Push. It never stages the shared worktree wholesale. Each private index starts from the current service HEAD and receives only that CUT's validated Project-scoped paths.
4. **Acceptance is a durable commit protocol.** A CUT is accepted only after its exact manifest has been verified against its isolated index, the commit/ref result is verified, and the terminal result is durably recorded. Ambiguous outcomes are reconciled by request/CUT identity and content evidence, never by blind duplicate commit.

These rules preserve the fixed topology: KB and PC each have one service-level Writer; ProjC has per-Project FIFO Writers and cross-Project file-mutation concurrency, with one repository-wide Git critical section.

## 2. Baseline and scope

The source baseline is the merged RoomKit Filesystem V1 Task 05 implementation at `congition/main@ade66d5584856921bcddedcc451f46615bea211a`. Its public Workspace, permit, Revision and MutationAuditEvent types remain the intended filesystem seam. MutationAuditEvent is an in-process result returned to trusted service code; it is not itself durable, globally ordered, or a recovery credential.

This candidate does not require changing cognition-fs. The service layer supplies operation identity, durable ordering, journal persistence, request ownership, Git isolation and recovery.

## 3. Fixed topology and ownership

| Domain | Workspace | Writer scheduling | Git coordination |
|---|---|---|---|
| KB | One stable service Workspace | One service FIFO; one active CUT Writer | One KB repository lock |
| PC | One stable service Workspace | One service FIFO; one active CUT Writer | One PC repository lock |
| ProjC | One stable Workspace per Project directory in one repository/worktree | One FIFO lane per Project; at most one active CUT per Project; eligible Projects may mutate concurrently | One ProjC repository-wide Git lock |

A Workspace is a file-operation and authorization context, not a Git Worktree. ProjC does not create per-Project Git repositories, branches or worktrees.

Ownership is divided as follows:
- cognition-fs: safe file operations, Workspace path/revision validation, per-Workspace mutation exclusion and returned mutation evidence.
- Service adapter: authentication/authorization, trusted context derivation, operation envelope and bounded LLM-facing tools.
- Service Worker: one service request, domain decision, journal orchestration, manifest assembly, recovery and terminal result.
- Service queue: durable request ordering and exclusive Writer ownership.
- Service Git adapter: private-index staging, diff validation, commit/ref verification and scheduled push.
- AI-PM: CUT creation/confirmation/dispatch and Task lifecycle; it does not make domain acceptance decisions.

No shared Worker state machine or cross-service transaction is introduced.

## 4. Trusted context and operation envelope

The service derives service identity, Project scope, repository root, Workspace root, CUT ID, service-generated request ID and Writer identity from authenticated server-side context. LLM input cannot select a root, repository, service or Project. ProjC Project ID must be explicit and authorized.

Each mutation is wrapped in a service-owned operation envelope:
- immutable `service_request_id`, `cut_id`, `workspace_id`, `project_id?`, `writer_id`;
- unique `operation_id` generated by the Worker;
- strictly increasing `operation_seq` scoped to the service request;
- operation kind and normalized Workspace-relative source/destination paths;
- expected precondition (opaque Revision plus, where available, a separately computed content digest);
- intended postcondition (create/replace/delete/move and expected content digest where determinable).

The opaque cognition-fs Revision remains an optimistic-concurrency token only. It is not serialized as a durable recovery credential and is not assumed to survive process restart.

## 5. Durable Mutation Journal and crash recovery

### 5.1 Write-ahead protocol

For each operation, the Worker performs the following sequence:

1. Allocate the next `operation_seq` and a unique `operation_id` while holding the request's single-Writer ownership.
2. Append an `OperationIntent` containing the complete operation envelope and precondition to a service-local durable operational journal.
3. Flush the journal record to the durability boundary before invoking cognition-fs. A successful append that is only in process memory is not durable.
4. Execute exactly one filesystem operation using the trusted Workspace and expected Revision.
5. Capture MutationAuditEvent and independently compute/verify resulting content state where needed.
6. Append `OperationCompleted` with the returned event fields, resulting digest/revision evidence, created directories and operation outcome; flush it durably.
7. Only then allow the next operation for that CUT to begin.

The journal is outside the canonical cognition content tree and excluded from all service Git repositories and staging. It is operational recovery metadata, not a second content authority. KB must be able to use this contract without PostgreSQL. The journal backend is deliberately an interface-level choice here; selecting a concrete database or storage product is out of scope.

The journal must provide append ordering, unique operation identity, monotonic sequence per request, integrity detection and an explicit durable-flush result. If the durable append/flush is unavailable, the Worker must not begin a new filesystem mutation.

### 5.2 Recovery of an intent without completion

After restart, the Worker replays journal records in sequence and reconciles each intent-only operation before permitting later operations in that Workspace:

- If the exact precondition still holds and the postcondition does not, the operation did not take effect; it may be safely retried with the same operation ID only if the operation is proven idempotent under that precondition.
- If the exact intended postcondition holds, record a recovered completion with observed content digest and filesystem state.
- If neither precondition nor postcondition holds, or evidence is ambiguous, mark the request `recovery_blocked`, preserve the worktree, and require explicit service recovery. Do not guess, overwrite, reset or discard.
- A move is reconciled as a two-path state (source and destination); delete is reconciled by absence plus recorded precondition; directory creation/rollback is included in the operation's outcome evidence.

A request in `recovery_blocked` retains its Project/Workspace lane. Later CUTs for that same Workspace do not start until reconciliation resolves the ambiguity. Other ProjC Project lanes may continue.

### 5.3 Ordering guarantees

`operation_seq` is allocated and durably recorded before each mutation. Since there is at most one active Writer per Workspace, operations within one CUT and Workspace have a strict total order. The timestamp is diagnostic metadata only and is never used to establish ordering. A journal replay must reject duplicate sequence numbers with different operation IDs and duplicate operation IDs with different envelopes.

## 6. Writer ownership and queue scheduling

### 6.1 Writer lifetime

A Writer acquires an exclusive durable lane lease before its first mutation. The lease is bound to service, Workspace/Project, service_request_id, CUT ID and Writer generation. It is held through:
- domain decision and all file operations;
- manifest finalization;
- Git staging and commit/ref verification, if accepted;
- durable terminal-state/evidence recording;
- callback scheduling/outbox persistence.

The lease is not released merely because the LLM finished editing or the filesystem calls completed. It is released only after terminal state is durable and no ambiguous mutation/commit remains.

If the process crashes, the lease expires only into a recovery state; it is not immediately reassigned for new mutation. A recovery owner must reconcile journal and Git state before a new generation may acquire the lane.

### 6.2 ProjC scheduling

Each Project has a FIFO lane ordered by durable enqueue sequence. The dispatcher selects the oldest currently eligible head item across Project lanes; a blocked Project does not head-of-line block unrelated eligible Projects. Only one item per Project may be active. Different Project lanes may execute filesystem mutations concurrently.

A Project lane remains occupied through its terminal durable record. A later request for the same Project cannot modify the shared worktree while the earlier request is committing or reconciling.

KB and PC each retain one service-wide FIFO lane, so their behavior is equivalent to a single lane.

### 6.3 Workspace context

Do not mutate a shared Workspace audit-context slot concurrently. The Worker passes immutable request context to its adapter operation envelope; if the current cognition-fs API requires mutable audit context, the service adapter must serialize its set/operation/clear sequence within the one active Workspace Writer. No two CUTs may share that context concurrently.

## 7. ProjC private-index Git isolation

### 7.1 Problem and guarantee

ProjC shares one working tree and one Git index namespace at repository level. A repository lock alone serializes Git commands but does not isolate which concurrently modified files enter a Commit. Therefore, V0.2 rejects shared-index `git add -A` or whole-worktree staging as an acceptable strategy.

The required invariant is:

> A CUT Commit contains only the verified changes belonging to that CUT's manifest and authorized Project directory. Changes from another Project Writer, pre-existing user edits, unrelated staged content or recovery metadata must never be swept into it.

### 7.2 Proposed private-index algorithm

Under the repository-wide Git lock, for one CUT:

1. Verify the Project lane is still owned by the same request/Writer generation and its journal has no unresolved operation.
2. Read the current service branch HEAD as the commit base. The branch ref must not change while this Git critical section is active.
3. Create a unique temporary index file outside the repository worktree (or in a protected service runtime directory) and set `GIT_INDEX_FILE` for every Git index operation in this transaction. Never use the shared `.git/index`.
4. Initialize the private index from the exact current HEAD tree (`read-tree HEAD` semantics).
5. Stage only the manifest's normalized paths, all constrained beneath the authorized Project directory, into the private index. Use explicit path arguments; no wildcard or repository-wide add.
6. Verify the private-index tree diff against the CUT manifest:
   - every staged path is in the manifest's allowed path set and Project prefix;
   - every expected create/modify/delete/move is represented correctly;
   - no manifest path has an unexplained staged delta;
   - content digests and Git blob/tree evidence agree with the completed journal where available;
   - no journal/recovery files or unrelated Project paths are present.
7. Create the commit object from the verified private index tree with the CUT ID, service request ID and manifest digest in commit metadata/message trailers.
8. Update the service branch ref with compare-and-swap against the HEAD read in step 2. If the ref changed, discard this attempt's private index/commit candidate and rebuild from the new HEAD after revalidating the manifest. Do not force-update.
9. Verify the resulting branch HEAD is the expected commit and record commit SHA, parent SHA, tree SHA, manifest digest and exact changed paths durably before reporting accepted.
10. Remove the temporary index only after commit/ref and journal state are safely recorded.

The Git adapter must use argument-safe process invocation (no shell string interpolation). Temporary index files require restrictive permissions, unique names, cleanup on success/failure and startup cleanup that never touches the shared index.

### 7.3 Concurrent Project writes

Project A and Project B may mutate distinct Workspace directories concurrently. While A is committing, B may continue file mutations, but B's files are not staged because A uses a private index initialized from HEAD and stages only A's manifest paths. When B later acquires the Git lock, it initializes from the then-current HEAD and stages only B's paths.

The per-Project lane prevents a later CUT in A from changing A's files before A's current manifest is committed. The private index prevents B's independent worktree changes from entering A's commit. Repository lock serializes branch-ref advancement and all Git metadata operations that affect the shared repository.

If the manifest contains a path outside the authorized Project prefix, fail closed. If a path is concurrently modified by a non-Writer actor, digest/precondition reconciliation fails and the request is blocked; do not widen the manifest.

### 7.4 Other services

KB and PC use the same isolated-index principle even though each has one Writer: do not sweep unrelated or pre-existing staged changes into a CUT commit. Each service has its own repository, index, credentials and lock.

## 8. Manifest, commit and terminal-state protocol

The finalized manifest is derived from durable journal completion records, not from timestamps or an in-memory event list alone. It contains:
- immutable request/CUT/service/Workspace/Project/Writer identity;
- ordered operation IDs and sequences;
- canonical changed-path set and move mappings;
- precondition and observed postcondition evidence;
- operation outcomes and rollback/created-directory evidence;
- manifest digest over a canonical serialization (serialization format remains a protocol/design dependency, not frozen here).

Before commit, the Git adapter verifies the isolated-index diff against this manifest. A mismatch is a hard failure and requires reconciliation.

Accepted transition:
1. Manifest is finalized and durable.
2. Private-index tree is verified against the manifest.
3. Commit object and branch-ref advancement are verified.
4. Commit evidence is durably recorded.
5. Terminal `accepted` result is durably persisted.
6. Callback/outbox delivery is attempted; retry uses the same service request identity.

A callback failure does not undo acceptance. A timeout never triggers a second logical commit.

Discarded transition: durable domain decision plus zero unaccounted canonical mutations; if speculative file edits occurred, they must be safely reconciled/reverted under a separate recorded operation before discarded can be terminal.

Failed transition: only after the service has durably recorded an unrecoverable failure. If state is ambiguous, use `recovery_blocked` as a non-terminal operational state; do not report terminal failed merely to release the lane.

## 9. Idempotency and ambiguous commit recovery

The service request ID is generated by the service and immutable for the CUT consumption. Same ID/same payload returns existing state; same ID/different payload is a conflict.

If a process crashes around commit/ref update:
- Search the service branch history and relevant commit objects for the exact service request ID, CUT ID and manifest digest.
- Verify parent/tree/path evidence against the durable manifest.
- If the exact commit is already reachable and the ref is correct, record the commit evidence and continue terminal persistence without creating another commit.
- If the commit object exists but the branch ref was not advanced, revalidate current HEAD and manifest; advance only with compare-and-swap when the intended parent is still current, otherwise rebuild a new verified commit from current HEAD.
- If evidence cannot distinguish committed from uncommitted state, keep the lane blocked for recovery. Never blindly retry `commit`, reset, force-push or discard unrelated work.

## 10. Push behavior

Push is independent of CUT acceptance. Each service attempts scheduled Push according to the architecture baseline (once per minute). Push failure retains local commits and does not reverse accepted CUTs. Remote divergence stops blind retry and surfaces a diagnosable condition. Push uses the service repository lock and never force-pushes, resets or rewrites history.

## 11. Domain authority and lifecycle

- KB independently curates or discards its domain content; no additional general human confirmation gate is introduced after CUT confirmation.
- PC preserves its protected human decision/publication boundary; a CUT is not approval to publish.
- ProjC independently owns Project-scoped technical facts and relationships such as `implements`.
- AI-PM owns CUT creation/confirmation/dispatch and Task lifecycle, not the service's domain decision.
- No shared infrastructure layer can approve, publish, classify or transfer authority between services.

## 12. Alternatives and trade-offs

**A — Service-specific adapters and Workers (recommended).** Small repeated adapters, clear authority, least coupling. Share only neutral value types and conformance tests after approval.

**B — Shared cognition-runtime.** Less duplication but creates premature coupling and risks a hidden fourth authority, universal Worker lifecycle or queue semantics that do not fit ProjC.

**C — Shared Git coordinator library only.** Could later extract private-index mechanics, but only after KB/PC/ProjC independently validate the same contract and the extraction does not own request lifecycle or domain state.

Option A remains the V1 recommendation. C may be considered later as a narrow technical extraction; B is not recommended.

## 13. Error and recovery states

At minimum distinguish:
- authorization denied / invalid trusted scope;
- invalid path, stale revision or foreign permit;
- journal unavailable or durability failure;
- intent-only operation / postcondition ambiguity;
- manifest mismatch;
- Project lane recovery-blocked;
- private-index creation/staging/verification failure;
- branch compare-and-swap conflict;
- ambiguous commit/ref outcome;
- durable terminal-record failure;
- push failure / remote divergence.

No failure path may release a Workspace lane while canonical file or Git state remains ambiguous.

## 14. Open decisions (not frozen)

1. Authentication mechanism and exact identity claims.
2. CUT reservation/submission/status/callback routes, schemas and payload limits.
3. Canonical serialization and digest algorithm/version for manifest and payload.
4. Concrete durable journal backend and retention policy (must meet write-ahead flush contract; KB cannot require PostgreSQL).
5. Exact lease implementation and fencing-token storage.
6. Git process/library choice and supported private-index behavior on target platforms.
7. Commit metadata/trailer syntax and commit identity policy.
8. Callback/outbox transport and retry policy.
9. Operational journal encryption, access control, compaction and privacy/retention.
10. Handling of external/manual edits to canonical working trees (V1 recommendation: detect and block; never absorb implicitly).

None of these choices promotes CUT Protocol V1 or selects a database. Any wire-level decision belongs in the canonical protocol registry after separate review and approval.

## 15. Required conformance and fault-injection evidence

Before any implementation can be authorized, a separate implementation Task must define tests proving:

1. Two ProjC Project Writers mutate concurrently; A's private-index commit excludes B's changes.
2. Two CUTs for one Project never overlap mutation, commit or terminal persistence.
3. A blocked Project lane does not block an unrelated eligible Project.
4. Pre-existing staged/untracked changes never enter a CUT commit.
5. A crash after durable intent but before mutation safely retries or records no-op.
6. A crash after filesystem mutation but before completion record is recovered from exact postcondition evidence.
7. An ambiguous commit/ref update is reconciled without duplicate logical commit.
8. A failed terminal-record write keeps the lane held and prevents the next same-Project Writer.
9. Duplicate sequence/op IDs with conflicting envelopes are rejected.
10. Cross-Project path, journal path and unrelated repository path staging are rejected.
11. KB works with the selected journal backend without PostgreSQL.
12. Push failure does not reverse accepted; divergence stops blind retry.

These are acceptance requirements for a future implementation design, not tests executed by this documentation task.

## 16. V0.1 remediation traceability

| Finding | V0.2 remediation | Status |
|---|---|---|
| R068-01 ProjC shared index contamination | Private per-CUT index from current HEAD; explicit manifest/project-prefix staging; tree verification; CAS ref update | Addressed in design; implementation proof pending |
| R068-02 Writer lifecycle incomplete | Durable lane held from pre-mutation through terminal persistence; recovery blocks same Workspace | Addressed in design |
| R068-03 No strict operation sequence | Durable monotonic operation_seq allocated before side effect; timestamps diagnostic only | Addressed in design |
| R068-04 Crash window between mutation and audit | Write-ahead intent + flush before side effect; completion flush after; postcondition recovery | Addressed in design |
| R068-05 Context-free mutation possibility | Immutable operation envelope required for every mutation; adapter rejects missing CUT/request/Writer context | Addressed in design |
| R068-06 Revision treated as recovery token | Revision is optimistic concurrency only; durable recovery uses operation IDs, journal and content evidence | Addressed in design |
| R068-07 ProjC scheduling fairness unclear | Per-Project FIFO lanes; oldest eligible head selected; blocked lane does not block other Projects | Addressed in design |
| R068-08 CUT correlation too weak | request ID + CUT ID + manifest digest in commit evidence and durable terminal record | Addressed in design |

## 17. Provenance and status

V0.2 is a new candidate, not an edit to the historical V0.1 review target. It inherits the same source baseline for design continuity; the exact `congition/main` HEAD must be refreshed before any implementation Task.

Status: **DRAFT / REMEDIATED CANDIDATE**. The author self-review findings have design responses, but no independent review has occurred. No Owner decision, protocol freeze, database choice, service implementation, PR or deployment is authorized by this document.
