# DEV-TASK-043 — Extract KB Domain from AI-PM

- Task ID: `DEV-TASK-043`
- Goal: `DEV-GOAL-001`
- Type: IMPLEMENTATION + VALIDATION
- Status: **Proposed**
- Authorization: **Not Authorized**
- Last Updated: `2026-12-09`
- Owner: KB engineering
- Execution Links: None
- Result Directory: `result/DEV-TASK-043/`
- Related: DEV-TASK-041, DEV-TASK-042, DEV-TASK-035
- Source baseline: to be refreshed at activation

## 1. Objective

Extract KB domain/application logic from AI-PM into KB-owned modules and adapters without changing externally observable lifecycle semantics.

## 2. Scope

- Inventory KB domain/application dependencies and classify each as KB-owned, shared contract or consumer-owned.
- Extract Source, Document, Revision, Extraction, Memory, review/publication, indexing and retrieval application boundaries.
- Replace direct imports of AI-PM Project/PC/ProjC internals with stable contracts/ports.
- Add characterization, contract and parity tests against the current implementation.
- Keep the old implementation available until the replacement passes acceptance.

## 3. Non-goals

- No data migration or consumer cutover.
- No behavior change to human confirmation or revision lifecycle without approved design.
- No Team ownership backfill.
- No direct PC/ProjC DB dependencies.

## 4. Inputs and constraints

- DEV-TASK-041 and 042 accepted.
- Fresh source audit and exact commit pin required.
- Do not move Task/Delivery/Requirement or PC/ProjC ownership into KB.
- Keep a modular service; avoid premature microservices.

## 5. Deliverables

1. KB-owned domain/application/contracts/adapters.
2. Dependency and port mapping.
3. Characterization and parity test evidence.
4. Extraction report with unresolved coupling list.

## 6. Acceptance criteria

- [ ] KB modules build independently of AI-PM application internals.
- [ ] Domain behavior has characterization tests.
- [ ] No cross-domain database reads are introduced.
- [ ] Human publication gates and immutable revision behavior remain intact.
- [ ] No consumer cutover or production data change occurs.

## 7. Dependencies and risks

- Dependencies: DEV-TASK-041 and 042; DEV-TASK-035 accepted.
- Risk: hidden dependency on shared Project/tenant context, docproc and RetrievalPort.

## 8. Authorization boundary

- Authorized actions: None until activated.
- Prohibited: schema/data migration, cutover, deployment, merge/release unless separately authorized.

## 9. Execution and evidence

None — not dispatched.

## 10. Status log

- 2026-12-09: Created **Proposed / Not Authorized**.

## 11. Completion / closure

Requires exact-head independent review and Owner acceptance.
