# DEV-TASK-106 — HCI-01 Goal-chat 讨论成果独立保留设计

- Task ID: `DEV-TASK-106`
- Goal: HCI-01 Goal-chat 1.0 Alpha
- Type: **DESIGN + DOCUMENTATION**
- Status: **Completed · AI-approved with conditions**
- Authorization: **Owner “go”**, 2026-12-21; bounded design and documentation only.
- Last Updated: 2026-12-21
- Owner: AI-PM / Goal-chat Owner；协调角色 Team Lead
- Repository: `Idevance/dev-ai-om`
- Execution Links: design addendum and Alpha baseline update; no code/PR/merge/release/deployment.

## 1. Objective

Define how valuable outcomes formed during Goal-chat discussion can be retained independently of whether the Goal-chat ultimately completes, is cancelled, produces a Goal, or proceeds to Candidate Intake.

## 2. Scope

- Separate discussion outcomes from Goal-chat lifecycle and Goal/CUT decisions.
- Define a minimal Discussion Output concept and its provenance.
- Define the relationship between retained outputs, explicit adoption, cross-Subject reuse and Candidate Intake.
- Update the HCI-01 Alpha design baseline and evidence registers.

## 3. Design decisions

1. **Discussion outcomes are independent of Goal-chat disposition.** A Goal-chat may end without a Goal, CUT or handoff while selected valuable outputs remain retained.
2. **Outputs can be formed incrementally.** LLM may identify and draft a useful output during discussion; the user can refine, keep or confirm it. Do not wait until Goal-chat completion to identify value.
3. **Retain only intentional outputs, not every conversational turn.** The raw Message history remains the source record. A Discussion Output is a concise, reusable synthesis, not a copy of the entire discussion.
4. **Keep the minimum shape.** An output has a title, content/summary and provenance to its source Subject and relevant Message(s). Do not introduce a new general-purpose knowledge-management system or complex lifecycle.
5. **Maturity is not adoption.** A draft or confirmed/kept output records its editorial maturity only. It does not mean the current Subject has adopted it as a decision, nor does it authorize formal Goal, CUT, Task or Domain Object changes.
6. **Cancellation does not erase retained outputs.** Cancelled Goal-chat does not create a final handoff package or trigger Candidate Intake, but previously retained Discussion Outputs remain available. Unretained transient drafts need not be preserved as standalone outputs.
7. **Completion does not force handoff.** Completed Goal-chat may retain outputs while the user selects none, some or all for a later handoff. Selection for handoff is a separate explicit user action.
8. **Reuse preserves provenance.** Other Subjects/Goal-chats may discover and reference retained outputs subject to access rules. Reference is not adoption; explicit adoption remains user-controlled.
9. **Candidate Intake remains unchanged in authority.** Only user-selected and explicitly authorized handoff material is submitted. AI-PM owns receipt and CUT lifecycle; Goal-chat outputs never become CUTs by themselves.

## 4. Acceptance criteria

- [x] Valuable outcomes can be retained before Goal-chat completion.
- [x] Goal-chat Completed/Cancelled and output retention are independent.
- [x] Cancellation preserves previously retained outputs but does not initiate handoff.
- [x] Output retention, reuse and handoff selection are distinct from explicit adoption.
- [x] Message history remains the source record; no duplicate conversation archive or knowledge platform is introduced.
- [x] Alpha baseline and evidence records are updated.
- [x] No implementation, schema, API, tests, runtime, PR, merge, release or deployment performed.

## 5. Review outcome

**Completed · AI-approved with conditions; design consistency PASS WITH CONDITIONS.**

The Alpha baseline now treats Discussion Outputs as small, intentionally retained syntheses whose lifetime is independent of Goal-chat completion/cancellation. This is a logical design concept only; it does not freeze a physical schema or authorize implementation.

Conditions: exact UI interaction, physical persistence and retention mechanics remain for a separately authorized implementation-level design. The output model must remain minimal and must not silently turn into a general knowledge base.

## 6. Execution log

| Date | Activity | Evidence |
|---|---|---|
| 2026-12-21 | Owner “go”; designed independent retention of valuable discussion outcomes | Design addendum V0.1; updated HCI-01 Alpha baseline |

## 7. Status log

- 2026-12-21: Created and started under Owner “go”; design/documentation only.
- 2026-12-21: **In Progress → Completed**; consistency PASS WITH CONDITIONS. No independent reviewer review was performed.

## 8. Authorization boundary

Authorized: bounded design/documentation in `Idevance/dev-ai-om`. Not authorized: source code, UI implementation, API/DTO, database schema/migration, tests, runtime probes, PR, merge, release or deployment. Design completion does not grant implementation authority.
