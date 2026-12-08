# Project Cognition and Knowledge Bootstrap — Validation-01 Matrix (Draft)

- Task: [DEV-TASK-027](../dev/tasks/DEV-TASK-027-project-cognition-knowledge-bootstrap.md)
- Design: [Design-01 Contract](PROJECT-COGNITION-KNOWLEDGE-BOOTSTRAP-DESIGN-01.md)
- Status: **Revised acceptance matrix draft; Owner decisions D-01–D-06 confirmed 2026-12-08; not implementation authorization**
- Date: 2026-12-08

## 1. Validation principles

- Test against current supported migrations and exact source commit; do not use stale runtime schema as the implementation baseline.
- Validate domain-specific outcomes, not a universal Project `initialized=true` flag.
- Every generated fact must have tenant/project ownership and source provenance.
- Draft/candidate/proposal is never equivalent to human-approved publication.
- Empty/no-repository projects are valid.
- Tests must prove that read-model queries do not trigger writes, repository analysis or publication.
- Negative authorization tests are mandatory, including cross-tenant and cross-project attempts.
- No implementation test is claimed as passing by this design artifact.

## 2. Project creation and PC baseline

| ID | Scenario | Expected result | Evidence / test assertion |
|---|---|---|---|
| PC-01 | Create Project successfully | Project, owner/config and Profile/Vision skeletons commit together | One transaction; exactly one identity per required singleton |
| PC-02 | Fail Profile or Vision ensure | Project creation rolls back; no partial Project or identity | Inject service/DB failure and assert all-or-nothing |
| PC-03 | Retry singleton ensure | No duplicate identity; existing identity preserved | Repeat operation; stable IDs/count |
| PC-04 | Create two Projects in same Tenant | Each Project receives its own project-scoped skeletons | No accidental cross-project sharing |
| PC-05 | Different Tenant cannot inspect or ensure another Project | Denied without leaking resource details | API/service authorization negative test |
| PC-06 | Skeleton exists without Revision | Read model says identity baseline exists, content maturity remains empty | Do not label full PC content complete |
| PC-07 | PC proposal pending human decision | Human-action item remains pending; no published version | Agent cannot approve/publish own proposal |
| PC-08 | PC publication succeeds through human gate | Immutable version appears; read model reflects published version | Verify version/revision/evidence linkage |

## 3. Empty and no-repository Project

| ID | Scenario | Expected result | Evidence / test assertion |
|---|---|---|---|
| PR-01 | Create Project and never bind Repository | Project remains valid; ProjC technical generation is not applicable only when scope explicitly says no Repository | No fabricated repository/tech-stack/module object |
| PR-02 | Repository intent unknown | Read model reports undetermined, not failed or complete | No empty-table inference to not_applicable |
| PR-03 | Owner explicitly marks no Repository in scope | Repository discovery becomes not_applicable | Persisted source of intent or approved equivalent |
| PR-04 | Project has no KB source | KB remains empty; no Document/Revision/Memory placeholder | Zero fake rows |
| PR-05 | Project has Requirements and Tasks | They remain authoritative in their own domains; no automatic duplicate KB Document | References/indexes may be derived without copying authority |

## 4. Repository verification and snapshot intake

| ID | Scenario | Expected result | Evidence / test assertion |
|---|---|---|---|
| REPO-01 | Bind Repository with valid Project authorization | Binding belongs to exact Project/Tenant | Cross-project binding denied |
| REPO-02 | Verify fails/unreachable | No snapshot analysis starts | Status and failure reason visible |
| REPO-03 | Verify succeeds, HEAD unchanged | No duplicate intake for same commit | Stable operation key |
| REPO-04 | Verify succeeds, HEAD advances | Snapshot intake is created for exact HEAD SHA | Evidence pins repository + commit |
| REPO-05 | Verify succeeds but intake submission fails | Verified HEAD retained; append-only failure audit records exact Repository ID, commit SHA, original `repo_verify` idempotency key and bounded error category in `after_data` | Failure locator survives process restart; verify the audit row is tenant/project scoped and append-only; no log-only claim |
| REPO-05a | Failure audit append itself fails (e.g. database unavailable) | System does not claim durable failure capture; error is separately logged and the limitation is observable | Inject audit-write failure; no false-positive retry marker; define safe recovery for current selected/confirmed anchor |
| REPO-05b | New observed HEAD is not selected/confirmed | No snapshot analysis may start against the unadopted observed SHA | Verify must not auto-submit unadopted HEAD; assert `waiting_for_human` and no intake row |

