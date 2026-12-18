# DEV-TASK-065 — SEM Runner Dispatch First-Mile (D-1) Design and Independent Review

- Task ID: `DEV-TASK-065`
- Goal: `DEV-GOAL-001`
- Type: `DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION`
- Status: **In Review**
- Authorization: **Authorized** — Owner `go` on 2026-12-15; read-only source analysis and D-1 design/review documentation only. No implementation, schema change or protocol freeze
- Last Updated: `2026-12-15`
- Owner: Idevance Owner
- Execution Links:
  - Design report: `result/DEV-TASK-065/d1-design-and-adversarial-review-2026-12-15.md` (coordinator-authored; independent review pending)
  - Result index: `result/DEV-TASK-065/README.md`
- Result Directory: `result/DEV-TASK-065/` — coordinator-managed; executor must not write here
- Related Protocols:
  - `IVP-SEM-PLATFORM-001` — Platform ↔ SEM execution acceptance
  - `IVP-SEM-RUNNER-IDENTITY-001` — Runner identity and session prerequisite
  - `IVP-SEM-RUNNER-DATA-001` v`1.0.0-draft.3` — HTTP long-poll data channel
- Target repositories:
  - `Idevance/sem` — provider and delivery authority
  - `Idevance/ai-pm` — platform execution acceptance / outbox producer
  - `Idevance/dev-ai-om` — task and central protocol records

## 1. Objective

Produce an evidence-backed, independently challenged design for closing SEM dispatch Gap D-1: converting a platform-accepted execution into a durable, eligible, Runner-addressable `execution_delivery` row that the existing SEM HTTP long-poll claim path can deliver.

The design must identify the exact ownership and transaction boundaries for Computer selection, delivery creation, binding/epoch assignment, idempotency, concurrency and recovery. It must be implementable without bypassing the existing claim, receipt, observation, release and binding-fence mechanisms.

This Task produces a design and review package only. It does not authorize implementation.

## 2. Scope

1. Re-verify current default-branch source and migration evidence in SEM and AI-PM; retain the 2026-12-15 survey baselines as historical evidence and record any newer HEAD separately.
2. Trace the full path from platform execution acceptance (`POST /internal/sem/v1/executions`) through durable acceptance/outbox/retry into SEM persistence, Computer selection, delivery creation and existing `claim_once` long-poll processing.
3. Identify the exact production tables, constraints, indexes, transactions, lock order, application services, repositories and API boundaries involved. Verify the reported absence of production `INSERT INTO execution_delivery` rather than relying only on the prior survey.
4. Compare bounded design options for the dispatch first mile, including where selection is performed (SEM vs platform), when a delivery row is created, and whether creation is synchronous with acceptance or driven by a durable internal worker.
5. Define the normative lifecycle and atomicity boundary:
   - accepted execution → queued delivery;
   - deterministic eligible Computer selection and no-capacity behavior;
   - `binding_epoch` allocation and its relationship to first-bind-wins claim;
   - C3 one-nonterminal-delivery-per-Computer invariant;
   - release-before-claim and release-after-claim races;
   - retries, duplicate platform submissions and worker restart recovery.
6. Define idempotency anchors and conflict behavior across platform acceptance, SEM execution identity and delivery creation. Show how a crash at every transaction boundary recovers without lost or duplicate effective delivery.
7. Define Computer eligibility inputs using existing SEM-owned facts only: active Computer/Runner/key/session state, heartbeat freshness, resource freshness, supervisor/admission state, draining, unresolved uncertain observation, prompt size and current slot/fence constraints. Do not invent additional eligibility dimensions without identifying an Owner decision.
8. Resolve protocol consistency questions, especially the relationship between:
   - Data Protocol §3 first-bind-wins binding committed on poll claim;
   - §9 wording that says `binding_epoch` is fixed at delivery creation;
   - the survey's statement that epoch generation is part of missing D-1.
   The design must specify whether the epoch belongs to execution binding, delivery creation, or a separate reservation generation, and explain the chosen invariant.
