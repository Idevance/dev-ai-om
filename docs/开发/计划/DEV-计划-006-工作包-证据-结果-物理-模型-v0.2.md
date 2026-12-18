# DEV-PLAN-006 — WorkPackage Evidence and Outcome Physical Model V0.2

- Status: **OWNER-APPROVED PHYSICAL-MODEL DIRECTION — NOT EXECUTABLE DDL — NOT IMPLEMENTATION AUTHORIZATION**
- Version: 0.2
- Date: 2026-12-08
- Parent logical baseline: [DEV-PLAN-002 V1.1](DEV-PLAN-002-workpackage-persistence-migration-spec-v1.md) — superseded for WorkPackage inventory count by this approved 18-table extension
- Application-service authority: [DEV-PLAN-005 V0.5](DEV-PLAN-005-workpackage-application-service-contract-v0.5.md) — Owner-approved under [DEV-DECISION-003 §28](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md)
- Consolidated physical blueprint: [DEV-PLAN-004 V0.4](DEV-PLAN-004-workpackage-table-ddl-constraint-blueprint-v0.4.md) — proposed full 18-table contract, not executable DDL
- Technical integration package: [DEV-PLAN-003 V0.3](DEV-PLAN-003-workpackage-18-table-technical-implementation-package-v0.3.md) — proposed, not executable DDL
- Source evidence: [Idevance/ai-pm @ 1e85c77d75cf145838f1068f3c1850fe07261f3d](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Related review: [DEV-REVIEW-005](../reviews/DEV-REVIEW-005-workpackage-current-implementation-gap-analysis-2026-12-08.md), [DEV-REVIEW-006](../reviews/DEV-REVIEW-006-workpackage-application-service-contract-review-2026-12-08.md), [DEV-REVIEW-007](../reviews/DEV-REVIEW-007-workpackage-application-service-contract-v0.5-follow-up-2026-12-08.md)
- Scope: physical modeling of criterion-scoped evidence, append-only invalidation, deterministic WorkPackage outcome evaluation and immutable evaluation evidence snapshots.
- Non-scope: executable SQL, migration number, source implementation, REST/MCP/UI/Outbox changes, live database operations or deployment.

> This document records the Owner-approved additive extension to the original 14-table baseline in DEV-PLAN-002 V1.1. DEV-DECISION-003 §29 approves the 14→18 inventory direction and this physical-model direction. DEV-DECISION-003 §30 additionally requires at least one required Outcome Criterion per immutable WorkPackage Revision. It does not approve executable DDL, implementation or deployment.

## 1. Executive decision

Use the existing 14-table WorkPackage logical model as the foundation and add **four narrowly scoped physical records** for the missing evidence/outcome history:

1. `delivery.work_package_evidence_invalidation` — append-only invalidation events for one exact evidence row.
2. `delivery.work_package_outcome_evaluation` — immutable header for each explicitly requested evaluation.
3. `delivery.work_package_outcome_evaluation_criterion` — immutable result for each criterion evaluated against one exact WorkPackage revision.
4. `delivery.work_package_outcome_evaluation_evidence` — exact evidence rows considered as support for a criterion result.

Keep the existing `delivery.work_package_evidence` as the immutable evidence-reference record, but normalize its external source identity as opaque typed keys (not a UUID-only polymorphic target). Do not add a second generic evidence registry, generic workflow engine, per-source table family, or separate outcome approval system.

The approved physical-model scope is therefore **18 WorkPackage-related tables** (14 original tables + 4 approved additions). Exact DDL remains proposed and must pass independent PostgreSQL review.

## 2. Terms and lifecycle

- **Outcome criterion:** a measurable statement in a pinned WorkPackage Revision describing what must be true for the package to be considered achieved.
- **Evidence:** a typed, revision-pinned reference to an authoritative source plus the source hash/authority snapshot observed when recorded. Evidence is not a copied source body, a URL by itself, or an AI assertion.
- **Evidence invalidation:** a later authoritative event showing that a previously recorded evidence reference must not qualify in future evaluations. It never edits or deletes the original evidence row.
- **Outcome evaluation:** an immutable, reproducible evaluation of all required criteria for one exact WorkPackage Revision, including criterion results and the exact evidence references used.
- **Outcome achieved:** a WorkPackage lifecycle state entered only when a complete evaluation for the current revision has result `passed`.
- **Reopen:** an explicit audited transition out of `outcome_achieved`; it does not delete or rewrite prior evaluations/evidence.

Task completion, Task review verdict, WorkPackage Outcome and Milestone Acceptance remain distinct:
- Task completion reports execution state.
- Task review verdict reports the Task delivery-review process.
- WorkPackage Outcome evaluates the WorkPackage's own revision-scoped criteria.
- Milestone Acceptance is the separate human-confirmed stage/contract acceptance record.

## 3. Proposed physical additions

### 3.1 Existing `delivery.work_package_evidence` — exact source-reference contract

The existing evidence row is the durable assertion that a particular criterion is supported by one exact source revision. The historical DEV-PLAN-004 V0.2 sketch used `evidence_id UUID` and nullable `evidence_revision_id UUID`; that is too restrictive for heterogeneous sources such as Git commit SHAs and external version keys. The current consolidated physical contract in DEV-PLAN-004 V0.4 §3.4 replaces that generic UUID assumption with:

| Field | Purpose |
|---|---|
| `evidence_domain` | Controlled adapter namespace, e.g. repository, task_delivery, artifact, knowledge, human_confirmation |
| `evidence_type` | Type within that adapter namespace |
| `source_object_key` | Canonical opaque stable key for the source object; text, not assumed UUID |
| `source_revision_key` | Required canonical opaque key for the exact immutable source revision/operation |
| `source_locator` | Optional display/navigation locator; never authority by itself |
| `source_content_hash` | Exact source content/manifest hash when the source exposes content bytes or a canonical manifest |
| `source_authority_state` | Authority state observed from the owning source domain at validation time |
| `source_authority_ref` | Optional stable source-domain authority record/reference |
| `adapter_contract_version` | Version of the adapter contract used to validate this evidence |
| `validated_at` | Time the source adapter validated the exact reference |
| `recorded_by, recorded_at` | Trusted actor and time the evidence row was recorded |
| `operation_id` | Idempotency identity for recording the evidence row |
| `rationale` | Why this source supports the exact criterion |

The row also carries `tenant_id, project_id, work_package_id, work_package_revision_id, outcome_criterion_id` and its own UUID primary key. The source object/revision keys are adapter-resolved identifiers; no generic polymorphic FK is attempted. The adapter must prove scope and authority before insertion. `source_content_hash` is mandatory for mutable/content-bearing source types and may be null only for source types whose immutable identity itself is the verifiable evidence anchor. The optional locator is not used for identity, deduplication or authority.

Append-only and immutable after insertion. Re-recording a changed source revision creates a new evidence row. Same operation ID + same payload returns the original row; payload mismatch rejects.

### 3.2 `delivery.work_package_evidence_invalidation`

One row represents one invalidation event against one exact `work_package_evidence.id`.

Proposed fields:

| Field | Purpose |
|---|---|
| `id` | Immutable event identity |
| `tenant_id, project_id` | Scope |
| `work_package_id, work_package_revision_id, outcome_criterion_id, evidence_id` | Exact evidence and criterion identity |
| `invalidation_kind` | Controlled vocabulary: `source_retracted`, `authority_withdrawn`, `content_hash_mismatch`, `source_revision_declared_invalid`, `human_invalidated` |
| `source_domain, source_event_key` | Originating source and stable source-event identity when externally generated |
| `reason` | Required human-readable explanation |
| `source_event_hash` | Optional hash of the canonical source event payload; no copied source body |
| `recorded_by, recorded_at` | Trusted actor and timestamp |
| `operation_id` | Stable idempotency identity for manual/system writes |

Constraints and behavior:
- Composite FK to the exact evidence row, including tenant, project, WorkPackage, WorkPackage Revision and criterion.
- Append-only: UPDATE/DELETE rejected by trigger and service boundary.
- Unique `(tenant_id, project_id, evidence_id, source_domain, source_event_key)` for externally generated invalidations; unique `(tenant_id, project_id, operation_id)` for manual/system retries. The same source event may invalidate multiple distinct evidence rows, but cannot invalidate the same evidence row twice.
- Duplicate delivery of the same source event returns the original invalidation record.
- Reinstatement never removes invalidation. If a source becomes eligible again, record a new evidence row pinned to the new exact source revision/hash.
- An invalidation only affects future evaluations. It never edits an earlier evaluation or Milestone acceptance snapshot.

**Important access distinction:** loss of the current requester's permission to read a source is not, by itself, a global evidence invalidation. The adapter must not create an invalidation event merely because one actor receives access denied. It returns a non-disclosing authorization/visibility result and the evaluation cannot use content the actor is not allowed to inspect. A durable invalidation requires an authoritative source-domain withdrawal/retraction or an audited human decision.

A newer source revision also does not automatically invalidate an older pinned revision. It is invalid only if the source domain explicitly declares the old revision invalid or the criterion's declared verification rule requires the latest revision.

Evidence recording uses the same non-disclosing rule: if the actor cannot read the source under its own domain policy, reject the request without storing a guessed or caller-asserted source reference.

### 3.3 `delivery.work_package_outcome_evaluation`

One row represents one explicit evaluation request against one exact WorkPackage Revision. Persist passed, failed and indeterminate evaluations so the LLM can explain both why a package achieved its outcome and what remains unproven.

Proposed fields:

| Field | Purpose |
|---|---|
| `id` | Immutable evaluation identity |
| `tenant_id, project_id, work_package_id, work_package_revision_id` | Exact evaluated aggregate/revision |
| `evaluation_no` | Monotonic sequence per WorkPackage, allocated under the WorkPackage row lock |
| `result` | `passed / failed / indeterminate` |
| `criteria_manifest_hash` | Hash of the exact criterion set and verification contracts |
| `evaluator_contract_version` | Version of deterministic evaluation semantics |
| `evidence_set_hash` | Hash of canonical criterion/evidence mapping |
| `snapshot_hash` | Hash of the complete canonical evaluation snapshot |
| `evaluated_by, evaluated_at` | Trusted actor and time |
| `operation_id` | Idempotency key, unique within project |
| `summary` | Short explanation; not authoritative over normalized criterion rows |

Rules:
- Composite FK to the exact WorkPackage and WorkPackage Revision.
- Unique `(tenant_id, project_id, work_package_id, evaluation_no)`.
- Unique operation ID within the project; operation payload hash mismatch rejects.
- Immutable after insertion.
- Only `result='passed'` can drive `outcome_achieved`.
- `failed` means at least one required criterion definitively failed or lacked qualifying evidence.
- `indeterminate` means evaluation could not reach a reliable verdict, for example a source adapter was temporarily unavailable. It must not be converted into success or silently treated as a definitive failure.
- Evaluation is explicit/command-driven, not run on every read or polling request.

### 3.4 `delivery.work_package_outcome_evaluation_criterion`

One row records the result of evaluating one criterion in one evaluation.

Proposed fields:

| Field | Purpose |
|---|---|
| `id` | Immutable criterion-result identity |
| `tenant_id, project_id, work_package_id, work_package_revision_id` | Scope and revision pin |
| `evaluation_id` | Parent evaluation |
| `outcome_criterion_id` | Exact criterion |
| `verdict` | `passed / failed / indeterminate / not_evaluated` |
| `verification_kind` | Typed operator used |
| `verification_contract_version` | Operator semantics version |
| `input_hash` | Hash of canonical operator inputs |
| `reason_code` | Stable machine-readable explanation |
| `result_summary` | Concise human-readable explanation |

Constraints:
- Unique criterion result per evaluation.
- Composite FK to evaluation and exact criterion within the same WorkPackage Revision.
- Every criterion in the evaluated revision receives one result row; optional criteria may be `not_evaluated` if not required by the evaluation policy, but all required criteria must be evaluated.
- Evaluation `passed` requires every required criterion result to be `passed`.
- No update/delete after insertion.

### 3.5 `delivery.work_package_outcome_evaluation_evidence`

One row maps one criterion result to one exact evidence row used or considered for that result.

Proposed fields:

| Field | Purpose |
|---|---|
| `id` | Immutable mapping identity |
| `tenant_id, project_id` | Scope |
| `evaluation_id, evaluation_criterion_id` | Exact evaluation and criterion result |
| `outcome_criterion_id, evidence_id` | Exact criterion and evidence |
| `disposition` | `supporting / rejected` |
| `reason_code` | Required for rejected evidence; stable adapter/evaluator reason |
| `observed_source_revision_key` | Exact opaque source revision key revalidated during preflight |
| `observed_content_hash` | Hash revalidated at evaluation time |
| `observed_authority_state` | Source authority state returned by the adapter |
| `adapter_contract_version` | Adapter version used for preflight |
| `validated_at` | Receipt validation time |
| `validation_receipt_hash` | Hash of the trusted canonical validation receipt |

Constraints:
- Composite FKs prove the evaluation, criterion result and evidence all belong to the same tenant/project/WorkPackage/WorkPackage Revision and criterion.
- Unique mapping per evaluation criterion/evidence/disposition.
- Immutable after insertion.
- The `evidence_set_hash` includes only canonicalized supporting mappings; rejected candidates remain available to explain a failed evaluation but do not count as support.
- Do not copy source bodies into this table.

## 4. Existing table extensions

### 4.1 `delivery.work_package_outcome_criterion`

The existing criterion table must be sufficient for deterministic, typed evaluation without treating free-form Markdown as executable code.

Proposed additive fields:
- `verification_kind`: controlled operator key.
- `verification_config`: validated JSONB parameters for that operator; this is a machine-readable projection, not the authority for criterion prose.
- `verification_contract_version`: evaluator semantics version.
- `criterion_definition_hash`: hash of the canonical criterion definition in the pinned Markdown revision.

The canonical criterion description and business meaning remain in the WorkPackage Markdown revision. The database projection is validated against that exact revision and hash. A changed criterion or verification contract creates a new WorkPackage Revision; no in-place edit is allowed.

Initial operator set (keep small):
1. `human_confirmation` — explicit human fact confirmation with actor/time/source reference.
2. `automated_check` — immutable CI/test/run result with pass/fail and exact run identity.
3. `artifact_integrity` — exact Artifact Service artifact/version with immutable content hash.
4. `review_verdict` — a completed Task delivery-review result, referenced as source evidence; Task review tables are not reused as WorkPackage criterion tables.
5. `numeric_threshold` — typed numeric observation, unit, comparator and threshold.
6. `source_authority` — exact source object/revision must satisfy its owning domain's published/confirmed authority policy.

Unknown operator kinds fail closed. New operators require a versioned adapter and tests, not a new generic rule engine.

### 4.2 `delivery.work_package`

Propose nullable `current_outcome_evaluation_id`, with an exact composite FK to an evaluation belonging to this WorkPackage.

- When status is `outcome_achieved`, the pointer must identify a `passed` evaluation for the current WorkPackage Revision.
- When explicit Reopen succeeds, clear the current pointer but retain all prior evaluation/evidence rows. The previous achieved evaluation remains queryable.
- A later re-achievement creates a new evaluation and points to it.
- Enforce pointer/status/revision consistency with a deferred constraint trigger or a single guarded write function; ordinary application filtering is insufficient.
- Add the column additively; backfill only from verifiable existing evaluation records. Do not fabricate historical snapshots.

## 5. Evidence source adapter contract

Do not add a generic evidence-source registry table in V1. Use a small application-level adapter registry keyed by `(evidence_domain, evidence_type)`, with typed result contracts and source-domain-owned authorization.

Adapter result categories:
- `eligible`: exact source object/revision exists, is visible to the evaluating actor, has an authoritative state accepted by the criterion, and its content hash/authority reference is captured.
- `ineligible`: exact source is definitively withdrawn/retracted, invalid, hash-mismatched or otherwise disallowed by its own authority policy; return a stable reason without leaking inaccessible source content.
- `temporarily_unavailable`: source could not be reliably checked; evaluation becomes indeterminate and is retryable.
- Requester-specific access denial is a non-disclosing authorization failure: reject the evaluation request without persisting an evaluation result or revealing source existence/content. It must not be persisted as global source invalidation.

Initial candidate adapters, subject to exact source-contract verification:
- Repository commit/tree reference (immutable commit SHA and content/tree hash).
- Task run / completed Task delivery-review result (source reference only; not reusing Task verdict semantics).
- Artifact Service artifact version (exact artifact/version identity and content hash).
- Published Knowledge document revision (exact document/revision and authority state).
- Human confirmation record (authenticated human principal and immutable operation identity).

PC / ProjC sources may be added only through their own source-domain adapters and visibility/authority rules. No blanket cross-domain read is implied by Project membership. A URL alone, LLM summary, unverified local file path or copied excerpt is not a qualifying source.

## 6. Deterministic evaluation protocol

Evaluation uses a strict preflight/commit split. **No remote or cross-service adapter call is permitted while a PostgreSQL transaction or WorkPackage/evidence row lock is held.**

**Phase A — source preflight, outside the transaction:**
1. Authenticate and authorize the caller for the exact Project and source-domain reads.
2. Resolve the requested WorkPackage Revision, criterion manifest and candidate evidence references. Check the caller's expected revision as an early rejection only; the authoritative revision check happens again in Phase B.
3. Call each source adapter outside any PostgreSQL transaction. The adapter returns an internal validation receipt binding `evidence_domain`, `evidence_type`, `source_object_key`, exact `source_revision_key`, content hash (when applicable), authority state/reference, adapter contract version, `validated_at` and `expires_at`/maximum-age policy.
4. Receipts are created by trusted adapters, never accepted from request JSON. A temporary source outage yields an indeterminate candidate; requester-specific access denial aborts the command without persisting an evaluation or disclosing source details.
5. If a receipt expires before Phase B, restart preflight; never refresh it while holding database locks.

**Phase B — local PostgreSQL transaction only:**
1. Begin a `READ COMMITTED` transaction. Check operation-ID replay before the expected-revision guard; same operation/payload returns the original result, mismatched payload rejects.
2. Lock the WorkPackage row, then verify the exact expected current revision and criteria manifest hash.
3. Lock all candidate `work_package_evidence` rows in ascending evidence UUID order. Re-check that each receipt matches the persisted evidence source keys/hash and is within its adapter freshness bound.
4. After obtaining the evidence locks, query committed invalidation rows. The invalidation service must lock the same WorkPackage first (where applicable) and evidence row second before inserting an invalidation. Both paths use the same deterministic order. At READ COMMITTED, the post-lock invalidation query observes any invalidation that committed while the evaluation waited.
5. If an evidence row is invalidated, do not use it. A definitive invalidation may make the criterion fail; a source/adapter outage yields indeterminate. A requester-specific access denial has already aborted Phase A.
6. Determine each criterion result using its declared typed operator. No free-form LLM judgement can directly produce a passed verdict.
7. Persist the evaluation header, one result per criterion and exact evidence mappings, including the validation-receipt snapshot fields.
8. Canonicalize the snapshot: sort by criterion key/ID, then evidence ID; normalize typed values, operator version and source revision/hash; exclude timestamps and non-semantic display text from the content hash.
9. Compute criteria manifest hash, supporting evidence-set hash and final snapshot hash from the canonical serialized representation.
10. If and only if the overall result is passed and all required criteria passed, update WorkPackage status to `outcome_achieved`, set `outcome_achieved_at` and `current_outcome_evaluation_id`. Write audit in this same transaction. Any failure rolls back all evaluation rows and the transition together.

**Race outcome:** if invalidation commits before the evaluation obtains the evidence lock, the evaluation sees it and cannot use that evidence. If evaluation obtains the lock and commits first, the invalidation waits and is recorded as a later event; it never rewrites the committed snapshot. Add concurrency tests for both orders.

Stable replay:
- Same operation ID + same payload hash returns the original evaluation.
- Same operation ID + different payload hash rejects.
- A new evaluation uses a new operation ID and next evaluation number.
- A duplicate replay is resolved before stale revision checks, returning the original result.

## 7. Invalidation and historical semantics

- Evidence rows, invalidation rows, evaluation headers, criterion results and evidence mappings are append-only.
- Invalidation does not delete evidence or mutate old evaluations.
- Old WorkPackage outcome snapshots remain facts about what was evaluated at that time, even if a source is later withdrawn.
- Current read models must distinguish: historically achieved, currently achieved, reopened, and evidence subsequently invalidated.
- A later invalidation does not silently change WorkPackage status. If the team needs to resume work, it uses the explicit Reopen command and reason under DEV-DECISION-003 §24.
- Re-evaluation after Reopen creates a new evaluation snapshot; never overwrite the old one.
- Access-control changes are evaluated against the current reader and source-domain rules. They do not automatically create global invalidation events.

## 8. Milestone acceptance relationship

Keep `delivery.milestone_acceptance_evidence` separate from WorkPackage Outcome evidence mappings. It is a separate acceptance snapshot, but it must use the same typed opaque source identity envelope (`evidence_domain`, `evidence_type`, `source_object_key`, `source_revision_key`, optional locator/hash/authority reference and adapter version). Do not retain a UUID-only generic external evidence target in this table either.

A Milestone acceptance may cite:
- a passed WorkPackage outcome evaluation (exact evaluation ID and snapshot hash);
- a repository commit / artifact version / published document revision;
- another explicitly supported source-domain reference.

The Milestone acceptance transaction freezes its own criterion-to-evidence mapping and immutable acceptance record. It may use a WorkPackage evaluation as a source, but it does not inherit or mutate that evaluation. Task `acceptance_criterion_verdict` remains Task delivery-review data and is not reused.

## 9. Read model requirements

LLM and UI queries must be able to answer:
- What outcome criteria belong to the current WorkPackage Revision?
- Which required criteria passed, failed or remain indeterminate?
- Which exact evidence rows support each passed criterion?
- Which source revision and content hash were checked?
- Which source adapter/operator version made the determination?
- Why was evidence rejected or temporarily unavailable?
- Was an outcome achieved, later reopened, and then achieved again?
- Was supporting evidence invalidated after an earlier achievement?

The read model must distinguish historical evaluation from current lifecycle state. It must not claim current achievement merely because an older evaluation passed.

## 10. Table inventory impact

| Existing approved V1.1 object | V0.1 proposal |
|---|---|
| `work_package_evidence` | Keep; replace UUID-only external source keys with canonical opaque source object/revision keys and pin authority/hash/adapter version |
| `work_package_outcome_criterion` | Add typed verification projection fields |
| `work_package` | Add current evaluation pointer |
| `milestone_acceptance_evidence` | Retain its separate immutable acceptance mapping; use the same typed opaque source identity envelope for external evidence references |
| Other 10 WorkPackage/Requirement/Milestone tables | No Evidence/Outcome semantic change |

Four approved additional tables:
- `work_package_evidence_invalidation`
- `work_package_outcome_evaluation`
- `work_package_outcome_evaluation_criterion`
- `work_package_outcome_evaluation_evidence`

This is the Owner-approved expansion from 14 to 18 WorkPackage-related tables under DEV-DECISION-003 §29. DEV-PLAN-002 V1.1 remains the historical 14-table baseline; DEV-PLAN-006 V0.2 is its approved additive extension. The detailed DDL/constraint blueprint must be consolidated into DEV-PLAN-004 and independently reviewed before executable DDL freeze or implementation.

## 11. Open technical gates

1. Validate exact composite FK anchors against the current migration chain and live target catalog.
2. Confirm the precise source identity/hash contracts for repository, Task run/review, Artifact Service and Knowledge revisions; the V0.1 opaque-key contract supersedes the UUID-only placeholder in DEV-PLAN-004 V0.2.
3. Define JSONB verification-config schemas and versioning for the six initial operator kinds.
4. Decide whether all evaluation attempts or only explicit user/service-triggered evaluations are persisted; V0.1 recommends all explicit command invocations, never background polling.
5. Define retention/index strategy for append-only evidence/evaluation history and idempotency keys.
6. Specify the deferred pointer/status/revision invariant for `current_outcome_evaluation_id`.
7. Verify that source access denial is non-disclosing and never converted into global evidence invalidation.
8. Keep the four-table approved extension aligned with DEV-PLAN-004 V0.4 and DEV-PLAN-003 V0.3; resolve any conflict before DDL freeze.
9. Produce exact executable DDL and obtain an independent PostgreSQL constraint/transaction review.
10. Confirm no overlap with existing KB evidence, PC/ProjC provenance, Artifact Service version ledger or Task review tables.

## 12. Test matrix

| Area | Required cases |
|---|---|
| Evidence identity | Exact source revision/hash pinned; mutable URL alone rejected; cross-tenant/project source denied |
| Invalidation | Append-only; duplicate source event idempotent; same evidence may have multiple distinct invalidation events; reinstatement requires new evidence row |
| Access | Requester access denial aborts without a stored evaluation or global invalidation; source-domain visibility is never widened |
| Criteria | Unknown operator rejected; unsupported version rejected; changed criterion requires new WP revision |
| Evaluation | Missing required evidence fails; temporary adapter outage yields indeterminate; all required criteria pass before achievement |
| Determinism | Input ordering does not change hash; same inputs/version produce same snapshot hash; changed source hash changes result |
| Replay | Same operation/payload returns same evaluation; payload mismatch rejects; duplicate replay precedes stale-revision guard |
| Lifecycle | Reopen clears current pointer but retains prior evaluation; re-achievement creates a new snapshot; invalidation does not rewrite history |
| Milestone | Acceptance pins its own evidence set; WorkPackage evaluation may be referenced but not mutated; Task review verdict is not reused |
| Immutability | UPDATE/DELETE rejected for evidence, invalidation, evaluation, criterion result and evaluation-evidence rows |

## 13. Review disposition and approval boundary

- DEV-REVIEW-008 P1-01 is addressed by the preflight/commit split: all remote source validation occurs before the transaction.
- DEV-REVIEW-008 P1-02 is addressed by the shared WorkPackage-then-evidence lock order and post-lock invalidation query at READ COMMITTED.
- DEV-REVIEW-008 P2-01 through P2-05 are retained as compatibility/guard requirements.

## 14. Approval and implementation boundary

- Owner approval: DEV-DECISION-003 §29, confirming the 14→18 logical inventory expansion and V0.2 physical-model direction.

- DEV-PLAN-005 V0.5 is Owner-approved as an application-service design baseline under DEV-DECISION-003 §28.
- DEV-PLAN-002 V1.1 remains the original approved 14-table logical baseline.
- DEV-PLAN-006 V0.2 is Owner-approved under DEV-DECISION-003 §29 as the additive 14→18 table physical-model direction.
- DEV-PLAN-004 V0.4 is the current proposed consolidated physical blueprint; DEV-PLAN-003 V0.3 is the current proposed technical integration package. Neither is executable DDL or implementation authorization.
- No source code, SQL, migration, API, MCP, UI or Outbox runtime was changed.
- No migration number was allocated.
- No implementation Task was created or activated.
- No database operation, production migration, merge, release or deployment was performed.
## Owner domain-alignment addendum — Requirement Revision and Baseline terminology (2026-12-14)

This physical-model direction consumes [DEV-DECISION-003 §32](../decisions/DEV-DECISION-003-requirement-workitem-milestone-model.md#32-owner-decision--requirement-as-the-persistent-need-no-standalone-baseline-or-intent-aggregate-2026-12-14).

- No generic Baseline aggregate/table is introduced by this evidence/outcome model.
- Requirement evidence and WorkPackage realization must retain the exact confirmed Requirement Revision identity where that revision is the basis of delivery. Requirement persistence does not imply WorkPackage/Task creation or scheduling.
- WorkPackage outcome evaluation remains pinned to the exact immutable WorkPackage Revision and its criteria. Milestone acceptance evidence remains pinned to the exact Milestone Acceptance Revision and its criteria. These are aggregate-owned versioned contracts, not a shared generic Baseline object.
- Requirement revision changes do not rewrite existing evidence, evaluations, WorkPackage pins or Milestone acceptance history; Idevance performs explicit impact analysis and revalidation decisions.
- Existing Milestone acceptance/evidence model and its human confirmation boundary are retained; no Milestone redesign is implied.

This addendum clarifies domain terminology and historical applicability only. It does not authorize executable DDL, migration, source/API/MCP/UI/Outbox implementation or deployment.
