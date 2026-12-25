# result/DEV-TASK-141 — Product-wide 人工介入聚合读契约设计

- Task: [DEV-TASK-141](../../docs/开发/任务/DEV-TASK-141-Product-wide人工介入聚合读契约设计.md)
- Authorization: [DEV-决策-020](../../docs/开发/决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md) D20-4（Owner 2026-12-25「go」）——design-only；实现未授权
- Status: **In Progress — 设计候选 V0.3（OD 裁决并入版）已交付（2026-12-25，blob `12ad69cf`）；V0.2 已定向复核 PASS（DEV-REVIEW-145 §10）；六项 OD 已全部裁决（DEV-决策-021/022）；待 Owner 整体确认（AC-06）+ 租户节 delta 定向核验（V0.3 §8-8）；实现未授权**
- Working mode: 仅主线（main 直接小提交）；无分支/PR

## Artifacts

| Artifact | Purpose | Source / provenance | Status |
|---|---|---|---|
| [Product-wide 人工介入聚合读契约设计候选 V0.3](../../docs/设计/Product-wide人工介入聚合读契约-设计候选-V0.3.md) | **OD 裁决并入版**（非新条件整改；前置 = V0.2 定向复核 PASS，结论显式继承）：并入 [DEV-决策-021](../../docs/开发/决策/DEV-决策-021-DEV-TASK-141聚合读契约OD裁决-2026-12-25.md)（**D21-1** 租户级读面立项 → §3.5 扩写为正式设计节：`GET /v1/pm/human-attention`，数据集 = `Visible(caller)` 全集、同一 `project_visibility_predicate` 判定点逐字复用（DEV-REVIEW-145 §5-2 已验证）、同四表投影零新状态、同键集分页、payload 新增 Product 归属派生字段（`product_id`/`product_name`，`core.product` + 既有 Product–Project association 派生）、回复同 REST 零改造、授权面差异如实列载（§3.5.7）、交付排期随实现授权任务确定；**D21-2** 分页 UI 组件口径 → §3.4 注记：优先复用 `src/components/ui/pagination`（reka-ui 已在依赖），前端实现约束非 API 契约变更）与 [DEV-决策-022](../../docs/开发/决策/DEV-决策-022-DEV-TASK-141聚合读契约OD裁决二-2026-12-25.md)（**D22-1** 同任务落地 → §2.4 注记；**D22-2** design approval 入队、**D22-3** 链接字段不去重 → §3.1 注记；**D22-4** 命名 `human-attention` → §3.2 标注）；§7 原 OD 表保留历史 + 表后裁决标注块（六项 OD 全部裁决完毕）；§8 增第 8 项（继承已验证机制 + delta「实现授权前的定向核验范围」：数据集边界/Product 归属派生字段/授权面差异）；零新增状态存储/授权分支/回复端点 | V0.3 更新执行会话 2026-12-25，dev-ai-om main 提交 `56d48a2e`，候选 blob `12ad69cf9910834825c5181e8a589791ccce8ef8`；底稿 = V0.2 blob `21fb756f`（原文未动）；落笔前 ls-remote 复核两实现仓库远端默认分支 ref 未变（ai-pm master `277ff0b1` / frontend main `9ce399b0`），钉值未复检未改动；不引入新源码论断（全部复用 V0.2 已核验机制与 DEV-决策-021 登记时核验）；dev-ai-om 落笔时 main `2497ac82` | DRAFT — OD 裁决并入版；待 Owner 整体确认（AC-06）+ 租户节 delta 定向核验（§8-8）；实现未授权 |
| [Product-wide 人工介入聚合读契约设计候选 V0.2](../../docs/设计/Product-wide人工介入聚合读契约-设计候选-V0.2.md) | V0.1 评审条件整改版（DEV-REVIEW-145 §8）：**MINOR-1（强制）**§0/§4 普适命题收窄为「可见性门 + 人工决策通道门按构造必然通过」+ 两条继承性拒绝路径如实披露（检查③治理级回复门：needs_approval 非 Lead/Approver 403，interaction.rs blob `baec9949` L1015-1026；检查⑤清扫间隙瞬态 Conflict）+「零改造复用既有 REST」结论不变 + Inbox UI 呈现含义登记（留前端任务）；NOTE-2 游标 NULL 编码实现期定义声明、NOTE-1 clamp 数值归属澄清、NOTE-3 分化点并入；§0 变更摘要逐条对应评审；零新增字段/端点/授权分支 | V0.2 整改执行会话 2026-12-25，dev-ai-om main 提交 `3c29ab02`，候选 blob `21fb756fadd2788c71a41b93ea7b9c81a57987e1`；整改底稿 = V0.1 blob `26044f22`（原文未动）；全部后端/前端钉值与 V0.1 相同未改（DEV-REVIEW-145 §2 已逐一比对一致；落笔前复核两实现仓库远端默认分支 ref 未变）；dev-ai-om 落笔时 main `62c0ee3d` | 历史 — V0.1 评审条件整改版；**定向复核 PASS（2026-12-25，DEV-REVIEW-145 §10，blob `21fb756f` 三方 pin 相符）**；由 V0.3 裁决并入版取代（见上行），blob 未改动 |
| [Product-wide 人工介入聚合读契约设计候选 V0.1](../../docs/设计/Product-wide人工介入聚合读契约-设计候选-V0.1.md) | 初版候选：现状核验、可见性枚举谓词（现行授权/实现谓词/目标态三层）、聚合端点候选契约（对象模型/分页/payload/一致性）、回复复用闭合论证、deadline 事实契约、缺口登记 GAP-1…6、开放决策 OD-1…6、评审要求 | 设计执行会话 2026-12-25，dev-ai-om main 提交 `2934b431`，候选 blob `26044f22205a985b6921a35a1c13455dff0c834f`；源基线 ai-pm `origin/master@277ff0b1` + ai-pm-frontend `origin/main@9ce399b0`（blob 清单见候选「源基线」节）；dev-ai-om 落笔时 main `3d599a35` | 历史候选 — blob 未改动；经 DEV-REVIEW-145 评审 PASS WITH CONDITIONS 后由 V0.2 整改版取代（见上行） |
| MINOR-2 移交增注（3 处，2026-12-25，提交 `423b57ef`） | 上游陈旧实现状态陈述的带日期增注（只加不改）：① [DEV-决策-020](../../docs/开发/决策/DEV-决策-020-DEV-TASK-139设计验收与四区IA裁决-2026-12-25.md) 文末「增注（2026-12-25，事实底座更新）」——D20-4「现行授权仅 IV-ACCESS-001」为登记时教义口径陈述，owning-Team 可见性已在 master 现行谓词生效，六项裁决不变；② [IA 基线 V0.2 §13.3-3](../../docs/设计/Product-centric前端信息架构-设计候选-V0.2.md) 增注——「Team-scoped Project 可见性未实现」陈述性陈旧已确认，约束本体不变；③ [Team 全域基线 V1.2 §7](../../docs/设计/Idevance-AI-知识-与-访问-基线-V1.md) 增注——§3.1/§7/§8/§10「无 team_id / 分支未合并」实现状态句相对 master 已陈旧，目标架构基线定位不变、原句保留 | V0.2 整改执行会话 2026-12-25，dev-ai-om main 提交 `423b57ef`（3 files，+9/-0）；依据 DEV-REVIEW-145 MINOR-2 处置建议与 §3-5/§3-6/§3-7 核验（TEAM-COLLAB 迁移 0063 + TrustedHuman 支经 PR #55 / 提交 `44bd2be6` 于 2026-12-13 合入 ai-pm master） | 完成 — 移交路径落地；六项裁决与各基线授权定位不变 |
| [DEV-REVIEW-145 独立评审报告](../../docs/开发/评审/DEV-REVIEW-145-Product-wide人工介入聚合读契约设计-独立评审报告-2026-12-25.md) | 候选 V0.1 独立评审：verdict **PASS WITH CONDITIONS**（0 BLOCKER / 0 MAJOR / 2 MINOR / 3 NOTE）；§1.4 TEAM-COLLAB 已合入 master 发现独立证实为真；MINOR-1 回复闭合命题收窄（needs_approval 治理回复门披露）；MINOR-2 上游陈旧陈述移交；评审请求 blob `d1534268`（提交 `b1469115`，控制会话补登） | 独立评审会话 2026-12-25（fresh session，与候选作者/前序评审会话无关）；评审读基线 dev-ai-om main `a6fc4412`→`9906dee4`（评审期间并发推进，候选/任务 blob 未变）；复核源基线同候选（ai-pm `origin/master@277ff0b1` + ai-pm-frontend `origin/main@9ce399b0`，blob 逐一比对一致） | 完成 — V0.2 已按 §8 修订条件整改交付；按报告 §9 做定向复验即可，无需整轮重审 |