9. Provide exact SQL/transaction pseudocode or equivalent sequence diagrams for the recommended design. Pseudocode must be labeled non-executable until implementation approval.
10. Assess observability, operational recovery and manual remediation for no eligible Computer, stale/retired Computer, duplicate creation, uniqueness conflicts, storage failure and ambiguous outcomes.
11. Conduct an adversarial review of the proposed design against double dispatch, cross-Computer duplicate assignment, stale epoch mutation, release/claim races, starvation, lock inversion, retry storms and authority leakage.
12. Recommend the smallest safe implementation slice and define a separate implementation Task proposal. Do not create or activate that implementation Task in this work.

## 3. Non-goals

- No source-code, test, migration, schema, OpenAPI, JSON Schema, configuration, CI or deployment changes.
- No implementation of D-1, no production dispatch enablement and no Runner client work.
- No change to the approved V1 transport decision: HTTP long-poll Scheme A remains the V1 transport.
- No WSS design or implementation.
- No changes to TLS/HTTPS owner deferral or trusted-ingress policy.
- No automatic `uncertain` reconciliation or operator slot-release policy; this remains outside V1 unless the Owner explicitly changes scope.
- No AI-PM business Task/Run lifecycle redesign and no mirroring of business state into SEM.
- No protocol status promotion to Approved/Active and no wire-freeze.
- No changes to Windows/Linux Runner repositories.

## 4. Mandatory context

Read and follow:

- `Idevance/dev-ai-om/AGENTS.md`
- `docs/cognition/README.md` and `docs/cognition/loading-policy.md`
- `docs/cognition/product-cognition.md` and `docs/cognition/project-cognition.md`
- `docs/cognition/EXECUTION-BOUNDARY-SEM-RUNNER-HARNESS-MCP.md`
- `protocol/README.md`, `protocol/catalog/README.md`, `protocol/PROTOCOL-AUTHORING-STANDARD.md`
- `protocol/IVP-SEM-PLATFORM-001.md`
- `protocol/IVP-SEM-RUNNER-IDENTITY-001.md`
- `protocol/IVP-SEM-RUNNER-DATA-001.md`
- `protocol/SEM-RUNNER-SURVEY-2026-12-15.md`
- `protocol/SEM-RUNNER-STATE-MACHINES.md`
- `protocol/SEM-RUNNER-CONFORMANCE-TESTS.md`
- relevant SEM and AI-PM AGENTS.md, architecture, API, migrations, source and tests.

PC and ProjC indexes are mandatory context-loading inputs but no PC/ProjC object or authority change is in scope. If the executor cannot load any required source, disclose the gap and do not claim complete context.

## 5. Verification baseline

Historical source survey pinned:
| Repository | Branch | Survey baseline |
|---|---|---|
| `Idevance/sem` | `main` | `949bbc8` |
| `Idevance/ai-pm` | `master` | exact current baseline must be verified at dispatch |
| `Idevance/dev-ai-om` | `main` | protocol consolidation `bab2d3b` |

Relevant source evidence already recorded in `SEM-RUNNER-SURVEY-2026-12-15.md`:
- SEM Platform acceptance: `crates/sem-infrastructure/src/execution_api.rs:164-236`.
- SEM long-poll claim: `crates/sem-infrastructure/src/identity/data_api.rs:814-1171`.
- SEM dispatch eligibility: `data_api.rs:969-1009` and `:1031-1061`.
- Delivery state and C3 uniqueness: migration `0006`, survey §1.5.
- D-1 finding: no production `INSERT INTO execution_delivery`; matches only in test files, survey §1.3.
- Platform acceptance / delivery claim / release lifecycle and SEM↔AI-PM vocabulary mapping are described in the central protocol/state-machine records.

At dispatch, verify the current branch HEADs. Pin exact full SHAs, inspect the source at those SHAs, and record whether the historical finding still holds. If the source has changed, do not silently use the old finding as current fact.

## 6. Deliverables

1. **D-1 Design Report** — current-state trace, source evidence, options, recommendation, invariants, transaction boundaries and failure recovery.
2. **Lifecycle and sequence diagrams** — platform acceptance to Computer selection, delivery creation, poll claim, receipt, observation and release.
3. **Persistence/constraint proposal** — exact existing constraints to reuse and any proposed schema/index changes, clearly marked Proposed and justified.
4. **Concurrency and crash matrix** — competing submissions, competing workers, poll-vs-release, eligibility changes, process restart and ambiguous commit outcomes.
5. **Idempotency matrix** — caller, anchor, payload comparison, duplicate response and recovery behavior at each boundary.
6. **Adversarial review report** — findings classified by severity, evidence and disposition.
7. **Protocol delta proposal** — exact sections/wording in the central protocols that need alignment; do not edit protocol docs in this Task.
8. **Implementation Task proposal** — bounded implementation phases, prerequisites, tests, rollback and separate authorization gates; proposal only.
9. **Result index** — coordinator archives reviewed artifacts under `result/DEV-TASK-065/README.md`.

