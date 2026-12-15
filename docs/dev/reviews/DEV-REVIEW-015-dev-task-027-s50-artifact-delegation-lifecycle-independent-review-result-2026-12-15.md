# DEV-REVIEW-015 §50 — Artifact Delegation 生命周期独立对抗审查结果 — 2026-12-15

- 审查对象：DEV-TASK-027 §50 Artifact Delegation（LMMS 授权凭证）生命周期作者审计
- 作者报告：docs/capabilities/audits/DEV-TASK-027-ARTIFACT-DELEGATION-LIFECYCLE-AUDIT-2026-12-15.md
- 审查性质：固定提交只读源码、迁移、测试源码与文档审查
- 总体结论：作者审计的核心生命周期缺口成立；DELG-01/02 确认，DELG-03/04/05 收窄。未发现需要撤回的核心发现，但纠正了若干证据表述，并发现 AS 一份 V10 阻断清单已过期。
- 本结果只关闭 DEV-REVIEW-015 §50，不验收 DEV-TASK-027，不授权实施或修复。

## 1. 固定基线与漂移

| 仓库 | 审查固定基线 | 审查时远端 main/master | 结果 |
|---|---|---|---|
| Idevance/ai-pm | 44bd2be64838032f409708d817d80c7959c0ded3 | 44bd2be64838032f409708d817d80c7959c0ded3 | 固定基线即远端 tip |
| Idevance/artifact-service | c83aa1c99b35cfb5490125ad7a2e18524fee8b1c | c83aa1c99b35cfb5490125ad7a2e18524fee8b1c | 固定基线即远端 tip |
| Idevance/sem | 73e643695c7c54bb7bb6a6e1db2398b4c4fa360b | e242eee7a1448abebda55b56ddf23033a135589c | 固定 pin 是当前 tip 的祖先；compare 显示 ahead 23 / behind 0，未替换固定 pin |
| Idevance/dev-ai-om | 审查启动基线 6e5fe905e5117ab00c70b7a2275dcfd8e047120a | 同左 | 本结果仅写入此仓库 |

SEM 边界搜索在当前 tip 未发现 delegation 实现命中；本审查不以此替代固定 pin，也不把 SEM 后续提交纳入本节结论。作者报告对 SEM 固定 pin 的 docs-only 结论未发现反证。

## 2. 方法与证据完整性

1. 按 §50 指定 SHA 重新读取 AI-PM 与 artifact-service 源文件；没有以当前分支漂移内容代替固定 pin。
2. 作者列出的 14 个 AI-PM 文件引用 blob 全部逐一匹配，包括 SDK claims / signer / delegating client、网关、publisher、viz 应用服务、REST 路由、测试与设计文档。0061 migration blob 也匹配。
3. 另行读取 AI-PM auth.rs / support.rs，以及 artifact-service main.rs、auth.rs、JWKS cache、HTTP route handlers、应用服务与 V10 operation-binding 文件。
4. 对 pm_delegation / delegation_revocation / is_revoked / with_shared_signer / ArtifactArchive / ArtifactDelete / OutputDownload 等符号做交叉搜索。搜索结果与固定文件内容一致：未找到 delegation ledger DDL、撤销请求消费者或额外 SDK 动作入口。
5. 未运行任何测试、服务、数据库或 runtime repro；所有测试仅检查测试源码。部署环境变量、生产配置、LMMS file-service 信任状态与真实请求行为均为 NOT VERIFIED。

## 3. 作者发现逐项裁决

