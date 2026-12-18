# Runner Cleanup Authorization and Protocol Design V1.1 — Review Remediation Proposal

- Date: 2026-12-12
- Governing Task: DEV-TASK-014
- Status: Revised draft for second independent review; not a frozen wire protocol or approved implementation contract
- Supersedes: V1 for review purposes; unresolved Owner choices remain open
- Inputs: DEV-TASK-012 discovery and DEV-TASK-013 Workspace Lifecycle Design V1
- Scope: authorization lifecycle, AI-PM/SEM/Runner responsibilities, message semantics, refusal, recovery and test scenarios
- Exclusions: code changes, API/DB migration, protocol freeze, physical cleanup, TTL policy, deployment

## 1. Design invariants

1. **No authorization, no cleanup.** Runner must not initiate deletion from TTL, disk pressure, process exit, Run terminality, directory age or local heuristics.
2. **AI-PM owns business authorization.** It evaluates Task/Run/review/evidence/retention state and issues a one-time authorization for one exact resource generation and one operation.
3. **Runner owns local enforcement.** It validates authorization and rechecks host-local facts immediately before destructive action. It may refuse; it cannot broaden scope.
4. **SEM is coordination, not authority.** SEM may carry opaque execution/release facts and relay requests/results. It must not mint business cleanup authorization, choose resources, or access host paths.
5. **Unknown means deny.** Missing, stale, contradictory or unavailable safety evidence blocks deletion.
6. **Authorization is not a command to ignore local safety.** A valid token is necessary but not sufficient.
7. **Process release and workspace cleanup are separate lifecycles.** Slot release follows positive process-empty/fencing proof; directory deletion has additional gates.
8. **One execution slot per Computer remains unchanged.** This proposal adds no same-host Harness concurrency.
9. **No fixed TTL is approved.** The historical 30-day candidate-staging value is not a cleanup policy.

## 2. Trust boundaries and responsibilities

| Actor | May do | Must not do |
|---|---|---|
| AI-PM | Evaluate business eligibility; record decision; issue/revoke authorization; hold/release resource; consume durable receipt | Directly delete host files; assume process exit equals SEM release |
| SEM | Relay opaque authorization reference/request/result; provide release/compensation facts; correlate execution IDs | Mint or widen authorization; decide retention; pass arbitrary paths as authority |
| Runner | Validate token; resolve immutable local resource identity; inspect process/fencing/filesystem/Git safety; delete exact authorized target; report receipt/refusal | Invent authorization; infer permission from TTL/disk pressure; delete siblings/parents; retry outside token scope |
| MCP/API gateway | Expose authorized AI-PM operations with caller scope and audit | Accept arbitrary path deletion requests or bypass AI-PM policy |
| Operator | Review candidates, resolve holds, approve policy-defined human gates | Manually bypass Runner's identity/safety checks |

The exact transport may be direct AI-PM↔Runner or relayed via SEM. That topology is intentionally not frozen here. Regardless of transport, the authorization issuer remains AI-PM and the final enforcement point remains Runner.

## 3. Resource and operation scope

An authorization targets an immutable resource tuple, not a path string:

- resource_kind: `run_worktree` or `runner_execution_directory`;
- resource_id and resource_generation;
- project_id/task_id/run_id/attempt_no correlation, where applicable;
- repository_id and Worktree ID, where applicable;
- runner_id and computer_id;
- owner_generation/fencing_token;
- manifest_digest and filesystem identity expectation;
- allowed_operation: exact operation enum (initial proposal: `delete_resource`);
- authorization_id, issuer, policy_version, issued_at, not_before, expires_at;
- unique nonce / one-time consumption identifier;
- evidence snapshot reference and reason code;
- optional human approval reference, if policy requires it.

The token must not authorize a path prefix, wildcard, parent directory, arbitrary recursive delete, another resource generation, or a different Runner/Computer. The local manifest and filesystem object identity must match. A canonical path is a locator, not sufficient authority.

Credentials and raw secrets are prohibited in the token and manifest. The wire representation (signed token vs opaque handle with online lookup) remains an Owner decision; security requirements below apply to either.

## 4. Eligibility and authorization lifecycle

### 4.1 Eligibility is a server-side conjunctive decision

AI-PM may issue an authorization only when every applicable gate is affirmatively satisfied:

