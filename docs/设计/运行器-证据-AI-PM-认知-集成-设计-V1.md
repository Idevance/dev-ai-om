# Runner 证据 → AI-PM Cognition 集成设计 V1

- 设计 ID：`DESIGN-RUNNER-COGNITION-01`
- 关联任务：[DEV-TASK-022](../dev/tasks/DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md)
- 状态：**草案——架构提案，不构成实施授权**
- 日期：2026-12-07
- 范围：AI-PM、SEM、Linux Runner、Windows Runner；ProjC 与 PC 集成

## 1. 执行摘要与决策

Linux 和 Windows Runner 应成为**经过认证的证据生产者**，而不是 Cognition 写入者。

拟议架构包含两条不同的证据路径：

1. **技术状态路径：**Runner 主机和仓库观察 → SEM 认证的采集/传输 → AI-PM 证据接收 → ProjC 候选 source/evidence/proposal → 人类决策与发布。
2. **执行验证路径：**Run/Task/Requirement/Design/ADR pins → SEM 分发和 Runner 执行 → 签名执行/测试证据 → AI-PM Run/Delivery/Review 记录 → 可选的、类型化的证据关联到 PC Feature/Scenario → 由所属领域执行人工验收。

两条路径可以共享证据 envelope 和身份框架，但不得合并成一个通用的“Runner 更新 Cognition”操作。

**禁止 Runner 直接写入 PC 或 ProjC；不提议自动发布。**

## 2. 当前状态基线

2026-12-07 审计记录的 HEAD：

| 仓库 | 审计 HEAD | 观察状态及限定 |
|---|---|---|
| ai-pm | `c966f7ca421691e0676ccd965f38b81b46a35fa5` | SEM SDK adapter 的 dispatch/sync/release wiring；ProjC repo-analysis proposal pipeline；尚无经过验证的真实 Runner → Delivery → Acceptance 完整闭环 |
| smark-sem | `4c4bce7038d1d67b49fdea13e74bf94ce85810a9` | Signed Platform APIs 和 Runner identity service；审计时 Runner Data Channel V1 仍受评审门禁约束 |
| smark-linux-runner | `0e135683adf4744a845b8d80a33857c07287e264` | 本地 process/cgroup supervisor；SEM enrollment/data channel 受门禁约束 |
| smark-window-runner | `1203a07472177485f56e3d086225e2fc8f06b460` | .NET 10/WPF supervisor、Job Object containment；SEM enrollment/WSS 和 delegated-grant 集成受门禁约束 |

这些仅是审计锚点。实施规划在承诺任何仓库变更前，必须刷新精确 HEAD、开放 PR、契约和 CI。

### 2.1 既有领域边界

- **SEM**：协调执行、Runner 身份/协议和面向执行的数据交换。
- **AI-PM Run**：拥有 Project 执行意图、Task/revision 绑定、dispatch control-plane 记录、fencing 和生命周期聚合。
- **Runner**：监管本地进程并报告观察/结果；不决定 Project 真相。
- **ProjC**：拥有技术项目认知：`repository`、`tech_stack`、`repository_module`。
- **PC**：拥有产品认知：feature、scenario、actor、capability、process 和产品语义。
- **Delivery / Review / Human Acceptance**：与进程完成、Cognition 发布均相互独立。

### 2.2 现有 ProjC 路径不等于 Runner 接入

AI-PM 当前通过 `derive_projc_cognition` 和 `projc::propose_from_analysis` 提供 repository-analysis 路由。这证明审计基线存在受治理的 repository-analysis → ProjC proposal 路径，但不能证明 SEM 或任一 Runner 当前是 ProjC 证据生产者。

只有在明确设计 source-kind 和 intake 契约后，才能复用 ProjC 的 source/evidence/proposal 治理。审计基线中，`projc::proposal.rs` 的 `ORIGIN_KINDS` 是封闭 allowlist：`ai_agent`、`kb_memory`、`manual_input`、`requirement_change`、`conflict_resolution`、`repo_analysis`；`projc.source.source_kind` 有独立且更宽的 CHECK allowlist，包含 `product_cognition`、`repo_analysis` 以及 KB/requirement/manual/external source kinds。Analysis handler 创建 `repo_analysis` proposal。该基线没有 `runner_observation` origin。Runner observation 的 issuer、freshness、host scope 和信任属性不同。因此新增 Runner-origin 路径必须提出明确的 ProjC domain/API/schema/audit/authorization 变更提案，不能只调用 `propose_from_analysis`。

## 3. 职责与信任边界

| 组件 | 拥有 | 不得拥有 |
|---|---|---|
| Linux / Windows Runner | 本地主机事实、supervisor 状态、进程观察、执行/测试输出、本地证据封装 | Project 真相、Cognition 审批、跨 Project 授权、PC/ProjC 发布 |
| SEM | Runner enrollment/identity、认证传输、dispatch 协议、执行侧 event/receipt 完整性、向 AI-PM 交付证据 | 产品语义、ProjC/PC 对象生命周期、人工验收 |
| AI-PM Run/Delivery | Project/Task/revision 绑定、Run 生命周期、dispatch fencing、Delivery/Review/Acceptance 记录 | 未验证的主机清单权威；若 Runner identity 归 SEM，则不得签发该身份 |
| AI-PM evidence intake | 验证 issuer、binding、schema、signature、replay、scope、size、freshness 和 policy；保留 raw/normalized provenance | 将来源事实改写成仿佛由 AI-PM 直接观察 |
| ProjC | 技术对象、证据、提案、决策和已发布技术 Cognition | Product feature/scenario 真相 |
| PC | Product 对象、产品语义、类型化验证/证据关联及受治理发布 | 主机清单或 repository module 所有权 |
| Human reviewer/Owner | 在需要时决定正式 Cognition 发布和验收 | 绕过审计轨迹 |

**信任规则：**不能仅因 Runner 提供了 `project_id`、`repository_id`、`task_id` 或 `feature_id` 等 payload 字段就信任它们。AI-PM 必须从已认证 enrollment、SEM dispatch grants 和服务端拥有的 Run/Task 绑定中推导或验证 scope。

## 4. 证据分类

不得使用一个不加区分的“runner telemetry”对象。至少区分：