| 作者发现 | 独立裁决 | 严重度校准 | 核心判断 |
|---|---|---|---|
| DELG-01 签发台账与撤销生命周期双侧缺失 | **CONFIRMED（后果表述收窄）** | P2 候选维持 | 无 delegation issuance persistence；AS revocation port 未进入生产状态或请求路径 |
| DELG-02 生产签发路径使用纯签名实现 | **CONFIRMED（装配路径纠正）** | P2 候选维持 | 实际生产 adapter 直接构造 Rs256Signer；持久化 signer hook 没有接入 adapter |
| DELG-03 §3.0 验证链闸门未完整落地 | **NARROWED** | P3 候选维持，独立 auth 风险不得淡化 | 真人通道、service/ct 拒绝已存在；严格 aud 与 purpose 必须存在的要求仍未满足 |
| DELG-04 字节面与 Action 词表/路由不一致 | **NARROWED** | P3 候选维持 | 字节下载确实走 LMMS FileServiceStore；但 15 个词表项并非全部可由当前 SDK 签发 |
| DELG-05 publish_version 非原子、未使用 CAS | **NARROWED** | P3 候选维持 | 两个 HTTP 写请求各自有新 jti，但共用同一个 Grant/delegation_id；无自动补偿，文档明确要求人工对账 |

### 3.1 DELG-01 — CONFIRMED：签发台账与撤销消费者缺失

**AI-PM 侧证据**

- 设计目标要求签发即写 pm_delegation，并通过 jti 建立撤销查询闭环；设计文档仍是 DRAFT / 待第二轮独立安全评审。
- SDK 的 build_write_claims / build_read_claims 每次构造新的 jti；delegation_id 来自 Grant。Grant helper 生成 UUID，但这只是内存值，不是数据库写入。
- Grant.delegation_id 的字段注释称其为 pm_delegation 外键；固定基线中不存在对应 delegation 表或 revocation 表。
- 对 pm_delegation 的代码搜索命中集中在设计文档、SDK 注释/字段注释与 preview-key 脚本，没有 migration DDL 命中。作者所述 66 个 migration 文件的精确文件数，本审查未通过目录枚举重新计数；但无 delegation DDL 的结论得到独立搜索与 0061 migration 核验支持。
- Delegated<T> 确实返回 claims / jti / exp；生产 adapter 主要使用 into_value() 或直接丢弃写调用返回值，没有把 claims 转成签发台账、撤销记录或审计事件。
- migrations/0061_viz_artifact_service_ref.sql 只增加 viz.artifact 的 service reference 字段，不建立 delegation 生命周期表。

**artifact-service 侧证据**

- port/revocation.rs 定义 DelegationRevocationChecker 与 FailClosedRevocationChecker，但固定基线 AppState 只有 DelegationVerifier，没有 revocation checker 字段。
- 生产 AiPmDelegationVerifier::verify 路径只做 JWKS、签名、iss/aud/purpose、时间、claims 形状与 action 验证；没有调用 is_revoked。
- 对 is_revoked / DelegationRevocationChecker 的仓库代码搜索未发现生产消费者；状态装配也未注入 checker。V11 在生产路径中不存在。
- port/revocation.rs 模块注释声称生产装配使用 FailClosedRevocationChecker、写路径保持关闭；这与 state.rs 的真实装配不一致。该注释是过期说明，不能作为运行时 fail-closed 证据。

**影响范围收窄**

作者报告“AI-PM 停机时 AS 写平面仍会继续接受请求”的绝对化表述需要收窄。AS JWKS cache 在缓存年龄小于 15 分钟时允许 last-known-good key 命中；超过最大陈旧时间且刷新失败才 fail-closed。委托 token TTL 上限为 300 秒。因此，在 AI-PM/JWKS 不可用时，已签发且未过期的 token 仍可能在缓存可用窗口内通过验证；但不能据此断言任何 AI-PM 故障状态下 AS 永远继续接受写入。真正成立的缺口是：没有每请求在线撤销检查，也没有 Q1 所要求的即时撤销/停机联锁；已有 token 的剩余接受窗口受 token exp 与 JWKS cache 规则共同约束。

结论：DELG-01 CONFIRMED。P2 作为候选严重度合理；部署 issuer 清单是否非空、生产实际接受窗口与真实暴露均 NOT VERIFIED。

