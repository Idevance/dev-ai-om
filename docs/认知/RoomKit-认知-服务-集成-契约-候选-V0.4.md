# RoomKit Cognition Service Integration Contract — Candidate V0.4

- Design ID: ROOMKIT-COGNITION-INTEGRATION-CONTRACT-CANDIDATE-V0.4
- Status: DRAFT / V0.3 INDEPENDENT-REVIEW REMEDIATION CANDIDATE — independent incremental review required; not approved for implementation
- Parent Task: DEV-TASK-068
- Supersedes: Candidate V0.3 for future review only; V0.2 and V0.3 are retained unchanged
- Prepared: 2026-12-18
- Governing architecture: IV-COG-REWRITE-001
- Reconciliation decision: IV-COG-REWRITE-002
- CUT protocol: IVP-AI-PM-COGNITION-CUT-001 v1.0 (Proposed; wire-level details TBD)
- Implementation target: Idevance/congition
- Source baseline: congition/main@ade66d5584856921bcddedcc451f46615bea211a
- Revision inputs: DEV-REVIEW-068-V0.3-IND (PASS WITH CONDITIONS; C1–C4 and V3-05/V3-06) plus Owner-confirmed multi-instance, one-Writer-per-directory, service-only working-tree, no-network-filesystem and Git-only cross-network synchronization constraints

> V0.4 is a documentation-only design proposal responding to the independent V0.3 review and the Owner clarification that canonical working directories are host-local and cross-network content synchronization occurs only through Git. It does not approve an API, transport, wire format, database, journal implementation, process supervisor, runtime deployment or source implementation. It does not freeze CUT Protocol V1. The concrete mechanisms below are normative requirements for subsequent design and review, not implementation authorization.

## 1. Executive summary

The integration remains service-owned: each cognition service owns its Worker, domain decision, durable request/operation recovery, and Git adapter. cognition-fs remains a bounded Workspace file-operation component.

V0.4 incorporates the V0.3 independent review and the Owner-confirmed network boundary:

1. Cognition services may run as multiple service instances, coordinated through durable cross-instance task and Writer scheduling state.
2. **Canonical working directories are host-local.** A host must not access another host's canonical directory through NFS, SMB, network mounts, remote filesystem protocols or any other direct filesystem path.
3. Each participating host has its own independent local Git clone/working tree. Cross-network transfer of canonical content and history occurs only through Git operations against the configured Git remote. A Git clone is a local working copy; no Git metadata directory, index or working tree is shared across hosts.
4. A logical Writer lane is globally exclusive across service instances for its canonical domain directory (KB/PC) or ProjC Project directory. The owning process writes only its host-local working copy. Different ProjC Project lanes may mutate concurrently.
5. Only Cognition service processes may modify their host-local canonical working copies. Manual/editor/unrelated-program edits are prohibited.
6. Git operations for one repository are serialized across service instances by a durable repository-wide coordination lane; local Git locks remain additional per-clone protection. Remote ref updates must be non-forced and fail visibly on divergence.
7. An unfinished oldest task is recovered before later requests in the same logical Writer lane can execute. A new owner must not take over while the previous Writer process can still execute side effects, including local mutation, commit or push.
8. Business correction of already accepted content is a new CUT that writes the desired prior value; it is not an in-place discard/revert of the old CUT.
9. Every expected Git staged change must match the durable operation journal and manifest exactly; missing or mismatched integrity evidence fails closed.

The DB is an operational coordination/recovery facility only. Git commit history remains the canonical cognition content/history authority. KB, PC and ProjC remain independent authorities and repositories.

The critical ownership rule is **one active Writer process per logical directory lane across all service instances**, with each process operating on a host-local working copy. KB and PC each have one service-wide logical lane; ProjC has one logical lane per Project directory. Different ProjC Project lanes may be mutated concurrently, while Git operations for the shared ProjC repository remain globally serialized across instances.

## 2. Baseline and scope

The source baseline remains the merged RoomKit Filesystem V1 implementation at `congition/main@ade66d5584856921bcddedcc451f46615bea211a`. The current `congition/main` repository rules and exact cognition-fs source were re-read for this revision.

Relevant verified source facts:
- `Workspace` owns an in-process mutation lock and audit-context slot.
- A `MutationPermit` serializes mutations only within the specific Workspace instance that issued it.
- `Workspace::open` creates a process-unique Workspace instance identity; opening the same root in another process does not share the first process's in-memory lock or audit context.
- `MutationAuditEvent` is immutable result evidence returned to the trusted caller, but is not durable, globally ordered, or a recovery credential.
- The audit context may be absent; the current filesystem component deliberately permits context-free mutation events. The service adapter must therefore enforce a bound operation envelope before dispatch.
- Revision tokens are process/session scoped and must not be reused as restart-stable recovery evidence.