1. Task/Run business state permits reclamation; no active or rework attempt references the resource.
2. For SEM-dispatched execution, release/compensation is complete and `sem_released_at` (or ratified equivalent) is recorded. Run terminality alone is insufficient.
3. Runner has reported positive process-containment emptiness and closed the relevant fencing boundary.
4. Required delivery output, logs, checksums and evidence are durable and addressable.
5. No review, appeal, investigation, incident or explicit retention hold exists.
6. Git state is preserved: no uncommitted/untracked/unpushed/unexported work is at risk. Unknown Git status blocks authorization.
7. Resource ID, generation, manifest and filesystem identity evidence are consistent.
8. No active dependency/reference requires the resource.
9. Policy version and authorization freshness are current.
10. Any required human approval is present and auditable.

Eligibility can change after issuance. Therefore Runner performs local revalidation and AI-PM must support revocation/hold signaling until consumption. A revocation race is handled by atomic one-time consumption or online status validation immediately before delete.

### 4.2 State machine

`Candidate → Evaluating → Eligible → Authorized → Dispatched → Validating → Cleaning → Cleaned`

Non-success outcomes:

- `Held`: business/review/evidence hold.
- `Denied`: one or more gates failed.
- `Expired`: validity window elapsed before consumption.
- `Revoked`: issuer invalidated authorization before consumption.
- `Refused`: Runner local validation failed.
- `CleanupFailed`: partial/failed deletion; reconciliation required.
- `NeedsHuman`: identity or state ambiguity cannot be safely resolved.

Authorization is single-use. State transitions must be durable and correlated by authorization_id plus resource_generation. A consumed authorization cannot be replayed, even if the original cleanup failed. A retry requires a fresh eligibility evaluation and new authorization.

## 5. Proposed message contract (logical, not wire-frozen)

### 5.1 Candidate report: Runner → AI-PM (optionally relayed by SEM)

`CleanupCandidateReport`

Required logical fields:
- report_id, resource_id, resource_kind, resource_generation;
- runner_id, computer_id, manifest_digest, filesystem identity observation;
- observed lifecycle state and last transition;
- process-containment status and evidence timestamp;
- Git dirty/untracked/unpushed observations and their limitations (Worktree only);
- local capacity pressure class and observation timestamp;
- active local references/leases if observable;
- refusal/uncertainty flags and diagnostic correlation IDs.

This report is advisory only. It cannot trigger deletion.

### 5.2 Authorization: AI-PM → Runner (direct or SEM relay)

`CleanupAuthorization`

Required logical fields:
- authorization_id, issuer_id, policy_version;
- exact resource tuple and allowed operation;
- target runner_id/computer_id;
- resource_generation, owner_generation and fencing_token;
- manifest_digest and expected filesystem identity;
- evidence_snapshot_ref and reason_code;
- issued_at, not_before, expires_at, nonce;
- human_approval_ref where required;
- signature or opaque lookup handle, according to selected trust design.

No broad path or glob authority is permitted.

### 5.3 Acceptance / refusal: Runner → AI-PM

`CleanupAuthorizationResult`

- authorization_id, resource_id/generation, runner_id/computer_id;
- result: accepted_for_validation / refused / expired / revoked / identity_mismatch;
- refusal_code, safe diagnostic detail, observation timestamps;
- local manifest/filesystem identity digest;
- consumed_at and idempotency correlation.

Acceptance-for-validation does not mean deletion has started or completed.

### 5.4 Completion receipt: Runner → AI-PM (optionally relayed by SEM)

`CleanupReceipt`

- authorization_id, resource_id/generation, operation;
- outcome: cleaned / already_absent_verified / cleanup_failed;
- started_at, completed_at;
- deleted object identity and parent identity verification;
- process-empty/fencing proof reference;
- manifest/tombstone update reference;
- partial-failure stage and retry-safe status;
- durable Runner journal sequence / receipt digest.

A receipt is evidence, not a replacement for AI-PM state transition. AI-PM reconciles receipt and resource state idempotently.

### 5.5 Hold / revoke: AI-PM → Runner (optionally SEM relay)

`CleanupHoldOrRevoke`

- authorization_id or resource_id/generation;
- action: hold / revoke;
- reason_code, issuer, issued_at, sequence/fencing generation.

Runner must reject a not-yet-consumed authorization if a newer hold/revoke is known. If connectivity is unavailable and revocation status cannot be proven under the chosen token model, fail closed. The design must choose bounded online validation or short-lived signed authorization plus a revocation channel; this remains open.