### 3.2 DELG-02 — CONFIRMED：生产 adapter 无持久化 signer 接入路径

作者对“纯签名生产路径”的核心判断成立，但实际调用链应更精确：

1. pm-api 的生产 router 选择 VizPublisherWiring::FromEnv。
2. routes.rs 调用 DelegatingArtifactPublisher::from_env()。
3. from_env() 调用 DelegatingArtifactPublisher::new()。
4. 该 new() 直接创建 Rs256Signer，并将其作为 SharedDelegationSigner 传给 DelegatingClient::with_signer()。
5. 该路径没有包装任何签发台账写入实现；缺少 signer 配置时 adapter 不装配，viz 写路径返回 ServiceNotConfigured。

ArtifactGateway::with_shared_signer 确实存在，但它属于单独的 ArtifactGateway 类型，固定基线没有生产调用方；实际 DelegatingArtifactPublisher adapter 不经由该类型装配，也没有对应的共享 signer 注入入口。因此，不能把 with_shared_signer 描述成一个只需配置即可启用的生产扩展点：当前真实 adapter 路径没有把它接入。

结论：DELG-02 CONFIRMED。§5.1“签发即写、写入失败即不签发”无法由当前生产 adapter 路径实现。P2 候选维持；生产环境是否启用该 adapter 仍 NOT VERIFIED。

### 3.3 DELG-03 — NARROWED：§3.0 不是全链路零实现

作者报告正确指出 require_bearer 在 auth.rs 调用 verify_token(token, jwks, None)，没有向 JWT 验证器传入预期 audience。但其“§3.0 验证链未实现”需要拆分：

**固定基线已经存在的防线**

- AuthenticatedIdentity.auth_mode() 将 purpose=user_login 映射为 interactive；api_key/auth_code、service/resource 与未知 purpose 分别映射为非 interactive 或 unknown。
- resolve_principal 路径拒绝 roles 含 service 的主体，并拒绝 ct=true 的跨租户 token。
- viz 写入口调用 require_project_visible 与 require_human_decision_context。
- require_human_decision_context 只允许 interactive（或受限 dev/test off），并再次查询数据库确认 principal.kind='human'。
- delegation claims 的 actions 不由 HTTP 请求体传入；SDK 从已定稿 WriteBinding 取单一 action，claims 字段私有。

**仍未满足的 §3.0 条件**

- verify_token(..., None) 不校验用户 JWT audience。
- AuthenticatedIdentity.auth_mode() 对 purpose 缺失的旧令牌保留兼容推断：只要 aud 存在就映射为 interactive。因此它没有强制 purpose 必须明确等于 user_login。
- 因而，不能仅凭 claims 的 action 构造不可由调用方控制，就把 §3.0 缺口解释成纯文档流程问题。action claims 结构性安全，与上游用户 JWT 的 aud/purpose 认证边界是两个不同问题。

结论：DELG-03 NARROWED。准确表述是“§3.0 严格 aud 与 purpose-presence gate 未完整落地；其他 service/ct/human/channel 防线已有实现”。P3 候选维持，但不把既有 P0-02 用户 JWT audience 问题淡化或并入本节重新定级。真实上游 token 组合与可利用性 NOT VERIFIED。

### 3.4 DELG-04 — NARROWED：字节面分离成立，15 项并非全部可签发

**路由与 Action 词表**

- artifact-service routes/mod.rs 的完整路由表没有 output download、artifact archive、artifact delete 路由。
- AI-PM Action::ALL 有 15 项，其中 11 个写动作、4 个读动作。
- 当前 SDK 的 ReadAction 只有 3 项；WriteOperationType 只有 9 项。build_write_claims 的 action 来自 WriteBinding，build_read_claims 的 action 来自 ReadAction。
- 因此，当前 SDK 实际可构造 12 类动作。artifact:archive、artifact:delete 与 output:download 是词表中存在、验证器可解析、但没有当前 SDK 签发入口且没有 AS 路由的 3 项。
- 所以作者报告“3 of 15 mintable actions”不准确；应写为“15 项 Action vocabulary 中有 3 项无当前 SDK mint path 且无 AS route”。

