# Runner Cleanup Authorization and Protocol Design V1.3.1 — DEV-REVIEW-023 Bounded Amendments

- Date: 2026-12-12
- Governing Task: DEV-TASK-014
- Status: **Owner-approved bounded design amendment (exact blob accepted 2026-12-12); not protocol-frozen**
- Supersedes: V1.2 for design review; all 13 Owner design choices are resolved by DEV-DECISION-PACKAGE-006 approval dated 2026-12-12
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

Credentials and raw secrets are prohibited in the token and manifest. The Owner-approved V1 representation is an opaque authorization handle with online issuer lookup and atomic consume. Signed self-contained-token fallback is not part of V1.

## 4. Eligibility and authorization lifecycle

### 4.1 Eligibility is a server-side conjunctive decision

AI-PM may issue an authorization only when every applicable gate is affirmatively satisfied:

1. Task/Run business state permits reclamation; no active or rework attempt references the resource.
2. For SEM-dispatched execution, the distinct authoritative SEM release-completion evidence projection defined by OR-03 is present and valid for the exact release operation. Legacy `sem_released_at` records only Platform release-request disposition and MUST NOT satisfy this gate. Run terminality, API `Ok`, NotFound, HTTP 202, transport ACK or request acceptance alone are insufficient.
3. Runner has reported positive process-containment emptiness and closed the relevant fencing boundary.
4. Required delivery output, logs, checksums and evidence are durable and addressable.
5. No review, appeal, investigation, incident or explicit retention hold exists.
6. Git state and topology are preserved under the declared capability: tracked/staged/unstaged/untracked/ignored content, nested repositories, submodules, LFS, local/unpushed commits, remote divergence, stash entries and stash reflog, reflog-only/dangling objects, in-progress merge/rebase/bisect state, Worktree administration metadata and shared object-database/ref locations are covered. Any Git internal state or topology not explicitly covered by the capability declaration is unknown and MUST be retained. A clean `git status` is not sufficient evidence.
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
- Git preservation observations and capability coverage (Worktree only), including stash/reflog/in-progress-operation state and repository topology;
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
- target absence verification and unchanged expected parent identity;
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

Runner must reject a not-yet-consumed authorization if a newer hold/revoke is known. The Owner-approved V1 token model requires online issuer lookup/consume; if the issuer/consume authority or current revocation state is unavailable, fail closed. No offline signed-token fallback is approved for V1.

## 6. Runner validation immediately before deletion

Runner must check, in order:

1. Authenticated issuer and integrity of token/handle.
2. Exact target Runner/Computer identity.
3. Authorization time window, policy version and one-time nonce status.
4. No newer hold/revoke; authorization not previously consumed.
5. Resource ID, generation, owner generation and fencing token match manifest.
6. Manifest digest and filesystem object identity match; parent identity is stable.
7. Resolved target is exactly the expected resource root and cannot resolve to root, parent, sibling or outside path.
8. No symlink/reparse-point traversal or substitution. Platform-specific handle/descriptor-relative checks MUST satisfy §J, §K and §P; if the required primitive or proof is unsupported or unavailable, refuse and retain.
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

## 13. Owner decisions (resolved by DEV-DECISION-PACKAGE-006)

1. **Transport topology — approved:** SEM is the normal relay between AI-PM and Runner, behind a transport-neutral logical contract. Any direct fallback must preserve the same issuer identity, authorization state and audit correlation.
2. **Token model — approved:** opaque authorization handle with online issuer lookup and atomic consume. No offline signed-token fallback is approved for V1; issuer unavailability means no new destructive work.
3. **Atomic consumption — approved:** AI-PM issuer-side transaction is the global linearization point, combined with Runner's durable Prepared/consume journal; both are idempotent.
4. **Human approval boundary — approved:** no universal approval for routine eligible cleanup; audited human disposition is required for business exceptions and protected-work decisions. Human approval cannot override technical safety unknowns or failed identity/process/filesystem/inventory proof.
5. **Git preservation evidence — approved:** conservative declared capability levels per resource class/platform; unsupported or unknown checks mean retain. Evidence covers tracked/staged changes, untracked/ignored files, nested repositories, submodules, LFS, local commits not pushed, remote divergence, base/branch lineage, external artifacts and business holds.
6. **Emergency disk pressure — approved:** independent non-destructive admission throttling, capacity reporting and alert prioritization are permitted; emergency deletion or weakened cleanup gates are prohibited.
7. **Resource classes — approved:** V1 covers only Run Worktrees and Runner execution directories. Repository caches/mirrors are excluded and require a separate policy plus integrity/dependency contract.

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

These amendments address DEV-REVIEW-017 findings F-1 through F-6 and supersede conflicting wording in §§4–7 and 11–13 above. Later V1.2/V1.3 amendments supersede earlier remediation text where explicitly stated. All historical statements about unresolved Owner choices are superseded by §13 and §R, which record the 2026-12-12 Owner-approved decision baseline. This document remains a logical design baseline, not a frozen wire/API/DB protocol or implementation authorization.

## A. F-1 — Authorization consumption and revocation linearization

### A.1 Authoritative consume transition

The authoritative linearization point is a **single atomic consume operation in the AI-PM authorization authority** (or its explicitly designated transactional authorization service). It must atomically verify, against the latest committed state:

- authorization exists, is issued, unexpired and not previously consumed;
- exact resource ID, kind, generation, owner generation, Runner and Computer match;
- no hold or revocation with a sequence newer than the authorization's eligibility snapshot exists;
- no other cleanup authorization is consumed or active for the same resource generation;
- the `cleanup_fencing_token` presented by the consume request equals AI-PM's currently recorded fencing value for this exact resource generation and active claim;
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

### A.4 Owner-approved V1 token representation

Owner-approved V1 choice: opaque authorization handle with online issuer lookup and atomic consume. Regardless of representation, **atomic consume is online and issuer-authoritative**. A signed token alone cannot prove non-replay or current revocation state and is not an approved V1 fallback. If the AI-PM consume authority is unavailable, new destructive work cannot start.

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