## 6. Runner validation immediately before deletion

Runner must check, in order:

1. Authenticated issuer and integrity of token/handle.
2. Exact target Runner/Computer identity.
3. Authorization time window, policy version and one-time nonce status.
4. No newer hold/revoke; authorization not previously consumed.
5. Resource ID, generation, owner generation and fencing token match manifest.
6. Manifest digest and filesystem object identity match; parent identity is stable.
7. Resolved target is exactly the expected resource root and cannot resolve to root, parent, sibling or outside path.
8. No symlink/reparse-point traversal or substitution; platform-specific handle-based checks protect against TOCTOU as far as supported.
9. Process containment is positively empty; no active lease/claim/replay owner remains.
10. Worktree preservation checks are current: dirty/untracked/unpushed state and all configured protected artifacts are safe. If signal is unsupported or ambiguous, refuse.
11. Evidence and required outputs are durable; local evidence journal is flushed.
12. Persist authorization consumption and `Cleaning` intent before deletion.
13. Delete only the exact authorized object; do not follow substituted links or recursively widen scope.
14. Verify target absence and expected parent integrity; persist receipt/tombstone durably.

Any failure yields a structured refusal and no deletion. A valid authorization never overrides a local refusal.

## 7. Failure, replay and recovery semantics

| Scenario | Required behavior |
|---|---|
| Duplicate authorization delivery | Idempotently report existing state; never execute twice |
| Stale generation/fencing token | Refuse as stale_identity |
| Authorization expired/revoked | Refuse; require new evaluation |
| Replay after successful cleanup | Return prior durable receipt; no second deletion |
| Replay after partial failure | Return CleanupFailed state; no implicit retry |
| Runner offline during revocation check | Fail closed unless selected protocol proves authorization remains current |
| SEM unavailable | Direct delivery or durable queue may be used only if authorization freshness/revocation can still be proven; otherwise defer |
| Process state unknown | Refuse; do not free slot or clean |
| Dirty/unpushed Git state | Refuse; preserve and raise NeedsHuman |
| Path/reparse-point/symlink mismatch | Quarantine and refuse |
| Manifest missing/corrupt | Quarantine; no path-based fallback |
| Crash before Cleaning intent persisted | Authorization remains unconsumed or state reconciled from durable journal |
| Crash after intent, before deletion | Reconcile exact object and journal; never blindly replay |
| Crash during partial deletion | Mark CleanupFailed, retain tombstone/accounting; new authorization required after reconciliation |
| Disk pressure / TTL elapsed | Candidate report only; never authorization |

Runner journal must be durable enough to distinguish not-started, started, partially deleted and completed outcomes after restart. AI-PM must treat repeated reports/receipts as idempotent and preserve the audit trail.

## 8. Disk pressure and scheduling

Disk pressure is an observation and prioritization signal only.

Permitted:
- report capacity metrics and pressure class;
- rank eligible candidates for operator attention;
- ask AI-PM to evaluate a candidate under normal policy;
- pause new nonessential provisioning under separately defined admission policy.

Forbidden:
- mint authorization;
- bypass review/evidence/dirty-state holds;
- delete the oldest directory;
- shorten retention or authorization checks;
- reuse a directory to avoid cleanup.

Emergency behavior may deny new work or request human intervention; it may not silently destroy user work.

## 9. Windows/Linux capability requirements

| Capability | Windows Runner | Linux Runner | Contract requirement |
|---|---|---|---|
| Process emptiness | Job Object/process containment evidence | cgroup v2/process containment evidence | Positive-empty proof, timestamp and fencing |
| Path identity | Canonical path plus volume/file ID and parent identity | Canonical path plus device/inode and parent identity | Path text alone insufficient |
| Link substitution | Reparse-point/junction checks and handle-based operations | Symlink/mount/bind-mount checks and descriptor-relative operations | Fail closed on unsupported safe resolution |
| Durable journal | Flush/atomic replace semantics appropriate to NTFS | fsync/rename/directory durability semantics | Crash-recoverable intent and receipt |
| Git state | Git status plus remote divergence checks | Same | Unknown or incomplete signal blocks cleanup |
| Delete result | Exact object deletion and verification | Exact object deletion and verification | No parent/sibling deletion; receipt required |

This is a requirements matrix, not a claim that either current Runner already implements all controls. Windows PR #12 remains unmerged at the discovery baseline; Linux mainline has process containment but no full Workspace lifecycle manager.