**字节面**

- fetch_spec 与 fetch_output 先使用 VersionRead delegation 读取 AS 版本/manifest 元数据，随后通过 LMMS FileServiceStore.store.get(tid, object_id) 直接取回字节。
- 输出字节不经过 artifact-service output download route，也不受独立 output:download action 的 AS 路由授权。
- 这确认了授权面分离，但不等于已证明未授权用户可以读取对象：LMMS file-service 的 resource-token、tenant/object scope 与 F-24 六项信任条件均未在本审查中验证。

结论：DELG-04 NARROWED。P3 候选维持；字节面的实际访问控制有效性 NOT VERIFIED。

### 3.5 DELG-05 — NARROWED：CAS 缺失与跨服务部分提交成立

**确认部分**

- decide_approval(approve) 在 PostgreSQL transaction 内读取审批行 FOR UPDATE、校验 pending 与双锚，然后在本地审批状态提交前调用 ArtifactPublisher::publish_version。
- publish_version 顺序执行 commit_version 与 set_current_version 两个独立 HTTP 请求。
- 唯一 AI-PM caller 将 expected_current_version_id 设为 None；AS 服务层只有在该字段为 Some 时才比较 current pointer，因此当前调用没有使用 CAS 锚点。
- AS commit_version_session 对非 Pending 版本返回 VersionConflict。若远端 commit 已成功而 set_current_version 失败，本地事务回滚；重试会在再次 commit 时遇到已非 Pending 状态，不能自动继续到 setCurrent。
- AI-PM port 文档明确记录该残余窗口并写明“需人工对账”。因此准确结论是缺少自动补偿/程序化 reconciliation；并非完全没有任何人工处置提示。

**必须纠正的 claims 细节**

- publish_version 只调用一次 Self::grant()，并把同一个 Grant 同时传给 commit_version 与 set_current_version。
- SDK 每次 send_write 都重新调用 build_write_claims，故两次请求各有新的 jti。
- 但 build_write_claims 将 delegation_id 直接复制自 Grant；因此两张 token 的 jti 不同、delegation_id 相同。作者报告中“每次 HTTP 调用 fresh delegation_id/jti”的表述不准确，应改为“每次 HTTP 调用 fresh jti；publish_version 的两个请求共用同一 delegation_id”。

结论：DELG-05 NARROWED。两次外部提交、CAS 未使用与自动恢复缺失均确认；delegation_id 的唯一性描述已纠正。P3 候选维持。

## 4. 新增审查观察：AS V10 阻断清单已过期

artifact-service 固定基线 docs/security/WP-LMMS-DELEGATION-03/REMAINING-BLOCKERS.md 仍写着 V10“零生产调用点”、artifact_id / operation_id 目标比较未实现。

但同一固定基线的代码显示：

- routes/artifacts.rs 的 9 个写 handler 均构造 WriteOperationBinding；
- service/artifact.rs 的 9 个对应写服务入口均调用 enforce_write_binding；
- operation_binding.rs 实现 caller_request_id、v1 request fingerprint、artifact_id 目标比较，以及 generation:cancel 的 operation_id 比较。

因此，作者报告“V10 已接线 W1–W9”的代码判断成立；REMAINING-BLOCKERS.md 的 V10 现状段落已过期。该观察不改变 DELG-01/02/05 裁决，也不授权修改 artifact-service 文档。operation_id 目前只对 generation:cancel 执行精确比较，其余路由按 D1 暂不比较；这是源文件明示的边界，不在本审查中扩张为新缺陷。

## 5. 关键机制与测试源码复核

**确认存在的机制**

