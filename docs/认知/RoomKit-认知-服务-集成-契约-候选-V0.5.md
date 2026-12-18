# RoomKit Cognition Service Integration Contract — Candidate V0.5

- Design ID: ROOMKIT-COGNITION-INTEGRATION-CONTRACT-CANDIDATE-V0.5
- Status: OWNER-ACCEPTED DESIGN (2026-12-18) — R1 simplified to one OS exclusive lock plus orderly drain; R2 move pre-image/post-image rules retained; independent R1/R2 re-review PASS after three MINOR precision fixes; accepted by the Owner; implementation is not authorized and requires a separate Task and explicit authorization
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
- The single-Writer exclusion is physically enforced through a genuine operating-system-managed exclusive resource — for example, an exclusive OS-level file lock held open by the Writer process — not through the mere existence or absence of a lock file or any other on-disk marker. Writer ownership is the held OS resource itself; observing that a lock file exists is not ownership verification. The ownership handle is acquired before any journal write or write-capable Workspace open and remains held for the Writer's entire lifetime.
- The OS exclusive lock handle is held for the Writer's entire lifetime. The handle is kept by the Writer runtime and is not exposed to mutation code or closed by unrelated code paths.
- Every write operation runs only while the Writer holds that lock. The Writer does not begin a new operation after shutdown starts.
- Orderly shutdown stops accepting new requests, waits for the current operation to finish, ensures its required journal completion record is durable, and then releases the OS lock. An in-flight Git staging/commit step of the current CUT is part of this drain; the lock is not released while a staging/commit sequence is in flight, and an interrupted commit remains handled by the §9 commit-recovery rules. The design does not add a separate shutdown journal record or a second shutdown-only capability.
- If the Writer process crashes, the operating system releases its lock. A replacement Writer must first acquire the same OS exclusive lock, then run the existing journal recovery rules before accepting new requests. The lock is the single-Writer exclusion mechanism; lock-file existence, PID checks and timeouts are not substitutes for the OS lock.
- If the Writer detects that it no longer holds the lock while still running, it stops starting operations and fail-closes. Recovery must not proceed on the assumption that an in-flight operation completed; the prior process must exit before recovery is allowed, and a replacement establishes that exit only through positive host-local process-supervision or OS termination evidence — never through a timeout. If prior-process exit cannot be established, recovery remains blocked for adjudication. The implementation must choose an OS lock primitive whose ownership and release behavior supports this process-lifetime rule.
- The ownership lock is host-local. It does not introduce cross-host locks, distributed locks, fencing, Writer election or automatic takeover; those remain deferred per §2.2.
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

Within one process, exactly one write-capable Workspace instance may be opened for a given canonical product directory; a second write-capable open must be rejected by the service layer. cognition-fs permits unsynchronized sibling Workspace instances over the same root by design, so this rule is service-owned, not filesystem-enforced.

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

There is one active Writer process for a product directory. Requests are accepted into a durable FIFO queue and processed one at a time. The OS exclusive lock defined in §2.1 prevents a second process from writing the same product directory. The Writer holds the lock for its lifetime. Orderly shutdown stops accepting new requests, waits for the current operation to finish and its completion evidence to become durable — an in-flight Git staging/commit step of the current CUT is part of this drain — then releases the lock. After a process crash, the OS releases the lock; a replacement must acquire it before reconciling the local journal. If lock ownership is unexpectedly lost while the prior process is still running, that process must stop and exit; recovery waits until that exit is established by positive host-local process-supervision or OS termination evidence and otherwise remains blocked for adjudication. No separate quiescence record, finalization guard, Writer generation or completion watermark is required.

The local journal is stored outside the canonical content directory and excluded from Git staging. It records immutable operation intent before filesystem side effects and completion evidence after the side effect. Each content-bearing operation records the exact intended post-image or a locally recoverable immutable payload plus its digest. The journal is operational recovery metadata, not a second content authority.

