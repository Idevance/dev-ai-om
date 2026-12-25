# DEV-TASK-153 — G-3-R1 同族谓词收窄与 INSTALL-001 §5.7 `guidance.mcp_url` 词表扩展

- Status: **Proposed（已登记待 Owner 批准；控制会话按 DEV-REVIEW-142 §14 复核建议立案）**
- Type: **IMPLEMENTATION + PROTOCOL INCREMENT**（window-runner + linux-runner + INSTALL-001 增量提案）
- Authorization: 未授权实施（本档仅为立案登记）；依据 = [DEV-REVIEW-142 §14 G-3 定向复核](../../result/DEV-TASK-135/DEV-REVIEW-142-接线修复轮复核-2026-12-24.md)（blob `82bb7ac3` @ `24c485aa`）行动提示 ③ + 控制会话 135 线显式推迟登记
- 相关：[DEV-TASK-135](DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md)（G-3 闭账线）；[INSTALL-001](../../protocol/IVP-SEM-RUNNER-INSTALL-001.md) Approved 0.2.1（§5.7 词表封闭 = 修订须增量提案）

## 1. Background

G-3 修复（window main `47f0b0d`）只覆盖 `PredicateOpencode`。复核单列残留：
- **G-3-R1**：同族前缀锚定仍在——window `PredicateCodex`（`UrlPrefixInText(body, PlatformBaseUrl)`）+ `PredicateWorkbuddy`，以及 **linux runner 全家族谓词**（`sem_install/discovery.rs` 仍前缀匹配）。假成功/假失败模式同样可达。
- 根除路径（复核建议）：镜像 exact-registered-URL 语义（window 已证的 `discovery.mcp_url` 部署配置锚方案）至同族；**或**协议层根治 = INSTALL-001 §5.7 增 optional `guidance.mcp_url` 线路字段（词表扩展须增量提案 + SEM/双 Runner 三端同发，发布次序 SEM 接受面先行——0.2.1 先例），落地后 runner 直接以 offer 字段为锚，消除部署配置依赖。

## 2. Scope（批准后）

1. INSTALL-001 §5.7 增量提案（`guidance.mcp_url` optional 字段 + 占位符/词表/双端镜像与 deny_unknown_fields 兼容声明 + 发布次序/回滚；0.2.1→0.2.2 minor additive）。
2. window-runner：`PredicateCodex`/`PredicateWorkbuddy` 收窄（offer `guidance.mcp_url` 优先，部署配置锚回退兼容）。
3. linux-runner：全家族谓词镜像同语义。
4. SEM：mint 写入 `guidance.mcp_url`（字段来自铸造入参，无新配置）。
5. 回归：window/linux 双端谓词测试镜像 + 三端发布次序验证。

## 3. Non-goals

`PredicateTrae` 恒不可判定（G-3-R2）随 O-138-3 取证另行处置；discovery 读面文案（G-3-R3）归 ops 文档项；不重定义 0.2.1 已批语义（additive）。

## 4. 现状风险口径

显式推迟登记（控制会话 2026-12-25）：现役真机只跑 opencode 引导，codex/workbuddy/trae 谓词与 linux 家族风险**不暴露**；采用 compact JSON 模板或启用非 opencode 通道前**必须**先完成本任务。

## 5. 验收标准

三端同发后：非 opencode 通道 guidance 在正确锚下 succeeded（复刻 762c95bc 语义）、陈旧前缀条目假成功不可能（复刻 24d705f6 语义）；INSTALL-001 → 0.2.2 Approved；双端门禁全绿；独立评审 + Owner 验收。