Until a resource class has a proven content-manifest capability, that class is not eligible for automated cleanup. DEV-DECISION-PACKAGE-006 resolves the resource-class decision: Repository caches/mirrors are excluded from V1 and require a separate policy and integrity/dependency contract.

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

## H. Historical Owner decision alternatives — superseded

This section preserves the alternatives recorded during the V1.1 remediation. Its “remain open” wording and candidate options are historical only and are superseded by the Owner disposition in DEV-DECISION-PACKAGE-006 and the resolved decisions in §13 and §R.

The 2026-12-12 Owner-approved V1 baseline is:
1. SEM is the normal relay behind a transport-neutral logical contract.
2. Authorization uses an opaque handle with online issuer lookup and atomic consume; no offline signed-token fallback.
3. AI-PM issuer-side atomic consume is the global linearization point, combined with Runner's durable journal.
4. Human disposition is required for business exceptions/protected-work decisions, but cannot override technical safety gates.
5. Git preservation uses conservative declared capability levels; unknown or unsupported evidence means retain.
6. Disk pressure may throttle admission and raise alerts, but never authorizes deletion.
7. V1 covers Run Worktrees and Runner execution directories; Repository caches/mirrors are excluded.

The earlier “central consume vs Runner journal” option is also superseded: issuer-authoritative atomic consume plus Runner's durable Prepared/consume/cleanup journal is the accepted baseline.

## I. V1.1 review gate

V1.1 is submitted for a second independent review specifically against DEV-REVIEW-017 F-1…F-6. It is not self-certified as passing. No implementation, protocol freeze, host operation or physical cleanup is authorized by this revision.


---

# V1.2 normative remediation amendments — DEV-REVIEW-018 F-7…F-9

- Revision date: 2026-12-12
- Status: Historical V1.2 revision status; superseded by the Owner-approved V1.3 design baseline in §R. The V1.2 safety requirements remain applicable unless explicitly superseded; this does not authorize protocol freeze or implementation.
- Reviewed findings: DEV-REVIEW-018 F-7 (P1), F-8 (P1), F-9 (P2).
- These amendments supersede conflicting statements in V1/V1.1. Unchanged provisions remain applicable. Where this amendment is stricter, the stricter rule controls.

## J. F-7 — Mutation exclusion from final inventory through deletion

### J.1 Safety invariant

The accepted descendant manifest must remain valid for the entire destructive operation, not merely at scan time. From the final manifest validation until the final deletion and verification, no actor other than the authorized Runner cleanup operation may create, remove, rename, replace, relink or modify any descendant or relevant parent entry.

A local cleanup claim alone is not a filesystem mutation barrier. Process-containment emptiness alone is not proof that unrelated host processes or user sessions cannot write the tree.

### J.2 Required resource capability boundary

Automated cleanup is eligible only for a resource provisioned under a Runner-managed, per-resource security boundary with all of the following properties:

1. The resource root and its parent identities are recorded at provisioning and bound to the resource generation.
2. Access is restricted to the Runner service identity and the explicitly assigned execution identity. Other users, interactive sessions and unrelated services have no read/write access to the resource tree.
3. Every process granted write access to the resource is launched under the resource's execution containment and is covered by the corresponding process-empty/fencing proof.
4. The Runner service is the only component permitted to change resource ownership, ACLs/permissions, names or directory structure outside the contained execution.
5. No shared writable parent, shared execution identity, host-wide scratch directory, or externally writable mount is permitted for automatically cleanable resources.
6. Privileged host administrators/kernel compromise are outside this protocol's threat model. If the host's trust state is uncertain or the resource boundary has been bypassed, cleanup is refused and the resource is quarantined logically.

A resource created before this boundary exists, or whose access history cannot be proven, is not retroactively eligible merely because its current path and manifest look correct.

### J.3 Quiesce and freeze sequence

The Runner must perform the following sequence while holding the exclusive resource-generation claim:

1. Close the resource's write-admission gate so no new execution process or writer can obtain access.
2. Confirm the execution lease is closed, the exact process containment is empty, and all writer processes launched with the resource identity have exited.
3. Revoke the execution identity's write capability and apply the platform-specific immutable cleanup phase. This operation must not be treated as sufficient by itself: it is combined with the access-boundary proof and process-empty proof above.
4. Prove that no writer outside the controlled execution could have held or obtained a writable handle. The design relies on the provisioning boundary to make such handles impossible; it does not rely on best-effort host-wide process or open-handle enumeration.
5. Re-open/resolve the resource through its verified root and parent handles/descriptors; regenerate the complete descendant manifest and compare it with the authorization-bound manifest. Any difference, inaccessible entry, unsupported object, or identity change aborts cleanup.
6. Keep the resource frozen for the entire deletion walk. Every entry operation is relative to verified directory handles/descriptors, does not follow links, and revalidates the entry identity and expected parent immediately before unlink/removal.
7. Verify the expected resource root is absent and its parent identity is unchanged; persist the receipt/tombstone before releasing the cleanup claim.

If any platform cannot enforce the access boundary, revoke writers, or maintain the freeze through deletion, the Runner must refuse whole-resource cleanup. It must not downgrade to scan-then-recursive-delete.

### J.4 Platform capability contract

**Windows**
- Provision a dedicated resource directory with a restrictive DACL granting access only to the Runner service identity and the assigned execution identity; do not rely on a shared interactive user identity.
- All execution processes with write access must be members of the exact containment and must not inherit broader access through another principal or shared writable parent.
- After positive containment emptiness, remove/revoke execution-identity write access and enter a Runner-controlled cleanup phase.
- Use volume identity and file IDs, handle-relative operations where supported, and revalidate each entry and parent identity. Reject reparse points, unexpected object types and volume-boundary traversal.
- The contract does not assume that Windows can reliably enumerate every open handle on the host. If the provisioning/access boundary cannot prove that no external writable handle could exist, automated cleanup is unsupported and must refuse.

**Linux**
- Provision a dedicated resource directory with restrictive ownership/permissions and a dedicated execution identity; do not share a writable UID with unrelated host services or interactive sessions.
- All processes granted write access must be contained by the exact execution cgroup/fencing boundary. Close write admission and revoke execution-identity write permission after positive cgroup emptiness.
- Use directory file descriptors and descriptor-relative traversal/removal; verify device/inode and parent identities, reject symlinks and mount/bind-mount crossings, and do not follow entries during traversal.
- Do not treat chmod/chown alone as proof that pre-existing writable file descriptors are gone. If the access-boundary and process model cannot prove such descriptors could not have escaped containment, automated cleanup is unsupported and must refuse.