Write-ahead sequence:
1. Allocate operation ID and sequence.
2. Persist complete OperationIntent and precondition.
3. Confirm the local journal durability boundary.
4. Execute one cognition-fs operation.
5. Observe resulting path/bytes and capture MutationAuditEvent.
6. Persist OperationCompleted with outcome, digest and path evidence.
7. Only then begin the next mutation.

If intent durability is unavailable, do not mutate. If completion cannot be persisted, stop the product Writer and recover before later requests proceed. Duplicate operation sequence numbers with different operation IDs, or duplicate operation IDs with different envelopes, are integrity errors that stop the product Writer.

On same-host process restart, reconcile the oldest unfinished operation before admitting later requests:
- exact precondition holds and postcondition is absent: operation did not take effect; retry only if its operation-specific idempotency predicate permits;
- exact postcondition holds: record recovered completion from observed bytes/path evidence;
- neither or ambiguous state: preserve files and enter recovery_blocked; do not guess, overwrite, reset or release the Writer.

Operation-specific idempotency predicates are mandatory:
- create: target absent means not executed; target present with content digest equal to the intended post-image means executed; any other target state is ambiguous;
- replace/edit: current digest equal to the recorded pre-image digest means not executed; current digest equal to the intended post-image digest means executed; otherwise ambiguous;
- delete: target exists with recorded pre-image evidence means not executed; target absence means executed only when the journal proves the exact target and parent/path scope; an unexpected replacement or object type is ambiguous;
- move: the source/destination pair must match one of the exact recorded before/after states; both present, both absent or conflicting destination content is ambiguous.

Torn journal records or missing evidence fail closed unless verified prior records prove that no side effect could have occurred after the last complete intent.

Recovery actions are limited to: exact intent replay under the operation's idempotency predicate; evidence-backed recovered completion recorded from observed bytes; a journaled compensating forward operation in a controlled recovery context; or explicit adjudication. No unjournaled file mutation is permitted.

V1 recovery is local to the designated product runtime/host. It does not promise automatic cross-host takeover or cross-host reconstruction. Loss of the host before Git synchronization may require manual operational recovery; this is an acknowledged limitation of the single-runtime V1 topology.

## 7. Git mutation and synchronization

Git is the canonical content/history authority. The service owns all Git operations for its product repository. Each CUT uses an isolated index or equivalent isolated staging mechanism and stages only explicit manifest paths.

Before the first mutation of a CUT, the Writer records the repository HEAD as the synchronization base in the request's durable operation envelope/manifest and verifies that the working tree differs from that base only by this CUT's journaled operations. Pre-existing dirty paths, untracked content or unpushed local commits block the CUT for reconciliation instead of being committed. All working-tree and parent comparisons in this section use that recorded base.

Before commit:
1. Finalize and durably record the mutation manifest.
2. Verify actual working-tree changes relative to the recorded synchronization base are within the manifest.
3. Verify staged paths exactly equal the authorized manifest paths.
4. Verify staged content per operation kind: for create/replace, the staged Git blob digest equals the journal completion digest; for delete, the exact path is absent from the staged tree; for move, the source path is absent and the destination blob digest equals the journal completion digest.
5. Reject pre-existing staged/untracked content or unrelated path changes.
6. Create one coherent commit for the accepted CUT whose metadata durably binds the service request ID, CUT ID and manifest digest (exact trailer syntax remains open under §11.7), and verify its parent equals the recorded synchronization base together with its tree/path evidence.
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

For uncommitted speculative edits and any compensating or recovery operation, the pre-image is anchored to the recorded synchronization base, and the journal records which of the two cases applies:
- target path exists in the synchronization base: the pre-image is that base tree's Git blob for the path. The Writer reads the blob from the base tree, verifies its content digest against the journaled precondition, and only then uses it as the recovery pre-image.
- target path does not exist in the synchronization base: the absence of the path at the base is the legitimate pre-image. The Writer must not read content from a nonexistent blob and must not treat base absence as a verification failure; recovery verifies that the current state is explained by this CUT's journaled operations on top of that absence.