This candidate does not require changing cognition-fs. It specifies the service-side contract required to use it safely. If implementation later proves that the current filesystem API cannot satisfy a required invariant, that becomes a separately authorized design/API task; it must not be silently patched within this contract.

The operating model explicitly requires host-local working copies and Git-only cross-network synchronization. A local canonical directory is never shared across hosts. The DB scheduling identity is a logical directory lane shared across service instances and hosts; only its current owner may write its own host-local clone. Process lifecycle/host-level ownership remains the physical process-exclusivity enforcement. A DB lease expiry alone is not proof that the old process has stopped.

## 3. Fixed topology and ownership

| Domain | Logical directory / host-local Workspace | Writer scheduling across service instances and hosts | Git coordination |
|---|---|---|---|
| KB | One logical service directory; each participating host has an independent local clone | One global service-wide FIFO lane; one active Writer process across all instances | One cross-instance KB repository Git lane |
| PC | One logical service directory; each participating host has an independent local clone | One global service-wide FIFO lane; one active Writer process across all instances | One cross-instance PC repository Git lane |
| ProjC | One logical Project directory per Project in one repository; each host has an independent local clone | One global FIFO lane per Project; one active Writer process across all instances for that Project; different Project lanes may run concurrently | One cross-instance ProjC repository-wide Git lane |

A Workspace is a host-local file-operation and authorization context, not a Git Worktree. Each host-local clone is an independent local copy of the same repository. ProjC does not create per-Project Git repositories, branches or worktrees. No canonical working directory, Git metadata directory or Git index is mounted/shared across hosts.

**Logical-lane and host-local directory rule:**
- Every lane has a stable logical directory identity independent of host path, clone path or process ID.
- The scheduler records the sole owner instance, host, local clone, process identity and generation for that lane.
- Only the current lane owner may mutate its host-local directory. No second service instance on any host may own the same logical lane concurrently.
- A host-local canonical directory is never opened remotely or shared through a network filesystem.
- Different ProjC Project lanes are independent and may mutate concurrently, including on different hosts.
- Reads may observe working-tree state as permitted by the central architecture; no snapshot-read guarantee is introduced.
- If ownership or replica synchronization is uncertain, the directory remains unavailable for new writes.

Ownership:
- cognition-fs: bounded file operations, path/revision validation, per-Workspace-instance mutation exclusion and returned mutation evidence.
- Service adapter: authentication/authorization, trusted directory derivation, immutable operation envelope and bounded LLM tools.
- Service Worker process: one lane-owned request, domain decision, journal orchestration, manifest, recovery and terminal result.
- DB coordination: durable enqueue order, lane owner/generation/process identity, recovery state and operational evidence references.
- Service Git adapter: isolated staging, diff validation, commit/ref verification and scheduled push.
- AI-PM: CUT creation/confirmation/dispatch and Task lifecycle.

No shared Worker state machine or cross-service transaction is introduced.

## 4. Trusted context and operation envelope

The service derives service identity, Project scope, logical directory identity, repository identity, host-local clone/Workspace root, CUT ID, service-generated request ID, service instance ID, host identity, operating-system process identity and Writer generation from trusted server-side context. LLM input cannot select a root, repository, service or Project. ProjC Project ID must be explicit and authorized.

Each mutation is wrapped in a service-owned immutable operation envelope:
- `service_request_id`, `cut_id`, `workspace_id`, optional `project_id`, `writer_id`;
- `service_instance_id`, process identity, and monotonically increasing Writer generation;
- unique `operation_id` and strictly increasing per-request `operation_seq`;
- operation kind and normalized Workspace-relative source/destination paths;
- expected precondition and intended postcondition, including content digest for byte-bearing operations;
- enqueue sequence and lane identity.

Every mutation must have a complete validated envelope. The adapter must reject a missing CUT/request/Writer/instance/generation context before exposing or invoking mutation tools. It must not rely on cognition-fs's optional audit context as the authorization mechanism.

The opaque cognition-fs Revision remains an optimistic-concurrency token only. It is not serialized as a durable recovery credential and is not assumed to survive process restart.

## 5. Durable Mutation Journal and crash recovery

### 5.1 Write-ahead protocol

For each operation, the owning Writer process:
1. Allocates the next `operation_seq` and unique `operation_id` under the durable lane ownership.
2. Appends an immutable `OperationIntent` containing the complete envelope and precondition.
3. Flushes the intent to the journal's actual durability boundary before invoking cognition-fs.
4. Executes exactly one filesystem operation in the lane's sole active Writer process.
5. Captures the returned MutationAuditEvent and independently observes the resulting bytes/path state.
6. Appends `OperationCompleted` with returned event fields, content digest, path evidence and outcome; flushes durably.
7. Only then begins the next operation for that CUT.

