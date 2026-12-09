# DEV-TASK-002 — SEM 集成现状调查

- Goal: DEV-GOAL-001
- Type: DISCOVERY
- Status: **In Progress**
- Authorization: **Authorized** — read-only SEM/AI-PM/Runner discovery and documentation; no implementation, protocol freeze, merge, release or deployment
- Last Updated: `2026-12-09`
- Execution Links: [SEM integration evidence report](../reports/DEV-TASK-002-sem-integration-discovery-2026-12-07.md); [R3 independent review](../../reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md); related SEM PRs remain separately governed
- Priority: P0 (integration planning prerequisite; not a product-severity classification)
- Created: 2026-12-07
- Execution mode: AI-led, read-only investigation
- Agent Role: AI Project Manager / AI Planner
- Agent Instance: No specialist implementation Agent assigned
- Evidence report: docs/dev/reports/DEV-TASK-002-sem-integration-discovery-2026-12-07.md

## Objective

核实 SEM 默认分支和未合并实现分支的当前事实，明确 Platform↔SEM 与 SEM↔Runner 两条协议的权威、状态、实现范围、独立审查门禁及待人类决策，给出可执行的后续调查/实现前置条件。

## Scope

1. 核验 smark-sem/main 当前 HEAD、README、正式架构索引、身份通道和 Runner Data Channel 状态。
2. 检查相关 PR：#9、#20、#23、#24、#25、#26、#28、#33；区分合并事实、Draft 提案、实现分支和审查材料。
3. 复核 Data Channel R1/R2 发现、修复提交、R2 报告、跨仓一致性报告、最终验收和 R3 独立审查门禁。
4. 核对 HTTP Data Channel 的 endpoints、session/PoP、dispatch claim、delivery/receipt、observation、release、uncertainty 和单机槽位约束。
5. 核对 Runner identity revoke/re-enrollment 生命周期设计与未决 Owner Decision。
6. 对照 AI-PM Platform SDK/adapter 与 SEM API 契约；识别接口版本、配置和授权边界。
7. 形成 wire-freeze checklist、风险清单和跨仓 E2E 验收条件。

## Non-goals

- 不修改 SEM/AI-PM/Runner 源代码、迁移、协议 DTO、OpenAPI、JSON Schema 或测试。
- 不合并、关闭、重定向或改变任何 PR/分支。
- 不触发 release/tag、package/image publish、部署或生产操作。
- 不将实现分支、PR 描述或实施者自审当作独立安全审查通过。
- 不重新讨论已由 Owner 决定的 V1 HTTP Data Channel 方向或 TLS 延后约束。

## Inputs

- luqizheng/smark-sem 默认分支 main。
- SEM PR #9/#20/#23/#24/#25/#26/#28/#33 及相关 review/acceptance 文档。
- AI-PM master 中 cognivance-sem-sdk adapter、sem_dispatch、Run claim/release/sync 逻辑。
- Windows/Linux Runner 默认分支及 identity R2 分支的双边证据。
- DEV-TASK-003 联合调查结果。

## Deliverables

1. SEM 当前实现与 Draft PR 状态报告。
2. Platform↔SEM 与 SEM↔Runner 的接口/版本/权威边界矩阵。
3. R2 修复与 R3 独立复审状态核验。
4. 未决 Owner Decision、wire-freeze 和安全审查清单。
5. 与 AI-PM/Runner 的 E2E 阻断与验收条件。

## Acceptance criteria

- 每项关键结论指向仓库、分支、HEAD、文件、PR、workflow 或审查报告。
- 明确区分 SEM main、PR 分支和历史基线。
- 说明 HTTP Data Channel 已批准方向但尚未 wire-freeze；TLS 不属于本 V1 范围。
- 不把 SEM 端测试客户端/双 socket 测试称为真实 Windows/Linux Runner E2E。
- R3 独立审查、Runner client、daemon、执行权和单机槽位均有明确状态。
- 未知项和人类决策项单独列出。
- 全程只读，不越权修改任何项目仓库。

## Authorization

本 Task 属于 DEV-GOAL-001 已授权的跨项目调查和规划范围。授权仅覆盖只读检索、代码/文档分析、测试与 CI 证据核对、报告编写和建议；不包含代码实现、协议冻结、合并、部署、发布或生产操作。

## Initial findings

- SEM main HEAD observed: 4c4bce7038d1d67b49fdea13e74bf94ce85810a9.
- SEM main README declares architecture migration in progress and does not declare production implementation complete; the identity channel is described as implemented/tested, while Runner Data Channel remains a Draft implementation stack.
- PR #23 (HTTP Data Channel draft), #24 (implementation) and #28 (R2 hardening) remain Open/Draft. PR #28 head: a62e728b2a810165597a652b5e84898d04159b14; its R2 code fix commit is dc3d94b4f38572e6824af274d584396508597ea0.
- PR #28 CI runs 47538727335 and 47538727340 succeeded, but no submitted PR review was present when queried; its final acceptance explicitly requires independent R3 review before merge.
- The R2 cross-repository report says Windows/Linux Runner Data Channel clients do not exist; no actual Runner-to-SEM-to-Harness end-to-end path is established.
- PR #33 identity revoke/re-enrollment R6 remains Draft, awaiting fresh independent review and Owner decision IDL-OD-08.

