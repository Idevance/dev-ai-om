# DEV-TASK-145 — SEM admin CLI 增量（mint guidance / computer delete）与铸造自检语义收窄

- Status: **Completed（Owner 2026-12-25 验收通过；F-1/F-2 随验收落地；实现快进合入 sem main `c0f775ad`；部署 + 运维清理批次收口轮执行中）**——原 In Review 声明保留于下方声明节——Owner 2026-12-25「135 按照你推荐执行」裁决 ③④ 授权实施；实现代理已交付（2026-12-25，分支 `feat/sem-admin-mint-computer-delete` @ `c0f775a`，基线 `7431a84`，3 提交未 push）；三子项全落：T-1 `admin guidance mint`（模板版本显式必填/凭据 stdin 或参数二选一/输出指纹 only）/ T-2 `admin computer delete`（迁移 0015 审计动作 + dry-run 默认 + FOR UPDATE 锚守卫 + 依赖序删除 17 表 fixture 验证）/ T-3 铸造自检收窄（**两处**宽谓词同口径收窄：install_api + sem-protocol `validate_guidance_shape`；新谓词 `leftover_registered_placeholders` 逐名扫描+点名报错；覆盖边界如实登记）。门禁：Windows 276/0 + Linux 容器 279/0（基线 269/0）+ fmt/clippy 双零；v4 权威模板经 CLI 铸出成功（替换产物零双括号——新久谓词均通过；真机被误拒形态是 v2，见 DEV-REVIEW-145 F-1 勘误）；基线偶发 flaky 一例如实登记（假设经评审代码路径**证伪**——F-2 改判机制未定案，35+ 连跑零复现）。**DEV-REVIEW-145 独立评审 PASS WITH CONDITIONS（0B/0M/2 MINOR，报告 blob @ `b33c26af`）**：F-1 声明勘误（非阻断）、F-2 flaky 改判登记；校正项——runner 双仓镜像校验仍持宽谓词（现役 v4 产物零双括号可正常消费，**跟进项仅在采用 compact JSON 模板前必须完成**）。待 Owner 验收（条件随验收落地）。
- Execution Links: 待派（实现代理；独立评审线照旧）
- Domain: `Idevance/smark-sem`（sem-server admin CLI + 铸造自检谓词）
- 相关任务/协议：[DEV-TASK-135](DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md)（Completed，遗留项归宿本任务）；[IVP-SEM-RUNNER-INSTALL-001](../../../protocol/IVP-SEM-RUNNER-INSTALL-001.md) Approved 0.2.1（占位符封闭集语义权威）

## 1. Objective

三个小增量，单任务交付（同仓同域、代码面相邻）：

1. **T-1 `admin guidance mint`**：经 CLI 铸造 `harness_guidance` 命令——参数 = template_id + version（显式）、目标 computer/runner 定位、operator、TTL（沿用服务函数 `mint_guidance_command` 既有语义与审计链）；输出 command_id（凭据/产物零明文，指纹 only）。动机：真机实测的铸造通道是一次性 helper（SSH 隧道直连服务函数，actor=`dev-task-135-agent`），部署版 SEM 无 mint 面——把已验证能力落为受审计的可信 CLI 面。
2. **T-2 `admin computer delete`**：删除 orphan computer（现状：`8a6a9c25`/`34781894` 惰性行，CLI 无删除子命令）。安全语义：仅允许删除**无 active runner、无未消费注册码**的 computer；默认 dry-run（打印将删除的行与其依赖引用），`--force` 才执行；删除动作进 identity audit 留痕。FK/引用面（runner、enrollment code、audit）须先核对迁移定义，必要时级联规则显式化并在报告说明。
3. **T-3 铸造自检语义收窄**：`install_api.rs` 替换后自检由「禁一切双括号（`contains("{{")||contains("}}")`）」收窄为「**未替换的已注册占位符残留**检测」——逐个扫描注册占位符封闭集的具体 `{{name}}` 形态；含 JSON 示例（相邻闭括号）的模板不再误拒（真机实测 v2 即被此误拒：注册成功但铸不出）。**零协议变更**：协议 0.2.1 语义即「无残留占位符」，本项为实现向已批准协议对齐。

## 2. Scope / Non-goals

- Scope：admin CLI 新增两个子命令 + 铸造自检谓词替换 + 对应测试；`mint_guidance_command`/`register_guidance_template` 服务函数行为不改（T-3 仅改自检谓词）。
- Non-goals：模板库 v1–v3 行的数据清理（归 T-2 同批运维处置或后续裁决，不在代码面）；ops/API 面暴露 mint（另议）；guidance journal `receipt_sent` 标志、redeem/MCP 同基、manifest 版本同步（135 登记态遗留，另行处置）；协议文档任何变更。

## 3. Inputs and constraints

- 输入：INSTALL-001 0.2.1（占位符封闭集 + 铸造语义权威）；[135 result 归档](../../../result/DEV-TASK-135/README.md)（v4 权威模板 + 真机证据 + 误拒实例）；sem main `7431a84`（现部署基线，服务函数与审计链已真机验证）。
- 约束：TB-013 零明文（CLI 输出/审计/日志指纹 only）；admin CLI = 本地可信操作员通道（enrollment 签发先例，无 web 面）；测试覆盖 mint 谓词正反例（含 JSON 示例模板正例、未替换占位符负例）与 computer delete 守卫分支（active runner 拒绝 / 未消费码拒绝 / dry-run 默认）；fmt+clippy+workspace 全测为合并门（项目容器配方照 135/137 先例）。