## 10. Audit and observability

Every transition records:
- event_id, timestamp, actor/service identity, correlation IDs;
- resource_id/kind/generation and authorization_id;
- previous/new state, policy version and reason code;
- evidence references/digests (not raw secrets);
- Runner/Computer identity and local check result;
- refusal code or receipt digest;
- idempotency/replay correlation.

Audit must distinguish candidate reported, authorization issued, authorization delivered, authorization consumed, deletion started, deletion verified, and receipt accepted by AI-PM. A single `cleanup_completed` boolean is insufficient.

Operator views should expose candidate reason, protected holds, last process proof, Git preservation status, authorization expiry, Runner refusal reason and partial-cleanup state.

## 11. Threat model summary

| Threat | Mitigation |
|---|---|
| Forged authorization | Authenticated issuer, signature/opaque lookup, strict audience |
| Cross-resource confused deputy | Exact resource ID/generation + runner/computer binding |
| Replay | Single-use nonce, durable consumption, idempotent receipt |
| Stale owner deletes reassigned resource | Owner generation/fencing token |
| TOCTOU/path substitution | Filesystem object/parent identity, handle-relative operations, revalidation |
| Concurrent Run/cleanup race | Exclusive claim, fencing, positive process-empty proof, atomic transition |
| SEM or Runner compromise attempts policy bypass | AI-PM-only issuer; Runner local checks; SEM relay-only |
| Disk exhaustion triggers data loss | Candidate-only reporting; admission pressure separate from deletion |
| Lost/partial receipt | Durable journal, tombstone, reconciliation and fresh authorization for retry |
| Dirty work destroyed | Git preservation gates and human hold on unknown state |

This is a design-level threat model, not a security certification. Platform-specific security review and fault-injection testing are implementation gates.

## 12. Test scenarios required before implementation acceptance

1. No token: cleanup is impossible.
2. Wrong issuer/signature/audience: refuse.
3. Wrong Runner/Computer/resource ID/generation: refuse.
4. Expired, not-yet-valid, revoked or already-consumed token: refuse.
5. Duplicate message/receipt: idempotent; one deletion at most.
6. Old owner generation/fencing token: refuse.
7. Run terminal but SEM release missing: AI-PM issues no authorization.
8. Process exits while containment still reports members: Runner refuses.
9. Review/incident hold appears after candidate report: authorization denied or revoked.
10. Dirty, untracked, ignored or unpushed changes: preserve and refuse.
11. Symlink/reparse-point/junction/mount substitution and parent replacement: refuse without deleting outside target.
12. Target path is root, parent, sibling or outside resource root: refuse.
13. Crash at each point before/after authorization consumption, Cleaning intent, first delete, partial delete, verification and receipt persistence: deterministic recovery.
14. Runner offline during revocation/hold lookup: fail closed according to chosen token mode.
15. SEM delayed, duplicated or unavailable: no authority widening; safe defer/retry.
16. Disk pressure and TTL signals: candidate report only.
17. Worktree vs execution-directory resource kind confusion: refuse.
18. Manifest missing/corrupt or filesystem identity unavailable: quarantine.
19. Evidence journal not durable: refuse.
20. Windows/Linux parity: same semantic outcomes for equivalent conditions, with platform-specific identity evidence.

## 13. Owner decisions required

1. **Transport topology:** direct AI-PM↔Runner vs SEM-relayed messages. Recommendation: preserve AI-PM as issuer and Runner as enforcement; allow either transport behind the same logical contract.
2. **Token model:** signed self-contained token vs opaque authorization handle with online lookup. Recommendation: opaque handle with online consume/revoke if connectivity is dependable; otherwise short-lived signed token plus mandatory revocation strategy. Must be resolved before protocol freeze.
3. **Atomic consumption:** central AI-PM/authorization service transaction vs Runner durable nonce journal. Recommendation: issuer-side single-use consume plus Runner durable journal, both idempotent.
4. **Human approval:** whether all cleanup requires human approval or only protected/ambiguous resources. Recommendation: no universal human approval for clearly safe eligible resources, but mandatory for dirty/unknown/held state; unknown always blocks.
5. **Git preservation evidence:** minimum supported checks for ignored files, submodules, LFS, remote divergence and external artifacts. Recommendation: define conservative capability levels; unsupported checks mean retain.
6. **Emergency disk pressure:** whether admission throttling may be introduced independently. Recommendation: yes, as a separate non-destructive control; no emergency deletion.
7. **Resource classes:** whether Repository caches/mirrors share this protocol. Recommendation: separate resource policy; this protocol first covers Run Worktree and Runner execution directory. Cache/mirror pruning needs its own dependency and integrity contract.

