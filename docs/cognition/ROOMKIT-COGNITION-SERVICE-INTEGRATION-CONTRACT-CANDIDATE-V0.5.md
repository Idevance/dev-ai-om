# RoomKit Cognition Service Integration Contract — Candidate V0.5

- Design ID: ROOMKIT-COGNITION-INTEGRATION-CONTRACT-CANDIDATE-V0.5
- Status: DRAFT / OWNER-DIRECTED SIMPLIFICATION — independent review required; not approved for implementation
- Parent Task: DEV-TASK-068
- Supersedes: V0.4 for future review; V0.1–V0.4 remain unchanged as historical candidates
- Prepared: 2026-12-18
- Governing architecture: IV-COG-REWRITE-001
- Reconciliation decision: IV-COG-REWRITE-002
- CUT protocol: IVP-AI-PM-COGNITION-CUT-001 v1.0 (Proposed; wire-level details TBD)
- Implementation target: Idevance/congition
- Source baseline: congition/main@ade66d5584856921bcddedcc451f46615bea211a
- Revision input: Owner confirmation on 2026-12-18 — one independent directory/workspace per product; same-product concurrency is not a V1 problem to solve.

> V0.5 is a documentation-only simplification. It deliberately removes distributed concurrency, cross-host Writer ownership, distributed fencing, repository-wide distributed Git locks and cross-host journal recovery from V1. It does not select a database, API, transport, deployment, process supervisor or implementation mechanism. It does not freeze CUT Protocol V1 or authorize source changes.

## 1. Executive summary

Each cognition product owns an independent content directory and independent Git repository:

- KB owns its own directory and repository.
- PC owns its own directory and repository.
- ProjC owns its own directory and repository.

The product directories and repositories are separate. A product's Cognition service is the only writer of its own directory. V1 assumes one active service Writer for each product; requests for that product are processed sequentially. V1 does not support concurrent writers for the same product, whether on one host or across hosts.

Cross-network directory access is prohibited. Hosts do not share or mount another host's working directory, Git metadata, index or worktree. Where a separate clone is used for distribution or backup, content and history move through Git synchronization only. A clone is a local copy, not a shared workspace and not a second authorized Writer.

The design retains the essential correctness controls:
1. Trusted service context determines product, directory, repository and Project scope; an LLM cannot choose arbitrary paths or roots.
2. All mutations are performed by the product's Cognition service through the bounded cognition-fs interface.
3. Each mutation has a complete service-owned operation envelope and ordered evidence.
4. A durable local operation journal supports restart recovery on the same product runtime/host. The journal is outside the canonical content directory and is not content authority.
5. Git staging is isolated to the current CUT's explicit manifest; actual staged content must match journal/manifest evidence exactly.
6. Git divergence, unexpected external edits, ambiguous recovery and integrity mismatches stop writes and require adjudication. No automatic force-push, destructive reset or silent adoption.
7. An accepted CUT is immutable. Correcting accepted business content requires a new CUT that writes the desired value.

The database is not selected by this candidate. Any operational persistence remains subordinate to the product's Markdown/Git content authority. KB must not be made dependent on PostgreSQL as its content authority.

## 2. V1 operating assumptions and explicit exclusions

### 2.1 Operating assumptions

- One product maps to one independent canonical content directory and one independent Git repository.
- One designated Cognition service runtime owns write authority for that product directory.
- That runtime has one active Writer process for the product; its queue is sequential/FIFO.
- A restart may resume the same product runtime on the same host using its local durable journal and local Git clone.
- Other clones, if present, are passive replicas for Git-based synchronization/backup; they do not write the same product's canonical content.
- Only the Cognition service may modify its canonical working directory. Manual editor changes and unrelated-process mutations are prohibited.
- Each product retains its own domain decision authority, Git history, remote and credentials.

### 2.2 Explicitly out of scope for V1

V1 does not design or promise:
- Multiple active Cognition service instances writing the same product.
- Concurrent Writers for one product directory.
- Cross-host Writer election, distributed FIFO lanes, distributed leases or fencing.
- Automatic failover of an active Writer to another host.
- Cross-host journal access or reconstruction of uncommitted post-image bytes.
- Concurrent ProjC Project-directory mutations.
- A repository-wide distributed Git lock or cross-host Git critical-section coordinator.
- Shared/network-mounted working directories, worktrees, Git metadata or indexes.