| 证据类别 | 示例 | 主要领域 | 典型生命周期 |
|---|---|---|---|
| Runner identity/attestation | 已 enrollment 的 Runner ID、平台、key epoch、supervisor version | SEM identity/audit | identity 生命周期 |
| Host inventory | OS build、架构、CPU/RAM 类别、已安装工具版本 | **默认属于 SEM operational Runner/host inventory，不是 ProjC 对象** | 短期；刷新/过期 |
| Runner capability | 支持的 isolation、process supervision、network/data-channel 功能 | **默认属于 SEM/Runner capability registry；只有具备独立 scope 证据的 repository/project 技术主张才可提升** | 按 Runner release 版本化 |
| Repository observation | checkout URL/identity、观察到的 commit、module/build manifest 事实 | ProjC 候选证据 | 绑定 commit |
| Run environment snapshot | 选定 toolchain 版本、环境 profile、container/image digest、资源限制 | Run evidence；部分事实可供 ProjC 参考 | 每个 Run 不可变 |
| Process outcome | started/exited/timeout/cancelled/exit status | Run lifecycle | 每个 attempt 不可变 |
| Test/quality result | test suite identity、command digest、测试数量、报告/产物 digest | Delivery/Review evidence | 每个 attempt 不可变 |
| Product validation claim | Feature/Scenario + Requirement revision + test evidence + result | PC-linked validation evidence | 受治理且 scope 受限 |
| Human acceptance | reviewer、decision、scope、rationale | Acceptance domain | 不可变决策记录 |

重要区别：

- Runner 主机安装了 .NET，是主机观察，不证明某个 repository 以 .NET 为目标。
- Repository manifest 声明 Rust，是仓库证据，不证明某个 Runner 使用了特定 Rust toolchain。
- Run snapshot 记录使用了 Rust 1.x，是执行证据，不证明所有 Project build 都使用该版本。
- 进程成功退出不等于测试通过；测试通过也不自动等于 Feature 验收。

## 5. 证据 Envelope 提案

定义有版本、规范化且大小受限的 envelope。这是契约提案，不代表现有 API。

必要逻辑字段：

| 字段 | 含义 |
|---|---|
| `envelope_version` | Schema 版本和兼容性契约 |
| `evidence_id` | 全局唯一、稳定的证据标识 |
| `issuer` | 已认证 Runner identity 和 key/credential epoch；由服务端解析 |
| `producer_component` | Supervisor/collector/test adapter 及其版本 |
| `evidence_class` | 枚举的分类值 |
| `subject` | Host、repository、module、Run、Task、Delivery 或 validation claim |
| `scope_binding` | 可由服务端验证的 project/repository/run 绑定；不得仅凭不可信声明接受 |
| `source_anchor` | 观察到的 repository URL identity 和 commit SHA，或 Run/Task/Requirement/Design revision pins |
| `observed_at` | Producer 观察时间戳 |
| `received_at` | 服务端接收时间戳 |
| `sequence` | Issuer 作用域单调序列或等效防重放 token |
| `payload_digest` | 规范 payload 或引用产物的 digest |
| `integrity` | Signature/MAC 引用和 key epoch，由 SEM/AI-PM 信任链验证 |
| `freshness` | Valid-from/expiry 或 policy 定义的 freshness class |
| `provenance` | Collector、command/test definition digest、source path/manifest 和转换链 |
| `redaction_profile` | 应用的脱敏 policy/version 及脱敏结果 |
| `artifact_refs` | 不透明且经过授权检查的引用，含 digest/size/media type |
| `correlation` | SEM dispatch ID、Run ID、attempt/generation 和 trace/correlation IDs |

要求：

- 必须规定规范序列化和签名覆盖范围；签名覆盖所有安全相关字段及 payload digest。
- 区分 Runner-to-SEM 传输认证、Runner-origin evidence attestation 和 SEM receipt signature。SEM receipt 证明 SEM 接受了特定 payload，不独立证明 payload 的主机侧事实真实。
- 在设计新签名层前，必须与实际 SEM Data Channel V1 契约对齐：草案复用已 enrollment Runner identity、绑定 key version 的 PoP data session 和 SEM Service Identity signing，但没有定义独立 Runner-signed evidence envelope。它明确仍是 internal HTTP（不是传输安全），并排除 evidence-fetch endpoints。必须区分 authenticated channel/session、SEM durable receipt 和主机观察事实真实性。SEM receipt 证明接受 payload，不证明观察正确。任何额外 Runner-signed envelope、hardware attestation 或 artifact-fetch channel 都是需要单独设计/批准的新协议扩展；不得静默增加平行 crypto stack。
- 大型日志/报告应作为有界、content-addressed artifacts 传输，不得使用无界 inline JSON。
- `received_at` 由服务端赋值；Runner 不能回填接收时间。
- 记录并处理 clock skew；`observed_at` 不足以防重放。
- 相同 digest 的重复 evidence ID 幂等；相同 ID、不同 digest 是安全冲突。
- Sequence window、nonce consumption 或等效防重放机制必须跨服务重启持久化。
- 未知 schema version 必须 fail closed 或进入隔离的兼容路径；绝不静默重新解释字段。

## 6. 身份、绑定与授权

### 6.1 身份链

拟议信任链：

1. Runner 已 enrollment，并具有 SEM 认可的 identity。
2. Runner 使用获批 credential/key lifecycle 向 SEM 认证。
3. SEM 验证 enrollment 状态、key epoch、撤销状态和平台身份。
4. Dispatch grant 将一次执行绑定到 AI-PM Run/attempt/generation，并限制 Runner 可报告的内容。
5. SEM 返回保留 Runner issuer 的认证证据。
6. AI-PM 验证 SEM authenticity，并从自身记录解析 Run/Task/project/repository scope。

Runner 自行声明的 project/repository ID 仅是提示。权威绑定来自服务端 dispatch/enrollment 记录。

### 6.2 授权不变量