| REPO-06 | Retry same Repository + failed commit | Retry resolves the durable failure record and re-submits with the exact original `repo_verify:{repo}:{commit}` key | Same logical intake is accepted/replayed; no duplicate intake/task/report |
| REPO-06a | Matching `repo_confirm` intake already accepted for the same Repository + commit | Failure is treated as satisfied; no second intake is created | Cross-key-family deduplication test; preserve key-family semantics |
| REPO-07 | New observed HEAD appears while an old commit failure is unresolved | Old failure remains anchored to old SHA; new observed commit is a separate unadopted state | No SHA substitution; adoption remains human-controlled |
| REPO-08 | Retry old commit after newer HEAD exists | Retry uses the old SHA only if it is still the selected/confirmed anchor; otherwise returns human-adoption-required | Explicit commit provenance and no silent adoption |
| REPO-08a | An open analysis report exists for the Repository | Retry is blocked with the existing report-open conflict semantics | Retry cannot bypass the open-report guard |
| REPO-09 | Two Repositories in one Project | Independent status and analysis per Repository | One successful repo cannot complete the other |
| REPO-10 | Analysis attempted before verification/commit anchor | Rejected | No source/evidence/object rows created |
| REPO-11 | Concurrent analyze requests for same key | One logical operation; deterministic conflict/reuse response | Idempotency and open-report guard |
| REPO-12 | Cross-Tenant principal retries another Tenant's intake | Denied | No data or status leakage |

## 5. ProjC governance and freshness

| ID | Scenario | Expected result | Evidence / test assertion |
|---|---|---|---|
| PCJ-01 | Analysis creates candidates | Candidates remain draft | No publication on analysis completion |
| PCJ-02 | Proposal is pending | Read model says awaiting human decision | Not counted as published cognition |
| PCJ-03 | Proposal rejected | Rejection retained; no publication | Audit history stable |
| PCJ-04 | Human approval/publication succeeds | Published version links to proposal, revision and evidence | Trusted-human gate enforced |
| PCJ-05 | Agent attempts to approve own proposal | Denied | Hard-gate negative test |
| PCJ-06 | Repository HEAD advances after publication | Prior publication remains historical; status becomes stale/refresh-needed | No silent overwrite |
| PCJ-07 | Repository A published, Repository B not analyzed | Project shows A current and B pending | No project-wide false green |
| PCJ-08 | Evidence references missing/mismatched commit | Publication denied or item requires manual review | Provenance validation |
| PCJ-09 | Duplicate proposal/publication request | No duplicate formal publication | Existing CAS/unique semantics |

## 6. KB source and publication lifecycle

| ID | Scenario | Expected result | Evidence / test assertion |
|---|---|---|---|
| KB-01 | No source exists | No Document or Memory is created | Empty is valid |
| KB-02 | Real source ingested | Draft Document/Revision retains source provenance | No automatic publication |
| KB-03 | Document revision confirmed by authorized human | Published revision and outbox/index event are created according to current contract | Human confirmation and transaction checks |
| KB-04 | AI attempts Document confirmation | Denied | Human-only policy |
| KB-05 | Document published | No Memory automatically appears | Separate lifecycle invariant |
| KB-06 | Memory candidate prepared | Remains proposal/draft pending review | No AI self-approval |
| KB-07 | Memory human review succeeds | Revision status and provenance reflect review | CAS/concurrency check |
| KB-08 | Requirement is referenced as a source | Requirement remains authoritative; no duplicate KB body unless explicitly curated | Cross-domain authority test |
| KB-09 | Tenant/project cannot access another project's KB records | Denied | Tenant and project isolation |
| KB-10 | Index is deleted/rebuilt | Authoritative Document/Revision remains unchanged | Derived index rebuild test |

## 7. Legacy coexistence and context assembly

| ID | Scenario | Expected result | Evidence / test assertion |
|---|---|---|---|
| LEG-01 | Existing Legacy rows are present | Read paths continue during approved compatibility window | No destructive migration |
| LEG-02 | New ProjC candidate is created | No Legacy shadow write | Single authority path |
| LEG-03 | Legacy and ProjC express same fact | Context assembler deduplicates or preserves explicit provenance/authority distinctions | No duplicate context injection |
| LEG-04 | Legacy route is disabled/deprecated (only after separate approval) | UI/API compatibility and user-visible errors are deliberate | No silent break |
| LEG-05 | Runtime has zero Legacy rows | Does not imply every other environment is empty | Per-environment inventory |
| LEG-06 | Legacy write path receives new request during transition | Behavior follows explicit Owner-approved route policy | No implicit policy inferred from this matrix |

## 8. Initialization read model and S01 UI