The platform rows above are capability requirements, not claims that current Windows/Linux Runner implementations already satisfy them. The supported filesystem and OS versions must be declared by implementation evidence. Unsupported filesystem semantics mean retain/refuse.

## K. F-8 — Hard-link boundary proof and safe unlink semantics

### K.1 Required manifest accounting

The manifest must group regular-file entries by stable filesystem object identity, not by path alone:

- Windows identity: volume identity plus file ID, with the platform-reported hard-link count from the opened file handle.
- Linux identity: device plus inode, with the platform-reported link count from the opened file descriptor/stat result.
- For every identity group, record all in-resource names found by the complete traversal, their parent identities, and the observed link count.
- Directories and other object types must be handled according to platform-specific semantics; unexpected hard-linked directories or unsupported object types are a hard refusal.

### K.2 Eligibility rule

For each regular-file identity group, automated whole-resource cleanup is permitted only if:

1. The traversal is complete and protected by the J mutation-exclusion contract.
2. Every observed in-resource name maps to the same stable object identity and has a verified in-resource parent.
3. The platform's link count is reliable for the supported filesystem.
4. The observed in-resource name count equals the reported link count at final preflight and remains consistent when the relevant file handle is revalidated immediately before deletion.
5. No link or alias points outside the authorized resource boundary.

If the reported count exceeds the number of in-resource names, if counts are unavailable/unreliable, if identity changes, or if the filesystem does not provide the required semantics, the entire resource cleanup is refused. The Runner must not guess where the other names reside.

This is intentionally conservative: it may retain a resource that could technically be safely unlinked, but it prevents the protocol from claiming complete ownership when external aliases cannot be excluded.

### K.3 Deletion semantics

Cleanup removes only directory entries whose verified parent lies within the exact authorized resource root. It never opens, truncates, overwrites or deletes an underlying file by a path outside that root; it never follows a hard-link name as a traversal edge; and it never attempts to remove an external alias.

Removing an in-resource hard-link name is allowed only after K.2 proves that all names for the object are inside the authorized resource and the mutation barrier remains active. If the filesystem or API cannot preserve this entry-only behavior, refuse.

### K.4 Required platform evidence

- Windows: obtain file identity and link count from the opened file handle (for example, volume/file ID and the standard-information link count); verify identity and count again before unlink. The implementation must document filesystem-specific guarantees and refuse unsupported filesystems.
- Linux: obtain device/inode/link count from the opened descriptor; use descriptor-relative unlink operations and revalidate identity/count. The implementation must document filesystem-specific guarantees and refuse unsupported filesystems.
- Both platforms: link-count equality is meaningful only with the complete traversal and mutation exclusion in J. A root-only scan or link-count check without a freeze is insufficient.

## L. F-9 — Atomic authorization reservation and cleanup-claim lifecycle

### L.1 Issuance reservation

AI-PM must atomically reserve the tuple `(resource_id, resource_generation)` before issuing an authorization. Reservation creation and authorization issuance occur in one authoritative transaction.

The logical invariant is:

- At most one non-terminal cleanup reservation exists for a resource generation.
- At most one authorization for that reservation may be consumed.
- A second issuance request for the same resource generation is idempotently mapped to the existing reservation/authorization or refused; it must not create a competing live authorization.

The reservation is an issuer-side serialization record, not a Runner filesystem lock and not deletion authority by itself. Database constraints/transactions must enforce uniqueness; an application-level check-then-insert is insufficient. This is a logical requirement and does not freeze a database schema.

### L.2 Reservation and claim states

The reservation lifecycle is:

`Reserved → Issued → Dispatched → Claimed → Prepared → Consumed → Cleaning → Cleaned`

Non-success states include `Denied`, `Held`, `Revoked`, `Expired`, `RefusedBeforeConsume`, `RefusedAfterConsume`, `NeedsReconciliation` and `CleanupFailed`.

- **Reserved:** unique per resource generation; no authorization has yet been exposed to Runner.
- **Issued:** one exact authorization is durably bound to the reservation.
- **Dispatched:** delivery attempted; delivery status does not confer a claim.
- **Claimed:** the designated Runner/Computer has acquired the local exclusive claim and AI-PM has recorded the claimant identity and claim generation.
- **Prepared:** Runner's durable Prepared journal is bound to the reservation, authorization and claimant.
- **Consumed:** issuer-side atomic consume succeeded for that exact Prepared digest.
- **Cleaning/Cleaned:** same operation is progressing or has a verified durable receipt.
- **Released/terminal:** reservation may be retired only under the release rules below.

### L.3 Claim acquisition and fencing

1. Only the Runner/Computer named in the authorization may acquire the claim.
2. Claim acquisition is idempotent for the same claimant and same reservation generation. A different claimant or Prepared digest is refused.
3. AI-PM records a monotonically increasing claim generation/fencing value. Runner persists it in the local journal and checks it before prepare and consume.
4. The local Runner claim is exclusive for that resource generation. It is not released merely because a process exits, a message times out, or a lease timestamp passes.
5. A claim lease may be used for liveness/monitoring, but lease expiry is not proof that the prior claimant stopped or that the authorization was not consumed.

### L.4 Release, expiry and replacement

A reservation may be released and a replacement authorization issued only when AI-PM can prove all of the following:

- the authorization was not consumed (issuer-side authoritative state);
- the authorization is revoked/expired or explicitly closed;
- Runner has provided a durable pre-consume refusal/release receipt tied to the same reservation and local journal, or an equally strong reconciliation proof establishes that no Prepared/consumable operation remains;
- no local cleanup claim or continuation remains live;
- resource generation and filesystem identity remain unchanged.

If Runner is unavailable, its journal is missing/corrupt, or the consume state/claim owner is uncertain, the reservation remains held in `NeedsReconciliation`. A timeout alone never frees it. An operator cannot manually clear the reservation without the same evidence gates.

