# DEV-TASK-041 — MCP Protected-Decision Permission Mapping Reconciliation

- Task ID: `DEV-TASK-041`
- Type: `DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION`
- Status: **Proposed**
- Authorization: **Not Authorized** — registration only; investigation/design dispatch requires Owner activation
- Last Updated: `2026-12-09`
- Priority: P2 (authorization-contract consistency; no current bypass established)
- Related: DEV-TASK-038-SECURITY-05; DEV-TASK-040; `Idevance/ai-pm` PR #55
- Execution Links:
  - PR baseline: [Idevance/ai-pm#55](https://github.com/Idevance/ai-pm/pull/55)
  - Reference implementation: `apps/pm-api/src/auth.rs` at PR HEAD `413d2fffcf568a8e51d43f077c7b198f08b134cc`

## Background

At PR #55 HEAD `413d2fff`, `MCP_TOOL_PERMISSIONS` maps both `pm_confirm_document_proposal` and `pm_veto_document_revision` to `PM_MCP_DOCUMENT_WRITE`. The adjacent source comment says formal human confirmation must never be represented by an MCP permission code and describes the intended authority as trusted REST/UI. SECURITY-05 separately adds an interactive-human channel gate to the MCP confirm/veto tools, while denying CPK/API-key/service/unknown channels.

This creates a contract/documentation inconsistency that must be resolved deliberately. It is not currently established as an exploitable authorization bypass: the MCP route applies permission checks to client-registry credentials, and the tool-level channel gate rejects machine channels. Interactive human MCP calls follow a different path and are accepted by the SECURITY-05 gate.

## Objective

Determine the intended supported surface for protected knowledge confirmation/veto and reconcile permission mapping, source comments, tests, and architecture documentation without weakening the human-decision boundary.

## Required investigation

1. Trace `require_mcp_permission`, `required_tool_permission`, CPK permission grants/defaults, and `ensure_human_decision_channel` for each caller channel.
2. Establish whether interactive human MCP invocation is an intentional supported path under the Owner's governance decision, or whether A* requires confirm/veto to be REST/UI-only.
3. Determine whether the `PM_MCP_DOCUMENT_WRITE` entries are operationally necessary for denial, redundant defense-in-depth, or stale mapping.
4. Compare source comments and design references (including A* and the S03 MCP inventory) with the current Owner-approved rule: MCP protected decisions must pass a real human decision channel.
5. Identify all externally visible tool schemas and compatibility implications before proposing removal or retention.
6. Define tests for CPK with/without DOCUMENT_WRITE, interactive human MCP, API key, service and unknown channels. Distinguish permission failure from human-channel failure.

## Design deliverable

Produce a decision record containing:

- normative statement of whether interactive human MCP confirm/veto is supported;
- exact channel × permission × tool behavior matrix;
- whether to retain, remove or relocate the two permission mappings;
- corrected comments/docs and compatibility implications;
- regression test matrix and explicit non-goals.

Do not presume the answer is to delete the mappings. Do not change runtime behavior in this Task.

## Acceptance criteria

- [ ] Current behavior traced from transport middleware through tool invocation.
- [ ] Owner-approved A* and SECURITY-05 governance rules reconciled.
- [ ] A single unambiguous normative contract is proposed.
- [ ] Design reviewed independently.
- [ ] No code, permissions, docs or PR changes until design is accepted and a separate Fix/Documentation Task is authorized.

## Risks and boundaries

Do not weaken default-deny channel checks. Do not grant CPK additional permissions. Do not remove tools or change client compatibility as part of investigation. Do not approve or merge PR #55.

## Status log

- 2026-12-09: Registered the permission-map/comment inconsistency for analysis. No implementation or documentation change authorized.