This definition applies to every operation kind without contradiction: create has a target-path-absence pre-image; replace/edit of a path that exists at the base uses that base blob; delete proves its recorded original content from the base blob before any compensating step. A move has a two-path pre-image and post-image, not merely a source pre-image: at the move's operation boundary the source must exist as the expected regular file with digest-verified content, and the destination must not exist. If the source exists at the synchronization base, its pre-image is the digest-verified base blob; if it was created by an earlier operation in the same CUT, its pre-image is that earlier operation's digest-verified journal post-image. The destination pre-image must be path-absence at the move boundary: if it was absent at the synchronization base, use recorded base-absence; if a prior operation in the same CUT created it, the journal proves it exists and the move must be rejected rather than overwrite it. A destination already present at the synchronization base also makes the move invalid. The move's post-image is the paired state source-absent plus destination-present with the expected content digest. Before recovery, classify only the exact recorded before-pair (source present with expected digest, destination absent) or exact after-pair (source absent, destination present with expected digest); any other pair, including both-present, both-absent, unexpected object type or conflicting destination content, is ambiguous and enters recovery_blocked. Where another operation's precondition refers to content created by an earlier operation of the same CUT, the journal's recorded post-image of that earlier operation is the pre-image source, digest-verified in the same way.

Before any recovery action executes, the Writer must verify that the current state matches the expected pre-image and the operation's recorded recovery preconditions. A current state that does not match the expectation, cannot be proven to match, or is ambiguous enters recovery_blocked. Recovery must never guess, silently overwrite, automatically substitute another version as the pre-image, or rewrite Git history. Do not use an unqualified checkout/reset or infer a pre-image from the current working tree.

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
19. A duplicate launch of the product runtime fails to acquire the OS exclusive lock and refuses to write. The Writer holds the lock for its lifetime. Orderly shutdown stops accepting requests, waits for the current operation and its required durable journal completion evidence — an in-flight Git staging/commit step of the current CUT is part of the drain — then releases the lock. After process crash, the OS releases the lock; a replacement acquires it before journal recovery. If lock ownership is unexpectedly lost while the prior process remains alive, it must stop and exit, and recovery waits until process exit, established by positive host-local process-supervision or OS termination evidence (never a timeout) and otherwise blocked for adjudication. No separate shutdown record, finalization guard, Writer generation or completion watermark is required.
20. A second write-capable Workspace open for the same canonical product directory within one process is rejected by the service layer.
21. Recovery uses only the allowlisted actions; for a path present at the synchronization base it uses the digest-verified base Git blob as pre-image, and for a path absent at the base it uses recorded base-absence without attempting to read a nonexistent blob; current state is verified against the expected pre-image and journaled recovery preconditions before any recovery action. Move conformance verifies both paths: source-present/expected-digest plus destination-absent is the exact before-state; source-absent plus destination-present/expected-digest is the exact after-state; the destination must be absent at the move boundary and must never be overwritten. A base-existing destination or a destination created earlier in the same CUT rejects the move. Any other source/destination pair enters recovery_blocked. No guessing, silent overwrite, unqualified checkout/reset or unjournaled file mutation is permitted.
22. Commit recovery locates the accepted commit by its bound service request ID, CUT ID and manifest digest, or fails closed when the identity cannot be found exactly once.

These are future conformance requirements. No implementation tests are executed or changed by this documentation task.

## 13. Historical review traceability

- V0.1–V0.3 findings and V0.3 independent-review conditions remain historical evidence.
- V0.4 introduced a multi-host coordination model to address the then-assumed multi-instance topology.
- On 2026-12-18, the Owner clarified and confirmed that V1 should assume one independent directory per product and should not solve same-product concurrent writers.
- Consequently V0.4 concerns that exist solely because of distributed multi-writer operation (cross-host fencing, distributed Writer lanes, repository-wide distributed Git lock, cross-host journal reachability/payload reconstruction and cross-host failover) are explicitly deferred, not carried as V1 blockers.
- V0.4 remains unchanged as a historical candidate and is superseded by this V0.5 candidate for future review.
- 2026-12-18: Independent design review DEV-REVIEW-068-V0.5-IND completed — PASS WITH CONDITIONS; Owner authorized the fix; conditions C1–C7 applied in place (see §14).