## Source audit baseline（钉时 2026-12-25）

- `Idevance/ai-pm`：`origin/master` = `277ff0b1922eb575d683e40dbe50e9477ebc1f26`（2026-12-23）；全部后端结论钉该 ref 的精确 blob（候选「源基线」节 15 项，含 migrations 0001/0010/0038/0040/0047/0063/0075）。本地检出 `7aa72993`（fix 分支）未采用为基线。
- `Idevance/ai-pm-frontend`：`origin/main` = `9ce399b05291d66b3281a7ecc4f4c9f8fff66037`；4 个前端 blob。
- 关键实现事实（全部 blob 实证，详见候选 §1）：per-project 读面全部经 `require_project_visible`（`support.rs` blob `e37d4d83`）→ `project_visibility_predicate`（`authz.rs` blob `db90d685`，TrustedHuman = owning Team 有效人类成员 / ExplicitGrant = 显式 project_member 行）；队列三腿 = `delivery.task_waiting`（活跃）/ `delivery.task_interaction`（pending）/ `governance.review_approval` + `design.design_approval`（pending），无分页；回复端点 `POST /v1/pm/interactions/{interaction_id}/responses`（blob `0d4e7ac2`）门链与 Project UI 上下文无关。
- **重大发现（候选 §1.4）**：TEAM-COLLAB Greenfield（迁移 0063 blob `9aa154f7`：`core.project.team_id NOT NULL` + 同租户复合外键）已于 2026-12-13 经 PR #55（提交 `44bd2be64838032f409708d817d80c7959c0ded3`）合入 master；TrustedHuman Team-wide 人类可见性已在 master 强制执行。[Team 全域基线 V1.2](../../docs/设计/Idevance-AI-知识-与-访问-基线-V1.md)（blob `2bcf7f1b`）§7/§10 实现状态陈述相对 master 已陈旧（授权语义「目标架构基线」标注不变）；IV-ACCESS-001（Approved）Product 成员方向未落谓词分支——候选登记为 GAP-2 + OD-3。