After consume, the reservation cannot be released for a new attempt. Successful cleanup terminalizes it as Cleaned. Any failure after consume requires reconciliation; a new authorization for another destructive attempt is permitted only after a fresh eligibility evaluation and an explicit generation-safe reconciliation decision. If partial deletion changed the resource identity or contents, the old generation must not be silently reused.

### L.5 Concurrency and recovery rules

- Two simultaneous issuance requests: one reservation wins atomically; the other observes that reservation and cannot mint another live authorization.
- Two simultaneous claimants: only the designated current claimant/fencing generation may proceed.
- Runner loss before consume: keep the reservation held until authoritative non-consumption plus durable pre-consume closure is proven; otherwise NeedsReconciliation.
- Runner restart after consume: only the same claimant and same Prepared digest may recover the original consume receipt and continue the same operation.
- Stale claimant after reassignment: refuse; reassignment is allowed only after the prior reservation is safely terminalized before consume. A consumed operation is never reassigned to a different Runner.
- Duplicate consume: same reservation, claimant and Prepared digest returns the original receipt; any mismatch is refused.

## M. Additional acceptance and fault-injection scenarios

Add to the existing V1/V1.1 matrix:

33. A resource with shared writable parent or shared execution identity is ineligible for automated cleanup.
34. An unrelated interactive user/service attempts to create or modify a descendant during cleanup; access is denied by the provisioned boundary.
35. A writer retains a handle or descriptor across the attempted freeze; if the provisioning/process model cannot prove it is contained and gone, cleanup refuses.
36. A descendant is created, renamed, replaced or modified between final inventory and deletion; mutation exclusion prevents it or cleanup detects the mismatch and refuses before deleting an unmanifested object.
37. Windows reparse point or Linux symlink/mount/bind-mount appears during the freeze/deletion window; cleanup refuses without crossing the boundary.
38. Hard-link group has an out-of-resource alias; observed link count exceeds in-resource name count and cleanup refuses.
39. Hard-link count is unavailable, unstable or unsupported by the filesystem; cleanup refuses.
40. In-resource hard-link names are all accounted for; cleanup removes only in-resource directory entries and leaves no external object affected.
41. Two simultaneous AI-PM authorization issuance requests for the same resource generation create at most one reservation/authorization.
42. Two Runner claimants race; only the designated fenced claimant can prepare/consume.
43. Runner is lost before consume; reservation is not freed by timeout alone and remains held until non-consumption and journal closure are proven.
44. Runner is lost after consume; only the same claimant and Prepared digest can recover the operation.
45. Pre-consume refusal with durable closure releases the reservation; missing/corrupt journal keeps it in NeedsReconciliation.
46. A stale reservation/claim generation attempts to consume after a newer generation is established; consume is refused.

## N. V1.2 review gate and non-authorization

V1.2 was reviewed through DEV-REVIEW-020 by direct GitHub access at the Owner's direction. That review is a coordinating-assistant review, not independent sign-off. V1.3 supersedes the V1.2 design review gate for the bounded F-10/F-11 remediation. A direct-access coordinating review of the exact V1.3 blob is the current design-verification step; it must not be described as an independent review.

No existing Runner is claimed to meet these capabilities. Until platform evidence exists, resources that cannot prove mutation exclusion and hard-link boundary completeness remain ineligible for automated cleanup. The separate implementation/security gate still requires platform-specific evidence and independent security review before protocol freeze or implementation acceptance.

No code, API/DB migration, wire protocol, protocol freeze, physical cleanup, TTL policy, merge, release or deployment is authorized by this revision.


### J.5 Handle/descriptor non-escape requirement

Filesystem ACLs/permissions and process-containment emptiness do not revoke an already-open writable handle or descriptor. Therefore the resource boundary must also prevent write-capable handles/descriptors from escaping the contained execution:

1. The execution sandbox must prevent inheritance, duplication, broker transfer, IPC/SCM_RIGHTS transfer, or any equivalent passing of writable file/directory handles to a process outside the exact execution containment.
2. Any Runner broker or helper that legitimately holds such a handle is part of the trusted resource boundary and must participate in the same exclusive claim, quiescence and journal protocol. It must close all writable handles before the final inventory.
3. A process outside the containment that may hold a writable handle, or an execution model that cannot prevent/attribute handle transfer, makes the resource ineligible for automated cleanup.
4. The protocol must not rely on host-wide handle enumeration as a substitute for preventing handle escape. If the implementation cannot enforce non-escape, it must refuse and retain the resource.

Add this requirement to both Windows and Linux capability evidence: Windows handle inheritance/duplication and broker behavior must be constrained; Linux descriptor inheritance and descriptor passing over IPC (including SCM_RIGHTS) must be constrained. The exact enforcement mechanism is an implementation/security-review decision, but absence of an enforceable mechanism is a hard capability failure.

Add acceptance scenario 47: a contained process attempts to pass a writable handle/descriptor to an out-of-containment process; transfer is prevented or the resource is refused, and no cleanup begins.


---

# V1.3 normative remediation amendments — DEV-REVIEW-020 F-10/F-11

- Revision date: 2026-12-12
- Status: Historical revision status; superseded by the Owner-approved V1.3 design baseline in §R. This amendment remains subject to the no-protocol-freeze/no-implementation boundary.
- Reviewed findings: DEV-REVIEW-020 F-10 (P2) and F-11 (P2).
- These amendments supersede conflicting reservation/recovery and hard-link deletion-accounting wording in earlier sections. All unchanged provisions remain applicable.

## O. F-10 — Post-consume refusal, partial deletion and generation-safe re-authorization

### O.1 Two distinct post-consume outcomes

A consumed authorization is never reusable. Recovery must distinguish these cases:

1. **Consumed, no namespace/content deletion began:** Runner may prove that no directory entry was unlinked, truncated, overwritten, renamed or replaced by the cleanup operation. The authorization is terminalized as `ConsumedAbortedNoMutation`. It is not released or replayable.
2. **Destructive namespace/content mutation began:** the authorization is terminalized as `CleanupFailedPartial` or `CleanupCompleted`; it can never authorize another destructive attempt against that resource generation.

