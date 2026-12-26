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


## 6. Exact review target pin — synchronized Owner decisions (2026-12-26)

**Review the exact candidate snapshot:** `Idevance/dev-ai-om/main@68cf84ea6deea6eee4ab55aade103444301228a9`.

| Target artifact | Exact blob SHA at target commit |
|---|---|
| Architecture V0.2 (OD-01…OD-04 aligned) | `f1bbf325d2c6ceec399fb1e7d870cf993b86c68f` |
| Runtime V0.2 (OD-01…OD-04 aligned) | `30ae630bb2704bbc61ff95c926ce37220b8c2ee5` |
| Goal-chat Contract V0.2 | `bc2dffdfc1b6c4b7984579096ab0f0aea36aed09` |
| Routing V0.2 | `53848156b57280aa60e0a8eee743416fd68f91c7` |
| i18n / Theme V0.1 | `41be9bd788028c24d8b11aee5ff9b482827f092f` |
| R-07…R-20 Matrix V0.1 (OD-04=B aligned) | `31cbd879261f33468b450f2477eab78b5dff2832` |
| Source Baseline V0.1 (all Owner decisions aligned) | `d6f75c3f28db2fb6cf25e7694c9ee437b4ead470` |
| Owner Decision Record V0.1 (OD-01=A, OD-02=A, OD-03=A, OD-04=B) | `955ef718f39ad1948c2c5f94865f8598e2aaed74` |

Pinned source refs at handoff (reviewer must independently reopen and report drift):
- `Idevance/ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7`
- `Idevance/ai-pm-frontend@0d314bfbf97491f30b6f740fa915785c638d4109`
- `Idevance/frontend@1943af3de255cc8d052484d6cfa2ec4a38880a7e`

The reviewer must independently inspect the pinned snapshot, verify every blob SHA, and report any mismatch or source drift before judging remediation. This brief is the handoff instruction and is not itself part of the pinned design candidate snapshot.

## 7. Review focus after Owner decisions

1. **OD-01=A / R-02:** verify exact REST-first polling behavior, completion evidence, hidden-tab pause, backoff, unknown state, same-Subject in-flight constraint, 409 handling and worker-readiness gate.
2. **OD-02=A / R-04:** confirm Bearer access/refresh plus IAM refresh is treated only as compatibility direction. Verify the design retains explicit gates for XSS mitigations, token lifetime, logout/tenant-switch clearing, cross-app behavior, same-origin/path topology and private SDK/CI access. No security approval may be inferred.
3. **OD-03=A / R-05:** confirm V1 Shell remains accepted, including persistent Project-bound AI Chat; DEV-TASK-166 V0.2 is not treated as superseding V1 and must be revised/independently UX-reviewed. Confirm full Vue-to-React migration direction remains intact without inferring cutover or retirement authorization.
4. **OD-04=B / R-15:** confirm relevant protected Goal-chat writes are blocked from Connected Alpha until backend audit model and queryable/verifiable evidence pass independent review/acceptance. Check actor, target/ownership, outcome, timestamp, correlation IDs, retention and query semantics; Product-scoped ownership must be addressed. No existing audit capability may be fabricated; a separate backend task is required but not authorized by this Task.
5. **R-01 / R-03 / R-06:** re-review the corrected Goal-chat contract, Product/Project route model and i18n/theme architecture against pinned source evidence.
6. **R-07…R-20:** verify each disposition, evidence, residual risk, owner and dependency; preserve original severity and do not self-close findings.

**Acceptance firewall:** all four Owner decisions are product/governance decisions only. They do not authorize source implementation, backend changes, implementation PRs, merge, release, deployment, cutover or Vue retirement. Independent review is not Owner architecture acceptance. DEV-TASK-169 remains In Review until independent review is complete.


## Authoritative re-review target pin — corrected 2026-12-26

This section supersedes every earlier target pin in this brief. The previous `ac0adec249289f54727c77850cb013dcdda16f45` target is historical and must not be reviewed.

- Repository: `Idevance/dev-ai-om`
- Branch: `main`
- Authoritative candidate snapshot: `68cf84ea6deea6eee4ab55aade103444301228a9`
- Candidate artifact blob SHAs re-fetched at that exact commit:

| Artifact | Blob SHA |
|---|---|
| REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.2.md | f1bbf325d2c6ceec399fb1e7d870cf993b86c68f |
| AI-INTERACTION-RUNTIME-DESIGN-V0.2.md | 30ae630bb2704bbc61ff95c926ce37220b8c2ee5 |
| GOAL-CHAT-STRUCTURED-RESPONSE-CONTRACT-V0.2.md | bc2dffdfc1b6c4b7984579096ab0f0aea36aed09 |
| PRODUCT-PROJECT-ROUTING-ARCHITECTURE-V0.2.md | 53848156b57280aa60e0a8eee743416fd68f91c7 |
| I18N-THEME-ARCHITECTURE-DECISION-V0.1.md | 41be9bd788028c24d8b11aee5ff9b482827f092f |
| R-07-R-20-REMEDIATION-MATRIX-V0.1.md | 31cbd879261f33468b450f2477eab78b5dff2832 |
| SOURCE-BASELINE-AND-FINDING-RECONCILIATION-V0.1.md | d6f75c3f28db2fb6cf25e7694c9ee437b4ead470 |
| ../DEV-TASK-165/OWNER-DECISION-RECORD-V0.1.md | 955ef718f39ad1948c2c5f94865f8598e2aaed74 |

The Review Brief and Result Archive are governance handoff artifacts and may receive a subsequent pin-correction commit. The independent reviewer must use the exact candidate artifact blobs above and verify the current Owner Decision Record before review. Any subsequent change to a candidate artifact invalidates this pin and requires a new handoff.



## Latest candidate for independent re-review — CR-01…CR-04 remediation

This section supersedes the historical 68cf84ea6deea6eee4ab55aade103444301228a9 candidate pin above. The prior Round-2 report NOT READY FOR REVIEW — NO NEW CANDIDATE remains a correct historical baseline-gate result; this new candidate was created after that report.

- Repository: Idevance/dev-ai-om
- Branch: fix/dev-task-169-cr01-cr04-remediation
- **Exact candidate commit:** 98960943bd00a2305218443e7c2085149ff7be92
- Candidate commit message: docs(DEV-TASK-169): address CR-01 through CR-04
- Review type requested: fresh independent targeted design/source review. The coordinator's remediation and self-check are not an independent verdict.

| Candidate artifact | Exact blob SHA at candidate commit |
|---|---|
| REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.2.md | 299e410134c0a5f8313c966c29223b53c05d46ca |
| AI-INTERACTION-RUNTIME-DESIGN-V0.2.md | 19d2feddb3dd8a9a7aca2c6e4cd60db132881955 |
| GOAL-CHAT-STRUCTURED-RESPONSE-CONTRACT-V0.2.md | 085a4c390963f2768779bc19a013d353b4c8791d |
| PRODUCT-PROJECT-ROUTING-ARCHITECTURE-V0.2.md | 31434632857111eb1abad355b7eae653abe08c96 |
| I18N-THEME-ARCHITECTURE-DECISION-V0.1.md | b8e018a6d1e1f58171d9d9c6a7846d100b935a73 |
| R-07-R-20-REMEDIATION-MATRIX-V0.1.md | 5e9cc1f82361df067ab7905f2a10ea342950130a |
| SOURCE-BASELINE-AND-FINDING-RECONCILIATION-V0.1.md | f8cd1b20b41cb4449c185c4e7fc9fbf48107cf60 |
| CR-01-CR-04-RESPONSE-MATRIX-V0.1.md | 232153e482c820709069b74f27729c19116a01f9 |
| DEV-TASK-169 Task contract | 3f28497a26e26111cbebcfa57aa91122eb29c119 |
| Owner Decision Record (unchanged authoritative input) | 955ef718f39ad1948c2c5f94865f8598e2aaed74 |

### Required independent review

1. Re-fetch the exact commit and every blob above; do not review the historical candidate.
2. Verify CR-01: OD-03=A and OD-04=B are consistently represented; V1 Shell + persistent Project-bound Chat remain explicit.
3. Verify CR-02 against the pinned backend router and ForkSubjectRequest: fork requires resolved parent lineage and actual message ID; create is non-actionable for an existing Goal-chat; no endpoint is invented.
4. Verify CR-03: OD-02=A remains compatibility direction only; detailed security/session design is explicitly deferred; objective evidence gates are complete enough to keep Connected Alpha blocked.
5. Verify CR-04: the provisional mutation inventory is complete against the pinned router; the separate backend audit task must finalize and independently accept protected-write classification and audit evidence before any relevant protected write is enabled.
6. Reassess R-01…R-20 individually, preserving original severity labels. Do not self-close findings or treat this response matrix as an independent verdict.
7. Check all cross-document references and stale decision-state wording. Report any unverified item as UNKNOWN.