## Verification status

- Source audit: completed（设计执行会话独立取证，全部结论带精确 blob；`git ls-tree` / `git cat-file -p` / `git grep`，MSYS 未用 `git show rev:path`）。
- Independent review: **completed（2026-12-25）**——DEV-REVIEW-145 verdict PASS WITH CONDITIONS（0 BLOCKER / 0 MAJOR / 2 MINOR / 3 NOTE）；V0.2 整改条件见报告 §8（MINOR-1 修订为强制条件；MINOR-2 移交控制会话/Owner，不阻塞候选）。（评审要求见候选 §8。）
- V0.2 rectification: **completed（2026-12-25，提交 `3c29ab02`，blob `21fb756f`）**——MINOR-1（强制）命题收窄 + 两条继承性拒绝路径披露 + Inbox UI 呈现含义登记；NOTE-1/2/3 一句话级顺带落实；MINOR-2 移交增注三处落地（提交 `423b57ef`）；零新增字段/端点/授权分支。
- Targeted re-verification: **completed — PASS（2026-12-25）**（DEV-REVIEW-145 §10：MINOR-1 收窄保真 / MINOR-2 三处增注 / 杂散文件事故闭环 / 状态一致，全部 CLOSED；报告 §10.5 结论：候选 V0.2 blob `21fb756f` 可呈 Owner 裁决 OD-1…6）。
- OD rulings: **completed（2026-12-25）**——六项 OD 全部裁决（[DEV-决策-021](../../docs/开发/决策/DEV-决策-021-DEV-TASK-141聚合读契约OD裁决-2026-12-25.md) D21-1 租户级立项 / D21-2 分页 UI 组件口径；[DEV-决策-022](../../docs/开发/决策/DEV-决策-022-DEV-TASK-141聚合读契约OD裁决二-2026-12-25.md) D22-1 谓词支同任务落地 / D22-2 design approval 入队 / D22-3 链接字段不去重 / D22-4 命名 `human-attention`），已并入候选 V0.3。
- Owner confirmation: pending（AC-06：候选 V0.3（裁决并入版）待 Owner 整体确认后方作为实现授权任务输入；不再有遗留开放决策）。
- V0.3 delta targeted verification: pending——租户级节 delta（数据集边界 / Product 归属派生字段 / 授权面差异）为「实现授权前的定向核验范围」（V0.3 §8-8）；其余内容继承 V0.2 已验证机制（同谓词复用/同四表投影/同 REST 回复/同分页）。
- Implementation authorization: **not granted**.
- 并发推进披露：DEV-TASK-140 线在 2026-12-25 高频推进（V0.1 落笔时 main `3d599a35`；V0.2 落笔时 main `62c0ee3d` 含其 V0.13 评审随迁提交）；本任务对其仅只读引用、用钉时 + 委托其任务文档表述，未修改其任何文件。

## Related

- 上游基线：[Product-centric 前端信息架构设计候选 V0.2（已验收）](../../docs/设计/Product-centric前端信息架构-设计候选-V0.2.md)（§13.3-2/3/4 设计约束的落实）；[DEV-REVIEW-144 独立评审报告](../../docs/开发/评审/DEV-REVIEW-144-Product-centric前端信息架构设计-独立评审报告-2026-12-24.md)（取证方法参照）
- 授权依据：[IV-ACCESS-001](../../docs/治理/决策/IV-ACCESS-001-Product-成员访问关联-Project-2026-12-23.md)（Approved）；AGENTS.md §1.5
- 协议关联：`protocol/IVP-AI-PM-MCP-001.md`（Draft 0.1.0——本契约为 REST 人类读面，不触碰 MCP 工具面；候选 GAP-6 登记）