## 14. Implementation gates

Before implementation or protocol freeze:
- Owner acceptance of DEV-TASK-013 lifecycle semantics and decisions that affect identity/ownership;
- Owner resolution of the seven decisions above;
- exact AI-PM/SEM/Runner message ownership and authentication model;
- independent security review of token, revocation, replay, fencing, filesystem identity, TOCTOU and crash recovery;
- Windows and Linux capability gap closure with exact-head tests;
- fault-injection acceptance matrix from §12;
- separate implementation Tasks and explicit activation.

No code, API/DB schema, wire protocol, physical cleanup, TTL, merge, release or deployment is authorized by this proposal.


---

# V1.1 normative remediation amendments

These amendments address DEV-REVIEW-017 findings F-1 through F-6. They supersede any conflicting wording in §§4–7, 11–13 above. All unchanged V1 sections remain applicable. This is still a design proposal: it does not freeze wire formats, select the transport topology or token representation, approve DEV-TASK-013's pending lifecycle choices, or authorize implementation.

## A. F-1 — Authorization consumption and revocation linearization

### A.1 Authoritative consume transition

The authoritative linearization point is a **single atomic consume operation in the AI-PM authorization authority** (or its explicitly designated transactional authorization service). It must atomically verify, against the latest committed state:

- authorization exists, is issued, unexpired and not previously consumed;
- exact resource ID, kind, generation, owner generation, Runner and Computer match;
- no hold or revocation with a sequence newer than the authorization's eligibility snapshot exists;
- no other cleanup authorization is consumed or active for the same resource generation;
- policy version and required business approvals remain valid.

If any check fails, consume fails without changing the authorization to Consumed. A hold/revoke committed before this transaction wins. This is the sole global ordering point; a local Runner timestamp or message arrival order cannot override it.

### A.2 Required Runner prepare/consume sequence

1. Runner acquires an exclusive local cleanup claim for the exact resource generation and fencing token. It rejects another local claimant.
2. Runner completes all local preflight checks and durably writes a `Prepared` journal record containing authorization ID, resource tuple, manifest digest, filesystem identities, claim/fencing data and preflight evidence digest. No deletion or destructive rename is permitted yet.
3. Runner requests atomic consume from AI-PM, binding the request to the prepared journal identity/digest and its Runner/Computer identity.
4. AI-PM atomically transitions `Authorized → Consumed` and returns a durable consume receipt bound to that exact prepared record. Duplicate consume requests for the same authorization and same prepared digest return the same receipt; a different digest or claimant is refused.
5. Runner durably records the consume receipt and `CleaningIntent` before the first destructive filesystem operation.
6. Runner performs a final local identity/process/content check using handle- or descriptor-relative operations where supported, then deletes only the exact authorized resource and persists verification/receipt.

The consume receipt is a bounded, exact-resource execution permit. Once AI-PM commits `Consumed`, a later hold/revoke cannot retroactively cancel that in-flight permit. A later hold applies to any new authorization and to other resources. Runner must still refuse if local safety checks fail; consumption never overrides local enforcement. This rule avoids pretending that a remote revoke and a filesystem unlink can be one atomic transaction.

### A.3 Crash and recovery rules

- Crash before the AI-PM consume commit: authorization remains unconsumed; Runner may retry the same consume request only with the same durable Prepared record.
- Crash after consume commit but before Runner records the consume receipt: on restart, Runner queries AI-PM using the same authorization ID and prepared digest. AI-PM returns the original receipt only to the same Runner/Computer claimant. Runner may continue only if the durable Prepared record and all current local checks still match.
- Crash after `CleaningIntent` but before the first delete: reconcile the same authorization and exact target. Continue only as a journal-linked continuation; never create a second independent cleanup attempt.
- Crash during/after partial deletion: terminalize the authorization as `CleanupFailed`; reconcile the manifest and filesystem. Any subsequent destructive attempt requires a fresh eligibility evaluation and a new authorization.
- Missing/corrupt Prepared record, mismatched claimant/digest, uncertain consumption state, or unavailable authoritative consume status: refuse and retain. No local guess or signed-token-only fallback is permitted.