## 4. Deliverables and acceptance

- 分支 `feat/sem-admin-mint-computer-delete`（或拆分小分支，实现代理按仓库惯例校准）；测试全绿 + fmt/clippy 干净；独立评审 → 修复/复核 → Owner 验收 → squash 合并 main → 部署镜像另行授权（10.1.1.20 可更新，但本任务验收不以部署为门）。
- 验收标准：三个子项各自可独立演示（T-1 铸出与 helper 等价的命令且审计链 actor=操作员；T-2 对 orphan 干跑/实删均正确且守卫分支拒绝非孤儿；T-3 v2 形态模板可铸、缺占位符替换的模板被拒且报出具体占位符名）。

## 5. Dependencies and risks

- 依赖：无外部前置（服务函数已在 main）。
- 风险：computer delete 的 FK 级联误删（以 dry-run 默认 + 守卫 + 迁移核对缓解）；自检收窄后残留占位符漏检（以封闭集逐名扫描 + 负例覆盖缓解——扫描目标集从「任意双括号」变为「已注册占位符形态」，漏检面等于未知形态占位符，报告须如实登记该边界）。
- 授权来源：Owner 2026-12-25 裁决（[135 §11](DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md)）。

## Status log

- 2026-12-25: Owner 裁决 ③④ 立项激活；实现代理派发（控制会话）。
- 2026-12-25: **实现交付**（分支 `feat/sem-admin-mint-computer-delete` @ `c0f775a`，基线 `7431a84`，3 提交未 push；T-1/T-2/T-3 全落；Windows 276/0 + 容器 279/0 + fmt/clippy 双零；scratch 库冒烟全链）。Actor：实现代理；记录：控制会话。
- 2026-12-25: **DEV-REVIEW-145 独立评审 PASS WITH CONDITIONS（0B/0M/2 MINOR）**，报告 + 索引入档 dev-ai-om `b33c26af`。T-3 两处收窄同谓词核证、T-2 FK 图全量交叉核对无遗漏、T-1 TB-013 纪律核证；门禁亲跑与声明逐位一致；CLI 8 路径全复现。条件：**F-1**「v4 = 旧自检必拒形态」声明失实（v4 替换产物零双括号、新旧谓词均通过；真机被拒形态是 v2——代码零影响，提交信息/登记文字勘误随验收落地）；**F-2** flaky 假设证伪改判（该测试 payload 无 detail、扫描短路不触发；机制未定案，35+ 零复现）。校正：runner 双仓镜像校验仍持宽谓词——现役 v4 产物可正常消费，跟进项仅在采用 compact JSON 模板前必须完成（登记为后续小任务候选）。**待 Owner 验收**。Actor：独立评审代理；记录：控制会话。
- 2026-12-25: **Owner 验收通过 → Completed + 执行序列启动**。① **合并**：sem main `7431a84` → **`c0f775ad`**（快进——基线零漂移核实）。② **收口轮已派**：sem 镜像 `git-c0f775ad` 构建 + 部署（迁移 0015 上线）+ **运维批次**（孤儿 computer `8a6a9c25`/`34781894`：revoke 过期码 → `computer delete --force`（dry-run 先行）→ 审计核对；模板 v1–v3 行清库（备份先行 + 在途引用检查））。③ F-1 勘误已由本档声明节修正（「v4 旧自检必拒」表述勘误见 DEV-REVIEW-145）；F-2 flaky 机制未定案维持登记。④ 收口后残留：B3 邀请管理卡对面（已随 155 落地——跨任务核）、无。Actor：Owner；记录：控制会话。
- 2026-12-25: **收口轮完成（部署 + 运维批次零异常；控制会话登记）**。① **部署**：sem 镜像 `idevance/sem-server:git-c0f775ad`（宿主机构建，基座按 Owner 指示 zhcoder `rust:1.100.1-slim-musl-v4` digest 核实一致；**runtime 基座偏差披露**：trixie builder 的 libcrypto 需 GLIBC_2.38 > bookworm 2.36 → runtime 配套改 `debian:trixie-slim`（GLIBC 护栏先例，包装 Dockerfile 仅两行 FROM，源码零改动，冒烟通过））；迁移 **0015 上线**（`_sqlx_migrations` 15/15）；身份锚 `sem-identity-f3ed8b3a` 未变；ERROR=0；runner b3bb2db8 重连心跳流动（boot_id 未变——本机 runner 未重启）。② **运维批次**：孤儿 computer——revoke 两过期码（审计 `2da766c6`/`6ec59f94`）→ dry-run 计划留档 → `--force` 实删各 2 行（审计 `1a1cba53`/`9193f431`，computer.deleted）→ `computer list` 仅剩活机 38695947；模板 v1–v3 删库（备份 `sem-runner_guidance_template-pre145-…dump` sha256 核对，过期票裁定 (b) 不阻断）→ 仅剩 v4 `f8468887`。③ **零影响核验**：活 enrollment/已消费码原样、其余 9 容器零触碰、回滚预案落纸（env 备份回 7431a84 + 模板单表 dump 恢复）。④ **Owner 复核项**：runtime 基座偏差（trixie-slim，护栏先例）；宿主机 ~1.4GB 过渡镜像留存待清理授权；`.env` SEM_COMMIT 顺带校正（2c9cc27→c0f775ad）。**DEV-TASK-145 全链完成**。Actor：收口代理；记录：控制会话。