- Runner 不能选择或扩大 Project scope。
- Runner 不能为未分配给其认证身份/dispatch grant 的 Run 提交证据。
- Runner 不能修改 Task、Requirement、Design、ADR、PC 或 ProjC 生命周期状态。
- 已撤销 Runner/key epoch 不能提交新的已接受证据；迟到证据按 policy 隔离或拒绝。
- Runner 被重新分配到其他 Project 时必须获得新 binding；旧证据仍归属于原 Project/Run scope。
- Delegated grant 遵循最小权限、短时效、audience 绑定和可撤销原则；避免长期、宽泛 Project token。
- Human approval 仍是独立交互授权路径。

## 7. 数据流 A——技术观察进入 ProjC

1. SEM enrollment/health 建立已认证 Runner identity 和 capability version。
2. 发出具有有界 scope 和 policy 的 Project 授权采集请求；采集授权不授予 repository 写权限。
3. Runner 采集允许的主机事实和仓库观察，记录 source anchor（repository identity + observed commit）以及 collector/tool versions。
4. Runner 使用有版本的 envelope 封装证据，并通过 SEM 上传。
5. SEM 认证 issuer，验证 enrollment/key epoch、sequence/replay、payload integrity、size 和 schema，然后转发签名/验证后的 receipt。
6. AI-PM evidence intake 从授权记录解析 project/repository binding；按 Project 配置和 policy 验证 repository identity 与 observed commit。
7. AI-PM 将不可变 raw evidence/receipt metadata 与 normalized claims 分开存储。Normalization 记录 parser/version，并保留指向原始 digest 的链接。
8. ProjC adapter 只将符合条件的技术主张映射为 `repository`、`tech_stack` 或 `repository_module` 候选项。不支持的主张保留为 evidence，不得臆造对象。
9. 既有 ProjC source/evidence/proposal lifecycle 创建候选 proposal。Source kind/origin 必须区分 Runner observation 和 `repo_analysis`，不得误标为 repository analysis。
10. 人类审查 source、commit、时间、冲突和主张置信度。发布使用既有 ProjC decision/publication controls。
11. 发布后的新观察应创建新的 evidence/revision/proposal，或将旧事实标记为 stale；不得静默改写已发布 snapshot。

### 7.1 Host facts 与 Repository facts

保持 host-scoped 和 repository-scoped subject 相互区分。一台 Runner host 可以执行多个 Project；一个 Project 也可以使用多个 Runner。没有 repository evidence 或明确的 inference record 时，不得将 host inventory 复制成 repository-level `tech_stack` 主张。

技术主张应包含：

- subject 和 scope；
- observed value 和 normalized value；
- evidence digest 和 producer；
- 相关时的 repository commit；
- observed time 和 freshness；
- confidence 和 method（直接观察、manifest 解析、命令输出、推断）；
- conflicts 和 supersession links。

## 8. 数据流 B——执行证据进入 Run/Delivery 和 PC links

1. AI-PM 针对精确 Task revision 和获批 execution context 创建/授权 Run。
2. SEM dispatch 绑定 Run ID、attempt/generation、Task revision 和获授权 repository/commit。
3. Runner 在平台特定 containment 下执行，并捕获 environment snapshot、command/test definition digest、process events 和 outputs。
4. SEM 验证 Runner identity、dispatch binding、event ordering、integrity 和 terminal receipt。
5. AI-PM 将证据协调到 Run control-plane 状态。进程退出只是一个生命周期事实，不意味着 Delivery 或 acceptance。
6. Delivery submission 按既有 Delivery contract 打包声明的输出和测试证据。
7. Review 评估提交的证据；human Acceptance 仍是独立决策。
8. 只有在验证 PC-owned relationship/evidence contract 后，测试/验证才可关联到 PC Feature/Scenario。审计过的 ProjC `implements`（repository_module ↔ PC feature_module）是实现映射，**不是**测试验证关系。不过，PC 已有类型化 `pc.evidence` 机制：`register_evidence` 可将 `test_result` evidence 附加到特定 PC object revision（包括 Feature object revision），并带 commit/file locator 和不可变 evidence hash。尚未建立的是一等、强 pin 的 Feature/Scenario-to-Run/Delivery association：当前 evidence contract 没有专用 Run ID、delivery/attempt ID、verifier-definition revision 或 environment snapshot 字段。因此必须保留 Run/Delivery 作为执行记录，并将 PC `test_result` 视为受治理的证据附件，而不是完整 Run-to-Scenario 可追溯契约已存在的证明。
9. PC evidence association 不得自动创建新 Feature/Scenario、将 Feature 标记完成或发布 PC version。任何正式 Product Cognition 变更都必须走 PC 自身的 proposal/approval/publication lifecycle。

### 8.1 验证强度术语

不得将这些状态建模为单一线性置信度阶梯。至少区分四个正交维度：(a) execution outcome、(b) verification result、(c) review decision、(d) human acceptance。示例：

- Execution outcome：`started`、`completed`、`failed`、`timed_out`、`cancelled`（Run 生命周期事实）。
- Verification result：`not_run`、`passed`、`failed`、`inconclusive`，每项均绑定具名 test/acceptance-criterion verifier 和精确 source/environment pins。
- Scenario coverage：`not_mapped`、`exercised`、`partially_exercised`；表示执行过场景路径，不代表产品行为正确。
- Review decision：`not_reviewed`、`approved`、`rejected`、`needs_changes`，归 Review domain。
- Human Acceptance：`not_decided`、`accepted`、`rejected`，归 Acceptance domain，并限定到 delivery/revision。

这些维度不是单一排序阶梯：Scenario 可能已执行但测试失败；Delivery 可能已 Review 但未 Acceptance。不得仅凭 process exit code 或 Runner 自我描述推断任何维度。

## 9. Linux / Windows 对等性

| 关注点 | Linux Runner | Windows Runner | 共享契约 |
|---|---|---|---|
| Process containment | cgroup/process supervisor 证据 | Job Object/process supervisor 证据 | 规范化资源/containment 主张加平台原生细节 |
| OS identity | distro/kernel/architecture | Windows edition/build/architecture | host-scoped 版本化 inventory |
| User/session | service/user namespace 细节，脱敏 | service 与 interactive session、logon/session 约束 | 显式 execution identity/session class |
| Toolchains | 已安装和选定的工具版本 | 已安装和选定的工具版本 | tool name/version/path digest，不传含 secret 的原始 env |
| Resource controls | 支持时的 cgroup CPU/memory/io 限制 | 支持时的 Job Object CPU/memory/process 限制 | 规范化限制 + 原生机制 |
| Network/data channel | transport 和 policy 结果 | WSS/network/session 约束 | 认证 channel 状态 |
| Artifacts | 文件系统路径/content digests | 文件系统路径/content digests | 不透明 artifact refs 和脱敏 |
| Supervisor health | service/process/cgroup 状态 | Windows service/WPF supervisor 状态 | heartbeat、版本、health 和失败原因 |

