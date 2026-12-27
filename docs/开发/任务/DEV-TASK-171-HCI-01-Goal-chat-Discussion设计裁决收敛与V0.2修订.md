# DEV-TASK-171 — HCI-01 Goal-chat / Discussion 领域模型设计裁决收敛与 V0.2 修订

- Task ID: `DEV-TASK-171`
- Goal: HCI-01 Goal-chat / Discussion domain model and interaction coordination design closure
- Type: `ANALYSIS + DESIGN + REVIEW + DOCUMENTATION`
- Status: **Completed — Design Accepted With Conditions (2026-12-27)**
- Authorization: **Authorized** — bounded design reconciliation and documentation revision only
- Last Updated: `2026-12-27`
- Owner: Idevance Owner; coordinator: ChatGPT; execution: designated design team
- Execution Links: [GitHub Issue #61](https://github.com/Idevance/dev-ai-om/issues/61); no implementation branch/PR
- Result Directory: `result/DEV-TASK-171/`
- Related Requirements / Work Items / Milestones / WorkPackages: HCI-01; related original design and Owner Decision Record Supplement
- Source baseline: `Idevance/dev-ai-om/main@ff23d3a487382a44e794520f223fb2ef1d45101c` (2026-12-27); design V0.1 blob `940db5e00603741988ac1a478728a66342f6c3c6`; Owner Decision Record Supplement blob `cc798c1fd8e61c13995a6e8895ca3171a90da07f`

## 1. Objective

Produce a reconciled HCI-01 Goal-chat / Discussion domain-model design revision (V0.2) that faithfully incorporates the Owner decisions recorded on 2026-12-27, resolves the identifier collision between the conversation's informal ODC labels and the original §14 ODC-01…12, preserves unresolved questions for explicit Owner review, and is ready for independent design review.

The original V0.1 remains immutable as the historical review target.

## 2. Scope

1. Re-read and pin the exact source versions before execution:
   - HCI-01 V0.1 design candidate.
   - `result/HCI-01/HCI-01-OWNER-DECISION-RECORD-SUPPLEMENT-2026-12-27-V0.1.md`.
   - Relevant HCI-01 baseline/UI/coordination documents and original §14 ODC definitions where needed to establish precedence and consistency.
2. Build a traceability matrix mapping every Owner decision in the supplement to:
   - the exact design sections and contracts affected;
   - the original §14 ODC items, if any, that it answers;
   - unresolved or conflicting source statements;
   - the disposition (incorporate, preserve as open, or raise to Owner).
3. Reconcile the original ODC-01…12 identifiers without reusing, overwriting, or silently renumbering them. Original ODCs not explicitly answered remain open.
4. Produce a new V0.2 design candidate, preserving V0.1 unchanged. Apply only decisions actually made by the Owner. Clearly separate:
   - confirmed Owner decisions;
   - design-team recommendations;
   - assumptions requiring Owner confirmation;
   - unresolved questions.
5. Incorporate the accepted domain and lifecycle rules, including:
   - first-class Discussion direction and message ownership by Discussion;
   - no historical data migration; new model only; old Root Subject model removed from the target model, without compatibility or dual-model path;
   - preserve Subject derivation as provenance only, not Discussion identity/message ownership;
   - separate independent Discussion histories for exploration directions;
   - fixed three-area Context Panel and Subject details via drawer/subpanel;
   - Subject `abolished` vs. Discussion `archived` distinct lifecycle states;
   - in-flight `queued`/`running` Execution blocks abolishment; no automatic cancellation;
   - abolishment irreversible, user-only, and requires explicit second confirmation;
   - only user selects final Subject; AI may compare/recommend but cannot self-select or automatically abolish alternatives.
6. Review all affected domain relationship diagrams, lifecycle/state machines, sequence diagrams, visibility/history inheritance rules, UI interaction flows, API/data-contract descriptions, invariants and acceptance scenarios for internal consistency. Do not invent API/schema details as Owner decisions.
7. Produce an independent design-review request/brief with exact V0.2 commit/blob references and review questions. Independent review must be performed by a reviewer who did not author the candidate.
8. Archive the V0.2 candidate, traceability matrix, and review brief/report in `result/DEV-TASK-171/` with a README artifact index and exact provenance.

## 3. Non-goals

- No edits to `Idevance/ai-pm`, `Idevance/ai-pm-frontend`, `Idevance/frontend`, or any other implementation repository.
- No source code, database schema/migrations, API implementation, event protocol, prompt, provider, worker, runtime, configuration, or deployment changes.
- No implementation Task creation or implementation dispatch.
- No PR merge, release, deployment, production/shared database mutation, or destructive operation.
- Do not revise or overwrite HCI-01 V0.1 or the Owner Decision Record Supplement.
- Do not treat design-team recommendations as Owner decisions.
- Do not close original ODC items unless traceability demonstrates the exact question was answered by an explicit Owner decision.
- Do not assume all derived Subjects must follow a specific mechanical convergence/selection workflow; the Owner stated that exploration may take different directions and ultimately there is one conclusion, but the exact mandatory convergence mechanism was not separately confirmed.
- Do not infer answers to original ODC-10/11/12 (Name ownership, Vue production strategy, Goal-level `member_team`) from the conversational decision labels D-10/11/12.
- Do not silently resolve original ODC-05 (Goal-level Discussion history inheritance) based on the separate derived-Subject exploration discussion.

## 4. Inputs and constraints

- Primary Owner decision source: [Owner Decision Record Supplement V0.1](../../result/HCI-01/HCI-01-OWNER-DECISION-RECORD-SUPPLEMENT-2026-12-27-V0.1.md).
- Historical design target: [HCI-01 V0.1](../../设计/HCI-01-Goal-chat-Discussion-领域模型与交互协调设计-V0.1.md).
- The V0.1 §14 ODC-01…12 labels already have established meanings. Preserve those meanings.
- Design authority and implementation authority are separate.
- Owner responses recorded in the supplement are authoritative; assistant interpretations explicitly marked qualified/provisional must remain qualified.
- If the exact mapping of an Owner decision to an existing ODC cannot be established, record it as a new descriptive decision mapping and leave the original ODC open pending Owner clarification.

## 5. Deliverables

1. HCI-01 Goal-chat / Discussion design candidate V0.2 as a new file; V0.1 unchanged.
2. Owner-decision-to-design traceability matrix, including original ODC disposition and unresolved items.
3. Updated domain diagrams, lifecycle/state machines, sequence diagrams and acceptance scenarios as needed for consistency.
4. Independent design-review brief/request, pinned to exact V0.2 blob/commit.
5. Independent review report and remediation disposition; if review finds BLOCKER/MAJOR, remediate in a new immutable candidate and obtain targeted re-review.
6. `result/DEV-TASK-171/README.md` artifact index with provenance and verification state.
7. Updated Task record, Task register and status board with accurate status/authorization separation.

## 6. Verification baseline

- Source baseline: `Idevance/dev-ai-om/main@ff23d3a487382a44e794520f223fb2ef1d45101c`; V0.1 blob `940db5e00603741988ac1a478728a66342f6c3c6`; supplement blob `cc798c1fd8e61c13995a6e8895ca3171a90da07f`.
- Baseline behavior/contract: V0.1 §14 contains twelve original ODCs; supplement records D-01…D-12 but explicitly warns these are not a replacement numbering system. V0.1 remains historical and immutable.
- Verification matrix:
  - Decision traceability and no silent renumbering: Applicable.
  - Domain ownership/message-history consistency: Applicable.
  - Lifecycle and state-transition consistency: Applicable.
  - UI information architecture consistency: Applicable.
  - Original unresolved ODC preservation: Applicable.
  - Source/API/schema implementation tests: N/A — design/documentation-only task; no implementation changes.
  - Build/CI: N/A — no code/build artifacts.
- Exit criteria: every incorporated rule has an explicit Owner-decision source; every original ODC has a reasoned disposition; no recommendation is presented as approved; all unresolved questions are explicit; diagrams/text/scenarios agree; V0.1 is unchanged; independent review has no unresolved BLOCKER/MAJOR.
- Provenance: source files fetched from GitHub main and exact blobs pinned above on 2026-12-27. Executor must re-fetch and confirm branch/commit before starting.

## 7. Acceptance criteria

- [ ] V0.2 is a new immutable candidate; V0.1 remains byte-for-byte unchanged.
- [ ] A complete traceability matrix maps D-01…D-12 to affected design sections and the original ODC-01…12 disposition.
- [ ] No original ODC identifier is overwritten, repurposed, or silently renumbered.
- [ ] All accepted Owner rules are reflected consistently in prose, diagrams, state machines, sequence flows and acceptance scenarios.
- [ ] Unresolved and qualified decisions remain explicitly unresolved/qualified; no inferred product decision is introduced.
- [ ] No implementation repository, code, schema, API, protocol, prompt, worker, configuration or deployment is changed.
- [ ] Independent review is performed by a non-author against the exact candidate; no unresolved BLOCKER/MAJOR remains.
- [ ] Result archive and governance indexes contain exact links, commit/blob provenance and verification state.
- [ ] Owner receives a concise decision/exception report for any remaining ambiguity; Task is not marked Completed until required Owner design acceptance is recorded.

## 8. Dependencies and risks

- Dependencies: Owner Decision Record Supplement V0.1; HCI-01 V0.1; relevant HCI-01 baseline and UI interaction documents.
- Risks / blockers:
  - Original §14 ODC labels collide with conversational labels; careless mapping could falsify governance history.
  - Derived-Subject final-conclusion semantics are not fully specified as a mandatory state machine.
  - Original ODC-05 and original ODC-10…12 remain independently unresolved unless exact evidence proves otherwise.
  - Other HCI-01 documents may contain contradictory accepted statements; report and request Owner decision rather than silently editing unrelated baselines.

## 9. Authorization boundary

- Authorized actions: read relevant HCI-01 governance/design documents; create a new V0.2 design candidate and related design-only traceability/review documents in `Idevance/dev-ai-om`; write Task-171 result archive; update Task-171 record, Task register and status board; request/perform independent design review within the same documentation-only scope.
- Prohibited actions: any implementation-repository modification; code/schema/migration/API/protocol/prompt/worker/provider/configuration changes; implementation task creation or dispatch; PR merge; release/deployment; production/shared database mutation; secrets access; changes to V0.1 or the Owner Decision Record Supplement.
- Authorization source: Owner “go” on 2026-12-27, following the proposed next step to have the design team revise HCI-01 from the recorded Owner decisions. Scope is design/documentation/review only.
- Stop conditions: conflicting authoritative Owner decisions; a new product decision required; need to change API/schema/security/authorization semantics beyond documented design; inability to preserve original ODC identities; request for implementation work; or source baseline drift. Stop and return the precise question/evidence to Owner.

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-27 | Coordinator | Registered bounded design revision task after Owner authorization | Owner “go”; Issue #61 |
| 2026-12-27 | Design team | Delivered immutable V0.2, traceability matrix, and review package; independent review completed PASS | Candidate commit `b194de163562ae139f2c080affe9c9a2b95fa2ec`, blob `89d982c169cf58de893a82864d95787ec4dd2252`; independent review report commit `78b2eee00fcf2b3d7bf398445c9e417ce51f5662` |
| 2026-12-27 | Owner | **ACCEPT WITH CONDITIONS** — accepted V0.2 as current design baseline; retained OQ-01…OQ-06 and original ODC-05/10/11/12 as OPEN; required MINOR-2 remediation in next design revision | [Owner Design Acceptance](../../../result/DEV-TASK-171/OWNER-DESIGN-ACCEPTANCE.md), commit `16a810e6c34bc255ee07e16f24f60158759b4842` |

## 11. Status log

- 2026-12-27: Created as **Ready / Authorized**. Owner “go” authorizes only bounded HCI-01 design reconciliation, V0.2 documentation revision and independent review; implementation remains unauthorized.

## 12. Completion / closure

**Completion recorded 2026-12-27:** V0.2 candidate, traceability matrix, independent review (PASS), and Owner design acceptance (ACCEPT WITH CONDITIONS) are evidenced in [result/DEV-TASK-171](../../../result/DEV-TASK-171/README.md). OQ-01…OQ-06 and original ODC-05/10/11/12 remain OPEN; MINOR-2 is a mandatory next-version remediation. Task completion does not mean all open questions are resolved and does not authorize implementation. Any implementation work requires a separate Task and explicit Owner authorization.