1. DelegationClaims 字段私有；写 claims 的 action 来自 SDK 已定稿 WriteBinding，而不是客户端提供的 actions 数组。
2. 写 token 必须有 caller_request_id；目标 artifact 不匹配、无目标路由携带 artifact_id 时签发侧拒绝。
3. TTL：默认 120 秒；SDK issuance_window 与 Rs256Signer::with_ttl 限制不超过 300 秒；AS validate_time_claims 再次限制 exp > iat 且 TTL ≤ 300 秒。
4. RS256、kid-strict JWKS、固定 audience=artifact-service 与 purpose=delegation；AS 配置为空时装配 ClosedDelegationVerifier，默认拒绝。
5. AS V10 在 9 个写服务入口执行；请求指纹由 method、实例化 path、caller 与 body 重算，不依赖调用方头字段。

**测试源码边界**

- AI-PM SDK 有 claims / signing / TTL / binding 单元测试；artifact_publisher adapter tests 覆盖调用顺序、服务引用与 file-service 中转，但没有签发台账持久化或撤销闭环测试。
- artifact-service operation_binding.rs 有 binding helper 单元测试；FailClosedRevocationChecker 有端口单元测试，但生产请求路径没有 checker 接线，故该单元测试不能证明生产撤销 fail-closed。
- 未执行任何测试；没有 HTTP E2E、部署配置或运行时撤销验证结论。

## 6. 最终裁决与未验证事项

| 项目 | 结果 |
|---|---|
| DELG-01 | CONFIRMED；P2 候选维持；将“AI-PM outage”后果收窄为无即时 revocation/liveness 联锁，已签发 token 在 TTL/JWKS cache 条件内仍可能通过 |
| DELG-02 | CONFIRMED；P2 候选维持；生产 adapter 的纯签名装配路径与死注入钩子已确认 |
| DELG-03 | NARROWED；P3 候选维持；缺严格 JWT aud 与 purpose-presence gate，其他 human/service/ct 防线已存在 |
| DELG-04 | NARROWED；P3 候选维持；3 个无路由 Action 不是当前 SDK 可 mint 的动作；file-service 字节授权仍未知 |
| DELG-05 | NARROWED；P3 候选维持；两 token jti 不同但共享 delegation_id；缺自动恢复，已有人工对账提示 |
| 新观察 | AS REMAINING-BLOCKERS.md 的 V10“零生产调用点”陈述过期；代码已接线 W1–W9 |

以下全部保持 NOT VERIFIED：

- 生产环境 ARTIFACT_API_DELEGATION_ISSUERS 与 AI-PM ARTIFACT_SERVICE_* 的实际配置。
- 生产环境是否真正启用 artifact-service delegation issuer，以及具体请求接受情况。
- AI-PM / JWKS 故障期间已有 token 的真实接受窗口与部署拓扑。
- LMMS file-service F-24 六项信任条件、resource-token endpoint 与字节访问控制。
- LMMS token-service 当前签发的 JWT purpose / aud / ct / roles 组合及其部署差异。
- 前端 viz 真实消费、下载与代理路径。
- 所有运行时、部署、网络、数据库与端到端行为。

## 7. 关键源码与 blob SHA

### AI-PM 固定 pin 44bd2be6

