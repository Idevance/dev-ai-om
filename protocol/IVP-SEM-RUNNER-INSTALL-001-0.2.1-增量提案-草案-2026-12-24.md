# IVP-SEM-RUNNER-INSTALL-001 0.2.1 增量提案草案（`download_failed` reason_code）

- 状态：**Draft（提议中）——待 Owner 批准**。本文件不是协议记录，不构成对 [IVP-SEM-RUNNER-INSTALL-001](IVP-SEM-RUNNER-INSTALL-001.md) **Approved 0.2.0**（blob `d1fcba69`）的变更，也不构成实现/部署授权。批准后由控制会话按协议演进流程合并入协议记录（§5.4 注册表 + §12 一致性测试 + §15 变更历史「0.2.1（批准合并）」行 + 版本头）并同步目录
- 版本：`0.2.1（提案）`（基于 Approved `0.2.0`）
- 创建日期：`2026-12-24`
- 提出来源：[DEV-TASK-135](../docs/开发/任务/DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md) 修复轮（DEV-REVIEW-142 F-1②）——三端随分支注记的 provisional 注册呈报材料：sem `docs/install-channel-fix-round-notes.md`（blob `cb6c2841` @ `981c56a`）、smark-window-runner 同名文件（blob `9c066362` @ `700c664`）、smark-linux-runner 同名文件（blob `643e46a6` @ `aa4bfb5`）
- 依据评审：[DEV-REVIEW-142 实现独立评审](../result/DEV-TASK-135/DEV-REVIEW-142-实现独立评审-2026-12-24.md)（blob `c0b1ca52`，F-1 MAJOR）+ [定向复核](../result/DEV-TASK-135/DEV-REVIEW-142-定向复核-2026-12-24.md)（blob `f95426f2`，F-1 四子项 CLOSED）
- 提供方负责人：Idevance/sem（sem-server）
- 消费方负责人：Idevance/smark-window-runner、Idevance/smark-linux-runner
- 关系协议：[IVP-SEM-RUNNER-DATA-001](IVP-SEM-RUNNER-DATA-001.md)、[IVP-SEM-RUNNER-IDENTITY-001](IVP-SEM-RUNNER-IDENTITY-001.md)（零触碰）
- 记录：控制会话（汇总呈报 Owner）

## H.0 增量总览与演进合规

按 INSTALL-001 §10 版本与兼容性规则的逐项合规判定：

| 增量 | 类型 | §10 判定 |
|---|---|---|
| reason_code 注册表新增 `download_failed`（phase = `download`，仅 `harness_install`） | 闭集枚举加值 | **minor**（0.1.0 §5.4 已声明「新增值随协议修订演进」；同 0.2.0 reason_code ×5 先例）；发布次序约束见 H.4 |
| `hash_mismatch` 保持 `verify` 专属 | 既有语义零改动（澄清成文） | — |
| `path_outside_root` 的 download/verify 配对 | 既有语义零改动 | — |
| `harness_guidance` / `harness_discovery` 的 reason_code 面 | 零改动（`download_failed` 不进 guidance 侧；`harness_discovery` 仍不可 failed） | — |
| `command_kind` / `phase` 词表 / 端点家族 / 状态机 / 单槽 / 凭据纪律 | **零改动** | — |

## H.1 缺口（问题陈述）

Approved 0.2.0 §5.4 reason_code 闭集中，`download` 相位**没有失败码**：`hash_mismatch` 仅配 `verify`；`path_outside_root` 是越界拒绝语义，不是下载失败语义。而 §5.3 规定相位次序为 `download → verify → install → configure → validate`——下载失败（网络不可达/超时、`download_url` 守卫拒绝、下载事务失败）时，Runner 没有合法的 `(phase, reason_code)` 配对可用于上报 `failed` 终态。

实现后果（DEV-REVIEW-142 F-1，MAJOR，三端实证）：Runner 把 download 失败误标 `hash_mismatch`@`download`——注册表配对违规；linux 端 `assert_reportable` panic、window 端异常路径使终态结果永远无法发送，命令滞留至 6h stale 提示位。这是协议闭集缺口，须以协议修订消化，不得由实现私定。

## H.2 规范文本（批准后合并入协议记录 §5.4 注册表）

注册表新增一行：

| reason_code | phase | 含义 |
|---|---|---|
| `download_failed` | download | 下载相位失败（网络不可达/超时、`download_url` 守卫拒绝、下载事务失败——如临时文件写入/重命名失败）；**未触碰 install_dir / config_path**（无半安装状态）；仅 `harness_install` kind |

**约束（规范）：**

1. **kind 限制**：仅 `harness_install`。`harness_guidance` 的 phase 词表为 `probe|dispatch|guide|verify`（无 download 相位）；`harness_discovery` 不可 failed（§5.4 既有条款不受影响）。
2. **配对闭集**：download 相位的合法配对仅 `(download, download_failed)` 与 `(download, path_outside_root)`。`(download, hash_mismatch)` 非法；`download_failed` 配任何非 download 相位非法。
3. **提供方拒绝行为**：上述非法配对 → results 端点 **400 `COMMAND_INVALID`**（§7 既有码，字段/注册表违例），命令**不落** `failed`。合法配对 → 201 / 200 duplicate，命令落终态 `failed(phase=download, reason_code=download_failed)`，终态重放 409 `COMMAND_ALREADY_TERMINAL`（§5.4 既有语义）。
4. **`hash_mismatch` 保持 verify 专属**：它是「下载成功但 sha256 或 size_bytes 比对不符」的唯一入口；不得以 `download_failed` 表达校验不符，也不得以 `hash_mismatch` 表达下载失败。
5. **清理语义**：download 相位失败不触碰 `install_dir` / `config_path`，设计候选 §9.3 清理表**不新增行**；临时下载文件的清理由 Runner 本地事务负责。
6. **`detail` 纪律不变**：≤256 字符、redaction 同 §5.3；不得含 `download_url` 的凭据 query（§5.1 禁凭据 query + §11 日志纪律）。
7. **投递保证不变**：failed 终态结果的持久投递属 §8 既有规范（「本地 durable journal 必须」+ 幂等锚重放）的实现补齐——修复轮 F-1① 的双端 durable 终态投递原语是其实现，**本增量不为 §5.6/§8 新增规范文本**。