**2026-12-18 Owner-directed R1 simplification.** The Owner rejected the added WriterQuiesced proof machinery as disproportionate to the V1 single-Writer requirement. The current R1 rule is intentionally limited to one OS-managed exclusive lock held for the Writer process lifetime; orderly shutdown stops new requests, drains the current operation and durable completion evidence, then releases the lock; after a process crash, the OS releases the lock and a replacement acquires it before journal recovery. If lock ownership is unexpectedly lost while the prior process remains alive, it must stop and exit before recovery proceeds. The following mechanisms are removed from the current contract and are not V1 requirements: WriterQuiesced, shutdown-finalization guard, Writer-generation terminality, final journal/completed-operation sequence binding and completion watermark. R2 move two-path before/after-state rules are unchanged. This supersedes the DEV-TASK-068 §18 quiescence-proof amendment (recorded in §14 below) and its corresponding R1 review questions; it does not authorize implementation.

## 14. Provenance and status

This candidate is based on the V0.4 contract, prior V0.3 independent review evidence, verified cognition-fs source facts and the Owner's 2026-12-18 scope confirmation. Source baseline remains Idevance/congition/main@ade66d5584856921bcddedcc451f46615bea211a; no source changes were made.

**2026-12-18 post-review amendment (conditions C1–C7, Owner-authorized).** The independent design review [DEV-REVIEW-068-V0.5-IND](../../result/DEV-TASK-068/DEV-REVIEW-068-V0.5-independent-review-result-2026-12-18.md) of blob `02c2e0b1aa3477edc25506b851b0a841dbaca43e` returned PASS WITH CONDITIONS and confirmed the Owner Single-Product / Single-Directory / Single-Writer scope is faithfully executed with no distributed residue. The following local-correctness amendments are applied in place — none reintroduces a distributed mechanism: resource-enforced single-Writer ownership token, restart termination gate and stale-process rejection (§2.1, §6 — review condition C1 / finding V5-01); exactly one write-capable Workspace instance per canonical directory per process (§4 — C2 / V5-02); operation-specific idempotency predicates and per-kind staged verification (§6, §7 — C3 / V5-03); commit metadata binding of service request ID, CUT ID and manifest digest (§7 — C4 / V5-04); recorded synchronization base with pre-CUT clean-state check (§6/§7 — C5 / V5-05); bounded recovery action allowlist and digest-verified synchronization-base pre-image rule (§6/§8 — C6 / V5-06); duplicate-operation integrity rule (§6 — C7 / V5-07); conformance additions §12(19)–(22). Status of the V0.5 author self-review's "one write-capable Workspace" retention claim is hereby made accurate by this amendment (review finding V5-02). The R1 (C1) mechanism wording in this paragraph is historical: the Owner-directed R1 simplification (§13) replaced it with the current process-lifetime OS exclusive lock rule; the C2–C7 content described here remains current.

**2026-12-18 R1/R2 targeted revision (Owner-directed; precision fixes to the applied C1/C6 amendment text, no scope change).** **R1** refines the single-Writer ownership-token semantics (§2.1, §6, §12(19)): side effects require operation-scoped guards atomically acquired through an encapsulated ownership controller; each guard pins the genuine OS-managed handle through the complete side-effect boundary and required immediate evidence; orderly shutdown closes the guard gate, drains in-flight guards and durable completion evidence before releasing the handle; unexpected loss closes the gate and blocks recovery while an in-flight outcome remains unproven; a replacement Writer must establish orderly quiescence or independently proven prior-process termination, because acquiring a now-free token alone proves neither termination nor completion of in-flight effects. No check/use gap or premature release is permitted. No cross-host lock, distributed lock, fencing, Writer election or automatic takeover is introduced. **R2** defines both recovery pre-image cases and makes move's two-path contract explicit (§8, §12(21)): source must exist with the expected digest, destination must be absent at the move boundary; base-existing or same-CUT-created destinations reject the move; recovery recognizes only exact source-present/destination-absent before-state or source-absent/destination-present expected-digest after-state; all other pairs block recovery. No Owner V1 scope decision, product topology, CUT Protocol V1 semantics or source baseline changed. The R1 operation-scoped-guard wording in this paragraph is historical: the Owner-directed R1 simplification (§13) replaced it with the current process-lifetime OS exclusive lock rule; the R2 move two-path content remains current.

