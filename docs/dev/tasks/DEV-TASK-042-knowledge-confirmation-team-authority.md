# DEV-TASK-042 — Knowledge Confirmation Owning-Team Authority Consistency Audit

- Task ID: `DEV-TASK-042`
- Type: `DISCOVERY + ANALYSIS + DESIGN + REVIEW + DOCUMENTATION`
- Status: **Proposed**
- Authorization: **Not Authorized** — registration only; investigation/design dispatch requires Owner activation
- Last Updated: `2026-12-09`
- Priority: P1 (formal knowledge publication authority boundary; no bypass established yet)
- Related: DEV-TASK-038; DEV-TASK-038-SECURITY-04/05; DEV-TASK-041
- Execution Links:
  - PR baseline: [Idevance/ai-pm#55](https://github.com/Idevance/ai-pm/pull/55)
  - Exact baseline: `413d2fffcf568a8e51d43f077c7b198f08b134cc`

## Background

The Greenfield authorization model defines governance confirmation as an owning-Team active human member action. The shared `ensure_governance_authorized` primitive enforces owning-Team membership for requirement / PC / ProjC / interaction domains. However, the knowledge redline application service `knowledge_proposal::confirm_redline_proposal` currently calls `require_human` and does not itself call `ensure_governance_authorized`.

The REST document handler applies project visibility and the interactive human-decision context gate before invoking the application service. MCP confirm/veto applies `ensure_member` and the SECURITY-05 human-channel gate before invoking the same service. These facades appear to constrain access, but direct application-service callers/tests and future callers may have different protection. The intended authority boundary and layer ownership therefore need explicit verification.

## Objective

Determine whether knowledge redline confirmation/veto is consistently restricted to an active human member of the owning Team across every supported entry point, including application-service direct callers, REST, MCP and internal workflows.

## Required investigation

1. Enumerate every call site of `confirm_redline_proposal` and `veto_revision`, including REST, MCP, tests, jobs and internal services.
2. Inspect `require_human`, `project_visible`, `ensure_member`, `require_human_decision_context`, and the shared `ensure_governance_authorized` contract.
3. Build a caller-path matrix for interactive owning-Team member, interactive non-member, inactive human, API key, CPK, service/agent, and dev/test `off` principal.
4. Verify both confirm and veto, including audit actor identity, archived-project guard, stale proposal behavior, transaction/lock ordering and no-side-effect rejection.
5. Decide whether owning-Team authority belongs in the application service (domain invariant) or must remain a mandatory facade precondition; assess whether direct service calls are a supported internal API.
6. Compare behavior with the Owner-approved rule that Team-wide active human members may perform ordinary knowledge confirmation, while AI/Agent/Runner/Service cannot perform protected human decisions.

## Design deliverable

Produce a design decision that states:

- the authoritative layer for owning-Team membership and trusted-human channel checks;
- whether application-service APIs must enforce the same invariant or accept a validated actor/context type;
- the REST/MCP facade obligations and error/ordering contract;
- direct-service test strategy and negative cases;
- transaction/locking implications and migration impact (prefer no migration unless proven necessary).

## Acceptance criteria

- [ ] All call sites and authorization layers enumerated.
- [ ] Current behavior matrix verified with source and tests.
- [ ] No assumption that a `HumanActor` value alone proves an interactive channel.
- [ ] Design preserves Team-wide human member authority and denies machine/service channels.
- [ ] Independent design review completed.
- [ ] No production code changes until Owner accepts the design and separately authorizes Fix.

## Risks and boundaries

Do not silently expand the scope to every knowledge write or all PC/ProjC/requirement domains. Do not weaken facade gates. Do not add a test-only bypass. Do not change application service signatures, database schema or behavior during discovery/design. PR #55 remains unmerged.

## Status log

- 2026-12-09: Registered the application-service versus facade authorization consistency question. This is an audit/design task only; no implementation authorized.