| 路径 | blob SHA |
|---|---|
| crates/idevance-artifact-client/src/delegation.rs | 3f001f47d19b2deab4778b00953066831e7066cf |
| crates/idevance-artifact-client/src/signer.rs | 4cd06153aca6032926afaa5c87809e2a56f8a5e1 |
| crates/idevance-artifact-client/src/delegating.rs | c4217bdda94c35627b8ce4ec6fa781b8c9f67e71 |
| crates/pm-infrastructure/src/artifact_gateway.rs | 05b7d2a7a5c64c054b8ab1cc2ff3bbfc4aa807ea |
| crates/pm-infrastructure/src/artifact_publisher.rs | 57934363f06f150c8894f8f958a1712d9cbc5b8a |
| crates/pm-application/src/visualization/artifact_service.rs | ab52e1a7b7ffb5edc639a47990a4b3581ec0b64d |
| apps/pm-api/src/routes.rs | 8e9acbd505b4319feac18c89639fa7784958e193 |
| apps/pm-api/src/viz_handlers.rs | 230433ef9fc694739c1976bde364e28d9912929e |
| apps/pm-api/src/auth.rs | 7e9963fab3e28c318a4af2760771bd923f3e1ee2 |
| apps/pm-api/src/support.rs | a6ca2b9a847a1cf9c5809d212814b99b4d2bfaab |
| crates/pm-infrastructure/tests/artifact_publisher.rs | 52dd0b5cf9d3a8b1abe526591bf36ea3d50beb25 |
| crates/pm-infrastructure/tests/integration_sdk_smoke.rs | 74408f4252fe3eab33f65b477a7fea81d5466b74 |
| docs/architecture/WP-LMMS-DELEGATION-01-AI-PM-INTEGRATION.md | 131344e9e6cda47842ed5dbf87fa70ee0ba260bc |
| migrations/0061_viz_artifact_service_ref.sql | f1807e3af7c5f5f63517b850e86e6d1ad489caae |

### artifact-service 固定 pin c83aa1c9

| 路径 | blob SHA |
|---|---|
| crates/artifact-application/src/port/revocation.rs | 07da46ffe59954fb492f05cd6d3e68effcbc8ae6 |
| crates/artifact-infrastructure/src/delegation/mod.rs | 228f8109519e8f0474cf0ec6a29798e1f582bb9f |
| crates/artifact-infrastructure/src/delegation/ai_pm.rs | 98d6bdf9ca38b9467277f36e4441f3fa04dee504 |
| crates/artifact-infrastructure/src/delegation/jwks.rs | fce3f398ba6d6568deb739fd5a39b8f61515dae9 |
| crates/artifact-application/src/service/operation_binding.rs | 46bdab2698b4c5a38072d306d899efa8dc6f25cc |
| crates/artifact-application/src/service/artifact.rs | f295a03e221c80dffc5f99c867c00cbee85413ef |
| apps/artifact-api/src/state.rs | ffdbfadf084ccab8017273fe963637c0b7fb4c9c |
| apps/artifact-api/src/config.rs | 98d40be403bde3ab4abc679a5541cec839adf6d3 |
| apps/artifact-api/src/main.rs | 2502401fa9ff387c8b3a17faa26881edb7091253 |
| apps/artifact-api/src/auth.rs | 0ec2b8d6d28f66cc3793aeaece0d4405c77e87f6 |
| apps/artifact-api/src/routes/mod.rs | 4bc6698caf075b969d9678b6c76048ad85436a21 |
| apps/artifact-api/src/routes/artifacts.rs | 2c35fecee8334caaddacc6e3bc6460eb0458a913 |
| docs/security/WP-LMMS-DELEGATION-03/REMAINING-BLOCKERS.md | 55e46528be8b94d9f5592218b5596a6de609b5c0 |

## 8. 范围与授权声明

- 审查仅读取 AI-PM 44bd2be6、artifact-service c83aa1c9、SEM 边界 pin 73e64369。
- 本轮唯一写入目标是 Idevance/dev-ai-om 的审查结果、DEV-REVIEW-015 §50 状态登记、DEV-TASK-027 进度登记与审查索引。
- 未修改 ai-pm、artifact-service、sem 或任何实施仓库；未修改 Schema、Migration、API、协议；未创建实施 PR；未执行测试、服务、数据库或 runtime repro。
- DEV-TASK-027 仍为 In Progress / Authorized（固定基线只读审计 + dev-ai-om 文档写入）。
- §50 独立审查完成不等于 DEV-TASK-027 验收；DELG 严重度仍是供 Owner 裁决的候选校准；本报告不授权 DEV-TASK-020 / 031 / 036 或任何修复工作。
