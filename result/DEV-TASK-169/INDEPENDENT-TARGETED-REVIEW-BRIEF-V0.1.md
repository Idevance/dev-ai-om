# DEV-TASK-169 — Independent Targeted Architecture Re-Review Brief V0.1

- Review type: **INDEPENDENT TARGETED RE-REVIEW**
- Status: **Ready for independent reviewer after source re-pin**
- Parent task: DEV-TASK-165 / Issue #54
- Remediation task: DEV-TASK-169 / Issue #58
- Review target files (all in `result/DEV-TASK-169/`):
  1. `REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.2.md`
  2. `AI-INTERACTION-RUNTIME-DESIGN-V0.2.md`
  3. `GOAL-CHAT-STRUCTURED-RESPONSE-CONTRACT-V0.2.md`
  4. `PRODUCT-PROJECT-ROUTING-ARCHITECTURE-V0.2.md`
  5. `I18N-THEME-ARCHITECTURE-DECISION-V0.1.md`
  6. `R-07-R-20-REMEDIATION-MATRIX-V0.1.md`
  7. `SOURCE-BASELINE-AND-FINDING-RECONCILIATION-V0.1.md`

## 1. Reviewer independence

Reviewer must use a fresh, independent context and must not have authored or coordinated DEV-TASK-169 remediation. Do not rely on the coordinator's summaries as evidence. Reopen the pinned source files and verify every material claim independently. Report any source baseline drift before evaluating the design.

## 2. Required source re-pin

Re-fetch current:
- `Idevance/dev-ai-om` main and exact target blobs;
- `Idevance/ai-pm` master and Goal-chat route/parser/execution files;
- `Idevance/ai-pm-frontend` main route, Goal-chat UI/API, locale and theme files;
- `Idevance/frontend` main and PR #7 current head/status (read-only);
- DEV-决策-019/020/025/026, DEV-TASK-166 status and Owner Decision Record.

If the backend parser, route table, message metadata, Vue consumption or approved decisions changed since the source report, stop and record the delta. Do not silently review against stale evidence.

## 3. Required findings

### R-01 — MAJOR
- Confirm Goal-chat metadata path is `message.metadata.goal_chat_envelope`.
- Confirm legacy eight-kind `InteractionEnvelope` belongs to `ai.conversation_message.metadata.envelope`, not Goal-chat.
- Verify exact model keys, parser behavior, stripped fields (`retain_action`, `workspace_digest`), persisted fields and client validation strategy.
- Verify actual REST endpoints and explicit user-confirmation rules; ensure no invented generic Subject-create endpoint.
- Verify malformed structured payload cannot trigger writes.

### R-03 — MAJOR
- Verify Product URL segment and Project `project_id` query context.
- Verify DEV-决策-025 D25-1…4 and DEV-决策-026 D26-1…3 are correctly represented.
- Verify Global Interventions / Product Harness Inbox / Notifications remain separate.
- Verify global Projects filter, Product list semantics, legacy `/project/*` preservation, Goal-chat/Output deep links and migration treatment for `/settings`, `/admin`, `/onboarding`, `/feeds`.
- Verify route names explicitly marked candidate where decisions do not freeze the slug.

### R-06 — MAJOR
- Verify locale asset provenance, i18n library recommendation, key parity/hardcode checks, enum/error mapping, document lang and preference.
- Verify semantic token layering, system/light/dark preference, first-paint handling and contrast requirements.
- Verify old Vue token file is not copied as an unexamined Shell/layout decision.

### R-07…R-20 — MINOR / NOTE
Review each disposition, evidence, residual risk and ownership in the matrix. Special attention:
- R-09 Human Attention deadline/generated_at/truncated/403 and Product/Tenant separation.
- R-10 error shapes and absence of generated AI-PM DTOs.
- R-11 protocol consumer registration and repo AGENTS/README baseline.
- R-14 GoalChat-keyed runtime host and atomic Subject snapshot.
- R-15 audit gap not silently accepted or fixed.
- R-16 Vditor optional and trusted/untrusted Markdown distinction.
- R-17 audit SSE query-token exception not reused for generation.
- R-18 inherited DEV-REVIEW-144/145 items.
- R-19 cross-app handoff and OD-02 session continuity dependency.
- R-20 legacy envelope writeback is not Human Gate and recorded != business effect.

## 4. Owner decision firewall

