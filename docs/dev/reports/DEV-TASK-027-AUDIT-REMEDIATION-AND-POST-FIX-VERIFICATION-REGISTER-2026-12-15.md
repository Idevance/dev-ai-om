# DEV-TASK-027 — Audit, Remediation, and Post-Fix Verification Register

- Task: `DEV-TASK-027`
- Register purpose: prevent audit, independent review, Owner disposition, remediation, and post-fix verification work from being forgotten or conflated.
- Last updated: 2026-12-15
- Canonical implementation authority: unchanged; this register does not authorize implementation.
- Current Task status: `In Progress`
- Current authorization: pinned read-only source audit; documentation writes in `Idevance/dev-ai-om` only.

## 1. Operating rules

1. Work is issued as **one separately numbered prompt/work order at a time**. Parallel work is allowed only for explicitly separated work orders with non-overlapping source ownership and output files.
2. Every work order has a unique ID, scope, fixed source pins, owner/agent, output path, dependencies, acceptance criteria, and status.
3. A work order is marked `[x]` only after its deliverable is fetched back from GitHub and its commit/blob SHA and required evidence are verified. A verbal completion report alone is insufficient.
4. After each verified completion, update this register and the DEV-TASK-027 task progress record. Never silently overwrite another worker's report or progress.
5. Audit authoring, independent adversarial review, Owner disposition, implementation/fix, post-fix independent audit, runtime verification, and final acceptance are separate lifecycle gates.
6. Every confirmed finding must be tracked through: finding → severity calibration → Owner disposition → remediation authorization → implementation PR/commit → post-fix audit → regression/runtime evidence (if separately authorized) → closure.
7. A finding is not closed merely because a fix was proposed, committed, merged, or covered by a test. Closure requires the defined post-fix evidence and the required human acceptance.
8. Keep `NOT VERIFIED`, `PARTIAL`, `BLOCKED`, and `NOT APPLICABLE` distinct. Do not check a parent workstream while child items remain open.
9. The current DEV-TASK-027 authorization remains read-only. No implementation fix, implementation PR, schema/API/protocol change, tests, builds, CI, service, database, HTTP, or runtime execution is authorized by this register.
10. If future fixes are approved, they must receive a separate explicit authorization and a separately tracked implementation work order. Post-fix audits must use the exact resulting implementation commit(s), not the old audit pin.

## 2. Status vocabulary

- `[ ] NOT STARTED`
- `[~] IN PROGRESS`
- `[x] VERIFIED COMPLETE` — artifact and evidence independently checked.
- `[!] BLOCKED` — dependency or Owner decision required.
- `[?] NOT VERIFIED` — evidence insufficient or scope not completed.
- `[-] DEFERRED / NOT AUTHORIZED`

## 3. Source baseline ledger

| Repository | Audit pin | Notes |
|---|---|---|
| `Idevance/ai-pm` | `44bd2be64838032f409708d817d80c7959c0ded3` | Fixed pin for the 2026-12-15 audit tranches |
| `Idevance/ai-pm-frontend` | `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c` | Frozen paired frontend pin for Slice 3–6 |
| `Idevance/sem` | `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` | Fixed §50 audit pin; later remote tip must not silently replace it |
| `Idevance/artifact-service` | `c83aa1c99b35cfb5490125ad7a2e18524fee8b1c` | Fixed §50 audit pin |
| `Idevance/dev-ai-om` | `main` | Documentation and governance register only |

For every new audit or post-fix review, record the exact commit and verify it before reading source. If the required pin changes, create a new baseline entry and explain why; never mutate an existing pin retrospectively.

## 4. Work order ledger — existing audit and review

This ledger records the known state from the current DEV-TASK-027 history. Before treating any row as complete, retain its canonical report path and verified commit/blob evidence in the task record.