## Execution log

### 2026-12-07 — SEM protocol and review-stack investigation
- Verified SEM main HEAD and README; read the HTTP Data Channel draft on the R2 fix branch.
- Inspected PR #23/#24/#25/#26/#28/#33 metadata, diffs, commit history and review status.
- Read SEM R2 security review, cross-repository R2 report and final acceptance.
- Verified PR #28 CI success and absence of submitted PR reviews at observation time.
- Compared SEM Data Channel server-side claims against Windows/Linux Runner main and identity R2 branches.
- Detailed evidence and remaining gates: see the linked evidence report.

## Completion

### Discovery Complete

This discovery Task may be closed when all of the following are satisfied:

- In-scope SEM default-branch and relevant proposed-branch baselines are pinned to exact commits.
- Platform↔SEM and SEM↔Runner contract authority, version, endpoint/DTO and lifecycle boundaries are documented with source references.
- Relevant implementation, tests, exact-head CI and independent review evidence are recorded, distinguishing default-branch facts from Draft-PR facts.
- Protocol gaps, validator coverage, reconciliation boundaries, risks, dependencies, unknowns and required Owner decisions are explicitly indexed.
- The evidence report states what is not implemented or not proven, including the absence of a real Runner-to-Harness E2E path.
- No implementation, wire-freeze, merge, deployment or runtime acceptance is implied.

### Integration Accepted (downstream outcome; not this discovery Task's closure gate)

Integration is accepted only through separately authorized implementation/validation work when the required protocol Owner decisions, contract validation and reconciliation gates, wire-freeze, bilateral Runner clients/host wiring, independent review, and real end-to-end evidence have passed. These outcomes are tracked by their owning later Tasks/Milestones and must not block closure of a completed read-only discovery.

R3 concurrency review is recorded as passed in the 2026-12-08 addendum. This Task remains Active until the Discovery Complete criteria above are evidenced and reviewed.

## Dependencies

- DEV-TASK-003 — Runner bilateral compatibility and host integration.
- DEV-TASK-006 — MCP delegated Harness identity and AI-PM business authorization boundary.


## 2026-12-07 capability-audit reconciliation

The AI-PM capability audit confirms the following cross-repository state at the observed source baseline:

- AI-PM resolves SEM SDK/protocol 0.1.0 from internal Kellnr. `SemSdkAdapter` is wired into `ai-pm-worker` dispatch/sync/release. This establishes Platform-side SDK consumer integration, not a complete Runner execution path.
- SEM main contains the signed Platform submit/get/release API, Inbox idempotency and Runner identity service.
- Runner Data Channel V1 remains in Draft PR #24/#28 and is not wire-frozen. R3 concurrency review passed at PR #28 head `1e29520cfd`; protocol Owner decisions and cross-repository G1/Runner client gates remain. Do not count Draft branch code as default-branch capability.
- Mutual-key-rotation work in SEM/Linux/Windows feature/design branches has not landed on all three default branches.
- The real process/delivery/exit/release loop remains unproven.

Detailed cross-repository audit: [SEM, Artifact, Runner and LMMS Integration — Current-State Audit](../../capabilities/audits/SEM-ARTIFACT-RUNNER-LMMS-CURRENT-STATE-2026-12-07.md).

This reconciliation does not change this Task's read-only authorization. It does not authorize Data Channel implementation, protocol freeze, review approval, merge or deployment.


## 2026-12-08 R3 review status update

The 2026-12-07 investigation details above are retained as historical observations. The subsequent exact-head R3 remediation and independent review are now complete:

- SEM PR #28 exact head: `1e29520cfddf7f35e003f65fbcd84de1bacd62c1` (Open / Draft / unmerged).
- R3-01 Claim/Release lock-order/deadlock finding: PASS.
- R3-02 per-Runner resource-report retention concurrency finding: PASS.
- Exact-head CI run `47859635196`: SUCCESS; protocol contract validation run `47859635294`: SUCCESS.
- Independent review addendum: [SEM Data Channel V1 R3 Independent Source Review](../../reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md).
- Implementation record: [DEV-TASK-023](DEV-TASK-023-sem-data-channel-r3-concurrency-remediation.md).

Remaining gates: protocol Owner decisions (§14.2/§14.3), contract-validator coverage (§14.5), reconciliation boundary (§14.4), wire-freeze, PR merge authorization, and actual Linux/Windows Data Channel clients plus host/daemon wiring. No real Runner-to-Harness E2E is established.


## Status log

- 2026-12-09: Canonical lifecycle state recorded as **In Progress** with Authorization **Authorized**. Existing execution history is preserved. This documentation normalization does not expand the Task's scope or grant additional permissions.


### 2026-12-09 live evidence refresh

- Refreshed SEM `main` to `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b`.
- Revalidated PR #28: Open/Draft/unmerged at exact head `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`; R3 CI and contract validation remain successful; GitHub PR review list is empty, with independent R3 review retained as a separate report.
- Remaining protocol decisions, validator/reconciliation gates and Runner client/host integration are unchanged.
- See the updated linked discovery report for exact evidence. Status remains **In Progress / Authorized**; no protocol freeze, merge or integration was authorized.