# Runner Cleanup Authorization and Protocol Design V1 — Proposal

- Date: 2026-12-12
- Governing Task: DEV-TASK-014
- Status: Draft for Owner review; not a frozen wire protocol or approved implementation contract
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