These are deferred future capabilities. Their absence is an intentional scope decision, not an unresolved V1 implementation defect. If high availability or multi-writer operation is later required, it must be introduced by a separately authorized design and review.

## 3. Product topology and ownership

| Product | Canonical directory | Git repository | V1 Writer model |
|---|---|---|---|
| KB | One KB-owned directory | Independent KB repository | One designated runtime; sequential requests |
| PC | One PC-owned directory | Independent PC repository | One designated runtime; sequential requests |
| ProjC | One ProjC-owned directory containing Project-scoped content | Independent ProjC repository | One designated runtime; sequential requests across the product |

No cross-product shared directory or repository is introduced. The three products may operate independently because their directories, repositories and authorities are separate. V1 does not prescribe concurrent execution as a correctness feature; sequential processing within each product is sufficient.

A Workspace is a bounded filesystem-operation and authorization context, not a Git Worktree. The service derives its root from trusted product/Project context. The LLM cannot supply an arbitrary root, repository, service identity or Project scope.

Only the designated service Writer may mutate the product directory. A passive clone on another host does not gain write authority. Cross-network transfer occurs through Git; direct filesystem access to another host is prohibited.

## 4. Component responsibilities

- **cognition-fs:** bounded file operations, path/revision validation, per-Workspace mutation exclusion and returned mutation evidence. It does not own Git, CUT lifecycle, approval, publication, queues or cross-service authority.
- **Product service adapter:** authentication/authorization, trusted directory derivation, operation-envelope validation and bounded LLM tool exposure.
- **Product Writer:** sequential CUT consumption, domain decision, operation journal, mutation manifest, Git staging/commit and terminal result.
- **Local operational persistence:** request identity, FIFO order, operation journal, recovery state, manifest and Git evidence. It is not canonical content authority.
- **Git adapter:** isolated staging, exact diff validation, commit evidence, fetch/push and visible divergence handling. Git commands remain unavailable to the LLM.
- **AI-PM:** CUT creation/confirmation/dispatch and Task lifecycle. It does not make the service's domain decision.

No universal shared Worker state machine or cross-service transaction is introduced. Neutral value types and conformance tests may be shared only after separate approval.

## 5. Trusted context and operation envelope

The service derives product identity, Project scope where applicable, canonical directory identity, repository identity, local Workspace root, CUT ID, service request ID, Writer identity and process identity from trusted server-side context. LLM input cannot select or override these values.

Each mutation carries an immutable service-owned envelope containing:
- service request ID and CUT ID;
- product and Workspace identity, and Project ID where applicable;
- Writer/process identity;
- unique operation ID and strictly increasing per-request operation sequence;
- operation kind and normalized Workspace-relative source/destination paths;
- expected precondition and intended postcondition, including content digest for byte-bearing operations;
- enqueue sequence and manifest association.

The adapter rejects missing or inconsistent trusted context before invoking mutation tools. It must not rely on cognition-fs's optional audit context as authorization.

The cognition-fs Revision remains an optimistic-concurrency token scoped to the Workspace session. It is not a durable restart credential.

## 6. Sequential Writer and local recovery

There is one active Writer process for a product directory. Requests are accepted into a durable FIFO queue and processed one at a time. No second Writer for the same product is started while the first is active or its state is ambiguous.

The local journal is stored outside the canonical content directory and excluded from Git staging. It records immutable operation intent before filesystem side effects and completion evidence after the side effect. Each content-bearing operation records the exact intended post-image or a locally recoverable immutable payload plus its digest. The journal is operational recovery metadata, not a second content authority.

Write-ahead sequence:
1. Allocate operation ID and sequence.
2. Persist complete OperationIntent and precondition.
3. Confirm the local journal durability boundary.
4. Execute one cognition-fs operation.
5. Observe resulting path/bytes and capture MutationAuditEvent.
6. Persist OperationCompleted with outcome, digest and path evidence.
7. Only then begin the next mutation.

If intent durability is unavailable, do not mutate. If completion cannot be persisted, stop the product Writer and recover before later requests proceed.

On same-host process restart, reconcile the oldest unfinished operation before admitting later requests:
- exact precondition holds and postcondition is absent: operation did not take effect; retry only if its operation-specific idempotency predicate permits;
- exact postcondition holds: record recovered completion from observed bytes/path evidence;
- neither or ambiguous state: preserve files and enter recovery_blocked; do not guess, overwrite, reset or release the Writer.