The journal is outside every host-local canonical content directory and excluded from Git staging. It is operational recovery metadata, not a second content authority. It must be durably reachable by every service instance that may be assigned recovery/takeover for the logical lane; an instance-local journal that another eligible recovery instance cannot read is non-conforming. Journal access is through its selected service durability backend, not by mounting another host's canonical directory. KB must satisfy this contract without requiring PostgreSQL. The concrete journal/coordination backend remains unselected.

If durable intent cannot be confirmed, no filesystem mutation begins. If completion cannot be durably recorded, the lane remains occupied and recovery reconciles the intent against observed state.

### 5.2 Process crash and restart recovery

On restart, the scheduler reads the DB's durable task/lane state and selects the oldest unfinished request for that lane before admitting later requests. Recovery replays journal records in sequence:
- exact precondition holds and postcondition absent: operation did not take effect; retry only if its operation-specific idempotency predicate permits;
- exact postcondition holds: record recovered completion from observed bytes and path evidence;
- neither or both ambiguous: preserve the working tree and set `recovery_blocked`; do not guess, overwrite, reset or release the lane.

Operation-specific predicates are mandatory:
- create: target absent means not executed; target digest equals intended digest means executed; any other target state is ambiguous;
- replace/edit: current digest equal to pre-image means not executed; current digest equal to intended post-image means executed; otherwise ambiguous;
- delete: target exists with recorded pre-image evidence means not executed; target absence means executed only when the journal proves the exact target and parent/path scope; unexpected replacement/type is ambiguous;
- move: source/destination pair must match one of the exact before/after states; both present, both absent or conflicting destination content is ambiguous.

For every content-bearing operation, the durable journal must retain or reference immutable exact post-image bytes (or an equivalent content-addressed payload) sufficient for another eligible recovery instance to reconstruct the operation in its own local clone; a digest alone is not enough to reconstruct lost uncommitted bytes. The payload reference and digest are bound to the operation envelope. This recovery payload is operational evidence, not a second canonical content authority; canonical content/history is still materialized and committed through Git. If exact post-image bytes cannot be recovered, cross-host recovery must remain `recovery_blocked` and require adjudication rather than guessing.

The journal must detect torn/invalid records. A torn tail may be ignored only if verified prior records remain intact and there is proof no side effect could have occurred after the last verified intent. Otherwise the lane is `recovery_blocked`.

### 5.3 Durable coordination and outbox

DB coordination records contain request identity/payload digest/enqueue sequence, logical lane identity, owner instance/host/local-clone/process identity, generation, lease/recovery state, operation/journal references, manifest and Git evidence references, terminal state and outbox delivery state. The durable coordination backend must make the logical lane and repository-wide Git lane visible consistently to all participating service instances. Enqueue order is durable and never inferred from timestamps.

If accepted terminal state is durable but callback delivery is absent, recovery reconstructs/retries the outbox using the same service request identity; it must not create a second commit or reverse acceptance. A coordination-store outage before intent persistence prevents new mutations. An outage during recovery keeps the lane blocked.

### 5.4 Ordering guarantees

Operation sequence is allocated and durably recorded before side effects. There is one active Writer process per directory, so operations in that directory have a strict total order. Wall-clock timestamps are diagnostic only. Duplicate sequence numbers with different operation IDs or duplicate IDs with different envelopes are integrity errors.

## 6. Writer ownership and queue scheduling

### 6.1 One process per directory

The DB determines FIFO order and the current logical lane owner across multiple Cognition service instances. The logical invariant is stronger and mandatory: **at most one process across all participating hosts may hold write authority for a logical canonical-directory lane at any moment.** The owner writes only its own host-local clone; a separate clone on another host does not create permission for a second owner.

A lane owner record includes service, stable logical directory identity, host-local directory/clone identity, request/CUT, service instance ID, host identity, process identity, generation, lease/heartbeat state and recovery state. Acquiring a lane must be atomic in the coordination mechanism across all participating hosts. The winning process opens/uses only its own host-local write-capable Workspace; losing instances on every host wait and do not open a competing Writer for the same logical lane.

A service instance may own multiple distinct ProjC Project lanes only when each lane maps to a different logical Project directory and each directory has its own exclusive Writer process. No two processes, on the same or different hosts, may own one logical Project lane concurrently.

### 6.2 Lease expiry is not process termination

A heartbeat timeout or lease expiry moves the logical lane to `recovery_pending`; it does not permit a second Writer process to begin writing, even on a different host with a separate local clone. The previous process must be confirmed unable to execute further side effects before a replacement process is activated. The prohibition on cross-network filesystem access prevents the replacement host from touching the old host's directory, but does not by itself stop the old process from creating commits or pushing stale content.