Changing the access boundary/ACL during freeze is not itself evidence that content deletion began. However, a pre-delete abort may be treated as no-mutation only if Runner durably proves the exact resource tree and identities are unchanged and the original supported access-boundary state has either been restored and verified or the resource remains held for reconciliation. If that cannot be proven, the resource remains `NeedsReconciliation`.

### O.2 Reservation terminalization and replacement

The reservation lifecycle gains terminal states:

- `ConsumedAbortedNoMutation`: consume succeeded, no content/namespace deletion occurred, and Runner has durably proved this outcome.
- `CleanupFailedPartial`: one or more authorized directory-entry removals or other destructive content operations occurred, but cleanup did not complete.
- `Cleaned`: the exact authorized resource generation was completely removed and verified.

A terminal reservation is never reopened. A replacement reservation is a new reservation record with a new reservation ID; it must not mutate or recycle the old record.

**Same-generation replacement is permitted only** after `ConsumedAbortedNoMutation` when all of the following are true:

1. AI-PM has the issuer-authoritative consume receipt and a durable Runner abort receipt bound to the same authorization, claimant, Prepared digest and journal sequence.
2. The Runner journal proves no destructive namespace/content operation occurred.
3. The complete resource manifest, resource root/parent identities, filesystem identities and generation-bound content digest still match the pre-consume Prepared record.
4. The resource access boundary is restored to a verified eligible state; otherwise the resource remains held.
5. The old local claim/continuation is durably closed and cannot resume.
6. AI-PM performs a fresh eligibility evaluation and atomically creates a new reservation for the same resource generation after confirming the prior reservation is terminal.

The new authorization has a new authorization ID, nonce, reservation ID and Prepared record. It cannot reuse the old consume receipt or journal as an execution permit.

**After any destructive namespace/content mutation**, the old resource generation is permanently closed to new authorization. AI-PM must:
1. retain the old generation, consumed authorization, partial receipt and journal as immutable audit lineage;
2. reconcile the exact remaining tree and determine whether all remaining content is still safe and fully classifiable;
3. establish a new resource generation (generation strictly greater than the old generation) with a new manifest digest and current root/parent/filesystem identities;
4. link the new generation to the prior generation and partial-cleanup receipt;
5. perform fresh business eligibility and preservation evaluation; and
6. atomically create a new reservation/authorization only for the new generation.

If the remaining tree, parent identity, access boundary, hard-link accounting or content disposition cannot be proven, no new generation is made eligible; the resource remains held/quarantined logically for reconciliation. A generation increment is not permission to discard unresolved content.

### O.3 AI-PM serialization invariant

AI-PM must enforce the following in its authoritative transaction:

- A resource generation has at most one non-terminal reservation.
- A terminal reservation is immutable and cannot be reopened.
- A new same-generation reservation is permitted only after the prior reservation is terminal `ConsumedAbortedNoMutation` and all O.2 evidence is committed.
- A new generation reservation is permitted only after the prior generation is terminalized as partial/cleaned and the new generation plus lineage are durably recorded.
- Old authorization IDs, consume receipts, Prepared digests and fencing generations can never be rebound to a replacement reservation or resource generation.

Application-level check-then-insert is insufficient; uniqueness and state transition must be enforced transactionally.

### O.4 Required recovery ordering

For a post-consume abort, Runner writes and flushes a per-operation abort intent, verifies no destructive namespace/content mutation occurred, restores/verifies the supported resource boundary, then writes and flushes `ConsumedAbortedNoMutation`. AI-PM terminalizes the reservation only after validating that receipt. If a crash leaves the order uncertain, the reservation remains `NeedsReconciliation`.

For partial deletion, Runner writes a per-entry destructive intent before each operation and a completion record after verifying the result. On restart, it reconciles each intent against the exact resource generation, object identity, parent identity and expected hard-link count. Any unexplained difference blocks continuation and requires reconciliation. The consumed authorization is never replayed as a fresh attempt.

### O.5 Additional acceptance scenarios

48. A consumed authorization is refused before the first destructive namespace/content operation; a durable `ConsumedAbortedNoMutation` receipt proves no deletion and the old reservation is terminalized, not reopened.
49. A same-generation replacement authorization is denied if the old consumed reservation lacks a complete no-mutation abort proof, boundary restoration proof, fresh eligibility evaluation or closed local claim.
50. Partial deletion terminalizes the old generation; a replacement authorization can target only a strictly newer generation with a regenerated remaining-tree manifest and immutable lineage to the old receipt.
51. A partial deletion with unknown remaining content, changed parent identity, unresolved hard links or uncertain journal remains held and cannot be reauthorized by merely incrementing the generation.

## P. F-11 — Deterministic hard-link deletion accounting

### P.1 Immutable initial accounting

For each regular-file object identity group, the Prepared manifest records:

- stable object identity and supported filesystem identity;
- the complete set of in-resource hard-link names, each with verified parent identity and relative name;
- initial filesystem-reported link count;
- a deterministic unlink order (stable ordering by verified relative parent/name);
- the expected remaining in-resource name set and expected remaining link count.

The group is eligible only when the initial reported link count equals the complete in-resource name count under the J mutation-exclusion boundary.

### P.2 Per-name unlink protocol

For each name in the deterministic order, Runner must:

1. Open/resolve the named entry relative to its verified parent handle/descriptor without following links.
2. Verify that the entry still resolves to the recorded object identity and that the parent identity is unchanged.
3. Verify the current link count equals the journal's expected remaining count before unlink.
4. Durably write and flush an `UnlinkIntent` containing object identity, name, parent identity, expected-before count, expected-after count and operation sequence.
5. Remove only that directory entry using the verified parent handle/descriptor.
6. Verify that the exact name is absent, all remaining names still resolve to the same object identity, and the reported link count decreased by exactly one.
7. Durably write and flush `UnlinkCompleted`, updating the expected remaining-name set and expected count by one.

No unrelated count change is permitted. A count increase, decrease by more than one, identity change, unexpected remaining name, parent mismatch or unsupported count observation causes refusal and `NeedsReconciliation`.

### P.3 Crash recovery between unlink and journal completion

If Runner restarts with an `UnlinkIntent` but no matching `UnlinkCompleted`, it must reconcile only that exact operation:

- If the named entry still exists with the original identity and the count equals expected-before, the unlink did not occur; it may continue the same journal-linked operation after revalidating the freeze.
- If the named entry is absent, every remaining in-resource name has the same identity, and the count equals expected-after, the unlink occurred; Runner may append the missing completion record for that exact intent.
- Any other state is ambiguous and requires reconciliation; Runner must not infer success from absence alone or perform another unlink.

This recovery is continuation of the same consumed operation, not a new authorization or claimant.

### P.4 Required acceptance scenarios

52. Three or more hard-link names exist inside one resource; each verified unlink decreases the expected count by exactly one and updates the journal before the next name.
53. Crash after `UnlinkIntent` but before unlink: recovery observes the original name and expected-before count and resumes only the same operation.
54. Crash after unlink but before `UnlinkCompleted`: recovery proves exact name absence and expected-after count, then completes the same journal entry without a second unlink.
55. An unexplained link-count delta, new alias, missing name, object-identity change or parent substitution occurs between unlinks; Runner refuses and requires reconciliation.

## Q. V1.3 review gate and non-authorization

V1.3 is a bounded design remediation for DEV-REVIEW-020. It must be re-read against the exact resulting blob, including the interaction of O and P with the earlier F-1…F-9 provisions. A direct-access coordinating review may verify the revision, but must not be described as independent sign-off.

No code, API/DB migration, wire protocol, protocol freeze, physical cleanup, TTL policy, merge, release or deployment is authorized by this revision.


## R. Owner approval and accepted decision baseline

Owner approval of [DEV-DECISION-PACKAGE-006](../dev/decisions/DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md) on 2026-12-12 ratifies all seven DEV-TASK-014 decisions: SEM is the normal relay behind a transport-neutral logical contract; opaque authorization handle with online issuer lookup/atomic consume is the V1 default; issuer-side AI-PM transaction is the global consume linearization point plus Runner durable journal; human approval is required for business exceptions/protected-work disposition but cannot override technical safety gates; Git preservation uses conservative declared capability levels and unknown means retain; disk pressure may throttle admission but never authorize deletion; V1 resource scope is Run Worktrees and Runner execution directories only, excluding caches/mirrors.

The six upstream DEV-TASK-013 lifecycle decisions and cross-task consistency rules are also accepted and apply to this design. The approved package is the authoritative decision record. This document remains a logical design proposal: the approval does not freeze wire formats, APIs, database schemas or transport implementation, and does not authorize code changes, tests, host operations, physical cleanup, merge, release or deployment. Before implementation, platform-specific security/capability evidence and separate implementation authorization remain mandatory.


---

# V1.3.1 normative amendments — DEV-REVIEW-023 R-1…R-16

- Revision date: 2026-12-12
- Status: **Proposed bounded text amendment; derived from independent review DEV-REVIEW-023 against V1.3 blob `0457035547eb1eb467f00037e578c51ccef5aefc`; pending Owner review of this exact revision.**
- Precedence: This section and the explicit V1.3.1 edits above are normative for this revision and supersede conflicting V1.3 wording. Unchanged V1.3 clauses and the Owner-approved DEV-DECISION-PACKAGE-006 / -007 semantics remain in force.
- Boundary: No OR-01…OR-09 technical decision is redefined. This amendment does not freeze a wire protocol, authorize implementation, tests, host operations or physical cleanup.

## S. R-1 — Complete Git internal-state and topology preservation

The minimum Git preservation capability for a `run_worktree` MUST cover, or explicitly declare unsupported and therefore retain:

1. Tracked, staged, unstaged, untracked and ignored content.
2. Nested repositories, submodules, LFS objects/pointers and external artifact references.
3. Local commits not proven exported/pushed, remote divergence, base commit and HEAD lineage.
4. Stash entries, including `refs/stash` and its reflog.
5. Reflog-only and dangling commits/objects not reachable from ordinary branch refs. A capability may use a `git fsck`-grade inventory or another demonstrated equivalent; if it cannot prove coverage, the result is Unknown and the resource is retained.
6. In-progress merge, rebase, cherry-pick, revert, bisect and other operation state, including relevant Git administrative metadata.
7. Linked-worktree administration metadata and the actual repository topology: standalone clone versus linked Worktree; common Git directory; object database; refs and reflog locations; alternates/object-store references; and whether each location is inside or outside the physical deletion boundary.

The capability declaration MUST state which Git directories, object databases, refs, reflogs and administrative metadata are inspected and preserved. It MUST identify the relationship between those locations and the resource deletion boundary. A linked Worktree's shared object database and refs MUST be evaluated at their actual common Git directory, not inferred from the Worktree path.

**Conservative rule:** any Git internal state, object store, ref/reflog namespace, administrative metadata or topology edge not explicitly covered by the declared capability is Unknown ⇒ retain / NotEligible. A clean `git status` MUST NOT be treated as proof that no user work remains.

## T. R-3 / R-4 — Physical overlap and container/child qualification

Provisioning attestation for each resource MUST record the verified physical containment relation to other registered resources on the same filesystem, including parent/child resource identity and generation where applicable. The relation is evidence-backed and is not inferred solely from path strings.

Two resources whose physical scopes overlap by filesystem ancestor/descendant containment MUST NOT hold simultaneous non-terminal cleanup reservations or local claims. AI-PM reservation issuance and Runner local claim acquisition MUST both enforce this exclusion. A conflicting request is rejected or queued; timeout or lease expiry alone does not release the exclusion.

A `runner_execution_directory` is a container, not a blanket authorization over every nested resource. For every nested `run_worktree` entry whose manifest disposition is `delete`, the container authorization MUST reference that child resource's own independently passed eligibility evaluation, exact resource tuple/generation and cleanup authorization/consume evidence. Otherwise that child MUST be retained and the container cleanup MUST be refused if retention would make whole-container deletion unsafe. Container-level classification alone never substitutes for the child's Git, retention, hold and identity gates.

Container cleanup is permitted only after every child resource has independently reached a safe terminal disposition under its own resource tuple. This is the normative, testable application of DEV-DECISION-PACKAGE-006 D13-4.

