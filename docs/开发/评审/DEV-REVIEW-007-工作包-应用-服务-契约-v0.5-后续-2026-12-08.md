# DEV-REVIEW-007 — WorkPackage Application Service Contract V0.5 Follow-up Review

- Review date: 2026-12-08
- Review type: focused follow-up to DEV-REVIEW-006
- Reviewed specification: [DEV-PLAN-005 V0.5 — WorkPackage Application Service Contract](../plans/DEV-PLAN-005-workpackage-application-service-contract-v0.5.md)
- Prior review: [DEV-REVIEW-006](DEV-REVIEW-006-workpackage-application-service-contract-review-2026-12-08.md)
- Domain authority: [DEV-DECISION-003](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md) §§17 and 23–27
- Source baseline: [Idevance/ai-pm](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Documentation baseline before follow-up: Idevance/dev-ai-om main @ 84d4dc6047e18f103f56a2e46cd0d5435892a82d
- Method: reviewed V0.5 against all DEV-REVIEW-006 findings and rechecked the exact-head authorization/approval/identity source excerpts already cited by DEV-REVIEW-006. No implementation or test execution.

## 1. Conclusion

**PASS WITH FOLLOW-UP — RECOMMENDED FOR OWNER APPROVAL AS AN APPLICATION-SERVICE DESIGN BASELINE.**

V0.5 closes the contract-level P1 contradictions identified in DEV-REVIEW-006 and gives concrete service requirements for the P2 findings. It is sufficiently coherent to be considered for Owner approval as the application-service contract baseline, provided the explicitly listed physical and implementation gates remain open.

This is **not** a pass for executable DDL, implementation readiness, source changes or deployment. The current code still has the observed approval endpoint gap and generic approval transaction behavior; V0.5 specifies the required future behavior but does not implement it.

## 2. DEV-REVIEW-006 finding disposition

| Prior finding | V0.5 disposition | Follow-up requirement |
|---|---|---|
| P1-01 — stale authority and approver-set wording | **Closed in document** | Authority order cites §§17 and 23–27; §10 states any active human Project Member is eligible |
| P1-02 — missing project membership on reused approval route | **Closed in contract; implementation gate remains** | V0.5 rejects unchanged reuse of the current endpoint; requires active human principal + exact target Project membership; actor comes from authenticated context |
| P1-03 — approval decision commits before command execution | **Closed in contract; implementation gate remains** | V0.5 requires approval + Milestone mutation + proposal state + audit in one PostgreSQL transaction; same approval ID retries after rollback |
| P2-01 — role-specific assignment permission wording | **Closed in document** | Contributor/Reviewer assignment requires project membership and valid target principal, not a special grant |
| P2-02 — Agent sponsor audit attribution | **Closed at logical contract level; physical mapping remains** | actor_id is execution principal; sponsoring_human_principal_id is a separate nullable principal reference; actor_identity_id retains credential identity meaning |
| P2-03 — baseline proposal transport underspecified | **Closed in contract** | Typed command pins tenant/project/Milestone/baseline revision/hash; generic proposal records are transport only |
| P2-04 — evidence adapter/evaluation underspecified | **Partially closed; bounded technical gate remains** | Typed adapter results and deterministic snapshot hashing are specified; operator schema, source adapters and normalized physical representation still require design/review |

## 3. Contract checks

### 3.1 Authorization remains low-friction

V0.5 does not add role tiers, per-object ACLs, dedicated approver grants, Owner-only edit restrictions, second approvers or quorum. The protected Milestone boundary is human confirmation plus exact-project membership, not a narrower human role.

The service contract correctly distinguishes:
- active human Project Member authorization;
- Agent execution identity;
- sponsoring human authorization identity;
- source-domain visibility for evidence.

The audit field proposal is explicit enough for the next physical-design pass without pretending the current AuditActor or governance.audit_log already stores the sponsor principal.

### 3.2 Approval transaction contract is coherent

V0.5 requires one PostgreSQL transaction for protected Milestone approval/acceptance/reopen/reaccept, including approval state, typed domain record, aggregate revision, proposal state and audit. It calls for a transaction-borrowing command handler rather than nesting a new transaction inside the existing executor.

On rollback, the approval remains pending and the same trusted approval ID/payload can be retried. On committed success, duplicate delivery returns the original result before stale-revision checks. This removes the irrecoverable approved-without-domain-result state identified in DEV-REVIEW-006.

### 3.3 Evidence semantics are now bounded

The adapter result is explicitly eligible, ineligible with a stable reason, or temporarily unavailable. Temporary unavailability is not treated as missing evidence. Outcome snapshots have a canonical ordering and deterministic hash, and later invalidation does not rewrite earlier snapshots.

Remaining technical work is correctly isolated to verification-operator schema, adapter conformance and reconciliation of the evaluation/invalidation records with the approved 14-table logical model.

## 4. Required gates retained

These gates must close before executable DDL freeze; they do not require additional Owner business decisions unless they would change a confirmed domain invariant:

1. Define the exact normalized representation for WorkPackage evidence invalidation and immutable outcome evaluation, reconciled with DEV-PLAN-002 V1.1 and DEV-PLAN-004.
2. Define criterion verification operator parameters and the first source-adapter conformance set.
3. Freeze the audit attribution column/FK and update all audit writers consistently; the logical contract names sponsoring_human_principal_id, but the physical migration and backfill/default semantics are not designed yet.
4. Produce exact transaction pseudocode/SQL ownership for the typed Milestone decision service and transaction-borrowing SignAcceptance handler.
5. Re-run the membership, retry, replay, concurrent approval and rollback tests after implementation; current source is not yet compliant merely because the design says so.
6. Complete live DB catalog, migration ledger, lock/failure and Task-producer rollout reviews already required by DEV-PLAN-003/004.

## 5. Recommendation

The Project Owner may approve DEV-PLAN-005 V0.5 as the WorkPackage Application Service Contract design baseline. Keep the approval explicitly separate from:
- executable DDL freeze;
- source implementation authorization;
- creation/activation of implementation Tasks;
- production migration, deployment or release.

No further business decision is required to close the V0.4 contract-review findings. The remaining work is technical design and validation under the already-confirmed rules.

## 6. Non-actions

- No AI-PM source code, SQL, database schema or migration was changed.
- No API/MCP/UI/Outbox runtime was changed.
- No tests or database operations were executed.
- No migration number was allocated.
- No implementation Task was created or activated.