The takeover invariant is:
> The new Writer process may begin only after the previous Writer process is known to have terminated or has been reliably prevented from executing any further filesystem, Git or terminal-state side effect.

Heartbeat expiry must be evaluated using one authoritative coordination-time/lease-measurement model selected with the process-fencing mechanism; timestamps remain diagnostic and never establish FIFO order. Clock skew, pauses, delayed heartbeats or coordination-store unavailability must fail closed. A DB compare-and-swap, row lock, TTL or incremented generation alone cannot prove this invariant if an old process can resume and still mutate its local clone or perform Git side effects. The design therefore requires a process-lifecycle/host-level termination or fencing mechanism for the previous owner, plus stale-generation rejection at every side-effect boundary. The concrete supervisor/host mechanism remains unselected. If termination/fencing cannot be proven, keep the logical lane blocked; do not start another Writer process.

The same termination/fencing rule applies to the repository-wide Git coordination lane: an expired repository-lane lease does not authorize a replacement while the prior process may still fetch, commit, update refs or push. This is not a requirement for two Writer processes to race and then rely on application-level generation checks. It is a prohibition on concurrent ownership of the same logical directory lane or repository Git lane. Generation is an additional stale-owner identity and audit guard, not a substitute for process termination/fencing. Every filesystem mutation, journal completion append, Git-critical-section entry, fetch/commit/ref/push operation and terminal-state persistence must reject a stale process identity or generation.

### 6.3 Writer lifetime and FIFO

The Writer owns its lane from before the first mutation through:
- domain decision and all file operations;
- manifest finalization;
- Git staging/commit/ref verification if accepted;
- durable terminal-state and evidence persistence;
- callback/outbox persistence.

The lane is not released when the LLM finishes editing or file operations complete. Later same-lane requests wait until the request is durably terminal and no mutation/commit ambiguity remains.

KB and PC each have one service-wide FIFO lane. ProjC has one FIFO lane per Project directory; the scheduler may dispatch the oldest eligible head request from each idle Project lane, while preserving FIFO within that Project. A blocked Project does not block unrelated Project directories.

### 6.4 cognition-fs Workspace and audit-context scope

At source baseline `ade66d5584856921bcddedcc451f46615bea211a`, the mutation lock and audit-context slot belong to an in-process `Workspace` instance. Permits are bound to that instance; opening the same canonical root in another process creates a separate lock/context. Therefore cognition-fs does not itself coordinate two service instances accessing the same directory.

The service contract must ensure only the lane-owning process creates/uses a write-capable Workspace for that logical directory. **Within one process, exactly one write-capable Workspace instance may be opened for a given canonical directory.** A second write-capable open for the same directory in that process must be rejected by the service layer. Mutation calls and `set_audit_context` / `clear_audit_context` must use the same Workspace mutation permit and be serialized. The adapter must always attach validated CUT/Writer context and reject context-free mutation results. No cognition-fs source change is authorized by this document.

## 7. ProjC private-index Git isolation

### 7.1 Required invariant

ProjC has one logical repository with independent host-local clones. Project directories have independent logical Writer lanes and may mutate concurrently in their respective local copies. All repository-level Git operations across all service instances/hosts are serialized by one durable repository-wide coordination lane; each clone's native Git locks are only local defense-in-depth. The logical directory lane must be acquired before mutation; the repository Git lane is acquired only after the journaled mutation set is complete. No code path may wait for a directory lane while holding the repository Git lane. Scheduled Push/fetch workers acquire only the repository Git lane and must not acquire a Writer lane. This lock order is mandatory to avoid cross-lane deadlocks. A repository lock alone does not isolate the staged snapshot.

A CUT Commit must contain only the verified changes belonging to its manifest and authorized Project directory. No other Project's changes, pre-existing staged content, journal files or unrelated paths may be included.

### 7.2 Private-index algorithm