## U. R-5 — Read-only reconciliation procedure

`NeedsReconciliation` is a non-destructive recovery state. Reconciliation itself MUST NOT rename, unlink, truncate, overwrite, repair-in-place or otherwise mutate the resource filesystem. Any destructive continuation is a separately authorized operation and MUST NOT be hidden inside reconciliation.

The reconciliation procedure is:

1. **Freeze and identify:** preserve the existing reservation/journal/tombstone; verify exact resource ID/generation, owner generation, fencing token, Runner/Computer, root and parent identity. If identity cannot be established, escalate to `NeedsHuman`.
2. **Read-only rescan:** inspect the current manifest, per-entry object/parent identities, hard-link names/counts, Git topology/internal state, process/containment evidence, outstanding provisioning/cleanup claims and durable journal sequence. No repair or deletion is allowed.
3. **Compare evidence:** compare the rescan with the last durable Prepared manifest, consume receipt, journal intents/completions, previous receipt and authoritative AI-PM reservation/authorization state. Preserve contradictory observations; do not overwrite them.
4. **Produce one explicit outcome:**
   - `CleanedProofEstablished`: only if the existing journal and current read-only evidence prove the exact already-authorized operation completed, including target absence and parent identity. This records proof; it does not perform cleanup.
   - `FreshEligibilityRequired`: only if the prior attempt is terminalized without ambiguous partial mutation and the resource still exists as the same verified generation. A new destructive operation requires a fresh complete eligibility evaluation and new authorization.
   - `NeedsHuman`: identity discontinuity, unexplained mutation/link-count delta, missing/corrupt journal, uncertain consume, unsupported Git/platform state, contradictory evidence or any condition not covered by the first two outcomes.
5. **Persist reconciliation evidence:** append an immutable reconciliation result with evidence references/digests, source journal sequence, actor, time and reason. Do not erase or rewrite prior facts.
6. **Escalation:** `NeedsHuman` may be cleared only by recording the exact business/preservation decision and then repeating the relevant read-only evidence checks. A human decision cannot override missing technical safety proof.

Timeout, process disappearance, path absence, a green `git status` or an operator assertion alone never resolves reconciliation.

## V. R-6 — Normative cross-repository message-family convergence

The V1 logical message contract consists of the following transport-neutral event families. SEM remains an opaque relay; AI-PM remains the sole online authorization issuer and consume authority; Runner remains the source of local materialization and filesystem facts.

**Resource identity and provisioning (OR-01):**
- `resource.provisioning_attested` — Runner reports the materialized resource tuple, local root/object identity, Git Worktree association where applicable, verified physical containment relations, platform/filesystem capability profile and evidence references. AI-PM allocates and records canonical `resource_id` and `resource_generation`; Runner does not mint those values.
- `resource.generation_advanced` — AI-PM records a new generation after a proven replacement or discontinuity. The old generation remains held/reconcilable; prior authorization and receipt cannot transfer to the new generation.

**Cleanup lifecycle (OR-05):**
- `cleanup.candidate_reported`
- `cleanup.authorization_issued`
- `cleanup.claim_acquired`
- `cleanup.prepared`
- `cleanup.authorization_consumed`
- `cleanup.refused`
- `cleanup.progress`
- `cleanup.receipt`
- `cleanup.reconciliation_requested`
- `cleanup.reconciliation_resolved`

Every message MUST carry the OR-06 identifier tuple appropriate to its stage, exact resource ID/generation and owner generation, producer identity, schema version, event/message ID, correlation ID and canonical payload digest. Cleanup claim/consume messages MUST carry the current AI-PM-issued `cleanup_fencing_token`. The Runner's local journal sequence remains distinct from SEM's execution event sequence and AI-PM's producer/inbox sequence.

OR-07 delivery semantics apply: AI-PM commits its durable Inbox before application ACK; duplicate ID plus identical digest is idempotent; same ID with different digest is conflict; sequence gaps require buffer/replay/reconciliation; timestamps are not ordering authority. SEM MUST preserve the payload digest and producer identity and MUST NOT interpret business eligibility or alter authorization scope. Direct fallback, if used, MUST preserve equivalent issuer, identity, digest, ordering, replay, audit and receipt semantics.

## W. R-7 — Current fencing validation at consume

The AI-PM atomic consume transaction MUST compare the presented `cleanup_fencing_token` with the currently recorded token for the exact `resource_id + resource_generation` and active claim. A stale, future, missing, mismatched or superseded token is rejected without consuming authorization. This comparison is in addition to, not a replacement for, owner_generation, SEM binding_epoch and Runner journal_sequence validation in their own domains.

## X. R-2 — Platform capability evidence gate

Before WS-3 or WS-4 begins enforcement-layer implementation, the relevant platform must have a separately reviewed capability specification that identifies:

- Supported OS versions, kernel versions, filesystems and mount/storage types.
- The concrete mechanism enforcing per-resource mutation exclusion and closing write admission.
- The concrete mechanism preventing writable handle/descriptor inheritance, duplication, broker transfer and IPC escape.
- The exact positive process-empty proof and its binding to the resource/Runner/host boot.
- Handle/descriptor-relative no-follow inventory and deletion primitives.
- Explicit unsupported cases and fail-closed behavior.
- Reproducible non-destructive capability probes and the evidence required before destructive-path tests.

Windows and Linux are evaluated separately. No platform may weaken the provisioning boundary or substitute best-effort process/handle enumeration to claim capability. If the mechanism cannot be proven, automated cleanup remains unavailable for that platform/resource class. This gate blocks WS-3/WS-4 destructive enforcement work, not adoption of this design direction or non-destructive preparation.

## Y. R-8…R-16 — Additional precision and operational gates

