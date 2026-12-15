# DEV-TASK-027 §50 — Artifact Delegation Owner Disposition Package

- 日期：2026-12-15
- 用途：提交 §50 独立对抗审查后的严重度与后续治理裁决
- 权威审查结果：[DEV-REVIEW-015 §50 独立审查结果](../reviews/DEV-REVIEW-015-dev-task-027-s50-artifact-delegation-lifecycle-independent-review-result-2026-12-15.md)
- 作者审计：[Artifact Delegation Lifecycle Audit](../../capabilities/audits/DEV-TASK-027-ARTIFACT-DELEGATION-LIFECYCLE-AUDIT-2026-12-15.md)
- 适用源基线：AI-PM `44bd2be64838032f409708d817d80c7959c0ded3`；artifact-service `c83aa1c99b35cfb5490125ad7a2e18524fee8b1c`；SEM `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b`
- Owner 裁决状态：**已接受严重度校准（2026-12-15）**；不构成安全设计任务激活、修复授权或实施许可。

## 1. Owner 已接受的严重度裁决

| 发现 | 独立审查结论 | 建议严重度 | Owner 裁决 | 裁决边界 |
|---|---|---:|---|---|
| DELG-01 签发台账与撤销生命周期缺失 | CONFIRMED（后果表述收窄） | P2 | **接受：P2** | 无签发持久化台账；AS 撤销 checker 未接生产请求路径。不能将故障后果表述为任意 AI-PM 故障下 AS 永远接受写入；已有 token 的接受窗口受 exp 与 JWKS cache 规则约束。 |
| DELG-02 生产 adapter 未接入持久化 signer | CONFIRMED（装配路径纠正） | P2 | 确认 P2 候选 | 实际生产 adapter 直接构造 Rs256Signer；ArtifactGateway 的共享 signer hook 不在该 adapter 的真实装配链中。生产环境是否启用该 adapter 仍 NOT VERIFIED。 |
| DELG-03 用户 JWT 严格 audience / purpose-presence gate | NARROWED | P3 | **接受：P3**；保留与既有 P0-02 的关联 | 已有 human/service/ct/channel 防线；仍缺严格 aud 校验与 purpose 必须显式存在的门槛。真实 token 组合和可利用性 NOT VERIFIED；本节不重新定级既有 P0-02。 |
| DELG-04 Action 词表、路由与字节面分离 | NARROWED | P3 | **接受：P3** | 15 个词表项中 3 项无当前 SDK mint path 且无 AS route；不能称为 3/15 个可签发动作。LMMS file-service 的 resource-token、tenant/object scope 与 F-24 信任条件 NOT VERIFIED。 |
| DELG-05 发布跨服务非原子与缺少自动恢复 | NARROWED | P3 | 确认 P3 候选 | commit_version / set_current_version 是两个请求，当前调用未使用 CAS；缺自动补偿/程序化 reconciliation，但已有人工对账提示。两个请求 jti 不同、delegation_id 相同。 |

**Owner 决定（2026-12-15）：接受上述严重度校准。** DELG-01/02 正式按 P2 记录；DELG-03/04/05 正式按 P3 记录。所有发现仍是源码级审计结论，尚未修复；运行时仍 NOT VERIFIED。该决定只批准严重度，不批准安全设计任务、Task 激活或任何代码修复。

## 2. 尚待另行决定的治理事项

1. **已完成：**Owner 已接受严重度校准（DELG-01/02 = P2；DELG-03/04/05 = P3）。
2. 是否将 DELG-01/02 作为优先进入安全设计闭环的控制面缺口；如是，需另行明确设计任务的范围、Owner 和授权。
3. 是否将 DELG-03 与既有 P0-02 用户 JWT audience 问题保持关联跟踪，而不在 §50 重复创建或重新定级。
4. 对新增观察（artifact-service `REMAINING-BLOCKERS.md` 中 V10 “零生产调用点”文字过期）是否仅登记为文档漂移，还是由其仓库 Owner 单独安排文档维护。当前 DEV-TASK-027 授权不允许修改 artifact-service。

## 3. 不属于本次裁决的事项

以下事项仍为 NOT VERIFIED，不应在没有新证据时推断为已发生的生产漏洞或已验证的安全失败：

- 生产环境 delegation issuer / AI-PM artifact-service 配置及真实 adapter 启用情况。
- AI-PM / JWKS 故障期间 token 的真实接受窗口和部署拓扑。
- LMMS file-service F-24 六项信任条件、resource-token endpoint 与字节访问控制。
- LMMS token-service 实际签发 JWT 的 purpose / aud / ct / roles 组合。
- 前端 viz 的真实消费、下载与代理路径。
- 运行时、部署、网络、数据库与端到端行为。

本包不要求重新打开 §50 已完成的独立审查，也不改变固定源 pin。

## 4. 授权与后续门槛

- §50 独立审查已完成；DEV-TASK-027 仍为 **In Progress / Authorized（固定基线只读审计 + dev-ai-om 文档写入）**。
- 本包记录的严重度校准已获 Owner 明确接受；其他治理事项仍待另行决定。
- 不激活 DEV-TASK-020、DEV-TASK-031、DEV-TASK-036 或任何其他 Task。
- 不修改 AI-PM、artifact-service、SEM 实施仓库；不修改 Schema、Migration、API、协议或运行配置。
- 不执行测试、服务、数据库或 runtime repro；不创建实施 PR。
- Owner 的严重度裁决与后续设计/实施授权是不同门槛，必须分别记录。