Under the durable cross-instance repository-wide Git coordination lane:
1. Revalidate that the Project lane's owning process/request/generation is still current and all journal operations are complete.
2. Fetch and verify the configured remote branch head; record its exact commit as the synchronization base.
3. Confirm that the current Project directory was synchronized from the recorded remote base before this CUT began, and that its current differences from that base are exactly attributable to this CUT's completed journal operations. Any unexplained local edit or pre-existing unpushed local commit stops processing and enters `remote_diverged` or `recovery_blocked`; do not overwrite local content.
4. Create a unique private `GIT_INDEX_FILE` outside the canonical content tree and initialize it from that exact remote HEAD tree.
5. Stage only explicit normalized manifest paths beneath the authorized Project directory; never use shared-index staging or `git add -A`.
6. Verify the private-index tree diff has exactly the manifest path set and expected operation outcomes.
7. For every create/replace, require staged Git blob digest to equal the durable journal completion digest. For delete, require exact path absence. For move, require source absence and destination blob digest equality.
8. Missing digest, unexplained staged path, path-prefix violation, mismatch or inability to determine a required blob is a hard integrity failure. Do not commit; reconcile or set `recovery_blocked`.
9. Create commit metadata binding service request ID, CUT ID and manifest digest.
10. Create the commit with the fetched remote HEAD as parent and advance only the host-local service branch ref using compare-and-swap against the exact local ref observed before commit; never force-update the local ref. Remote Push is a separate operation governed by §10. When Push is attempted, it must use a non-forced fast-forward/ref update; if the remote head has moved incompatibly or Push is non-fast-forward, preserve the local commit and enter `remote_diverged`; do not automatically merge, rebase, reset or rewrite history.
11. Verify the resulting local ref, parent, tree, commit and path evidence; durably record them before accepted terminal state. Remote Push/ref outcome is tracked separately under §10. A remote push failure does not reverse a locally durable accepted CUT, but it blocks further repository commits until the pending Push or divergence/network state is reconciled according to the approved recovery policy.

The private index isolates staging state; it is not a snapshot of the working tree and does not itself prevent concurrent file mutation. Directory-level Writer ownership plus exact journal-to-working-tree-to-index digest comparison supplies the required proof.

### 7.3 Concurrent Project writes

Project A and Project B may mutate distinct directories concurrently, including on different hosts and in separate local clones. The global repository Git coordination lane serializes their fetch/commit/push phases. A's private index stages only A's manifest paths and must verify their exact digests. B's changes remain unstaged in A's index. B later constructs its own private index from the then-current remote HEAD under the same cross-instance repository lane.

If any path changes during staging or digest verification, the operation fails closed. Do not widen the manifest or adopt unexplained changes. Before a Writer begins a new CUT, it must acquire the logical Project lane and the repository Git coordination lane, fetch the latest remote branch state, and synchronize its host-local Project directory from that state only when the Project lane is idle and no journaled mutation or unpushed commit is pending. Synchronization may update only the authorized Project directory; it must not checkout/reset the entire shared working tree while other Project lanes may have local mutations. Any unexplained local change or same-Project remote divergence blocks the lane for reconciliation. The synchronization base commit must be recorded in the CUT's durable operation envelope/manifest.

### 7.4 KB and PC

KB and PC also use isolated staging and exact journal-to-index verification. Each has its own repository, host-local clone, index, credentials and cross-instance repository Git lane. Before a new KB/PC CUT begins, the owning lane synchronizes its clean host-local working copy from the latest remote branch under that repository lane; because each has one service-wide Writer lane, no other same-repository content mutation may be active during this synchronization.

## 8. Manifest, commit and terminal-state protocol

The canonical manifest is derived from durable journal completion records. It includes request/CUT/service/Workspace/Project/Writer/process/generation identity, enqueue and operation sequences, ordered operation IDs, normalized paths and move mappings, exact pre/postcondition evidence, content digests and operation outcomes.

Before commit, the Git adapter must prove equality between:
1. journaled operation completion;
2. observed working-tree paths and bytes;
3. private-index staged tree/blob contents.

No optional `where available` digest check is permitted for a content-bearing operation. Missing or mismatched evidence prevents commit.

Accepted transition:
1. all operations are complete and journaled;
2. manifest is finalized and durable;
3. private-index tree is exactly verified;
4. commit and ref advancement are verified;
5. commit evidence is durably recorded;
6. terminal `accepted` state is durably persisted;
7. callback/outbox delivery is attempted/retried with the same request identity.

A callback failure does not undo acceptance. A timeout never creates a second logical commit. V0.4 does not yet prove that a locally accepted commit object survives loss of the host before scheduled Push. The implementation design must resolve this durability gap without silently changing the existing rule that Push is independent of CUT acceptance; until a durable recovery/replication strategy is specified, host-loss durability of an accepted-but-unpushed commit remains an open gate.

**Business correction:** an accepted CUT is immutable. To restore an earlier value, create a new CUT that writes that value. Example: CUT-1 writes A→B and is accepted; CUT-2 later writes B→A and is independently accepted. The first CUT and its commit remain unchanged.

The CUT Protocol V1 outcome vocabulary is not changed here. A non-accepted CUT that has made no canonical mutation may follow its existing domain outcome. If an interrupted/failed CUT has partially mutated the working tree, its journaled effects must first be reconciled. Do not treat business `discarded` as an undo operation for accepted content. Any required compensating mutation must be a new journaled forward operation within a controlled recovery context; if safe attribution is impossible, remain `recovery_blocked`. For uncommitted speculative edits, the pre-image source for a compensating operation is the relevant blob at the recorded Git HEAD, and it may be used only after its content digest is verified against the journaled precondition. Do not use an unqualified checkout/reset or infer a pre-image from the current working tree.