对等性指语义和证据质量等效，而不是 OS 字段或实现完全相同。平台特定证据必须仍可查询。

## 10. 安全、隐私与完整性

需要应对的威胁：

- Runner credential 被盗或主机被攻陷；
- 伪造 project/repository/run identifiers；
- 事件重放、乱序或重复；
- 跨 Project 证据注入；
- 主机重新分配后证据过期、key 已撤销；
- 恶意超大或格式错误的 payload/artifact；
- 通过环境 dump、日志、路径或测试输出泄露 secret；
- 上传后 artifact 被替换；
- Collector/parser 被攻陷或测试报告造假；
- 时钟操纵和虚假 freshness；
- SEM 与 AI-PM 之间的 confused-deputy 行为。

必需控制：

- 认证 issuer，并将证据绑定到特定 dispatch/enrollment context；
- 对规范 payload digest 签名并验证 key epoch/revocation；
- 持久化 replay/idempotency ledger 和 generation fencing；
- 服务端 project/repository/Run binding；
- 严格限制 schema、payload、artifact 数量和大小；
- 上传前按 secret pattern 和 policy 脱敏，并在服务端再次扫描；
- 默认绝不采集完整环境变量，使用 allowlist；
- 除非必要且获批，避免原始用户名、home path、IP 和机器标识；
- 使用 content-addressed artifacts、不可变 digest 引用和访问控制检索；
- 对每个 accept/reject/quarantine/normalize/propose/publish 操作审计；
- 使用最小权限 grant 和独立人工审批。

被攻陷的 Runner 仍可能谎报其本地观察到的事实。Signature 证明 issuer 和完整性，不证明真实性。高影响主张需要交叉佐证、可复现采集或独立证据。

## 11. Freshness、漂移、撤销与协调

- Host inventory 是临时信息，必须按 evidence class 过期。
- Repository observation 绑定精确 commit；branch 移动不会改写旧观察。
- Run environment snapshot 对该 attempt 不可变。
- Toolchain 漂移产生新 observation，不覆盖旧 snapshot。
- 撤销会阻止已撤销 identity/key epoch 接受新证据。历史证据仍可追溯，但可标记 trust-compromised。
- 重复投递按稳定 evidence identity 和 digest 幂等。
- 相同 identity、不同 digest 作为 integrity conflict 隔离。
- 乱序事件根据 sequence/generation 和权威 Run 状态协调；不得使终态回退。
- 部分上传保持 incomplete；只有 digest/length/receipt 验证成功后才能成为合格 evidence。
- Repository 重新分配需要显式服务端 binding 更新，不迁移历史证据。
- 冲突观察应保留 source/time/scope；issuer 或 scope 不同时不得静默选择最新值。
- Normalization 失败时保留 raw evidence，并允许使用新 parser version 确定性重处理。

## 12. 存储与领域归属提案

这是逻辑归属提案；精确表/service 边界须在当前 HEAD 重新审计后通过源码级设计确定。

| 记录 | 建议权威 | 说明 |
|---|---|---|
| Runner identity/enrollment/key epoch | SEM | SEM 拥有 identity 和 revocation lifecycle |
| Dispatch grant 和 execution assignment | AI-PM + SEM contract | AI-PM Run scope；SEM execution authorization |
| Raw evidence envelope 和 receipt | Evidence intake / execution evidence store | 不可变、content-addressed、受保留策略控制 |
| Normalized technical claims | 与 ProjC 关联的 AI-PM evidence layer | 必须保留 raw digest 和 parser provenance |
| ProjC source/evidence/proposal | ProjC domain | 既有人工治理的正式化路径 |
| Run/process/test results | AI-PM Run/Delivery 和 SEM event/receipt records | 与 Cognition 区分 |
| PC validation association | **未验证；需要 PC-owned contract** | 当前 `implements` 关系不是验证证据。不得声称已有支持；在 PC-owned 类型化模型获批前，Run/Delivery evidence 保持权威 |
| Human review/acceptance | Review/Acceptance 所属领域 | 不可变 actor 和 decision provenance |

若 SEM 拥有 Runner identity，不要在 AI-PM 创建重复 identity registry。不要在关系型行中存储无界 raw logs。Artifact bytes 放在指定 artifact service，并使用 digest 和授权引用。

## 13. 失败与恢复矩阵

| 故障 | 必需行为 |
|---|---|
| Runner 离线 | 不伪造 heartbeat；按 policy TTL 将观察标记为 stale |
| SEM 不可用 | 仅在获批时进行有界本地缓冲；保留持久 sequence；退避重试 |
| AI-PM intake 不可用 | SEM 保留 authenticated receipt/outbox 直到确认；不得静默丢弃 |
| Signature 无效/key 已撤销 | 拒绝或隔离；记录安全审计；不得创建 Cognition proposal |
| 未知 schema | fail closed/隔离；发出兼容性告警 |
| 跨 Project/Run binding 不匹配 | 拒绝；不得泄露其他 Project 是否存在 |
| 相同 digest 重复 | 返回先前 receipt/幂等结果 |
| 重复 ID、不同 digest | 隔离并触发安全事件 |
| Artifact 缺失/digest 不匹配 | evidence incomplete；不得推进到 validation |
| Parser 失败 | 保留 raw evidence；确定性重试 normalization |
| ProjC conflict | 创建可审查的 conflict/proposal；绝不覆盖已发布事实 |
| PC association 不支持 | 保留 execution evidence；不得臆造 schema 捷径 |
| Review/Acceptance 失败 | 保留既有 Run/Delivery 结果；不隐含接受 |

## 14. 分阶段实施提案

本文不授权实施。