## H.3 一致性测试增量（§12 TBD-C1 扩展）

| 场景 | 断言 | 状态 |
|---|---|---|
| download 失败 → `(download, download_failed)` 终态 result 受理并落库 | sem 契约测试 `download_failed_reason_is_registered_for_install_results` | 已随修复轮交付，经定向复核 F-1② 核证 |
| 误配对 `(download, hash_mismatch)` → 400 拒绝且命令不落 failed | sem 契约测试同上 + linux wire 单测 + window registry `Assert.Throws<ArgumentException>` | 同上（三端一致拒绝） |
| 双端 download 失败终态 e2e 送达 | linux `download_failed_terminal_result_is_deliverable_end_to_end` / window `Download_failure_yields_download_failed_and_the_terminal_result_is_sendable` | 同上（F-1④） |
| `download_failed` 仅 `harness_install`；`harness_discovery` 不可 failed 不受影响 | sem `allows_kind` / linux `reason_code_allows_kind` / window registry 配对断言 | 同上（F-1②③） |

## H.4 兼容性、发布与回滚

- **兼容性**：additive（新增枚举值）；既有值语义零改动；封套 `schema_version` 不变（=1）；协议版本 `0.2.0 → 0.2.1`（minor）。
- **受影响消费者**：sem-server（枚举 + DB CHECK 迁移 `0014_runner_install_download_failed_reason.sql` + OpenAPI/JSON Schema 枚举）、smark-window-runner、smark-linux-runner。
- **发布次序（规范）**：**SEM 接受面先行，Runner 发送面随后**。旧 SEM 对 `download_failed` 返回 400（§7：4xx 确定性不可重试）——Runner 先于 SEM 发版会重现 F-1 缺口（终态无法发送）；SEM 先行是纯增量接受面，对旧 Runner 无影响（旧 Runner 在 download 失败时仍处 0.2.0 缺口行为，非新回归）。「三端同发」在本增量下的精确含义 = 同一发布窗口内 SEM 先上线、两个 Runner 随后跟进；任一 Runner 未跟进不构成对 SEM 的破坏。
- **回滚**：
  - SEM：应用层回退至 0.2.0 接受面即可；**DB CHECK 扩容不收缩**（若库内已存在 `download_failed` 终态行，收缩 CHECK 会被既有行阻塞——保留扩容无害，属向前兼容的宽松约束）。
  - Runner：回退至不发送该码的版本 = 回到 0.2.0 缺口行为（非新破坏）。
  - 本通道整体回滚口径不变（§10：关闭安装端点路由 fail-closed）。

## H.5 实现现状（provisional，非规范）

三端已在 DEV-TASK-135 修复分支集中注册（各仓单一注册点），**批准前为实现级临时注册**，不视作协议已批准语义：

| 端 | 分支 @ 提交 | 注册点 | 配套 |
|---|---|---|---|
| sem | `feat/install-channel` @ `981c56a` | `crates/sem-protocol/src/runner_install.rs` `InstallReasonCode::DownloadFailed`（`allows_phase = download`、`allows_kind = harness_install`） | 迁移 0014 两表 CHECK 扩容；`docs/protocol/` OpenAPI/JSON Schema 枚举同步（description 标注 provisional） |
| smark-window-runner | `feat/install-channel` @ `700c664` | `SemInstallReasonCodes.DownloadFailed`（`SemRunnerInstallClient.cs`） | `InstallRegistry` 配对表 |
| smark-linux-runner | `feat/install-channel` @ `aa4bfb5` | `REASON_DOWNLOAD_FAILED`（`wire.rs`） | `wire020.rs` `reason_code_allows_kind` |

三端线路行为一致（Runner 发送 ⇔ SEM 接受 ⇔ DB CHECK 放行），无单端漂移（DEV-REVIEW-142 定向复核查证）。

## H.6 批准后动作（控制会话执行，不授权部署）

1. 合并 H.2 注册表行与约束入协议记录 §5.4；§12 增量补 H.3 场景；§15 增「0.2.1（批准合并）」行；版本头与状态头更新为 `0.2.1`；目录 `protocol/catalog/README.md` 同步。
2. 通知三端将注记文件与 OpenAPI/Schema description 的 provisional 标注转正式（属各仓后续小提交，随各分支合并）。
3. 生产启用仍受协议 §13 ⑥ 单独授权约束，本提案不改变之。

## H.7 Owner 待裁

| ID | 事项 | 建议 |
|---|---|---|
| OD-0.2.1-1 | 批准 0.2.1 增量（H.2 规范文本 + H.3 一致性测试增量） | **批准**——additive、三端 provisional 实现已经独立评审与定向复核、缺口为 MAJOR 级协议闭集缺口 |
| OD-0.2.1-2 | 发布次序口径（H.4：SEM 先行、Runner 同窗口跟进） | **采纳**——由 §7「4xx 不可重试」直接推出，无其他安全次序 |

## H.8 修订记录

| 版本 | 日期 | 说明 |
|---|---|---|
| 0.2.1（提案）r0 | 2026-12-24 | 初稿：控制会话汇总 DEV-TASK-135 修复轮三端 provisional 注册呈报 Owner（依据 DEV-REVIEW-142 F-1 及其定向复核） |
