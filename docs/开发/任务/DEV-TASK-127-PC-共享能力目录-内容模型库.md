# DEV-TASK-127 — PC 共享能力目录内容模型库（Idevance/congition）

- Task ID: `DEV-TASK-127`
- Goal: `DEV-GOAL-001`
- Type: `IMPLEMENTATION + VALIDATION + REVIEW + DOCUMENTATION`
- Status: **Completed**（Owner 最终验收：2026-12-23；技术交付、独立评审与证据归档均已完成）
- Authorization: **Authorized** — Owner 于 2026-12-23 会话指示「创建任务并且实施，项目是 D:\projects\congition」；设计依据见授权来源
- Last Updated: `2026-12-23`
- Owner: Idevance 项目 Owner（本会话为控制会话兼执行方，经 Owner 明确指示）
- Execution Links: `Idevance/congition` 分支 `feat/pc-catalog-task-127`（`3fc8454c1f28…` 实现 + `3cd5588fec5c…` 评审修复，快进合并）；main `4cfb019dc68e…`（复核 NOTE 小修）；CI run `51296176622` success；无 PR（gh PAT 建权不足，兜底见 §9/实施报告）
- Result Directory: `result/DEV-TASK-127/` — 见 [Task result archive rule](README.md#task-result-and-evidence-archive)
- Related Requirements / Work Items / Milestones / WorkPackages: [DEV-决策-015](../决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md)（§5 需求、D15-7、D15-8）、[TB-016](../../治理/技术-决策-基线-登记册.md)、[PC 共享能力目录设计输入候选 V0.1](../../认知/PC-共享能力目录-设计-输入-候选-V0.1-2026-12-23.md)
- Source baseline:
  - `Idevance/dev-ai-om` main `1f778d1e`（2026-12-23）：设计输入候选 V0.1（引入提交 `4e85aa36`）、DEV-决策-015、TB 册 TB-001…TB-016、协议目录
  - `Idevance/congition` main `3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5`（2026-12-23 与 origin/main 一致）：仅 `crates/cognition-fs`；workspace edition 2024、MSRV 1.94、`unsafe_code=deny`、CI 门禁 fmt/clippy(-D warnings)/test
  - 种子条目证据仓库（只读引用）：`Idevance/infra` main `172feb92`、`Idevance/deploy` main `dd3f8fe`、`Idevance/ai-pm-frontend` main `12cd413`、`Idevance/ai-pm` `82529535`

## 1. Objective

在 `Idevance/congition` 新增 workspace 成员 crate `pc-catalog`，实现 PC 共享能力目录的**内容模型层**：条目文档模型（Markdown 正文 + 受限 YAML 风格 front matter）、结构校验（枚举封闭 + 条件规则 + D15-4 非 TLS 引用告警）、`INDEX.md`「共享能力」分区的确定性渲染/拼接/回读，以及基于既有 `cognition-fs` Workspace 的目录加载器；并以设计输入候选 V0.1 §7 种子清单为内容落 `fixtures/seed/` 夹具（明确标注 DRAFT/迁移语义）。完成后：crate 进入 workspace 门禁（fmt/clippy/test）双平台验证通过，种子夹具全量通过校验，PR 合并回 congition main，本任务在 dev-ai-om 完成登记与证据归档。

本 crate 是 TB-016 所指「共享能力目录」的第一块可复用地基；**它不是 PC 服务本体**——不含 CUT 消费、提案/审批/发布治理、Git commit/push、数据库或任何服务 API。

## 2. Scope

### 2.1 上下文基线（认知加载披露）

本任务实际读取并受其约束的来源（均在 Source baseline 所列提交实读）：

- [KB / PC / ProjC 独立重构架构基线 V1](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md)（Owner 已确认）：三独立权威、Markdown+Git 规范、§16.1 文件操作边界、禁止第四权威/共享认知对象模型
- [PC 共享能力目录——设计输入候选 V0.1](../../认知/PC-共享能力目录-设计-输入-候选-V0.1-2026-12-23.md)（DRAFT）：§4 候选对象模型（字段表、类别/约束/状态枚举、§4.4 索引分区）、§7 种子清单、§9 开放决策 SC-01…09
- [DEV-决策-015](../决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md)：D15-3（分层权威）、D15-4（禁环境绝对 URL）、D15-7/D15-8
- [技术决策基线登记册](../../治理/技术-决策-基线-登记册.md) TB-001…TB-016（种子条目 mandatory 依据）
- [PC V1 服务设计候选](../../认知/PC-V1-服务-设计-候选-2026-12-17.md)（DRAFT）§4.2/§5.3（ID 不透明、front matter 草样方向——均未冻结，本 crate 参数化承载，不抢答）
- `Idevance/congition` AGENTS.md 与 `crates/cognition-fs` 公共 API（Workspace/permit/Revision/错误类型/限额常量；tests/common 辅助模式）
- [认知加载策略](../../认知/加载-策略.md)、[认知内容编写规范](../../认知/编写-规范.md)（证据/状态表述纪律）

### 2.2 Implementation

1. workspace 注册：`Cargo.toml` members 增 `crates/pc-catalog`；crate `edition.workspace`/`rust-version.workspace`/`[lints] workspace = true`。
2. **条目模型**：`Category`（service/sdk/component/package/infrastructure/method）、`Constraint`（mandatory/prefer_reuse/optional）、`Status`（available/designated/deprecated）封闭枚举；`CatalogEntry` 字段对齐候选 §4.2：id、name、summary、category、provider、constraint、status、tb_ref（条件）、replaced_by（条件）、evidence_commit（条件）、verified_date（可选）+ Markdown 正文。
3. **受限 front matter 解析器**（零新增外部依赖）：`---` 围栏、`key: value` 单行标量、可选双引号转义、CRLF 容忍、未知键/重复键/坏键名/坏行拒绝；正文为围栏后全部内容。
4. **结构校验**：mandatory ⇒ tb_ref 匹配 `^TB-[0-9]+$` 且非 mandatory 禁带；deprecated ⇒ replaced_by 必填且非 deprecated 禁带；available ⇒ evidence_commit 必填；evidence_commit 为 7–64 位小写 hex；verified_date 为真实日历日；id 匹配 `^[A-Za-z0-9][A-Za-z0-9._-]{7,63}$`；name ≤120 / summary ≤200 / provider ≤120 字符；`http://`（非 TLS）在 front matter 值或正文出现 → 告警（D15-4 机械子集，文档注明局限）。
5. **INDEX 分区**：`<!-- pc-catalog:shared-capabilities begin/end -->` 标记块内 Markdown 表（名称/类别/一句话/约束/状态/ID，`|` 转义），按 (类别序, name 字节序, id) 稳定排序；提供 render / splice（替换或追加）/ parse（回读行）。
6. **加载器**：`load_catalog` 基于 `cognition-fs` Workspace（read/list 分页 + permit 纪律），逐 `.md` 解析校验，按文件收集错误（基础设施错误向上传播），返回 entries + warnings + file errors；不复制 cognition-fs 职责，不复刻其任何安全边界。
7. **种子夹具** `fixtures/seed/`：候选 §7 全部 13 条 + 2 条 method 示例（TB-002、TB-006），每条含证据 commit 与核验日期；`user-label` 为 `designated`；vditor/PostgreSQL/Redis 为 `optional`；文件头注释与正文声明「种子语料 DRAFT，PC 内容仓库建立后迁移」。
8. **测试**：解析器/校验正反例、渲染确定性、splice 插入与替换、分区回读 round-trip、加载器（tempdir + cognition-fs 写入后加载，含坏文件）、种子夹具全量校验。

### 2.3 Documentation

- crate `lib.rs` 顶部文档：定位（内容模型层）、与 cognition-fs 边界、格式规范（front matter 键表 + 校验规则）、种子夹具语义、未决事项指引（SC-01/02/04/05/07/08 指回设计输入候选）。
- dev-ai-om 侧：本任务文件、任务索引/看板登记、`result/DEV-TASK-127/` 证据归档、独立评审记录（`docs/开发/评审/DEV-REVIEW-127-*` 惯例）。

## 3. Non-goals

- PC/KB/ProjC 服务本体、CUT 消费、提案/审批/发布治理、Git commit/push 机器、数据库、迁移、服务 API/HTTP/MCP 面。
- `/mcp`、Domain Context、任何协议文档与线路变更（SC-03 属独立流程）；PC 内容 Git 仓库创建（Owner 的 GitHub 动作）；目录内容的正式写入（SC-08 待派发）。
- SC-04（designated 命中处置）、SC-05（optional 升强制）、SC-07（跨 Product 引用）等 Owner 待决事项——crate 以参数与文档注记承载，不实现任何倾向。
- ai-pm、ai-pm-frontend、infra、deploy 及其他仓库的任何代码/配置变更。
- 不引入新外部依赖（serde_yaml/toml/uuid/ulid 等一律不加）；不写 `unsafe`；不建 deny.toml/rustfmt.toml/clippy.toml。

## 4. Inputs and constraints

- 输入即 §2.1 所列文档与基线；种子条目的事实以候选 §7 及其证据提交为准，写入夹具时逐条带 evidence_commit 与 verified_date=2026-12-23。
- **TB-016 合规声明（新建理由）**：已查共享能力目录——目录本身尚不存在（本任务即其第一块地基），无既有条目可覆盖「目录内容模型库」能力；故新建，符合 D15-7「确需新建的须写明所查条目与新建理由」。
- 约束：congition workspace 既有门禁（fmt/clippy `-D warnings`/test、`unsafe_code=deny`、MSRV 1.94、roomkit 依赖钉 `ad391b9` 不动、新依赖须论证零新增传递图——本任务直接零新增）；dev-ai-om 仅主线小步提交、显式路径 add、写前 fetch；不并行写同一文件。
- 执行环境事实：CI 仅 Linux 单 job（PR→main 触发）；Windows 门禁靠本地验证；Linux 容器配方见任务状态日志。

## 5. Deliverables

1. `Idevance/congition` PR：新 crate `crates/pc-catalog`（model/frontmatter/entry 校验/index/loader + 文档）+ workspace members 更新 + Cargo.lock。
2. `crates/pc-catalog/fixtures/seed/`：15 条种子条目 + 全量校验测试。
3. 测试套件全绿（Windows 本地 + Linux 容器 + CI）；fmt/clippy 干净。
4. 独立评审请求与结果记录（`docs/开发/评审/`，评审者独立于作者）；评审发现闭环证据。
5. `result/DEV-TASK-127/README.md` 及证据文件（源 SHA、双平台测试输出摘要、CI run、评审结论）。
6. dev-ai-om 任务索引与看板状态同步。

## 6. Verification baseline

- Source baseline：见文件头。执行前执行方复核 congition 工作区干净且 main == origin/main。
- Behavior/contract baseline：cognition-fs 现有行为（permit/revision/错误/限额）不被本任务改动；workspace 既有测试全数保持绿。
- Test baseline：基线命令 `cargo fmt --all -- --check`、`cargo clippy --workspace --all-targets -- -D warnings`、`cargo test --workspace`；基线状态 = congition main `3cb4b9b8` CI 绿（Task 05 收尾）。
- Coverage matrix：正常路径（合法条目解析/校验/渲染/加载）Applicable；错误路径（每条校验规则正反例、解析器各失败形态、加载器坏文件）Applicable；边界（长度上限、hex/日期/ID 格式边界、`|` 转义、CRLF）Applicable；状态转换 N/A（无生命周期机）；权限/安全 N/A（只读加载、无认证面）——但 cognition-fs permit 纪律必须被遵守并测试引用；并发 N/A（单写者模型外置）；构建/发布检查 = workspace 三门禁 + 双平台。
- Exit criteria：三门禁双平台全绿；种子夹具全量通过且断言覆盖 §7 关键现状（designated/optional/mandatory+tb_ref）；CI run 绿并留档。
- Baseline provenance：2026-12-23 实读（dev-ai-om `1f778d1e`、congition `3cb4b9b8`）；未访问运行时环境。

## 7. Acceptance criteria

- [x] `pc-catalog` crate 合入 congition main（快进合并；gh PAT 无法建 PR 的兜底已按 §9 授权边界执行），workspace 三门禁全绿，CI run `51296176622` success 留档。
- [x] 候选 §4.2 字段表全部落地为模型字段 + 校验规则，且每条规则有正反例测试。
- [x] INDEX 分区渲染确定性（同输入同输出）与回读 round-trip 测试通过。
- [x] 加载器基于 cognition-fs 且其 permit/revision 纪律未被绕过或复制；坏文件按文件收集错误。
- [x] 种子夹具 ≥15 条，覆盖候选 §7 全部行 + 2 条 method 示例；user-label=designated、vditor/PostgreSQL/Redis=optional、TB 覆盖项=mandatory 带 tb_ref；全量校验测试通过。
- [x] 零新增外部依赖（Cargo.lock 除 path 成员外无新增节点，+9 行实证）；无 `unsafe`。
- [x] crate 文档声明：非 PC 服务本体、SC 开放事项不抢答、种子语料迁移语义、D15-4 告警局限。
- [x] 独立评审（非作者）完成：Round 1 PASS WITH CONDITIONS（F-01…F-11）→ 修复 `3cd5588f` → 同评审者定向复核 **PASS** 全 CLOSED；N-1/N-2 以 main 小修 `4cfb019d` 闭环；记录归档。
- [x] `result/DEV-TASK-127/` 归档完整（精确 SHA、测试计数、CI 链接、评审结论）；任务索引/看板同步。
- [x] 残余未知显式列出（Windows CI 缺位 → 以本地验证替代并注明；ID 编码/布局/引用格式仍属 PC 设计开放项；scan_truncated 无夹具测试已披露）。

## 8. Dependencies and risks

- Dependencies：DEV-决策-015（D15-7/D15-8）、设计输入候选 V0.1、TB-016、congition cognition-fs 既有基线（Task 00–05 已合并）。无未满足前置。
- Risks / blockers：宿主 Windows 工具链版本可能低于 1.94（缓解：Docker 容器验证，本 crate 无平台特定代码）；手写解析器的格式争议（缓解：格式是本 crate 规范而非通用 YAML，严格规格 + 正反例测试 + 评审确认）；种子条目证据 commit 为短 SHA（缓解：夹具字段允许 7–64 hex，正文记录完整来源指向）。

## 9. Authorization boundary

- Authorized actions：在 `Idevance/congition` 建 feature 分支、新增 `crates/pc-catalog` 及测试/夹具、更新 workspace members 与 Cargo.lock、本地与容器内构建测试、推送分支、创建 PR、CI 观察；在 `Idevance/dev-ai-om` 主线登记任务/看板/结果归档/评审记录（小步提交）。
- Prohibited actions：合并 PR 前的任何生产分支直写；改动 cognition-fs 既有代码与其测试；协议文档/`/mcp`/ai-pm 变更；创建远端内容仓库；发布/部署/密钥/破坏性操作；SC-04/05/07 裁决代行。
- Authorization source：Owner 2026-12-23 指示「创建任务并且实施，项目是 D:\projects\congition」；设计依据 DEV-决策-015 D15-7/D15-8 + 设计输入候选 V0.1 + TB-016。
- Stop conditions：congition 远端分叉或工作区不干净且无法无损恢复；workspace 既有测试在未触碰文件上转红；评审发现架构级冲突（如 crate 被认定构成「第四权威」风险）；Owner 撤回指示。

## 10. Execution and evidence

| Date | Actor | Activity / transition | Evidence |
|---|---|---|---|
| 2026-12-23 | 控制会话 | 任务创建并激活（Proposed→In Progress·Authorized，Owner 会话指示）；登记索引/看板 | 本文件；dev-ai-om main `9ff0c5c2` |
| 2026-12-23 | 控制会话（执行） | congition 分支 `feat/pc-catalog-task-127` 提交实现 `3fc8454c`（crate + 15 条种子夹具 + 测试） | congition `3fc8454c1f282641007921fa1a65458fc84e9a36` |
| 2026-12-23 | 控制会话（执行） | 双平台门禁自验全绿（Windows rustc 1.100.1 + Linux 容器 uid 1000；fmt/clippy/test 31 套件） | 实施报告 §3 |
| 2026-12-23 | 控制会话 | 推送分支；gh PAT 建权不足（GraphQL 403/REST 422），按 §9 兜底改走「评审后快进合并」；登记评审请求 | dev-ai-om `b8ef64c7`；[评审请求](../评审/DEV-REVIEW-127-PC-共享能力目录-内容模型库-评审-请求-2026-12-23.md) |
| 2026-12-23 | 独立评审代理 | Round 1：**PASS WITH CONDITIONS**（F-01 MAJOR + F-02…F-11），评审人独立复跑 Windows 门禁 | [逐字存档 Round 1](../../../result/DEV-TASK-127/DEV-REVIEW-127-评审记录-逐字存档-2026-12-23.md) |
| 2026-12-23 | 控制会话（执行） | 修复轮 `3cd5588f`（F-01…F-09 closed、F-10/F-11 addressed、+8 测试）；双平台门禁复验全绿 | congition `3cd5588fec5c784663d5938a514d923f8bef1ee4` |
| 2026-12-23 | 独立评审代理 | 定向复核：**PASS**，F-01…F-11 全 CLOSED；新 NOTE N-1/N-2 | 逐字存档 Re-Review |
| 2026-12-23 | 控制会话（执行） | 快进合并至 congition main；N-1/N-2 小修 `4cfb019d`；main CI run `51296176622` **success** | congition main `4cfb019dc68e16a24d22d857da4e26b599bd5d46`；CI run 链接见实施报告 |
| 2026-12-23 | 控制会话 | 评审结果归档 + result/DEV-TASK-127 归档 + 本任务状态 In Progress→In Review | dev-ai-om 提交（见状态日志）；[评审结果](../评审/DEV-REVIEW-127-PC-共享能力目录-内容模型库-独立-评审-结果-2026-12-23.md) |
| 2026-12-23 | Owner | **最终验收通过**；DEV-TASK-127 状态 In Review → Completed。验收仅覆盖 `pc-catalog` 内容模型/验证/加载能力，不接受 DRAFT 种子内容为正式目录，不裁决 SC-04/SC-05，也不授权 PC Service 实现 | Owner 明确确认：「确认」；本次会话记录 |

## 11. Status log

- 2026-12-23: Created as **In Progress / Authorized**（非 Proposed 起步：Owner 同会话先确认需求与落位（DEV-决策-015）后明确指示「创建任务并且实施」，创建即激活）。Actor：控制会话。
- 2026-12-23: In Progress → **In Review**（实现合并 congition main `4cfb019d`、独立评审最终 PASS、result 归档完成；全部技术验收标准已勾验）。Actor：控制会话。
- 2026-12-23: In Review → **Completed**（Owner 最终验收通过）。验收边界：接受 `pc-catalog` 内容模型、校验、INDEX 处理与加载能力；不将 15 条 DRAFT 种子语料升格为正式 PC 目录内容；不裁决 SC-04/SC-05/SC-08；不构成 PC Service 实现授权。Actor：Owner（确认）/控制会话（登记）。

## 12. Completion / closure

全部验收标准已满足（§7 全勾）：实现合并（congition main `4cfb019dc68e16a24d22d857da4e26b599bd5d46`，CI run `51296176622` success）、独立评审两轮闭环（最终 PASS）、证据归档于 [result/DEV-TASK-127/](../../../result/DEV-TASK-127/README.md)。**Owner 已于 2026-12-23 明确最终验收通过，任务状态正式为 Completed。** 本次验收仅覆盖 `pc-catalog` 技术交付，不代表正式目录内容发布，不裁决 SC-04/SC-05/SC-08，也不授权 PC Service 实现。