Pinned backend source:
- Idevance/ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7
- Router blob: 5fb714c51b4a559aa7e5278d955b15c645934888
- Model prompt/parser blob: 7d92b21de74d0e27d759d36ab651e01a44b93f5b
- ForkSubjectRequest blob: 142533750b448e6cbb3b8e14869c1ba14b9d82b2

**Current gate:** candidate delivered / independent re-review pending / DEV-TASK-169 remains In Review. This is not Owner architecture acceptance and does not authorize implementation, backend task creation, merge, release, deployment, cutover or Vue retirement.



## Final candidate pin after contract projection refinement — 2026-12-26

This is the latest authoritative handoff section and supersedes the immediately preceding 98960943bd00a2305218443e7c2085149ff7be92 candidate pin. The final candidate now also separates the untrusted SubjectSuggestionWire from the client SubjectSuggestionView, whose only actionable variant is a fully resolved fork.

- Repository: Idevance/dev-ai-om
- Branch: fix/dev-task-169-cr01-cr04-remediation
- **Exact candidate commit:** fdd6c3da6e915ab1261302c99475afcb04521e68

| Candidate artifact | Exact blob SHA at candidate commit |
|---|---|
| REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.2.md | 299e410134c0a5f8313c966c29223b53c05d46ca |
| AI-INTERACTION-RUNTIME-DESIGN-V0.2.md | 19d2feddb3dd8a9a7aca2c6e4cd60db132881955 |
| GOAL-CHAT-STRUCTURED-RESPONSE-CONTRACT-V0.2.md | fc4aba992c4c766f156df311b76e20f6b7b52420 |
| PRODUCT-PROJECT-ROUTING-ARCHITECTURE-V0.2.md | 31434632857111eb1abad355b7eae653abe08c96 |
| I18N-THEME-ARCHITECTURE-DECISION-V0.1.md | b8e018a6d1e1f58171d9d9c6a7846d100b935a73 |
| R-07-R-20-REMEDIATION-MATRIX-V0.1.md | 5e9cc1f82361df067ab7905f2a10ea342950130a |
| SOURCE-BASELINE-AND-FINDING-RECONCILIATION-V0.1.md | a39427b08b6d859160c5b07da5a99bea4d7eb67f |
| CR-01-CR-04-RESPONSE-MATRIX-V0.1.md | 232153e482c820709069b74f27729c19116a01f9 |
| DEV-TASK-169 Task contract | 6f121f5736493e8c4d123d60bc0963d982c53fb8 |
| Owner Decision Record (unchanged authoritative input) | 955ef718f39ad1948c2c5f94865f8598e2aaed74 |

### Review requirements

- Verify every blob against this exact candidate commit before reviewing.
- CR-01: verify OD-03=A / OD-04=B consistency and persistent V1 Shell Chat.
- CR-02: verify wire action vs client projection. Only a fork with a server-resolved message ID in the selected parent lineage can be actionable; create is explicitly unsupported for an existing Goal-chat.
- CR-03: verify detailed security/session design is deferred with objective evidence gates and Connected remains blocked; OD-02=A is compatibility direction only.
- CR-04: verify all mutating routes in the provisional inventory against the pinned router. The separate backend audit task must finalize protected classification and independently accept audit model/query evidence.
- Reassess R-01…R-20 individually; preserve original severity and do not self-close findings.
- This candidate is a coordinator-prepared design revision, not an independent review or Owner acceptance.

Pinned backend evidence remains:
- Idevance/ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7
- Router blob 5fb714c51b4a559aa7e5278d955b15c645934888
- Model prompt/parser blob 7d92b21de74d0e27d759d36ab651e01a44b93f5b
- ForkSubjectRequest blob 142533750b448e6cbb3b8e14869c1ba14b9d82b2

**Gate:** candidate delivered; independent re-review pending; DEV-TASK-169 remains In Review. No implementation, backend task creation, merge, release, deployment, cutover or Vue retirement is authorized.