- **Phase 0——契约与源码重新审计：**刷新默认分支 HEAD、PR 状态、SEM Data Channel 门禁、SDK 版本、现有 event/receipt schemas、AI-PM evidence storage 和 ProjC/PC 写入契约。
- **Phase 1——身份与证据契约：**在 SEM/Linux/Windows 间确定 envelope、签名、防重放、grant binding、schema 兼容和隐私规则。
- **Phase 2——执行证据闭环：**在 cognition ingestion 前完成真实 Runner enrollment/data channel、event ordering、terminal receipt、artifact integrity 和 AI-PM Run reconciliation。
- **Phase 3——技术证据接入：**引入有界 host/repository observation collection 和 AI-PM evidence intake；初期只读/隔离，通过安全验收后再生成 ProjC proposal。
- **Phase 4——产品验证关联：**定义 PC-owned 类型化链接，将精确 Feature/Scenario 和 Requirement revision 关联到 test/Delivery evidence；人工 Review/Acceptance 门禁保持不变。
- **Phase 5——运行验收：**Linux cgroup-v2 和 Windows service/interactive-session 验收，撤销/重放/跨 Project 对抗测试、故障恢复、审计完整性和保留策略验证。

每个阶段都需要独立的明确实施授权和仓库专项验收。Phase 2 的真实执行证据闭环未获接受前，不得启动 Phase 3。

## 15. 端到端验收矩阵

1. 已 enrollment 的 Linux Runner 报告 host inventory；issuer、key epoch 和 freshness 验证通过。
2. 已 enrollment 的 Windows Runner 报告等效规范化 host/toolchain facts，并带平台原生 session 细节。
3. Runner 无法伪造其他 Project、repository、Task、Run 或 Feature binding。
4. 已撤销 Runner/key epoch 无法提交新的已接受证据。
5. 重放 sequence/evidence ID 被幂等拒绝或返回原 receipt。
6. 相同 evidence ID 携带被篡改 payload 时隔离。
7. Runner host inventory 不会自动复制到 repository `tech_stack`。
8. Repository observation 绑定观察到的 commit，branch 移动不能修改它。
9. Run evidence 绑定精确 Run attempt/generation 和 Task revision。
10. Process exit success 不会生成 test-pass、Delivery acceptance 或 PC validation。
11. Test evidence 绑定 test definition digest、commit、environment 和 artifacts。
12. Artifact 缺失/篡改阻止 validation promotion。
13. ProjC candidate 保留 source、evidence、confidence、commit 和 freshness。
14. AI-only principal 不能审批或发布 ProjC cognition。
15. PC Feature/Scenario association 指明精确 target/revision 和 validation scope。
16. 一个 Scenario 的测试通过不能将无关 Feature 标记完成。
17. Human Acceptance 与 Runner process completion 和 Review 保持独立。
18. 跨 Project 重新分配不移动或暴露历史 evidence。
19. 含 secret 的 environment/log 输出必须脱敏或拒绝。
20. SEM/AI-PM 故障恢复不得静默丢失 evidence 或重复状态转换。

## 16. 开放决策与评审门禁

实施前需 Owner 或安全/架构评审：

- Runner host inventory 是否默认继续作为 SEM operational metadata；只有有独立证据支持的 repository-scoped 技术主张才可提交 ProjC。
- ProjC 是否增加一等 `runner_observation` source/origin 路径，包括允许 actor、审计语义、证据关联和 migration 策略。
- PC 是否需要新的类型化 Feature/Scenario validation-evidence 模型；不得复用既有 `implements` links 作为测试证据。
- 精确 evidence retention classes 和 artifact retention policy。
- 哪些 evidence classes 可无人值守采集，哪些必须有明确 Project 授权采集请求。
- PC validation association 是复用现有类型化 relationship/evidence tables，还是需要新的 PC-owned model。
- 高影响技术主张和产品验证所需的佐证等级。
- 是否允许 Runner 离线缓冲，以及最大时长/大小和加密要求。
- 最终 Schema 所有权和跨仓库协议版本化方式。

## 17. 授权边界

本文仅为设计提案，不授权任何仓库中的代码、Schema、协议、credential、enrollment、host、CI、PR、merge、deployment 或 release 变更。每个实施批次都需要单独的明确 Owner 授权。

## 附录 A——术语边界

- Runner 是证据生产者和进程监管器，不是 PC/ProjC。
- SEM 是执行协调和 Runner 协议边界，不是 Cognition 权威。
- ProjC 是 Project Cognition，不是 PC。
- PC 是 Product Cognition，不是 Project Cognition。
- Run success、test pass、Delivery submission、Review 和 Human Acceptance 是不同状态。
- Evidence 可以支持 Cognition proposal；Evidence 本身不是已发布 Cognition 事实。

## 18. V1.1 细化——所有权、接入契约与完整性门禁

本节使下一版设计更具体。它仍是提案，不描述已实现 API 或已批准 Schema 变更。

### 18.1 真相来源所有权矩阵

| 事实 | 权威 owner | Project 可见？ | Cognition 处置 |
|---|---|---|---|
| Runner identity、enrollment、key epoch、supervisor health | SEM | 仅授权的运维元数据 | 本身永远不是 PC/ProjC 事实 |
| Host inventory（OS build、CPU/RAM、已安装工具、主机标识） | SEM/Runner operational registry | 默认不可见；共享主机数据尤其受限 | 不从 host inventory 创建 ProjC objects |
| Runner capability（cgroup、Job Object、isolation、transport support） | SEM/Runner release capability contract | 仅运维能力 | 只有 Project 架构决策明确采用该能力且记录独立证据时才提升到 ProjC |
| Repository identity 和 observed commit | AI-PM repository binding + repository source | 在 Project 授权范围内可见 | ProjC repository source/evidence |
| Repository tech-stack 声明 | 精确 commit 的 repository manifests/build files | 在 Project 授权范围内可见 | ProjC tech_stack candidate，附 path/commit/digest 和 parser provenance |
| Repository module/build graph | 精确 commit 的 repository source | 在 Project 授权范围内可见 | 只有 discovery evidence 支持 module 边界时才成为 ProjC repository_module candidate |
| 每 Run environment snapshot | AI-PM Run context，由 Runner/SEM receipt 佐证 | 授权范围内的 Run 参与者 | 不可变 Run evidence；不得覆盖通用 Project tech_stack |
| Process 和 test results | Run/Delivery evidence | Run/Delivery 授权 | 默认不是 Cognition 真相 |
| Feature/Scenario validation claim | PC-owned contract + Run/Delivery evidence | Project 授权的产品上下文 | PC-owned model 验证/批准前不得建立 PC association |
| Review 和 Human Acceptance | 既有 Review/Acceptance domains | 获授权 Project 参与者 | 不得从 Runner result 推断 |

