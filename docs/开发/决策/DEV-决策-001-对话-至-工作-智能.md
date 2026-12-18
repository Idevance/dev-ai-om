# DEV-DECISION-001 — Conversation as a Source of Governed Work

- Status: Owner-confirmed working direction; formal product/domain approval pending
- Date: 2026-12-07
- Goal: DEV-GOAL-001
- Related Requirement: DEV-REQ-001
- Related Work Item: DEV-WI-001

## Decision

AI-PM treats Conversation as an interaction and context source, not as a Task or Work Item. AI-PM should identify and maintain typed candidate domain objects from conversations, including Requirements, Decisions, constraints, findings, risks, Work Items and Tasks, with source provenance and lifecycle state.

Work Item is a unified registration/relationship/activity layer, not a parent container for Tasks. Tasks remain independently trackable execution contracts and are created only when there is concrete work to dispatch, own and accept.

## Governance

- Draft/proposed extraction is allowed only within the authorized Goal scope.
- Formal confirmation and approval remain human-controlled.
- Confidence, repeated agent statements or successful extraction do not confer authority.
- Existing records should be reconciled and linked rather than duplicated.
- This record captures the agreed working direction; formal product semantics and architecture changes must follow the existing governance process and be recorded in the authoritative product/architecture locations.

## Rationale

A chat-to-Task-only model loses Requirements, decisions, constraints, evidence and unresolved questions, while creating excessive Tasks from ordinary discussion. A typed, provenance-preserving model lets AI-PM manage work without turning every conversation into an execution unit.

## Cognition Update Task (CUT) relationship

The Owner-confirmed [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md) adds a specific immutable work-item type to the conversation-to-work model.

- Conversation remains an interaction/context source, not a Task or CUT itself.
- A Conversation may yield zero or more CUT drafts; drafts are reviewed with the user and each CUT requires separate user confirmation.
- Requirement confirmation does not confirm an associated CUT. CUT–Requirement associations are optional and do not imply parent/child ownership.
- A confirmed CUT is frozen and dispatched by AI-PM to all three cognition authorities (KB, PC and ProjC). Each service independently decides whether to absorb it.
- CUT is not a Task, Work Item aggregate or cognition authority. A service may separately request an AI-PM Task when it discovers follow-up work.
- Consumed CUTs are immutable historical work items. A later correction requires a new CUT, not revision or reopening of the old one.

The detailed lifecycle, UUID, ACK, callback, Git evidence and service-owned `todo.md` rules are governed exclusively by the CUT Protocol Baseline V1.
