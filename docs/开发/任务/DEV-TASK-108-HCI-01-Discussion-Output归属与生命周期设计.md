# DEV-TASK-108 — HCI-01 Discussion Output 归属与生命周期设计

- Task ID: `DEV-TASK-108`
- Goal: HCI-01 Goal-chat 1.0 Alpha
- Type: **DESIGN + DOCUMENTATION**
- Status: **Completed · AI-approved with conditions**
- Authorization: **Owner “go”**, 2026-12-21; bounded design/documentation only.
- Last Updated: 2026-12-21
- Owner: AI-PM / Goal-chat Owner；协调角色 Team Lead
- Repository: `Idevance/dev-ai-om`
- Execution Links: design addendum and Alpha baseline update; no code/PR/merge/release/deployment.

## 1. Objective

Clarify the ownership, provenance, lifecycle and cross-Goal-chat reuse semantics of retained Discussion Outputs without introducing a global knowledge-management subsystem.

## 2. Design decisions

1. **Goal-chat owns the Output.** A retained Discussion Output belongs to exactly one source Goal-chat. Its source Subject is provenance/context, not the ownership boundary.
2. **Subject is attribution, not lifetime.** Every Output records the Subject in which it was formed. Subject Active/Inactive changes, switching, forking, merging or later restructuring do not transfer, duplicate or delete the Output.
3. **Goal-chat terminal state does not invalidate retained Outputs.** Completed and Cancelled Goal-chats retain their explicitly retained Outputs. Outputs remain independently referenceable subject to the existing authorization and visibility rules.
4. **No global ownership.** Output is not a globally owned knowledge object and is not detached from its originating Goal-chat. This keeps ownership simple and traceable.
5. **Cross-Subject use is a reference.** A Subject may reference an Output from another Subject in the same Goal-chat when authorized. The reference preserves source Goal-chat, source Subject and Output identity; it does not copy or transfer ownership.
6. **Cross-Goal-chat use is also a reference.** A new Goal-chat may discover and reference an older Output only through the existing authorized cross-Goal-chat access path. The source Output remains owned by its original Goal-chat; reference does not make it a local Output.
7. **Derived work creates a new Output.** If the current discussion materially changes, extends or reinterprets a source Output and the user explicitly asks to retain that new synthesis, create a new Output owned by the current Goal-chat and attributed to its current Subject. Record provenance to the source Output as a reference; do not overwrite or fork the source record.
8. **Subject fork does not copy Outputs.** Inherited Message visibility through Subject.Parent/ForkMessageId does not imply automatic inheritance or duplication of Outputs. Outputs remain owned by the Goal-chat and retain their original source Subject. The current Subject can reference them through the normal authorized flow.
9. **No cascading lifecycle.** Inactivating a Subject or completing/cancelling a Goal-chat does not cascade deletion, status changes or ownership transfer to Outputs. Goal-chat completion still gates Candidate Handoff; cancellation still forbids handoff.
10. **No new lifecycle complexity.** Alpha does not add Output archival states, transfer operations, global collections, cross-Goal-chat synchronization or automatic propagation. Existing retained/maturity semantics remain unchanged.
11. **Source traceability remains mandatory.** An Output keeps its source Subject and relevant source Message references. A derivative Output additionally retains a source-Output reference where applicable.
12. **Authority boundaries remain unchanged.** Retaining or referencing an Output is not adoption, Goal confirmation, Candidate Handoff, CUT confirmation or Task creation. AI-PM remains authoritative for Candidate Intake, CUT and formal Task lifecycle.

## 3. Minimal mental model

- **Owner:** one Goal-chat.
- **Origin:** one source Subject, plus relevant source Messages.
- **Reuse:** reference the original Output.
- **New synthesis:** create a new Output in the current Goal-chat/Subject and reference its source.
- **Lifetime:** independent of Subject status and Goal-chat terminal status.
- **Handoff:** only through the existing user-authorized Completed flow.

This is a logical ownership rule, not a physical schema/API contract.

## 4. Acceptance criteria

- [x] Each retained Output has exactly one owning Goal-chat.
- [x] Source Subject is provenance and does not own or govern Output lifetime.
- [x] Subject lifecycle and Goal-chat Completed/Cancelled do not invalidate retained Outputs.
- [x] Cross-Subject and cross-Goal-chat reuse references the source without moving/copying it.
- [x] Materially new retained synthesis creates a new Output with source provenance.
- [x] Subject fork does not automatically duplicate Outputs.
- [x] Existing access control, explicit adoption and Candidate Handoff boundaries remain intact.
- [x] Alpha adds no global knowledge base or additional lifecycle workflow.
- [x] Baseline and evidence records updated and read back.
- [x] No implementation, API/schema, tests, runtime, PR, merge, release or deployment performed.

## 5. Review outcome

**Completed · AI-approved with conditions; design consistency PASS WITH CONDITIONS.**

The ownership rule is a recommended minimal logical baseline under the Owner's “go” for bounded design work. It does not claim a separate explicit Owner confirmation of every semantic detail. Conditions: implementation must preserve source authorization on every cross-Goal-chat reference; a reference must not silently become a local retained Output; derivative synthesis must be explicitly retained by the user; no lifecycle cascade may invalidate retained material.

No independent reviewer review was performed.

## 6. Execution log

| Date | Activity | Evidence |
|---|---|---|
| 2026-12-21 | Owner “go”; defined Output ownership, provenance, lifetime and reuse | Design addendum V0.1; updated HCI-01 Alpha baseline |

## 7. Status log

- 2026-12-21: Created and started under Owner “go”; bounded design/documentation only.
- 2026-12-21: **In Progress → Completed**; consistency PASS WITH CONDITIONS.

## 8. Authorization boundary

Authorized: bounded design/documentation in `Idevance/dev-ai-om`. Not authorized: source code, UI implementation, API/DTO, database schema/migration, tests, runtime probes, PR, merge, release or deployment. Design completion does not grant implementation authority.