Owner decision state at review handoff (verify against the current Owner Decision Record):
- **OD-01 / R-02: DECIDED — A (2026-12-26).** Owner accepted REST-first Alpha degradation and conditional polling of the existing message read endpoint. Verify the exact operational constraints in the Owner Decision Record; do not reinterpret this as implementation or release authorization.
- **OD-02 / R-04: DECIDED — A (2026-12-26).** Verify Bearer/IAM refresh compatibility direction and ensure all security/deployment/private SDK validation gates remain explicit; no security acceptance or implementation authority.
- **OD-03 / R-05: DECIDED — A (2026-12-26).** Verify V1 Shell with persistent Project-bound AI Chat remains the accepted baseline; V0.2 is still a candidate to revise and independently UX-review. Confirm the full Vue-to-React migration direction is not confused with Shell choice.
- **OD-04 / R-15: DECIDED — B (2026-12-26).** Verify backend audit model plus queryable/verifiable evidence is a prerequisite before relevant protected Goal-chat writes are opened in Connected Alpha; a separate backend task is required and is not authorized by this decision.

Reviewer must not recommend treating coordinator assumptions as Owner decisions. Do not upgrade or downgrade original finding severity labels. Confirm that the architecture/runtime/matrix/archive artifacts accurately reflect OD-01=A, OD-02=A, OD-03=A and OD-04=B, without treating product decisions as implementation authorization or claiming unmet security/audit gates are satisfied.

## 5. Review method and output

- Read-only static design/source review. Do not modify implementation repositories.
- Do not run or claim tests/builds; this is not an implementation task.
- Record exact reviewed commit and blob SHA for every target file.
- For each R-01…R-20: verdict (CLOSED / PARTIAL / OPEN), evidence, residual risk and severity unchanged.
- Reassess cross-document consistency and ensure DEV-TASK-165, DEV-TASK-169, archive and status references agree.
- Overall verdict: PASS / PASS WITH CONDITIONS / NEEDS REVISION.
- Any required remediation must be reported to the coordinator; no automatic implementation authorization follows.

This brief is not Owner acceptance and does not authorize code changes, merge or deployment.


## 6. Exact review target pin (2026-12-26; updated after OD-01 decision)

Review target: `Idevance/dev-ai-om/main@ac0adec249289f54727c77850cb013dcdda16f45`.

| Target artifact | Exact blob SHA |
|---|---|
| Architecture V0.2 (OD-01 aligned) | `01f204ddbc2a5f9b4cd7efaf22f71c89877d5f60` |
| Runtime V0.2 (OD-01 aligned) | `d0cbc7f7f0f4ec77ac06ced6a2e59c60ad0fdefb` |
| Goal-chat Contract V0.2 | `bc2dffdfc1b6c4b7984579096ab0f0aea36aed09` |
| Routing V0.2 | `53848156b57280aa60e0a8eee743416fd68f91c7` |
| i18n / Theme V0.1 | `41be9bd788028c24d8b11aee5ff9b482827f092f` |
| R-07…R-20 Matrix V0.1 | `496e9edec8e6e9253eab3a10c2b75aded5ad3ed4` |
| Source Baseline V0.1 | `7fc4a263812ce292f26a8f88c3f86c2b12218561` |
| Owner Decision Record V0.1 (OD-01=A) | `5078077836b3655d9a9cdc2aab0a620655824ee4` |

Pinned source refs at handoff: ai-pm master `a226774d64a5c0af5de09beeec98c89343aa85c7`; ai-pm-frontend main `0d314bfbf97491f30b6f740fa915785c638d4109`; frontend main `1943af3de255cc8d052484d6cfa2ec4a38880a7e`. The reviewer must independently reopen each source and report any drift.

The review brief itself is a governance instruction artifact and may be updated independently of the pinned design candidate commit. Review the design artifacts and Owner Decision Record at the exact target commit above.


## Owner decision update — all four decisions recorded (2026-12-26)

The authoritative Owner Decision Record now records OD-01=A, OD-02=A, OD-03=A and OD-04=B. The reviewer must validate the candidate against all four decisions. Specific mandatory checks:

1. OD-02=A is a compatibility direction only; XSS mitigations, token lifecycle, logout/tenant clearing, cross-app session behavior, deployment topology and private SDK/CI access remain evidence gates.
2. OD-03=A retains the accepted V1 Shell with persistent Project-bound AI Chat. DEV-TASK-166 V0.2 must not be treated as accepted or as replacing V1. Full migration from Vue `Idevance/ai-pm-frontend` to React `Idevance/frontend` remains the strategic direction, but no cutover or retirement is authorized.
3. OD-04=B blocks opening the relevant protected Goal-chat writes in Connected Alpha until backend audit capability and queryable, verifiable evidence pass independent review/acceptance. Confirm no candidate claims existing writes are audited. A separate backend task is required; this task does not create or authorize it.

The prior review target pins below are historical and must be refreshed after the synchronized document updates; reviewer must use the new exact commit and blob SHAs recorded in the updated Result Archive.