**2026-12-18 R1 orderly-quiescence proof amendment (historical; superseded by the later Owner-directed simplification).** The prior R1 text required a replacement Writer to establish orderly quiescence but did not define a verifiable proof. This amendment defines a controller-generated `WriterQuiesced` terminal journal record (§2.1, §6, §12(19)): it is created only after the guard gate is permanently closed, all in-flight guards and side-effect capabilities have drained, and required completion evidence is durable; the controller writes it through a controller-only shutdown-finalization path while the genuine OS handle is still held; it binds product/canonical-directory identity, journal identity, Writer-instance generation, final durable journal sequence, completed-operation sequence and completion watermark; it must become durable before handle release; a replacement validates the intact terminal record for the prior Writer generation and confirms no later record is attributed to that generation after acquiring the OS resource; subsequent journal records are permitted only under the replacement generation after token acquisition and proof validation. Unexpected handle loss cannot produce this proof; absent a previously completed valid record, recovery requires independently proven prior-process termination. Crash-boundary conformance requirements are added to §12(19). This does not change Owner V1 scope, topology, CUT Protocol V1 semantics or source baseline. Fixer-side verification is archived in [DEV-REVIEW-068 V0.5 R1 orderly-quiescence proof verification](../../result/DEV-TASK-068/DEV-REVIEW-068-V0.5-r1-r2-quiescence-proof-verification-2026-12-18.md); it is not an independent review.

**2026-12-18 independent R1/R2 re-review (DEV-REVIEW-068-V0.5-R1/R2-IND-RE) — PASS WITH CONDITIONS; precision fix round applied.** An independent re-review of exact blob `9540faf26009915649afd211cd3061dc45baf76d` (HEAD `c0bab94f476ea059d59183973d5abbe8d68caf6b`) returned **PASS WITH CONDITIONS**: the Owner-directed R1 simplification is faithfully executed, the R1 lifecycle rules are achievable with real OS primitives, and R2 is correctly and completely retained and consistent with IV-COG-REWRITE-001 §16.1.2–§16.1.3; no BLOCKER and no MAJOR findings. Three MINOR documentation-precision findings were returned and are applied by this revision: F-1 (§14 historical R1 wording lacked supersession markers), F-2 (§13 dangling "§18" reference), F-3 (§2.1/§6/§12(19) unexpected-loss exit-evidence and Git-drain wording). Observations O-1 (§11 lock-primitive open-decision entry) and O-2 (duplicate lifetime bullet) require no change and were not applied. The fix round is documentation-precision only: no mechanism, scope, protocol or Owner-decision change; R2 content unchanged. Full report including the fix record and targeted re-review confirmation: [DEV-REVIEW-068-V0.5-R1-R2-INDEPENDENT-REVIEW-2026-12-18](../../result/DEV-TASK-068/DEV-REVIEW-068-V0.5-R1-R2-INDEPENDENT-REVIEW-2026-12-18.md).

Status: **OWNER-ACCEPTED DESIGN (2026-12-18)** — independent R1/R2 re-review PASS after all three MINOR findings were resolved and confirmed by targeted re-review. The Owner accepts this V0.5 design baseline. This acceptance does **not** authorize source implementation, database/schema selection, CUT Protocol V1 freeze, API/MCP, deployment, implementation PR, merge or runtime change; those require separately scoped Tasks and explicit authorization.