### 18.2 ProjC Runner-origin 接入契约提案

审计 AI-PM 基线的当前源码事实：

- ProjC object types 仅限 repository、tech_stack 和 repository_module。
- `projc.proposal.origin_kind` 有六值 allowlist，最后一项为 `repo_analysis`。
- `projc.source.source_kind` 单独受约束；审计基线记录了 product_cognition 和 repo_analysis source kinds。
- 当前 repository-analysis worker 调用 `derive_projc_cognition` 和 `projc::propose_from_analysis`；它不是通用 Runner evidence intake API。

未来契约提案（需 Schema/API 评审）：

1. 增加明确命名的 Runner-origin source kind 和 proposal origin kind（候选名称：`runner_observation`）；不得滥用 `repo_analysis`。
2. 增加专用 application entry point，只接受已验证 evidence references 和服务端解析的 project/repository binding。不得将 Runner 任意提供的 project IDs 当作权威。
3. 在 source/evidence provenance 中保留 SEM receipt ID、Runner issuer/key epoch、evidence ID/digest、repository identity、commit SHA、collector/parser version 和 observation time。
4. 使用代表已验证 ingestion service 的 service principal 进行 audit attribution。将 Runner issuer 保留为 evidence provenance；不得冒充 human actor，也不得允许 service principal 审批/发布。
5. 仅将 repository-scoped claims 映射到现有三个 ProjC object types。Host inventory 留在 ProjC 之外。
6. 只有在人类治理的 proposal 创建后，才复用现有 ProjC proposal/decision/publication lifecycle。正式审批和发布仍仅限人类。
7. 实施前，在当时的 AI-PM HEAD 检查实际 `source_kind` CHECK、`origin_kind` CHECK、source/evidence API signatures、actor authorization 和 audit requirements。Migration 必须显式且兼容既有行。

### 18.3 多层幂等矩阵提案

幂等必须在每个持久化边界强制执行；上游 deduplication key 不够。

| 层 | 候选稳定 key | 重复行为 | 完整性冲突 |
|---|---|---|---|
| Runner event | (runner identity, key epoch, sequence, dispatch generation) | 返回先前 acknowledgement | 相同 sequence、digest 改变 → quarantine |
| SEM receipt | SEM receipt ID + payload digest | 返回先前 receipt | 相同 receipt ID、payload 改变 → reject/security audit |
| AI-PM raw evidence | evidence ID、issuer 和 digest | 复用不可变 raw evidence | 相同 evidence ID、digest 改变 → quarantine |
| Normalized claim | (evidence ID, normalizer version, claim key) | 复用确定性 normalized claim | 相同 parser/version 输出不同 → nondeterminism incident |
| ProjC source | (project, repository, source kind, evidence digest, source anchor) | 仅在身份和 provenance 精确匹配时复用 | 同一逻辑 source 的 provenance 改变 → 新版本或 conflict，绝不静默覆盖 |
| ProjC evidence | 既有 ProjC evidence identity constraints + raw evidence reference | 复用匹配 evidence | 不匹配 → conflict/quarantine |
| ProjC proposal | (project, origin, source/evidence set, target version, proposal fingerprint) | 返回/协调现有 pending 或 terminal proposal | member set 或 target version 改变 → 独立 proposal 或显式 supersession decision |
| PC validation association | (project, PC object/revision, Run attempt, verifier definition, evidence digest) | 复用精确 association | revision/verifier/evidence 改变 → 独立 association |

这些 key 是设计候选，不声称当前索引已经存在。尤其历史审计指出 ProjC source registration 缺少行级 natural-key 去重；依赖重试安全前，必须重新检查当前 Schema，并设计数据库约束或事务 ledger。

### 18.4 加密信任配置提案

保持三种证明相互独立：

- **Channel authentication：**当前连接 SEM 的 peer 控制一个已 enrollment credential。
- **Runner-origin integrity：**证据 bytes 在 Runner 已 enrollment 的 key epoch 下生成/背书。
- **SEM receipt integrity：**SEM 接受了特定 payload digest、identity、dispatch binding 和 receipt time。

V1 信任配置必须与实际 SEM Data Channel V1 契约对齐：

- 使用 SEM 已 enrollment 的每 Runner credential 和绑定 key version 的 PoP session 作为 V1 channel identity；绝不在 AI-PM 创建第二套 Runner identity store。
- 将 SEM receipt 视为持久化接受/协调证据，不视为主机报告真实的密码学证明。
- 当前 Data Channel draft 未规定 Runner-signed payload envelope、artifact-fetch endpoint 或 hardware attestation。这些是明确的 V2/extension 候选，不是 V1 假设。
- Internal HTTP 模式在受控网络段上为明文，明确不属于 transport security。必须保留部署限制；不得称 channel 为 production-secure 或 mutual encryption。
- 若未来批准 evidence-envelope extension，首先在 SEM protocol authority 中定义 key custody、key epoch、rotation/revocation、canonical serialization、digest/signature coverage、test vectors 和 compromise assumptions。Hardware attestation 是独立可选层级，绝不能从 OS 类型推断。

### 18.5 采集授权与共享主机隐私

区分两类采集：

**A. SEM operational health**

- 目的：Runner online/health、supervisor version、支持的协议和 capacity/load signals。
- 授权：SEM enrollment 和 operational policy。
- 范围：仅 Runner/host operational registry。
- Project 可见性：默认拒绝。

**B. Project 授权的 repository/run evidence**