Terminal `failed` must not be used merely to release an ambiguous lane.

## 9. Idempotency and ambiguous commit recovery

The service request ID is immutable for one service-local CUT consumption. Same ID/same payload returns existing state; same ID/different payload conflicts.

Commit recovery searches branch-reachable history for the exact service request ID, CUT ID and manifest digest, then verifies parent/tree/path evidence:
- one exact reachable commit with matching evidence: record commit evidence and continue terminal persistence;
- no matching commit: retry only after verifying current HEAD and exact manifest;
- conflicting/multiple matches or ambiguous ref state: block for adjudication;
- do not search unbounded dangling/unreachable objects as a required recovery mechanism;
- never blindly duplicate commit, reset, force-push or discard unrelated work.

Outbox recovery reuses the durable terminal accepted state and same request identity; it never repeats the content commit.

## 10. Push behavior

Push is independent of CUT acceptance. Each service attempts scheduled Push according to the architecture baseline (once per minute), under the durable cross-instance repository-wide Git coordination lane. A transient network failure retains local commits and does not reverse accepted CUTs; retry uses the same commit/ref evidence. A non-fast-forward update or unexpected remote branch movement enters `remote_diverged`: fetch and preserve evidence, but do not automatically merge, rebase, reset, force-push or rewrite history. Repository commits remain blocked until a separately authorized reconciliation path resolves the divergence. No host may synchronize by copying files or mounting another host's working directory; Git is the only cross-network content synchronization mechanism.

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
- lane already owned / same-directory Writer process already active;
- owner heartbeat/lease expired but prior process termination not proven;
- remote synchronization pending / remote branch diverged / non-fast-forward push;
- local clone not reconciled to remote branch / host-local worktree drift;
- recovery pending / recovery blocked;
- stale generation or process identity;
- coordination store unavailable / journal durability failure / torn journal;
- intent-only operation / operation-specific pre/postcondition ambiguity;
- missing or mismatched journal, working-tree or staged-blob digest;
- manifest/path-prefix mismatch;
- private-index staging/verification failure;
- branch compare-and-swap conflict / ambiguous commit-ref outcome;
- terminal-state persistence failure;
- outbox delivery pending / push failure / remote divergence.

No failure path may start a second same-directory Writer or release a lane while canonical file or Git state remains ambiguous.

## 14. Open decisions (not frozen)

1. Authentication mechanism and exact identity claims.
2. CUT reservation/submission/status/callback routes, schemas and payload limits.
3. Canonical serialization and digest algorithm/version for manifest and payload.
4. Concrete durable journal and coordination backend; KB must not require PostgreSQL.
5. Host-local clone topology is fixed: no network-mounted/shared canonical directories; cross-network content synchronization is Git-only. The concrete process/host termination-proof or fencing mechanism for safe lane takeover remains open.
6. Git process/library choice and supported private-index behavior on target platforms; Git remote transport/authentication and server-side ref policy.
7. Commit metadata/trailer syntax and commit identity policy.
8. Callback/outbox transport and retry policy.
9. Operational journal encryption, access control, compaction and retention.
10. OS/service-account enforcement that only Cognition service processes can mutate canonical working trees.
11. Authorized remote-divergence adjudicator, evidence packet, bounded recovery allowlist and safe transition out of remote_diverged; automatic merge/rebase/reset/force-push remains prohibited unless separately decided.
12. Remote branch authority and server-side ref policy, including treatment of administrator, bot or other out-of-band ref advancement.
13. Durability/recovery of an accepted local commit object and exact commit SHA if the owning host is lost before scheduled Push; preserve the existing Push-independent acceptance rule unless the Owner separately changes it.
14. Durable storage, access control, encryption and retention for exact post-image payload bytes/content-addressed references required to recover uncommitted operations on another host; these remain operational recovery metadata, not canonical content authority.
15. Enforcement and verification of Writer-lane-before-repository-lane lock ordering, including deadlock, starvation and lock-holder failure behavior.

These choices remain open. No DB product/schema, host orchestration, API/MCP, deployment or CUT wire contract is selected by this candidate.

## 15. Required conformance and fault-injection evidence