A recovery continuation is not a second authorization use: it is the same uniquely identified operation, bound to the same durable Prepared record and AI-PM consume receipt. The journal must prevent two concurrent continuations.

### A.4 Token representation remains an Owner choice

Signed self-contained token vs opaque handle remains open. Regardless of representation, **atomic consume is online and issuer-authoritative**. A signed token alone cannot prove non-replay or current revocation state. If the AI-PM consume authority is unavailable, new destructive work cannot start.

## B. F-2 — Resource content inventory and preservation

A resource-root identity check is not proof that its descendants are disposable. Both supported resource kinds require a complete, durable, generation-bound content manifest.

The manifest must enumerate, or cryptographically commit to a complete enumerator result for:

- every descendant entry and object identity (including directories and files);
- content class, creator/owner, lifecycle owner and disposition (delete, preserve/export, or prohibited/unknown);
- nested repositories and Git metadata, ignored/untracked files, submodules and LFS material;
- generated outputs, logs, delivery artifacts and external-artifact references;
- symlinks/reparse points, junctions, mount/bind-mount/volume boundaries, hard links and other aliasing;
- file identity, parent identity and relevant metadata needed to detect replacement between inventory and deletion.

Rules:

1. `run_worktree`: Git cleanliness alone is insufficient. Untracked/ignored content, nested repositories, submodules, LFS and remote divergence must be covered by the declared preservation capability. Any content not explicitly proven preserved/exported or disposable blocks cleanup.
2. `runner_execution_directory`: every descendant must be Runner-managed and explicitly classified as disposable, or independently preserved/exported and excluded from deletion. User-created, unknown, externally referenced or unclassified content blocks whole-directory deletion.
3. A manifest must be complete for the exact resource generation and bound to the filesystem identities. An incomplete scan, inaccessible entry, unsupported object type, changing tree, or digest mismatch is a hard refusal.
4. Mount points, bind mounts, volume boundaries, symlinks/reparse points, junctions, hard-link aliases and parent substitution must not be traversed or recursively removed as part of ordinary resource deletion. Unsupported safe handling means retain/refuse.
5. Immediately before destructive start, Runner revalidates the manifest and object identities. The deletion algorithm must operate relative to verified directory handles/descriptors and must not follow links or cross mount boundaries.
6. A root manifest digest without a complete descendant inventory is not sufficient evidence.

Until a resource class has a proven content-manifest capability, that class is not eligible for automated cleanup. This does not decide whether Repository caches/mirrors join V1; the resource-class Owner decision remains open.

## C. F-3 — Exact semantics for already-absent resources

`already_absent_verified` is valid only when a durable Runner journal/tombstone proves that the **same authorization ID, resource ID and generation** previously reached a persisted `CleaningIntent` (or later) and the exact target was verified absent as part of that operation.

If the target is absent before a matching durable intent exists, or if only a path string matches, Runner must not report successful cleanup. It returns `identity_mismatch` or `reconciliation_required`, preserves parent/tombstone evidence and requests reconciliation. Parent identity and generation tombstone must also match. An unexpected disappearance is not success.

## D. F-4 — Quarantine is logical by default

`Quarantined` means the resource generation is marked non-reusable, non-claimable and non-cleanable pending investigation. It is a control-plane/journal state only; it does not imply rename, move, chmod, archive, mount, or any other filesystem mutation.

Any physical isolation or relocation is a distinct operation with its own resource identity, exact scope, authorization, local safety checks, journal and recovery contract. Ordinary cleanup authorization does not authorize quarantine mutation.

## E. F-5 — Human decisions cannot override missing safety evidence

Three categories must remain separate:

- **Business hold:** may be released only by the authorized business owner under an audited policy. Releasing a hold causes a fresh eligibility evaluation; it does not directly authorize deletion.
- **Preservation decision:** dirty/untracked/unpushed/user-created work must be exported, accepted, or otherwise explicitly resolved under an auditable process. After resolution, regenerate the manifest and perform a fresh eligibility evaluation.
- **Non-overridable safety unknown:** unknown process emptiness, fencing, resource/filesystem identity, incomplete content inventory, missing/corrupt journal, unsupported safe path operation, or contradictory local evidence always denies cleanup. No human approval or emergency flag can convert unknown into true.