- 目的：repository manifest/module observation，或特定 Run 的证据。
- 授权：AI-PM 检查 Project membership 和 repository binding；有界 SEM dispatch/collection grant 标明精确 Project、repository、commit、Run（如适用）、允许的 collectors 和 expiry。
- 范围：仅 allowlisted repository roots 和声明的 evidence classes。
- 共享主机：不得采集宽泛 host inventory、其他 Project paths、process lists、environment dumps 或 tenant metadata。
- 重新分配：新的 Project binding 需要新授权；旧证据保留原不可变 scope。
- 默认规则：不得任意采集环境变量、secrets、home-directory scans、完整 process command lines 或无界日志。上传前脱敏，服务端再次检查。
- 采集失败或被拒字段记录为 omissions；collector 不得为了“扫描完整”而静默扩大 scope。

### 18.6 依赖门禁清单

所有适用门禁必须在精确 commit 上独立验证后，才能启动 Cognition ingestion 实施：

1. SEM Runner identity enrollment、key rotation/revocation 和 authorization 已合并/发布并测试。
2. Linux Runner Data Channel integration 已合并/发布，精确 HEAD CI 通过，真实主机 event/receipt 测试通过。
3. Windows Runner WSS/data-channel integration 已合并/发布，精确 HEAD CI 通过，包括支持时的 service/interactive-session 行为。
4. 两个平台生成等效的契约级证据，并显式标注平台差异。
5. SEM 验证 sequence/replay、generation fencing、payload integrity、artifact digest 和 terminal receipt。
6. AI-PM 在不使用 mock executor 的情况下端到端协调真实 Runner Run，包括 retries、late events 和 process exit。
7. Delivery submission、Review 和 Human Acceptance 保持分离，并有真实集成证据。
8. 安全测试覆盖 cross-project binding、revoked key、replay、altered digest、shared-host scope、secret redaction 和 artifact substitution。
9. 只有门禁 1–8 全部通过后，才可考虑只读/隔离的 ProjC evidence intake pilot。

审计基线中的 Draft PR 和 mock-executor E2E 不满足这些门禁。实际授权阶段必须刷新当前 PR 状态、精确 HEAD 和 CI。

精确基线补充说明：

- ProjC 当前 seed 三个 `object_type` 值（`repository`、`tech_stack`、`repository_module`）。Relationship 和 conflict 是独立 aggregate，不是额外 `object_type`。
- Migration 0025 中 `projc.source.source_kind` 有九值 allowlist；`projc.proposal.origin_kind` 有独立的六值 allowlist。Runner intake 必须分别扩展适用 CHECK。
- 当前 `projc.register_source` 插入时没有 natural-key uniqueness constraint；历史契约将每次 analysis 一个 source 视为调用约定。`projc.evidence` 有 evidence-identity unique constraint。V1.1 幂等提案必须保留这一差异，并在可重试 Runner ingestion 前要求事务型 source idempotency ledger/constraint。
- PC `register_evidence` 已支持将 `evidence_type='test_result'` 附加到特定 PC object revision。它没有专用 Run/Delivery/attempt/verifier/environment pins。应扩展这条类型化 evidence 路径，而不是另造无关的第二套 evidence store。

## 19. 第二次独立评审处置——2026-12-07

第二次评审：[DEV-TASK-022 第二次独立评审](../reviews/DEV-TASK-022-SECOND-INDEPENDENT-REVIEW-2026-12-07.md)。

评审确认 V1.1 职责拆分，同时收紧四项重要契约：

- 当前 SEM Data Channel V1 覆盖 identity-bound sessions、heartbeat/resource reports、pull delivery、receipts、process observations 和 release；**不**定义任意 test/artifact evidence transport 或 Runner-signed evidence envelope。
- SEM `internal-http` 为明文，明确不是 transport security。不得将当前 channel evidence 描述为 hardware-attested 或 production-secure。
- PC 已支持附加到 PC object revision 的 `test_result` evidence；缺少的是一等 Run/Delivery/attempt/verifier/environment traceability pin。ProjC `implements` 与测试验证无关。
- ProjC 有三个 seed `object_type` 值；relationship/conflict 是独立 aggregate。`source_kind` 和 `origin_kind` 有不同 allowlists；source registration 没有行级幂等，而 evidence identity 有。

当前跨仓库门禁快照：

- SEM Data Channel PR #24 和 R2 hardening PR #28 仍为 Draft；PR #28 合并前需要 R3 独立评审。
- SEM R1 PR #25 和跨仓库 G1 PR #26 仍为 Draft/CHANGES_REQUIRED。
- SEM identity revoke/re-enrollment design PR #33 仍为 Draft，并有独立的 Owner/Review 门禁。
- Linux 和 Windows Runner 主线仍不包含 SEM Data Channel clients。Windows README 仍写 WSS，而 SEM 较新的 V1 方向是 HTTP；实施前必须协调该文档不一致。

处置：**有条件接受继续设计；不代表设计冻结或实施就绪。**DEV-TASK-022 仍为 In progress。未授权 source/protocol/Runner 实施或 runtime 操作。

## 20. V1.2 候选——2026-12-09 实时证据刷新

状态：**V1.2 候选修订，仍为 Draft。**本节根据 2026-12-09 只读刷新更新设计证据基线和门禁清单，记录见 [Ledger §12](../plans/DEV-TASK-022-LIVE-CROSS-REPOSITORY-GATE-EVIDENCE-LEDGER-2026-12-07.md)。当前证据不反驳 §§1–19 的任何条款；V1.1 架构契约（职责拆分、证据分类、envelope 对 transport/receipt/attestation proofs 的区分、正交验证维度、幂等矩阵、采集授权类别）**保持原样有效**。变化的是本设计必须引用的事实基线。

### 20.1 基线刷新（规划时替代 §2 锚点表）