## 7. Acceptance criteria

- [ ] A1 — Current SEM and AI-PM source baselines are pinned to full commit SHAs; every material implementation claim cites file, symbol and line range.
- [ ] A2 — Platform acceptance → SEM execution → delivery → claim → receipt/observation/release is traced end to end, with ownership and persistence authority explicit at each hop.
- [ ] A3 — The absence/presence of production delivery creation is verified from current source, not inferred from documentation or test fixtures.
- [ ] A4 — At least two viable designs are compared, with explicit trade-offs and a single recommended design or a clearly stated Owner decision needed.
- [ ] A5 — Computer selection policy is deterministic, SEM-authoritative, testable and fail-closed; no eligible Computer behavior is specified.
- [ ] A6 — `binding_epoch` semantics are internally consistent with first-bind-wins, delivery identity, C3 and stale-message fencing; the current protocol wording conflict is explicitly resolved.
- [ ] A7 — Transaction boundaries and lock ordering are explicit; duplicate submission/worker races cannot create two effective deliveries for one execution or violate C3.
- [ ] A8 — Release-before-claim, release-during-claim and release-after-claim races preserve existing release fencing and terminal-state semantics.
- [ ] A9 — Retry, idempotency, crash recovery and unknown-commit outcomes are specified at every durable boundary.
- [ ] A10 — No AI-PM business state is mirrored or redefined; SEM remains owner only of infrastructure execution/delivery coordination.
- [ ] A11 — Adversarial review covers the risks in §2.11 and reports residual risks/Owner decisions.
- [ ] A12 — Recommended implementation Task proposal is complete but remains unregistered/unactivated unless the Owner separately directs it.
- [ ] A13 — Scope compliance is confirmed: no code/schema/test/config/Runner/production changes and no protocol status promotion.

## 8. Dependencies and risks

- Dependencies: SEM Platform API protocol; SEM Runner Identity and Data protocols; current SEM and AI-PM source/migration/test baselines.
- Risks:
  - Incorrect epoch allocation can invalidate fencing or permit stale observations to mutate a later binding.
  - Computer selection outside SEM could create a second authority or leak infrastructure eligibility rules into AI-PM.
  - A non-atomic bridge can lose accepted executions or create duplicate delivery rows after retries/restarts.
  - Lock-order changes can regress the existing poll/claim/release concurrency guarantees.
  - The Data Protocol's current epoch wording may be inconsistent and must be reconciled before implementation.

## 9. Authorization boundary

**This Task is Proposed / Not Authorized.** A separate explicit Owner activation is required before dispatching the read-only design/review work.

If activated, allowed actions are limited to read-only inspection of the named repositories and producing the deliverables through the normal submission channel. Coordinator-only archival into `result/DEV-TASK-065/` is separate.

Prohibited under this Task:
- any source/test/schema/migration/OpenAPI/fixture/config/workflow writes in SEM or AI-PM;
- any writes to Runner repositories;
- creating branches, commits, PRs, issues or tags in implementation repositories;
- database mutation, service operation, enrollment, dispatch enablement, deployment, release or publication;
- modifying central protocol documents or promoting their status;
- creating/activating the downstream implementation Task.

Stop and request Owner direction if the design requires a product/business authority change, a protocol semantic change beyond the stated D-1 boundary, production data, secrets, or an unresolved security decision.

## 10. Status log

- 2026-12-15: Created as **Proposed / Not Authorized** to define the bounded D-1 design/review scope.
- 2026-12-15: Owner replied `go`; activated as **In Progress / Authorized** for read-only source verification, design analysis and review documentation only. D-1 implementation, schema/API changes, protocol freeze and Runner work remain unauthorized.
- 2026-12-15: Coordinator source trace and adversarial design report delivered to `result/DEV-TASK-065/`; Task moved to **In Review / Authorized**. Independent third-party review, Owner decisions on D1-OD-01…09, and Owner acceptance remain pending. No implementation authority is implied.