A human approval reference is evidence that a required business decision occurred; it is never a generic bypass bit for Runner checks.

## F. F-6 — Exclusive claim and complete state transitions

There is at most one live cleanup authorization/claim for a resource generation. AI-PM serializes authorization issuance and atomic consume by resource ID + generation. Runner independently holds a local exclusive claim fenced by owner generation and fencing token. A stale claimant cannot delete after reassignment.

Logical transitions:

`Candidate → Evaluating → Eligible → Authorized → Dispatched → Prepared → Consumed → Cleaning → Cleaned`

Terminal or side states:

- `Denied`: eligibility failed before authorization.
- `Held`: business hold exists; no authorization may be consumed.
- `Revoked` / `Expired`: authorization invalidated or expired before consume.
- `Refused`: Runner local validation/preflight failed; no destructive operation began.
- `NeedsHuman`: preservation/business ambiguity requiring a human decision; safety unknown remains non-overridable.
- `Quarantined`: logical non-reusable state pending investigation.
- `CleanupFailed`: destructive operation began but did not complete/verify; reconciliation required.

Transition rules:

1. Hold/revoke before atomic consume prevents consume and therefore prevents destructive start.
2. After atomic consume, the exact permit is in flight and is not retroactively revoked; later holds block future authorizations. Runner's local safety refusal remains authoritative.
3. Only one authorization may be consumed for a resource generation. Competing authorizations are denied/invalidated.
4. `Refused` before destructive start consumes no authorization if the refusal occurred before atomic consume. If local safety changes after consume, terminalize that authorization as refused-with-consumed-permit and require reconciliation plus a fresh authorization; never reuse it for a second attempt.
5. `CleanupFailed` always requires reconciliation and a new authorization before another destructive attempt.
6. `Cleaned` requires verified absence and a durable receipt/tombstone. A repeated message returns the existing state/receipt and performs no new deletion.

## G. Additional acceptance tests

Add the following to the V1 scenario matrix:

21. Hold/revoke commits immediately before atomic consume: consume fails and no deletion begins.
22. Hold/revoke commits immediately after atomic consume: current exact permit remains bounded/in-flight; later authorizations are blocked.
23. Two authorization requests race for one resource generation: at most one can be consumed.
24. Crash after AI-PM consume commit but before Runner receipt persistence: same prepared claimant recovers the original receipt; different claimant/digest is refused.
25. Crash at every step in Prepared → Consumed → CleaningIntent: no duplicate independent destructive attempt.
26. Execution directory contains ignored/untracked/user-created/unclassified content: whole-resource cleanup is refused.
27. Manifest scan encounters inaccessible descendants, mount boundary, link, hard-link alias or tree mutation: refuse without crossing the boundary.
28. Target absent without matching durable CleaningIntent/tombstone: not reported as successful cleanup.
29. Quarantine request: logical state only; no filesystem mutation occurs.
30. Human approval is supplied while process/filesystem/content evidence remains unknown: cleanup remains denied.
31. Two Runners or stale owner generations claim the same resource: only the current fenced claimant can proceed.
32. A consumed permit experiences a local safety change before destructive start: Runner refuses; permit is terminalized and cannot be reused.

## H. Owner decisions retained

The following remain open and are not silently decided by this remediation:

1. Transport topology (direct AI-PM↔Runner or SEM relay).
2. Token representation (signed token or opaque handle), subject to the mandatory online atomic-consume semantics in §A.
3. Human approval policy for otherwise eligible, unambiguous cleanup (no universal human approval is assumed by this proposal).
4. Minimum Git preservation capability levels and evidence for ignored files, submodules, LFS, remote divergence and external artifacts.
5. Whether emergency admission throttling is independently permitted; it never authorizes deletion.
6. Whether additional resource classes (Repository cache/mirror) are in scope; automated cleanup remains disabled for any class without complete inventory capability.
7. DEV-TASK-013 lifecycle and identity choices remain proposals until separately accepted.

The earlier “central consume vs Runner journal” option is no longer an open alternative: the proposed contract requires issuer-authoritative atomic consume plus Runner's durable Prepared/consume/cleanup journal. This is a safety requirement, not a wire-format choice.

## I. V1.1 review gate

V1.1 is submitted for a second independent review specifically against DEV-REVIEW-017 F-1…F-6. It is not self-certified as passing. No implementation, protocol freeze, host operation or physical cleanup is authorized by this revision.