Before implementation authorization, a separate implementation Task must define tests proving:
1. Two service instances contend for one KB/PC lane; only one process opens a write-capable Workspace.
2. Two instances contend for one ProjC Project lane; only one process mutates that directory.
3. Two distinct ProjC Project directories mutate concurrently on separate hosts/local clones; the durable repository-wide Git coordination lane serializes fetch/commit/push across all instances.
4. A Writer process pauses or loses heartbeat; a second process cannot start until the first is proven terminated/fenced.
5. A DB lease expires while the old process remains alive; lane remains blocked and old process cannot be treated as safely replaced.
6. Same-directory Workspace instances cannot be independently opened for write by competing processes under the selected runtime enforcement.
7. Coordination DB outage before intent flush prevents mutation; outage during recovery blocks later same-lane requests.
8. Accepted CUT A→B followed by corrective CUT B→A preserves both commits.
9. Partial unaccepted operation recovery follows exact create/replace/delete/move predicates.
10. Staged blob digest differs from journal completion digest; commit is rejected.
11. Stale process/generation cannot mutate, complete journal, enter Git critical section or persist terminal state.
12. Accepted terminal state with missing callback delivery reconstructs outbox without another commit.
13. Torn journal tail is handled without losing verified history or overlooking possible side effects.
14. Prohibited manual/external working-tree edit is detected as integrity incident and never silently absorbed.
15. Private index excludes pre-existing staged/untracked content and other Project paths.
16. Branch-reachable commit recovery finds exactly one request/CUT/manifest identity or fails closed.
17. Two hosts use independent local clones; attempts to access the other host's canonical directory by network filesystem/path are rejected, and only Git transfers repository content.
18. Two service instances on different hosts contend for the same logical directory lane; only one receives Writer ownership and the other cannot open a write-capable Workspace.
19. Two ProjC Project lanes on different hosts mutate concurrently; all Git fetch/commit/push operations are serialized by the durable repository-wide Git coordination lane.
20. A remote branch advances while a local Project lane is active; same-Project path divergence blocks, while unrelated Project commits are preserved in the next private-index tree.
21. A non-fast-forward push preserves local commits, records `remote_diverged`, performs no force-push/automatic rewrite and blocks subsequent repository commits pending reconciliation.
22. A stale generation is rejected at filesystem mutation, journal completion, Git lock entry, commit/ref/push and terminal-state persistence.
23. A second write-capable Workspace open for the same directory in the same process is rejected.
24. A host-local Writer crashes and a different host is selected for recovery; the new instance can read the durable journal, verifies prior process termination/fencing, reconstructs exact uncommitted post-image bytes from durable payload references, synchronizes via Git and reconciles before admitting later work.
25. A content-bearing operation has only a digest and no recoverable post-image payload; cross-host recovery remains blocked and does not invent/recreate bytes.
26. A host fails after a local commit is accepted but before Push; the recovery design proves how the exact commit object and accepted commit SHA remain recoverable without violating Push-independent acceptance.

These are future conformance/fault-injection requirements. No implementation tests are executed or changed by this documentation task.

## 16. Independent V0.2 review finding traceability

| Finding | V0.3 disposition |
|---|---|
| IND-068-01 stale Writer after lease expiry | Normative same-directory single-process ownership; lease expiry enters recovery_pending; replacement forbidden until old process termination/fencing is proven; DB CAS/TTL alone insufficient |
| IND-068-02 discard/revert pre-image | Accepted-CUT correction is a new CUT; no business rollback/discard of accepted content; partial unaccepted operations use journaled recovery |
| IND-068-03 optional digest verification | Fail-closed equality required among journal completion, observed working-tree content and private-index staged blobs/tree |
| IND-068-04 operation idempotency | Exact create/replace/delete/move pre/postcondition predicates |
| IND-068-05 recovery allowlist | Resume/reconcile exact intent; verify exact postcondition; journaled compensating forward operation; explicit adjudication; no direct unjournaled file edits |
| IND-068-06 audit-context scope | Verified from source: context/permit/lock are per Workspace instance and process; adapter must ensure one Writer process per directory and bind context per operation |
| IND-068-07 lease semantics | Owner/process/generation/heartbeat/expiry and recovery-pending semantics; expiry is not takeover authorization |
| IND-068-08 Git history search | Search branch-reachable history using request/CUT/manifest and parent/tree evidence |
| IND-068-09 torn journal/outbox | Torn-tail fail-closed rules and terminal-state-driven outbox reconstruction |
| IND-068-10 worktree reconciliation | Detect drift; no external mutation is allowed; never silently adopt unexpected bytes |

## 17. V0.3 independent-review condition disposition

