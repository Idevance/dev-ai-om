# DEV-REVIEW-140 — V0.15 Alpha 有界复审报告（2026-12-25）

- Review ID: `DEV-REVIEW-140`
- Candidate: [Product-owned WorkPackage V0.15 Alpha](../../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.15-Alpha.md)
- Exact candidate blob: `d4489ad061da89bac3bccd18d1827322f0705107`
- Governance repository: `Idevance/dev-ai-om`
- Implementation source baseline: `Idevance/ai-pm` `master@277ff0b1922eb575d683e40dbe50e9477ebc1f26` (re-fetched during this review; matches V0.15's pinned source baseline).
- Review scope: bounded V0.15 design consistency review against the candidate, DEV-TASK-140, Alpha complexity-reduction report, V0.14 findings and the recorded V0.15 review request.
- Review mode: **same-assistant bounded consistency review; NOT an independent external review**. No claim of independent reviewer separation is made.
- Source inspection: no new ai-pm source/schema/API/test/migration inspection was performed; source baseline identity was rechecked only. This is a design-document review, not implementation conformance evidence.

## 1. Verdict

**PASS WITH CONDITIONS** — Critical 0 / Major 0 / Minor 2 / Observation 2.

This verdict applies only to candidate blob `d4489ad061da89bac3bccd18d1827322f0705107`. V0.15 resolves the substantive V0.14 mismatch about historical business-data retention and defines the Product–Project link-withdrawal rule. The domain model and exact-Revision Acceptance contract are internally coherent at the candidate level.

**This is not the requested independent review** because the reviewer is not independent of the assistant that prepared the candidate. An external independent reviewer must confirm this bounded result before treating the independent-review gate as complete. This report does not constitute Owner Acceptance or implementation authorization.

## 2. V0.14 finding disposition

| V0.14 finding | V0.15 disposition |
|---|---|
| M-01 historical business-data preservation/read parity/legacy Acceptance retention | **Closed in candidate design.** V0.15 §§5, 8, 10, 13–14 explicitly permit fresh bootstrap or controlled destructive reset; no historical business-data migration, legacy classification, backfill, dual-read/write or old-row parity is required. |
| m-01 Product–Project link withdrawal after binding | **Closed in candidate domain rule.** V0.15 §§2.2, 13 and 14 say withdrawal blocks future bindings only; already-bound Tasks retain their execution Project and are not automatically unbound or suspended. |
| O-01 bounded Alpha evidence/scope | **Retained as conditions, not falsely closed.** V0.15 §§9–11 keep touched-surface evidence, four authorization boundaries and bounded unresolved design-freeze deliverables. |

## 3. Review checks

### 3.1 Historical application business data

**PASS.** The candidate clearly distinguishes application business data from governance and operational audit evidence.

- It covers old WorkPackage, Task, Acceptance, beneficiary, Evidence, evaluation, projection and related operational business rows.
- It permits a fresh database/bootstrap or controlled destructive reset.
- It does not require legacy Acceptance classification, historical beneficiary preservation, old Project-owned row read parity, historical backfill, dual-read or dual-write.
- It preserves governance decisions, review reports, Git history, deployment/audit evidence and already-applied migration history.
- Backup/restore is framed as operational failure recovery, not a business-data retention obligation.

No normative requirement to preserve historical application business rows was found in V0.15 §§1–14. Conditional wording about data deliberately carried forward (§5 item 5) does not create a retention obligation.

### 3.2 Exact-Revision Product Acceptance

**PASS at design-contract level.** V0.15 §4 requires:

- non-null exact `task_revision_id` for every new formal Acceptance;
- same-tenant, same-Task Revision referential integrity;
- Task-root-first locking before freshness validation;
- serialization of Revision advancement and Completed transition against the same Task root;
- current-Revision-only completion gate;
- authenticated human Product Member identity derived from the request principal, not caller-supplied `accepted_by`;
- no legacy-unbound Acceptance state in the post-cutover dataset.

This preserves the Owner-approved O-01 Option A. Existing implementation conformance is not claimed.

### 3.3 Product–Project link withdrawal

**PASS at domain-rule level.** V0.15 §2.2 explicitly separates future binding eligibility from existing execution context:

- an inactive/withdrawn link prevents a new binding;
- an already-bound Task retains its recorded Project;
- withdrawal does not automatically unbind or suspend that Task;
- every subsequent Project resource read and execution action remains subject to that exact Project's own authorization and policy checks;
- Product Membership and WorkPackage membership do not grant Project access.

A focused test case should be explicitly listed in the implementation evidence matrix; see Minor finding m-01.

### 3.4 Authorization boundaries and unbound Task

**PASS as a target contract.** V0.15 §3 distinguishes Product Task/WorkPackage management, Project resource access/execution, Task binding and human Product Acceptance. It correctly states that Product Membership is insufficient for Project access. §§2.1–2.2 and 11 require unbound Product-native Tasks to be excluded from Ready/Run and all Project execution surfaces, with proof across Alpha execution entry points.

### 3.5 Cutover and migration safety

**PASS WITH CONDITIONS.** V0.15 §5 and §9 require the implementation design to select fresh bootstrap or controlled destructive reset, name exact schemas/tables/data included and excluded, define preconditions, operator confirmation, operational backup/restore, failure recovery, deployment sequence and post-cutover validation. It prohibits silent partial deletion and rewriting already-applied migration files.

The precise data-loss boundary and deployment procedure are correctly left as bounded implementation-design deliverables, not falsely represented as already settled.

### 3.6 Deferred design-freeze items

**PASS.** V0.15 §11 accurately leaves these unresolved for focused design before freeze:

- exact touched tables and API/consumer matrix;
- stable Product/WorkPackage identity and projection storage key;
- minimum Evidence fields and source authorization check;
- selected fresh-bootstrap vs destructive-cutover mode and exact loss/recovery procedure;
- exact IV-ACCESS-001 role/action mapping;
- proof that every Alpha Task execution entry point rejects an unbound Product-owned Task.

These are genuine conditions, not reasons to reopen a 425-file full-repository census.

## 4. Findings

### m-01 — Link-withdrawal behavior needs an explicit implementation test row

**Severity: MINOR**

- Candidate: §2.2, `d4489ad061da89bac3bccd18d1827322f0705107`.
- The domain behavior is clear, but §9's required evidence list does not name the withdrawal scenario as an explicit test.
- Add one row to the implementation touched-surface/test matrix proving all four outcomes: (1) withdrawn link rejects a new binding; (2) existing bound Task keeps its Project; (3) withdrawal does not itself suspend/unbind the Task; (4) subsequent Project reads/actions still require Project authorization and are not granted by Product Membership.
- No candidate rewrite is required if the implementation evidence matrix makes this explicit before implementation review.

### m-02 — “Full cutover program” out-of-scope wording should be read narrowly

**Severity: MINOR**

- Candidate: §8, Explicitly out of scope; compare §5 and §9.
- §8 excludes “a full cutover program”, while §§5 and 9 require a bounded, executable cutover/reset plan with exact loss boundary, operator confirmation, recovery, sequencing and validation.
- These can be reconciled if “full cutover program” means a platform-wide/generalized migration program, not the bounded Alpha cutover plan. Record that interpretation in the implementation design to avoid dropping the required bounded plan.

### O-01 — Review independence is not established

**Severity: OBSERVATION**

- This report is a same-assistant consistency review. It cannot satisfy an independent-review requirement or claim reviewer separation.
- Obtain an external independent review against the exact candidate blob before marking the independent-review gate complete.

### O-02 — Implementation baseline is pinned but not audited in this pass

**Severity: OBSERVATION**

- ai-pm `master` was re-fetched and confirmed at `277ff0b1922eb575d683e40dbe50e9477ebc1f26`, matching the candidate pin.
- This review did not inspect current source blobs, migrations, route handlers or tests. No implementation conformance conclusion is made.
- The bounded touched-surface matrix and implementation tests remain mandatory.

## 5. Inherited/open conditions

- C-1 full-repository caller census remains OPEN and is not an Alpha prerequisite; affected callers must still be included in the bounded touched-surface matrix.
- C-2 full-system authorization inventory remains OPEN; the four Alpha authorization boundaries and relevant negative tests remain mandatory.
- C-3 global lock-order census remains OPEN; affected Task Revision/Acceptance/Completed and WorkPackage transactions require focused concurrency evidence.
- C-4 broad historical compatibility/backfill program is not an Alpha requirement under the Owner's no-history-retention decision; bounded reset safety and post-cutover validation remain mandatory.
- C-5 full Product Git projection redesign remains deferred; Product/WP stable identity, tenant isolation and concurrency protection remain design-freeze requirements.
- Evidence Contract Drift remains OPEN platform-wide; the minimum Alpha Evidence provenance and authorization contract remains required.
- IV-ACCESS-001 action mapping and all unbound execution-entry rejection proofs remain unresolved design-freeze deliverables.
- No inherited condition is declared closed without evidence.

## 6. Required next actions

1. Obtain a genuinely independent review of exact candidate blob `d4489ad061da89bac3bccd18d1827322f0705107`; this report is a consistency pre-review only.
2. In implementation design, explicitly add the four-part Product–Project link-withdrawal test described in m-01.
3. Clarify that “full cutover program” excludes generalized migration work but does not waive the bounded Alpha reset/cutover plan in §5/§9.
4. Complete §11 design-freeze deliverables against a refreshed ai-pm source HEAD before any implementation authorization request.

## 7. Authorization and change record

- Only governance review documentation is being recorded.
- No `Idevance/ai-pm` source, SQL/DDL, migration, API, test or runtime data was changed.
- No PR, merge, release, deployment, backfill or Owner Acceptance occurred.
- V0.15 remains **DRAFT / NOT OWNER-ACCEPTED**.
- Implementation remains **NOT AUTHORIZED**.