| Work order | Scope | Current state | Next gate / notes |
|---|---|---|---|
| HIST-41 | §41 API / Execution Contract | [x] Existing author audit and independent review recorded | Keep findings in unified matrix |
| HIST-42 | §42 | [?] Current canonical status not reconciled in this register | Verify task record and canonical report before disposition |
| HIST-43 | §43 Outbox / Wire | [x] Independent review recorded | Include corrections in final matrix |
| HIST-44 | §44 TaskPlan baseline | [x] Independent review recorded | Include test-coverage wording correction |
| HIST-45 | §45 TaskPlan / Work Item projection | [x] Existing review recorded | Preserve P2 projection-parity calibration |
| HIST-46 | §46 DocProc lifecycle | [x] Independent review recorded | Runtime timing remains NOT VERIFIED |
| HIST-47 | §47 Task assignment / executor authorization | [x] Existing audit/review recorded | Owner qualification-contract decision remains relevant |
| HIST-48 | §48 ACP-06 checkpoint cross-scope | [x] Existing audit recorded | Runtime reproduction NOT VERIFIED |
| HIST-49 | §49 Delivery Run terminal path | [x] Independent review recorded | SEM protocol/Runtime boundaries remain open |
| HIST-50 | Artifact delegation lifecycle | [x] Independent review + Owner severity disposition recorded | P2/P3 accepted; no fix authorization |
| HIST-51 | KB / PC / ProjC Schema-to-Rust | [x] Independent review + Owner disposition + errata recorded | SR-01/SR-02 P3; IR-C joint design; no fix authorization |
| REST-1..6 | REST / MCP / SDK / frontend contract slices | [x] Six bounded slices recorded | Overall REST/SDK acceptance remains open |
| SCHEMA-KB-PC-PROJC | KB / PC / ProjC deep schema reconciliation | [x] Deep audit and §51 review recorded | Other schema domains remain outstanding |
| FRONTEND-7 | Requirement call-site + Issue/Risk/Blocker coverage + unified matrix | [ ] NOT STARTED | Next frontend work order; separate prompt required |

### Historical independent review backlog

| Work order | Section range | State | Required evidence |
|---|---|---|---|
| REV-HIST-A | §15–§21 | [ ] NOT STARTED | Independent source re-fetch, counter-evidence, severity calibration, report corrections |
| REV-HIST-B | §22–§27 | [ ] NOT STARTED | Same |
| REV-HIST-C | §28–§33 | [ ] NOT STARTED | Same |
| REV-HIST-D | §34–§40 | [ ] NOT STARTED | Same |

These ranges are a proposed batching plan, not proof that every section in the range is still unreviewed. At the start of each work order, reconcile the canonical §1–§51 request/result index and skip only sections whose independent result is already present and verified. Do not duplicate or overwrite existing completed reviews.

## 5. Work order ledger — remaining audit coverage

The following are independent audit workstreams. They may be executed concurrently only when their source scopes and report paths do not conflict.

| Work order | Scope | State | Dependencies / output |
|---|---|---|---|
| AUD-FE-7A | Requirement legacy API global call-site trace | [ ] NOT STARTED | Frontend pin above; report subsection in Slice 7 |
| AUD-FE-7B | Issue / Risk / Blocker backend-to-frontend capability map | [ ] NOT STARTED | AI-PM + frontend pins above; report subsection in Slice 7 |
| AUD-FE-7C | Slice 1–7 consolidated frontend/backend gap matrix | [ ] NOT STARTED | Depends on 7A and 7B verified results |
| AUD-SCHEMA-ALL | Remaining domain-wide DDL / migration / Rust reconciliation | [ ] NOT STARTED | First inventory uncovered domains and migration range; exclude completed KB/PC/ProjC scope |
| AUD-OUTBOX-REPLAY | Outbox replay, version compatibility, retry/dead-letter/recovery and producer-consumer reconciliation | [ ] NOT STARTED | Reconcile §43 before opening new findings |
| AUD-CROSS-SERVICE | Cross-service lifecycle / consistency / recovery audit beyond completed §49–§50 | [ ] NOT STARTED | Explicitly avoid duplicating completed evidence |
| AUD-EXTRACTION | Final extraction/no-extraction evidence package | [ ] NOT STARTED | Depends on domain inventory, sharing analysis, schema and contract coverage |
| AUD-DOGFOODING | Development workflow dogfooding closeout | [ ] NOT STARTED | Record actual workflow evidence and friction; no simulated runtime claims |
| AUD-OPEN6-WP | OPEN-6 and WorkPackage acceptance semantics reconciliation | [ ] NOT STARTED | Owner decision dependencies must be explicit |

Before splitting `AUD-SCHEMA-ALL` into parallel domain work orders, create a source-domain inventory with exact migration ownership and ensure each table/migration has exactly one primary auditor. Cross-cutting reviewers may challenge findings but must not create competing primary reports.