1. **R-8 receipt precision:** a receipt verifies target absence and unchanged expected parent identity; it does not claim to inspect the identity of an object after that object has ceased to exist.
2. **R-9 manifest digest:** before protocol freeze, define one canonical manifest serialization (including field ordering, string/number encoding, path/name representation, absent/null distinction and schema version), digest algorithm/version and test vectors. Prepared, authorization, journal and receipt MUST bind to the same canonical digest semantics. No implementation may invent a local canonicalization.
3. **R-10 strict filesystem wording:** all traversal/deletion must satisfy the normative J/K/P rules. Unsupported handle/descriptor or no-follow behavior means refuse; there is no "best effort" downgrade.
4. **R-11 journal performance:** batching or group flush is permitted only when ordering and durability are preserved such that every destructive unlink has its durable intent committed before the unlink can occur, and recovery can distinguish every completed namespace mutation. Performance optimization cannot weaken crash consistency.
5. **R-12 threat boundary:** compromise of the Runner service or its trusted local enforcement process is a protocol-premise failure. The protocol does not claim to remain safe against a malicious/fully compromised Runner; detection, host recovery and re-enrollment are separate incident-response concerns. Privileged host/kernel compromise remains outside the trust model.
6. **R-13 database disaster recovery:** backup/restore and event replay procedures MUST prevent regression of authorization issuance/consumption, reservation terminalization, fencing tokens, inbox deduplication and evidence references. These records are logically append-only/non-regressible. A restore that cannot prove monotonic continuity MUST place affected resources/authorizations on hold and reconcile against Runner tombstones/journals; it MUST NOT resurrect an old authorization as reusable.
7. **R-14 eligibility snapshot limitation:** issuance-time eligibility is a recorded snapshot. If the evidence-snapshot store is lost before consume and no newer hold/revoke exists, the system cannot claim that every eligibility predicate was recomputed at consume. This limitation MUST be visible in audit/operations documentation; any required evidence freshness failure still denies consume.
8. **R-15 provisioning interlock:** while a resource generation has an active non-terminal cleanup reservation/claim or is in its frozen cleanup window, new provisioning, writer admission, rematerialization or descendant creation within the overlapping physical scope is denied. Provisioning may resume only after the cleanup reservation is safely terminalized and the resource identity state is reconciled.
9. **R-16 Windows path aliases:** Windows capability declarations and tests MUST explicitly cover 8.3 short names, NTFS alternate data streams, trailing dots/spaces, reserved device names, case-folding collisions and `\\?\` normalization, in addition to reparse points/junctions. The capability profile MUST distinguish NTFS from ReFS; hard-link assumptions and link-count evidence must be filesystem-specific (ReFS does not support hard links).
10. **Linux filesystem floor:** Linux capability declarations MUST state the supported kernel floor and the use/availability of descriptor-relative no-follow primitives. Where `openat2` is selected, the capability profile and tests MUST state the enforced resolution flags, including `RESOLVE_NO_XDEV`, `RESOLVE_NO_SYMLINKS` and `RESOLVE_NO_MAGICLINKS` where required by the chosen boundary, plus the exact fallback/refusal behavior when unavailable. NFS and other network/distributed filesystems with unsupported inode/link-count stability are excluded unless a separate capability proof demonstrates the required guarantees. Unsupported filesystem/mount types are NotEligible.

## Z. Additional acceptance scenarios 56–67

56. Worktree has a stash entry while all ordinary status dimensions are clean → refuse/NeedsHuman; no deletion.
57. Reflog-only/dangling commits exist after branch reset/rewrite and are not covered by the capability → Unknown ⇒ retain.
58. In-progress merge/rebase/cherry-pick/bisect state → refuse.
59. Linked-worktree topology: shared object database/refs outside deletion boundary survive; if Git objects or refs are inside the boundary, export/push and prove preservation before cleanup; record required administration-metadata tombstones.
60. Concurrent cleanup reservation/claim for a container and a physically nested child Worktree → the second request is rejected or queued; no overlapping active claims.
61. Dirty or held child Worktree inside an execution-directory container → whole-container cleanup refused; container classification cannot bypass child Git/retention gates.
62. Reconciliation performs read-only rescan and resolves only to CleanedProofEstablished / FreshEligibilityRequired / NeedsHuman with evidence; assert zero destructive filesystem calls.
63. New provisioning/writer admission during an active cleanup freeze or overlapping non-terminal reservation → denied.
64. Windows 8.3 short-name, trailing-dot/space, ADS or path normalization substitution → identity validation refuses.
65. AI-PM database restored to pre-consume state while Runner tombstone/journal proves consume already occurred → replay returns the original receipt; authorization is never reusable and no second deletion occurs.
66. NFS/network filesystem without proven inode/link-count semantics → capability exclusion and direct refusal.
67. Eligibility evidence snapshot lost after issuance without a newer hold → record the declared limitation; do not claim full consume-time reevaluation, and refuse if required freshness cannot be proven.

## AA. Freeze and implementation gates

The following are distinct gates and MUST NOT be collapsed:

- **Design-baseline adoption:** V1.3 direction and Owner-approved OR decisions may be used as the target architecture baseline.
- **V1.3.1 text acceptance:** Owner reviews the exact amended blob and accepts/rejects the bounded text changes.
- **Cross-component contract confirmation:** the single Idevance Owner confirms the unified cross-repository contract against evidence for AI-PM, SEM, Windows Runner, Linux Runner and Repository/Git. Component evidence is mapped by technical boundary; separate human appointments/signatures are not required by the one-person-company governance model.
- **Platform capability sign-off:** Windows and Linux each provide their own capability evidence; one platform's proof cannot substitute for the other.
- **Independent security review:** an independent reviewer examines the exact amended contract and platform evidence; coordinating-assistant self-review is not independent.
- **Protocol freeze:** requires accepted text, reconciled OR contract semantics, canonical manifest encoding, platform evidence and independent review, followed by explicit Owner freeze decision.
- **Implementation authorization:** remains separate and must name the exact workstream/repository/actions. This amendment does not authorize destructive implementation, tests against real workspaces, host operations or physical cleanup.

End of V1.3.1 proposed amendments.


## Owner disposition — 2026-12-12

The Idevance Owner approved this exact V1.3.1 text by the explicit instruction `go`, against blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`. This accepts the bounded design-text amendments R-1…R-16 and acceptance scenarios 56–67 as the updated design baseline. It does **not** constitute cross-repository contract confirmation, platform capability sign-off, independent security review, protocol freeze, implementation authorization, destructive-test authorization, host operation or physical-cleanup authorization. OR-01…OR-09 remain unchanged.