| ID | Scenario | Expected result | Evidence / test assertion |
|---|---|---|---|
| UI-01 | Newly created Project with PC skeleton only | Optional PC identity-baseline indicator visible; explicitly says no published PC content implied; current three required InitItems and `not_determinable` completion remain unchanged | No universal initialized badge |
| UI-11 | S01 status semantics are derived | All seven states, including `waiting_for_human`, are preserved | Human action is not flattened into in-progress/blocked |
| UI-12 | Add PC/ProjC/KB observability | Existing eight InitItem keys and three required keys remain stable; new items are optional and additive | `project_cognition` remains Discovery; `code_analysis` remains repo_import |
| UI-13 | Empty Repository binding list | `repository_access=not_started`; ProjC is not declared not-applicable without authoritative no-repository scope | Empty table is not interpreted as Owner intent |
| UI-14 | Observed HEAD differs from selected commit | Adoption is `waiting_for_human`; existing published cognition remains anchored to accepted commit | No silent adoption or analysis of unconfirmed HEAD |
| UI-02 | No Repository selected yet | Repository scope shown as undetermined/not_started, not as error | Reason and next action visible |
| UI-03 | Explicit no-repository decision | ProjC technical item is not_applicable | No fabricated work |
| UI-04 | Repository intake failure | Risk block shows a retry action only when a durable unmatched failure record exists; action resolves exact failed SHA | Action permission checked; no action for unrecorded or non-retryable failure |
| UI-04a | Add PC/ProjC/KB observability | New `cognition_knowledge_summary` block is additive and independently degradable; all six existing blocks remain unchanged | API compatibility test; new block failure does not degrade existing blocks |
| UI-04b | New Command Center block unavailable or absent during rollout | Existing Command Center renders normally without the optional block | Frontend fallback/type compatibility test |
| UI-04c | PC skeleton-only Project | Summary distinguishes Profile/Vision identity skeletons from revisions and published versions | No “PC published/complete” false positive |
| UI-04d | KB Document published but no Memory exists | Summary reports Document and Memory lifecycle separately | No automatic Memory inference |
| UI-05 | Pending Proposal | Appears under human attention, not completed | Deep link to authoritative proposal |
| UI-06 | Several repositories have mixed states | Per-repository states shown independently | Aggregate cannot hide pending/failed repo |
| UI-07 | Settled Project | Initialization details can collapse while unresolved risks remain visible | Existing Command Center hierarchy |
| UI-08 | Read-model query is repeated | No mutation, enqueue, verify, analyze or publication side effect | Read-only integration test |
| UI-09 | Unknown source data | Shows undetermined/manual review | Never infer completion |
| UI-10 | Project is archived/closed | Read model respects archive policy; no new work is silently started | Lifecycle gate |

## 9. Existing Project reconciliation

| ID | Scenario | Expected result | Evidence / test assertion |
|---|---|---|---|
| REC-01 | All required PC skeletons exist | No-op | Stable identity IDs |
| REC-02 | One/both PC skeletons missing | Dry-run identifies exact Project and missing key | No write in dry-run |
| REC-03 | Authorized ensure for one Project | Only that Project's missing skeletons created | Tenant/project authorization |
| REC-04 | Same ensure retried | No duplicate objects | Idempotent helper |
| REC-05 | Repository unverified | No ProjC generation | No guessed commit |
| REC-06 | Repository analyzed at old commit | Classified stale; refresh uses new verified commit only | Historical revision retained |
| REC-07 | No KB source | No placeholder | Empty valid |
| REC-08 | Legacy rows exist | Preserve and report; no automatic copy/delete | Explicit migration gate |
| REC-09 | Inventory spans multiple tenants | No cross-tenant joins or leaked fields | Isolation tests |

## 10. Required test suites and release evidence

Before an implementation Task can be accepted, map each test ID to:
- application/service unit or integration test;
- API authorization test;
- database migration/schema test if schema changes are proposed;
- frontend component/E2E test where UI behavior changes;
- exact CI run and commit SHA.

At minimum, implementation validation must include:
- Project create transaction + PC singleton integration tests;
- Repository verify/intake failure injection, append-only audit persistence, audit-write failure, exact-commit retry/restart, cross-key-family deduplication and selected-commit gate tests;
- multi-Repository freshness and per-Repository read-model tests;
- ProjC proposal/approval/publication and agent self-approval denial;
- KB Document/Memory human-gate and no-auto-memory tests;
- Legacy no-dual-write/context-dedup tests;
- cross-tenant and cross-project negative tests;
- S01 Command Center E2E for pending work, current execution and risk display, plus optional new-block degradation and backward compatibility.

No test result is asserted by this design document. All cases remain acceptance requirements until executed on an authorized implementation branch.