## 6. Mandatory finding lifecycle — audit to fix to post-fix audit

Every finding that survives independent review must have a stable ID and a row in the remediation ledger below.

| Finding ID | Source report | Independent review | Owner disposition | Fix authorization | Implementation PR/commit | Post-fix audit | Regression/runtime evidence | Closure |
|---|---|---|---|---|---|---|---|---|
| DELG-01 | §50 | Complete | P2 accepted | [-] Not authorized | — | [ ] | [ ] | Open |
| DELG-02 | §50 | Complete | P2 accepted | [-] Not authorized | — | [ ] | [ ] | Open |
| DELG-03 | §50 | Complete | P3 accepted | [-] Not authorized | — | [ ] | [ ] | Open |
| DELG-04 | §50 | Complete | P3 accepted | [-] Not authorized | — | [ ] | [ ] | Open |
| DELG-05 | §50 | Complete | P3 accepted | [-] Not authorized | — | [ ] | [ ] | Open |
| SR-01 | §51 | Complete; narrowed to P3 | P3 accepted; joint design constraint | [-] Not authorized | — | [ ] | [ ] | Open |
| SR-02 | §51 | Complete; narrowed to P3 | P3 accepted; joint design constraint | [-] Not authorized | — | [ ] | [ ] | Open |
| SR-03..SR-06 | §51 | Complete | Calibration/errata recorded; implementation not authorized | [-] Not authorized | — | [ ] | [ ] | Track per finding if Owner later requests fixes |
| Other confirmed findings | Various | Varies | Pending per finding | [-] Not authorized unless separately approved | — | [ ] | [ ] | Must be enumerated from reports |

### Required stages for each future fix

- [ ] F1 — Finding has a stable ID, reproducible source evidence, severity and impact statement.
- [ ] F2 — Independent review confirms, narrows or rejects it; author report is corrected by bounded errata.
- [ ] F3 — Owner records disposition: accept / defer / reject / needs design.
- [ ] F4 — A separate implementation scope is prepared, including affected repositories, compatibility, migration, rollback and tests.
- [ ] F5 — Explicit implementation authorization is recorded. No inferred authorization.
- [ ] F6 — Implementation PR/commit is linked to the finding ID.
- [ ] F7 — Post-fix independent audit uses exact implementation commit(s), verifies the original failure path and checks adjacent invariants.
- [ ] F8 — Regression tests/CI/runtime evidence are recorded only when separately authorized and actually executed.
- [ ] F9 — Owner accepts closure; the finding and parent audit acceptance rows are updated.
- [ ] F10 — If the fix changes contracts, schema, lifecycle or authority, open a new follow-on audit work order and update the unified matrix.

A fix is not complete at F5 or F6. Post-fix review and acceptance are mandatory.

## 7. Prompt issuance and completion log

Issue prompts separately. Do not send the entire backlog as one undifferentiated prompt.

| Prompt ID | Work order | Issued to / date | Prompt artifact or message reference | Completion artifact | Verified commit/blob | State |
|---|---|---|---|---|---|---|
| P-001 | TBD | — | — | — | — | [ ] NOT STARTED |

When a prompt is completed:
1. Verify the report exists in `dev-ai-om`.
2. Fetch it back and check evidence, scope, pin, line references and blob SHA.
3. Check the corresponding work order.
4. Add the completion commit/blob and any follow-up findings here.
5. Update the parent DEV-TASK-027 progress record.
6. Only then issue the next separate prompt.

## 8. Current authorization and closeout boundary

DEV-TASK-027 remains `In Progress / Authorized` for pinned read-only source audit and documentation writes in `dev-ai-om` only.

This register does not authorize:
- implementation changes in AI-PM, frontend, SEM or Artifact Service;
- schema, migration, API, SDK, event or protocol changes;
- tests, builds, CI, service/database startup, HTTP calls or runtime reproductions;
- activation of another DEV-TASK or a WorkPackage;
- changing DEV-TASK-027 to Completed.

The final DEV-TASK-027 closeout must reconcile every work order and finding in this register, identify explicitly deferred/not-authorized items, and obtain the required Owner acceptance. Do not mark the Task complete while any mandatory acceptance criterion remains open.