Create/replace/edit/delete/move operations require exact operation-specific pre/postcondition checks. Torn journal records or missing evidence fail closed unless verified prior records prove that no side effect could have occurred after the last complete intent.

V1 recovery is local to the designated product runtime/host. It does not promise automatic cross-host takeover or cross-host reconstruction. Loss of the host before Git synchronization may require manual operational recovery; this is an acknowledged limitation of the single-runtime V1 topology.

## 7. Git mutation and synchronization

Git is the canonical content/history authority. The service owns all Git operations for its product repository. Each CUT uses an isolated index or equivalent isolated staging mechanism and stages only explicit manifest paths.

Before commit:
1. Finalize and durably record the mutation manifest.
2. Verify actual working-tree changes are within the manifest.
3. Verify staged paths exactly equal the authorized manifest paths.
4. Verify staged blob/tree content matches operation completion digests.
5. Reject pre-existing staged/untracked content or unrelated path changes.
6. Create one coherent commit for the accepted CUT and verify its parent/tree/path evidence.
7. Persist commit evidence before persisting terminal accepted state.

Any mismatch fails closed. Do not commit partial or unexplained changes.

Cross-network synchronization is Git-only. No NFS/SMB/network mount, remote filesystem access, shared working directory, shared Git metadata or shared index is allowed. A passive clone fetches/pulls through Git under an operationally controlled synchronization procedure; it does not mutate the canonical directory or become a second Writer.

Push remains distinct from CUT acceptance under the existing architecture semantics. A transient push failure retains the local commit and does not reverse acceptance. A non-fast-forward push or unexpected remote movement enters remote_diverged: preserve local and remote evidence, stop further writes/commit/push as appropriate, and require explicit reconciliation. V1 does not prescribe automatic merge, rebase, reset, force-push or silent history rewriting.

V1 does not provide high-availability durability for an accepted local commit that has not yet reached the Git remote if the sole Writer host is permanently lost. This limitation must be documented operationally; changing acceptance semantics or adding replication-before-acceptance requires a separate Owner decision.

## 8. CUT lifecycle, acceptance and correction

A service request ID is immutable for one service-local CUT consumption. Same ID/same payload returns the existing state; same ID/different payload conflicts.

An accepted CUT requires:
- all intended mutations completed and journaled;
- manifest finalized;
- staged tree verified against the journal and manifest;
- one coherent Git commit created and verified;
- commit evidence durably recorded;
- terminal accepted state durably persisted;
- callback/outbox delivery attempted or queued for retry with the same request identity.

Callback failure does not undo acceptance. A timeout must not create a second logical commit. The exact CUT wire contract remains governed by the Proposed CUT Protocol V1; this document does not freeze routes, schemas or transport.

An accepted CUT is immutable. To correct accepted content, create a new CUT that writes the desired value. Do not discard, revert or rewrite the accepted CUT's history.

If an interrupted non-accepted CUT partially mutated the working tree, reconcile its journaled effects before processing later work. A business discarded outcome is not an undo mechanism. Ambiguous partial state remains recovery_blocked.

Domain authority remains separate:
- KB independently curates or discards its content under KB rules.
- PC preserves its protected human decision/publication boundary.
- ProjC owns Project-scoped technical cognition and its relationships.
- AI-PM owns CUT dispatch and Task lifecycle, not the service domain decision.

## 9. Idempotency, divergence and error handling

Commit recovery searches branch-reachable history for the exact service request ID, CUT ID and manifest digest, then verifies parent/tree/path evidence:
- one exact match: recover commit evidence and continue terminal persistence;
- no match: retry only after verifying current HEAD and exact manifest;
- multiple/conflicting matches or ambiguous refs: stop for adjudication.

At minimum distinguish:
- invalid authorization or trusted scope;
- product Writer already active;
- local journal unavailable or recovery pending/blocked;
- operation pre/postcondition ambiguity;
- unexpected working-tree edit or manifest mismatch;
- staged digest mismatch;
- ambiguous commit/ref outcome;
- callback delivery pending;
- push failure or remote_diverged;
- local clone synchronization required.

No failure path may silently absorb external edits, commit unrelated content, discard accepted history or continue after ambiguous canonical state.

## 10. Alternatives and trade-offs

