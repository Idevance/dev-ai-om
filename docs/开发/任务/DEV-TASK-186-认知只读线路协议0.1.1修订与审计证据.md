# DEV-TASK-186 — 认知只读线路协议 0.1.1 修订与审计证据

- Status: **Completed**（Owner 2027-01-01 确认三个 PR 全部合并：`dev-ai-om` #75 → #76 → `congition` #5；合并提交 `00b6f3e6` / `9f62b8bc` / `229b4c6b`。注：`congition` PR #5 合并提交上的 CI `Check formatting` 仍失败，成因为基线 rustfmt 漂移（R-4=B 裁定不随本任务修复），不代表 CI 通过；后续独立处理。0.1.2 已获 Owner 批准为 Approved 0.1.2（DEV-决策-038 D38-1）；基线 rustfmt 独立修复按 D38-2 暂缓立项）
- Authorization: **Authorized（bounded）** — Owner 于 2027-01-01 转交 DEV-TASK-185 评审/审计结论并指示「可直接交给开发执行」；范围仅限在独立修订分支修订三份协议、产出审计证据与测试证据
- Type: **DOCUMENTATION + VALIDATION**（协议修订 + 源码/测试取证；不修改服务代码）
- Owner: Idevance Project Owner
- Created: 2027-01-01
- Last Updated: 2027-01-01
- Execution Links: 分支 `docs/dev-task-186-protocol-audit-0.1.1`（基线 `dev-ai-om@5bd335ee`）；源码取证基线 `congition@f2172a77c42bfe469c47617b61c996899475805c`；交付 PR：`Idevance/dev-ai-om` [#75](https://github.com/Idevance/dev-ai-om/pull/75)（merge `00b6f3e6cc66e421b37d02e00b13c1dfd9b4a656`）、[#76](https://github.com/Idevance/dev-ai-om/pull/76)（merge `9f62b8bc7b1a12b328eedd64370030d9e674d811`）、`Idevance/congition` [#5](https://github.com/Idevance/congition/pull/5)（merge `229b4c6b33988e5784915fd66a0ac03e38c5dd5b`）
- 输入：[DEV-REVIEW-169 独立评审报告（审计结论原文归档）](../评审/DEV-REVIEW-169-认知只读线路协议与Product级只读授权-独立评审-请求-2027-01-01.md)；[审计结论归档](../../../result/DEV-TASK-185/DEV-REVIEW-169-独立评审报告-2027-01-01.md)；[DEV-TASK-185](DEV-TASK-185-认知只读线路协议独立评审与批准准备.md)
- 结果归档：[result/DEV-TASK-186/README.md](../../../result/DEV-TASK-186/README.md)；[审计证据 PROTOCOL-AUDIT-EVIDENCE-0.1.1](../../../result/DEV-TASK-186/PROTOCOL-AUDIT-EVIDENCE-0.1.1.md)
- 关联：[DEV-决策-037](../决策/DEV-决策-037-GoalChat-产品级认知只读访问裁决-2026-12-31.md)；[IV-ACCESS-001](../../治理/决策/IV-ACCESS-001-Product-成员访问关联-Project-2026-12-23.md)（§6 修订 1）

## 1. Objective

按 DEV-TASK-185 评审/审计结论，修订 `IVP-PC-SERVICE-001` / `IVP-PROJC-SERVICE-001` / `IVP-KB-SERVICE-001` 只读线路协议为 Draft 0.1.1（保留 0.1.0 原文），并提交源码与协议逐项对应的审计证据、P0 逐项 PASS/FAIL、P1 处置说明。

## 2. Scope

1. 以 `congition@f2172a77c42bfe469c47617b61c996899475805c` 源码只读核对与运行测试为取证，修订三份协议为 Draft 0.1.1（新文件，不覆盖 0.1.0）。
2. 产出 `result/DEV-TASK-186/PROTOCOL-AUDIT-EVIDENCE-0.1.1.md`：P0-01…P0-06 逐项 PASS/FAIL + 源码位置 + 测试证据；P1-01…P1-05 处置；八项审计范围证据（路由、身份验证、授权、错误处理、数据读取、数据标识、测试覆盖、能力缺失）；额外更正 X 项；测试缺口 G 项。
3. 将审计结论原文归档为 `result/DEV-TASK-185/DEV-REVIEW-169-独立评审报告-2027-01-01.md`，更新索引。
4. 归档运行时探针测试源码于 `result/DEV-TASK-186/probe-tests/`（不写入 congition 仓库）。

## 3. Non-goals

- 不修改 `main`、不合并、不推送合并请求；不修改 `5bd335ee` 与 0.1.0 原文文件；
- 不修改 `congition` 任何分支、提交或工作树文件（探针仅在临时 detached worktree 运行后移除）；
- 不批准协议（批准权归 Owner）；不进入实现、不修改服务代码；
- 不重新设计 `IV-ACCESS-001` 修订 1、`DEV-决策-037` 或设计候选 V0.1。

## 4. 交付物与验收

| 编号 | 交付物 | 判据 | 状态 |
|---|---|---|---|
| D-1 | `protocol/IVP-PC-SERVICE-001-0.1.1.md` | PC P0-01/03/04/05/06 与 P1-01…05 已按源码修订；0.1.0 原文未改 | 已产出 |
| D-2 | `protocol/IVP-PROJC-SERVICE-001-0.1.1.md` | ProjC P0-01/05/06 与 P1-01…05 已修订；关系图缺失显式标注 | 已产出 |
| D-3 | `protocol/IVP-KB-SERVICE-001-0.1.1.md` | KB P0-01/02/05/06 与 P1-01…05 已修订；含责任声明原文；时间字段缺失显式标注 | 已产出 |
| D-4 | `result/DEV-TASK-186/PROTOCOL-AUDIT-EVIDENCE-0.1.1.md` | P0 逐项 PASS/FAIL（6/6 PASS，测试缺口显式标注）；P1 逐项处置；八项审计证据；测试名称/结果/未覆盖；能力缺失清单 | 已产出 |
| D-5 | `result/DEV-TASK-186/probe-tests/*.rs` | 探针测试源码与运行结果可复现 | 已产出（6/6 passed） |
| D-6 | 索引更新（protocol README、catalog §3、评审 README、任务 README、result README） | 0.1.1 指向清晰、0.1.0 仍可检索、状态均为未批准 | 已产出 |

**验证证据：** congition 基线工作树现有单元测试 317 项 + 读契约测试 15 项全部通过；本交付探针 6 项全部通过（命令与结果见证据文档 §3.7）。

## 5. 授权边界与门禁

- 本任务只授权文档修订、源码只读核对与临时工作树测试；**不授权**修改服务代码、批准协议、合并或部署。
- 流程位置：评审/审计结论转交 → 本任务（0.1.1 修订草案 + 证据）→ 定向复核 → Owner 批准 → 另行授权实现。

## 6. 状态日志

| 日期 | 变更 | 证据 |
|---|---|---|
| 2027-01-01 | 注册并执行：自 `5bd335ee` 切出 `docs/dev-task-186-protocol-audit-0.1.1`；完成三份 0.1.1、审计证据、探针测试与索引更新；状态 → In Review | [result/DEV-TASK-186/README.md](../../../result/DEV-TASK-186/README.md) |
| 2027-01-01 | 后续开发（协议 0.1.1 已获独立复核 APPROVED — READY FOR IMPLEMENTATION）：`congition` 分支 `feat/dev-task-186-readline-protocol-0.1.1` @ `6166942`；修正 D-1（ProjC 项目列举仅目录）；新增 22 项只读合同测试 + 2 项单测，G-01/02/03/04/05/06/07(PC·ProjC)/08/09/10/11/12 闭合；D-2（KB §5.4 边界文本）与 R-1（`INVALID_CURSOR` 措辞）上报待裁；两仓库分支已推送；报告 PR #76 已创建（stacked on PR #75）；congition PR #5 已创建（CI `Check formatting` 失败为基线既有）；未改 main | [IMPLEMENTATION-REPORT-0.1.1-2027-01-01.md](../../../result/DEV-TASK-186/IMPLEMENTATION-REPORT-0.1.1-2027-01-01.md) |
| 2027-01-01 | Owner 裁定 R-4（PR #5 的 CI `Check formatting` 基线 rustfmt 漂移）：按选项 B 保持 PR #5 范围不变，不随本任务修基线格式，另立格式修复任务/PR；PR #5（实现）与 PR #76（交付报告）仍未合并、未改 main | [PR #5](https://github.com/Idevance/congition/pull/5) |
| 2027-01-01 | Owner 裁定 R-1=A（维持 400 `VALIDATION_FAILED`，不新增公开码 `INVALID_CURSOR`）、R-2=A（KB §5.4 协议勘误，不动实现）、R-3=A（413 读面测试接受为已知低风险限制）；登记于交付报告 §7.1 | [IMPLEMENTATION-REPORT-0.1.1-2027-01-01.md](../../../result/DEV-TASK-186/IMPLEMENTATION-REPORT-0.1.1-2027-01-01.md) |
| 2027-01-01 | R-2 落实：新增 KB 0.1.2 勘误草案（E-1，§5.4 边界 + §5.2 注记）与评审请求 DEV-REVIEW-170（待复核）；未改实现、未改 0.1.1 原文、未合并 PR、未改 main | [IVP-KB-SERVICE-001-0.1.2.md](../../../protocol/IVP-KB-SERVICE-001-0.1.2.md)；[DEV-REVIEW-170](../../../docs/开发/评审/DEV-REVIEW-170-KB只读线路0.1.2勘误草案-定向复核-请求-2027-01-01.md) |
| 2027-01-01 | 补齐 KB 永久合同测试（G-07 KB `missing_documents_directory_validates_cursor_before_the_empty_page`、G-06 KB 跨 Workspace `cursor_from_another_kb_workspace_is_refused`）；`congition` HEAD → `b3d2b2c`（`kb_read_contract` 11→13 passed）；G-07 KB 缺口闭合；未改实现逻辑、未合并 PR、未改 main | [IMPLEMENTATION-REPORT-0.1.1-2027-01-01.md](../../../result/DEV-TASK-186/IMPLEMENTATION-REPORT-0.1.1-2027-01-01.md) |
| 2027-01-01 | 专家独立复核（Owner 转交）：DEV-REVIEW-170 **APPROVE**（KB 0.1.2 E-1）；PR #5 实现验收 PASS（无业务代码阻塞）；PR #75 READY；PR #76 文档同步后合并；PR #5 合并前需处理基线 CI formatting 门禁；建议合并顺序 PR #75 → PR #76 → PR #5；未合并、未改 main | [DEV-REVIEW-170-独立复核结论-2027-01-01.md](../../../result/DEV-TASK-186/DEV-REVIEW-170-独立复核结论-2027-01-01.md) |
| 2027-01-01 | 按复核意见同步非阻塞文档问题：DEV-REVIEW-170 请求文件 G-07 说明与状态、PR #76 描述测试数 11→13；协议索引/评审索引/结果索引与交付报告 §7.1/§7.1.1 记录复核结论；未改 E-1 正文、未改实现、未合并 | [IMPLEMENTATION-REPORT-0.1.1-2027-01-01.md](../../../result/DEV-TASK-186/IMPLEMENTATION-REPORT-0.1.1-2027-01-01.md) |
| 2027-01-01 | 三个 PR 已按授权顺序全部合并（#75 `00b6f3e6` → #76 `9f62b8bc` → congition #5 `229b4c6b`）；PR #5 合并提交 CI 仍失败（基线 rustfmt，R-4=B）；Owner 确认收尾；文档回填 PR #77 待合并 | [result/DEV-TASK-186/README.md](../../../result/DEV-TASK-186/README.md) |
| 2027-01-01 | Owner 最终裁定（[DEV-决策-038](../决策/DEV-决策-038-KB只读线路0.1.2批准与基线rustfmt暂缓-2027-01-01.md)）：D38-1 KB 0.1.2 由 Draft 批准为 **Approved 0.1.2**（仅更新状态头与 §14，E-1 正文不改；另开小 PR 更新状态）；D38-2 基线 rustfmt 独立修复**暂缓立项** | [DEV-决策-038](../决策/DEV-决策-038-KB只读线路0.1.2批准与基线rustfmt暂缓-2027-01-01.md) |

## 7. 合并收尾（2027-01-01）

| 顺序 | PR | 仓库 | 合并结果 | 合并提交 |
|---|---|---|---|---|
| 1 | #75 | `Idevance/dev-ai-om` | MERGED（base `main`，0.1.1 协议修订 + 审计证据） | `00b6f3e6cc66e421b37d02e00b13c1dfd9b4a656` |
| 2 | #76 | `Idevance/dev-ai-om` | MERGED（PR #75 合并后 base 调整为 `main` 并复核 diff；交付报告 + KB 0.1.2 勘误 + DEV-REVIEW-170） | `9f62b8bc7b1a12b328eedd64370030d9e674d811` |
| 3 | #5 | `Idevance/congition` | MERGED（只读面实现对齐 0.1.1 + 24 项集成测试 + 2 项单测） | `229b4c6b33988e5784915fd66a0ac03e38c5dd5b` |

- `main` 最新：`dev-ai-om` = `9f62b8bc`；`congition` = `229b4c6b`。
- 已知遗留（不阻塞合并，但不得表述为 CI 通过）：`congition` PR #5 合并提交的 `RoomKit Filesystem Unix CI` 仍为 failure，原因是既有基线 rustfmt 漂移（如 `crates/kb-service/src/cut/accept.rs`）；按 Owner 裁定 R-4=B，本任务不扩大范围修复，后续应独立处理基线格式问题。
- 协议文本自合并入 main 起未再改动：0.1.1（三份）与 KB 0.1.2 保持合并时原文，批准/评审状态由协议索引与任务记录承载。0.1.2 于 2027-01-01 获 Owner 批准为 Approved 0.1.2（DEV-决策-038 D38-1）；基线 rustfmt 独立修复按 D38-2 暂缓立项。