| 仓库（当前名称） | 2026-12-09 默认分支 HEAD | 相较审计锚点的实质变化 |
|---|---|---|
| `Idevance/ai-pm` | `master` `1e85c77d75cf145838f1068f3c1850fe07261f3d` | SDK consolidation 已合入：`crates/idevance-sem-sdk`（PR #53）；精确 HEAD 的 PA-07/PA-08 CI 成功；仓库内 Runner（`apps/ai-pm-runner`）仍存在（PR #26 仍 Draft） |
| `Idevance/sem`（原 `smark-sem`） | `main` `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` | `idevance-sem-*` crate 命名（PR #36）及 `idevance-sem-protocol 0.1.0` publish wrapper + workflow（PR #38）已合并；尚未完成发布（crates.io 404；workflow_dispatch publish attempt run 48064352956 在 occupied-version guard 失败；修复分支 `fix/sem-contract-publish-api-guard` @ `e9b3fc68` CI 失败，尚无 PR） |
| `Idevance/linux-runner`（原 `smark-linux-runner`） | `main` `59380b34a1fdeb2d187099718250fb8d8927a37e` | LNX-07 真实 cgroup-v2 acceptance 经 PR #19 合并；issue #18（launch-before-exec integration）仍开放 |
| `Idevance/window-runner`（原 `smark-window-runner`） | `main` `1203a07472177485f56e3d086225e2fc8f06b460` | 无变化 |

仓库重命名不改变本设计中的任何所有权/权威声明；所有 SEM/Runner 职责边界对重命名后的仓库仍然适用。

### 20.2 Identity lifecycle 状态变化及其信任影响

- Owner 决策 **IDL-OD-08 已决定**（2026-12-08）：发布 `runner revoke` 前必须移除旧的 `recover-key` mutation surface；实现位于 SEM PR #35（`f7740510…`，Draft，包含三次已验证的绿色运行，其中包括编排的 PostgreSQL redeem-vs-revoke interleavings）。
- PR #33 的 R6 设计评审（`eb4524b7…`）是**Owner 指定的同执行器评审，明确不是独立评审**；此前 R4-X 独立专家评审对 R5 返回 CHANGES_REQUIRED。Revoke 路径明确移除了 900 秒 quiescence gate（已记录的安全降级），R3-X-01（planned-rotation exact-replay）仍开放。
- **设计后果：**§6.1 identity chain 和 §18.6 gate 1 不得视为 identity lifecycle 已关闭。以下门禁清单要求在授权任何 Runner-client 实施前，对 identity lifecycle 进行**独立安全评审**（覆盖 revoke、re-enrollment、quiescence-downgrade acceptance 和 R3-X-01）；同执行器评审或 Owner waiver 均不满足要求。若 Owner 永久豁免 identity lifecycle 独立评审，必须在 Owner decision register 中记录明确的风险接受决策，不得静默继承。

### 20.3 依赖门禁清单刷新（替代 §18.6 状态，不改变顺序）

| § | 门禁项 | 2026-12-09 状态 |
|---|---|---|
| 1 | SEM identity enrollment/rotation/revocation 已合并、发布、测试**且独立评审** | 部分推进：PR #34（mutual key rotation）已合并 main；revoke design R6（PR #33）+ implementation（PR #35）仍 Draft；评审非独立；R3-X-01 开放；**未满足** |
| 2 | Linux Runner Data Channel client 已合并/发布并通过真实主机 event/receipt 测试 | 未开始；identity branch 未变；LNX-07 本地 containment 已合并（PR #19），但 issue #18 仍开放；**未满足** |
| 3 | Windows Runner Data Channel client 已合并/发布 | 未开始；main 和 identity branch 未变化；**未满足** |
| 4 | 两个平台具有等效契约级证据 | 未满足（无 clients） |
| 5 | SEM 验证 sequence/replay、fencing、integrity、artifact digest、terminal receipt | 未满足；Data Channel stack #23/#24/#25/#26 仍为 Draft；契约仍是 DRAFT/未冻结 wire，未进入 main |
| 6 | AI-PM 不使用 mock executor 的真实 Runner Run E2E | 未满足；`MockSemPort`/fake executor 仍是 master `1e85c77d` 当前实现；DEV-TASK-021 仍为 Proposed |
| 7 | Delivery/Review/Human Acceptance 真实集成证据 | 未满足 |
| 8 | 安全测试（跨 Project binding、revoked key、replay、digest、shared-host、redaction、substitution） | 未满足 |
| 9 | 隔离的 ProjC intake pilot | 被 1–8 阻塞；在 `1e85c77d` 重新验证 ProjC allowlists 未变（origin_kind 六值、source_kind 九值，无 `runner_observation`）；`pc.evidence` 仍缺 Run/Delivery/attempt/verifier/environment pins |

### 20.4 当前源码契约重新验证（满足本修订 §18.2 第 7 项）

2026-12-09 在精确 ai-pm master SHA `1e85c77d75cf145838f1068f3c1850fe07261f3d` 重新阅读；结果与 V1.1 契约所依据的审计基线一致：

- `projc.proposal.origin_kind` CHECK 和 `projc::proposal::ORIGIN_KINDS` 仍是六值 allowlist；`projc.source.source_kind` 仍为九值；二者都没有 Runner-origin kind。Runner intake 仍需分别扩展两个 allowlist，并增加 §18.2 所述专用入口。
- `pc.evidence` 仍支持绑定 PC object revision 的 `test_result`，并具有 `file_path` + `commit_sha`，但没有 Run/Delivery/attempt/verifier/environment columns。§8 第 8 步和 G6-B 保持原样。
- AI-PM 的 SEM 集成现通过整合后的 `idevance-sem-sdk` crate；这只是依赖命名变化，不改变 Run/Delivery evidence model，也没有增加真实 delivery loop。

### 20.5 触发实质性（契约变更）修订的条件

为保持可追溯性，本次刷新识别出以下未来触发条件；目前均未发生：

1. SEM Data Channel V1 wire-freeze（使 §18.4 能引用精确 V1 trust profile，而不再写“与草案对齐”）。
2. ProjC 对 `runner_observation` source/origin kinds 的批准或拒绝（解决 §16 项 2/6）。
3. PC-owned validation-evidence model 决策（解决 §16 项 3 和 G6-B）。
4. SEM 对 evidence-envelope extension/artifact-fetch channel 的决策（解决 G6-A scope）。
5. `idevance-sem-protocol` 发布以及 publish-guard fix 的结果（影响 §18.2 第 7 项的 SDK distribution 假设，不改变架构）。

V1.2 仍是候选：尚未设计冻结，DEV-TASK-022 也未达到实施就绪。实施授权仍按 §17 单独设门禁。