**A — One designated sequential Writer per product (recommended V1).** Smallest safe operating model. It avoids distributed coordination and cross-host recovery while retaining trusted context, journaling, exact Git evidence and fail-closed behavior.

**B — Multiple service instances with distributed Writer coordination.** Deferred. Requires distributed ownership, process fencing, journal reachability, failover and Git serialization; not justified by the current operating assumption.

**C — Shared runtime/Worker across domains.** Not recommended. It risks merging KB, PC and ProjC domain lifecycle and authority.

V1 selects A as the Owner-confirmed scope direction. B may be reconsidered only through a separately authorized future design. This is not a database or deployment product selection.

## 11. Open decisions (not frozen)

1. Exact authentication mechanism and identity claims.
2. CUT reservation/submission/status/callback routes, schemas and payload limits.
3. Canonical serialization and digest algorithm/version.
4. Concrete local durable journal and operational coordination backend; no DB product is selected, and KB must not require PostgreSQL as content authority.
5. Git library/process choice, isolated-index implementation and supported platform behavior.
6. Git remote transport/authentication and server-side branch policy.
7. Commit metadata/trailer syntax and commit identity policy.
8. Callback/outbox transport and retry policy.
9. Local journal encryption, access control, compaction and retention.
10. OS/service-account enforcement that only the Cognition service mutates the canonical directory.
11. Authorized remote-divergence adjudicator and bounded reconciliation procedure.
12. Operational backup/restore procedure for the sole Writer host and locally accepted but not-yet-pushed commits.

No distributed lease/fencing backend, cross-host recovery payload store, multi-writer Git coordinator, database product/schema, API/MCP, deployment or CUT wire contract is selected.

## 12. Required conformance and fault-injection evidence

Before implementation authorization, a separate implementation Task must define evidence for:
1. A second Writer for the same product is not started while the designated Writer is active.
2. Requests for one product execute sequentially in durable FIFO order.
3. KB, PC and ProjC directories/repositories remain isolated.
4. An LLM cannot select an arbitrary root, repository or Project.
5. Missing operation envelope/CUT identity rejects mutation.
6. Journal intent is durable before filesystem side effect.
7. Crash after intent, after mutation and before completion is reconciled by exact pre/postcondition rules.
8. Ambiguous/torn journal evidence blocks later requests.
9. Manifest paths exactly match actual and staged Git paths.
10. Staged content digest mismatch prevents commit.
11. Pre-existing staged/untracked/unrelated content is not committed.
12. Accepted CUT A→B followed by corrective CUT B→A preserves both commits.
13. Commit creation/terminal persistence/outbox retry does not duplicate commits.
14. Manual or unrelated-process working-tree mutation is detected and not silently absorbed.
15. Git push failure preserves accepted local commit; non-fast-forward enters remote_diverged without automatic history rewrite.
16. Cross-network content synchronization uses Git only; no remote filesystem or shared worktree is used.
17. Passive clones do not acquire write authority for the canonical product directory.
18. Host loss with an accepted but unpushed local commit is handled according to the documented backup/restore limitation and does not falsely claim HA durability.

These are future conformance requirements. No implementation tests are executed or changed by this documentation task.

## 13. Historical review traceability

- V0.1–V0.3 findings and V0.3 independent-review conditions remain historical evidence.
- V0.4 introduced a multi-host coordination model to address the then-assumed multi-instance topology.
- On 2026-12-18, the Owner clarified and confirmed that V1 should assume one independent directory per product and should not solve same-product concurrent writers.
- Consequently V0.4 concerns that exist solely because of distributed multi-writer operation (cross-host fencing, distributed Writer lanes, repository-wide distributed Git lock, cross-host journal reachability/payload reconstruction and cross-host failover) are explicitly deferred, not carried as V1 blockers.
- V0.4 remains unchanged as a historical candidate and is superseded by this V0.5 candidate for future review.

## 14. Provenance and status

This candidate is based on the V0.4 contract, prior V0.3 independent review evidence, verified cognition-fs source facts and the Owner's 2026-12-18 scope confirmation. Source baseline remains Idevance/congition/main@ade66d5584856921bcddedcc451f46615bea211a; no source changes were made.

Status: **DRAFT / OWNER-DIRECTED SIMPLIFICATION**. Independent review is required before design acceptance. No source implementation, database selection, CUT Protocol V1 freeze, API/MCP, deployment, merge or runtime change is authorized.