| Review item | V0.4 disposition | Remaining gate |
|---|---|---|
| C1 — physical topology and termination proof | Owner clarification incorporated: no cross-network directory access; each host uses an independent local clone; cross-network content sync is Git-only. | Concrete old-process termination/host-fencing mechanism and fault-injection proof remain open before implementation-design sign-off. |
| C2a — instance-spanning Git lock | Defined as one durable repository-wide coordination lane across service instances/hosts, with per-clone Git locks as local defense-in-depth. | Concrete coordination backend and failure/fencing semantics remain open. |
| C2b — journal reachability | Journal must be in a durable service backend reachable by every eligible recovery instance; local-only journals are non-conforming. | Concrete backend and durability guarantees remain open; KB must not require PostgreSQL. |
| C3 — stale-generation side-effect rejection | Normative rejection required at filesystem mutation, journal completion, Git critical-section entry, commit/ref/push and terminal persistence. | Implementation conformance and fault-injection evidence required. |
| C4 — one Workspace per directory per process | Normative: exactly one write-capable Workspace instance per canonical directory per process; second open rejected. | Service-layer enforcement and conformance test required. |
| V3-05 — compensating pre-image | For uncommitted speculative edits, use the Git HEAD blob as pre-image only after digest verification against the journaled precondition; no checkout/reset shortcut. | Clarification added to §8. |
| V3-06 — heartbeat clock | Lease/heartbeat measurement must use one authoritative time source/measurement model selected with the fencing mechanism; wall-clock timestamps remain non-ordering diagnostics. | Concrete clock source, monotonicity/tolerance and failure semantics remain open. |

## 18. V0.4 unresolved risk register

| Finding | Severity candidate | Current disposition | Required independent challenge |
|---|---|---|---|
| V4-01 remote divergence adjudication | P2 | Automatic merge/rebase/reset/force-push prohibited; repository commits blocked in `remote_diverged`. | Define authorized adjudicator, evidence packet, bounded recovery allowlist and safe return transition. |
| V4-02 repository Git-lane fencing | P1/P2 | Same old-process termination/fencing and stale-generation rules apply to the repository-wide Git lane. | Prove a paused former owner cannot fetch, commit, update refs or push after takeover. |
| V4-03 host-local clone synchronization | P2 | Path-scoped Project sync and quiescent KB/PC sync required; unexplained dirty state blocks. | Verify untracked/dirty/local-commit handling and concurrency with other Project directories. |
| V4-04 remote branch authority / external writers | P2 | Unexpected remote movement is fail-closed; server-side policy remains open. | Define behavior for administrator/bot/out-of-band ref advancement and branch protection assumptions. |
| V4-05 accepted local commit durability before Push | P1/P2 | Existing Push-independent acceptance semantics preserved, but host-loss recovery of an accepted unpushed commit is not yet proven. | Determine how exact commit object/SHA survives host loss without silently making Push an acceptance gate. |
| V4-06 lane lock ordering | P2 | Directory lane before mutation; repository Git lane only after journal completion; no inverse acquisition. | Verify all worker, scheduler and Push paths obey the order and avoid starvation/deadlock. |
| V4-07 cross-host recovery payload | P1/P2 | Durable journal must retain/reference exact post-image bytes; digest-only evidence cannot reconstruct a lost host's uncommitted mutation. | Verify payload durability/access/security and ensure it remains operational recovery metadata, not a second content authority. |

## 19. Provenance and status

V0.4 is a new candidate derived from V0.3 and the independent V0.3 review. V4-01…V4-07 are explicitly unresolved review risks, not approved implementation choices. It preserves V0.2 and V0.3 unchanged as historical review targets. The Owner's network-boundary clarification is recorded as: no cross-network directory/filesystem access; each host uses a local Git clone; cross-network content synchronization is Git-only.

Sources read for this revision:
- `Idevance/dev-ai-om/AGENTS.md` and Cognition Loading Policy.
- IV-COG-REWRITE-001, KB V1 baseline, PC V1 candidate, ProjC domain baseline and CUT Protocol V1.
- RoomKit Filesystem V1 Task 00–05 taskbooks and Task 05 implementation baseline.
- V0.2 Candidate, author self-review, independent review request, and Owner-provided independent review result IND-068-01…09.
- `Idevance/congition/main@ade66d5584856921bcddedcc451f46615bea211a`: `audit.rs`, `workspace.rs`, `lib.rs`, and concurrency/audit tests.

Key source facts: cognition-fs locks and audit context are per Workspace instance, not cross-process; same-root opens in distinct processes do not share the in-memory lock/context. The service layer must enforce directory-level single-process ownership.

Status: **DRAFT / V0.3 INDEPENDENT-REVIEW REMEDIATION CANDIDATE**. Independent incremental review is required. Host-local working copies and Git-only cross-network synchronization are now explicit; concrete process fencing, journal/coordination backend, remote divergence adjudication, accepted-unpushed-commit durability and cross-host recovery payload handling remain open. No implementation, database selection, CUT Protocol V1 freeze, API/MCP, deployment, merge or runtime change is authorized. No implementation, database selection, CUT Protocol V1 freeze, API/MCP, deployment, merge or runtime change is authorized.
