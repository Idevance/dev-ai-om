# DEV-TASK-165 — Owner Decision Record V0.1

- 状态：**ALL OWNER DECISIONS RECORDED — OD-01 / OD-02 / OD-03 / OD-04 DECIDED**
- 创建日期：2026-12-26
- 关联任务：[DEV-TASK-165 / Issue #54](https://github.com/Idevance/dev-ai-om/issues/54)
- 独立评审：[INDEPENDENT-ARCHITECTURE-REVIEW-REPORT-V0.1.md](./INDEPENDENT-ARCHITECTURE-REVIEW-REPORT-V0.1.md)
- 评审基线：`Idevance/dev-ai-om@634eefdb4ff89b846fabbe7e593900b85b33f2f3`
- 评审结论：**NEEDS REVISION**（0 BLOCKER / 6 MAJOR / 9 MINOR / 5 NOTE）

## 1. 本记录的目的与权限边界

本记录仅收集需要 Owner 明确裁决的产品、安全和跨任务治理事项。它不替 Owner 作决定，不改变任何已接受决策，不构成实现授权。

DEV-TASK-165 仍限定为只读审计、架构设计与治理文档。后续架构候选修订、独立复核和 Owner 验收必须分别记录。DEV-TASK-167 的 App Shell 实现授权不因本记录而扩大；不得据此开始 Goal-chat API 集成、认证改造、后端改动、生产切流或 Vue 退役。

## 2. Owner 决策摘要

| Decision | 关联 Finding | 需要 Owner 决定 | 当前状态 |
|---|---|---|---|
| OD-01 Alpha Goal-chat 等待与失败体验 | R-02 MAJOR | 是否接受当前 REST-first 后端条件下的 Alpha 降级体验，以及是否采用既有消息读端点条件轮询 | **DECIDED — A（2026-12-26）** |
| OD-02 React/Vue 并行期认证与令牌策略 | R-04 MAJOR | 选择现有 Bearer 会话延续方案，或另行提出安全/后端改造 | **DECIDED — A（2026-12-26）** |
| OD-03 Shell 决策基线 | R-05 MAJOR | DEV-TASK-166 React-native V0.2 是否正式取代 Owner 已确认的 V1 Shell 基线 | **DECIDED — A（2026-12-26）** |
| OD-04 Goal-chat 审计缺口 | R-15 NOTE | 是否接受当前缺口作为明确限制并另立后端任务，及前端呈现边界 | **DECIDED — B（2026-12-26）** |

---

## 3. OD-01 — Alpha Goal-chat 等待、完成与失败体验

**关联 Finding：** R-02（MAJOR）  
**事实基线：** `ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7`。当前 Goal-chat 没有生成 SSE/WebSocket、单次 execution 读取或取消端点；单次团队回复是一次完整模型调用。消息面不暴露 execution 状态。失败只更新 execution 行，不写失败消息。相同 Subject 有 queued/running execution 时，新提交返回 `goal_chat_conflict`；该错误还与其他冲突原因共用错误体。旧 Vue 客户端已通过既有消息读端点每 2500ms 轮询，并以服务端消息集中出现对应 team_reply 作为完成事实。

**Owner 需要裁决：**

1. Alpha 是否接受以下已知限制：
   - 不提供 token streaming、生成进度或工具活动展示；
   - 同一 Subject 同时只允许一个在途提交；
   - 执行失败在当前消息读面不可见，客户端不能伪造失败结论；
   - 刷新/重连后，若最后一条仍是用户消息且没有对应 team_reply，只能显示中性「状态未知 / 等待回复」，不得推断成功或失败；
   - worker 执行循环若未启用，提交可能持续处于 queued；部署配置必须作为上线前置条件核验。
2. 是否采用现有消息读端点的条件轮询，以在 team_reply 写入后自动显示回复；若采用，是否接受以 2500ms 为初始周期并在页面隐藏时暂停、失败时退避的实现策略。

**可选决策：**

- **A — 接受 REST-first Alpha 降级（建议作为当前候选）**：使用既有消息读端点条件轮询；服务端消息集是完成事实；失败/刷新后状态保持中性未知；同 Subject 在途期间禁用发送；不新增或假设后端 API。GAP-API-01（D19-2 execution 读端点）继续作为后续后端依赖登记。
- **B — 接受 REST-first，但不自动轮询**：发送后保持中性等待，只有用户手动刷新/重新进入才重新读取消息；必须在 UX 中明确这一体验。
- **C — Alpha 不接受上述限制**：先暂停 Goal-chat Connected Alpha，另立后端任务补充 execution 状态读取/失败可见性等契约，再重新评估前端切片。

**协调方建议（非决定）：** A。它复用已存在读面，不虚构传输协议，且与旧 Vue 已验证的完成检测方式一致。需明确 409 的多种成因不能一律翻译为幂等冲突；在当前后端错误契约下，应采用保守、非误导的冲突提示。

**Owner 正式决定：** **A — 接受 REST-first Alpha 降级体验，并采用既有消息读端点条件轮询。**  
**裁决日期：** 2026-12-26  
**Owner 原文：**「我对 OD-01 的正式裁决是：A。」  
**决定落实边界：**
- 复用既有消息读端点；以服务端消息集中出现本次提交对应的 `team_reply` 作为完成事实，不新增或假设 execution 状态 API、SSE、WebSocket 或取消端点。
- 采用 2500ms 初始轮询周期；页面隐藏时暂停，轮询失败时退避。
- 不提供 token streaming、生成进度或工具活动展示。
- 同一 Subject 在途期间禁用再次发送；不得把所有 409 冲突统一解释为幂等冲突，提示必须保守且不误导。
- 执行失败或刷新/重连后无法确认时，只能显示中性「状态未知 / 等待回复」，不得推断成功或失败。
- Connected Alpha 开放前必须核验执行 worker 已启用；不得将 queued 误报为正在生成或已完成。
- GAP-API-01（D19-2 execution 读端点）继续登记为后续后端依赖。

本决定接受上述 Alpha 产品限制及条件轮询策略；不代表接受无限期无提示等待，也不构成后端 API 改造、实现、部署或 Connected Alpha 上线授权。具体等待提示与用户可见文案仍须在设计/验收中落实。

**Owner 补充说明：** 未提供。

---

## 4. OD-02 — React/Vue 并行期认证与令牌策略

**关联 Finding：** R-04（MAJOR）  
**事实基线：** 当前 pm-api 使用 Bearer JWT；未发现 Cookie/session 鉴权。旧 Vue 前端把 access/refresh token 存入 localStorage，并通过 IAM refresh 端点续期。React 候选一方面禁止持久化任何凭据，另一方面又称沿用当前会话模型，二者矛盾。不同源部署时 localStorage 不共享。旧前端依赖私有 registry SDK，现有 CI/registry 现实也需单独评估。

**Owner 需要裁决：**

选择 React Connected 模式的认证方向，并确认并行期部署形态。安全实现细节仍须有明确威胁模型与技术验证；本决策不应被理解为对某种浏览器存储方式的无条件安全背书。

**可选决策：**

- **A — 兼容现有会话模型**：在安全审查后沿用当前 Bearer access/refresh token 与 IAM refresh 流程；修正候选文档中绝对化的「绝不持久化任何凭据」表述，严格区分会话令牌与其他敏感授权上下文；优先评估同源不同路径部署以降低并行期会话割裂。必须补充 XSS 风险缓解、令牌生命周期、登出/租户切换清理、跨应用会话行为，以及私有 SDK/CI 获取方案。
- **B — 更严格的客户端存储/续期模型**：只有在证明现有 IAM 能力支持且无需后端变更后采用；需给出可验证的续期与刷新行为，不得假定存在未核实能力。
- **C — httpOnly Cookie / BFF**：作为长期安全方向候选，但涉及后端或网关改造，超出 DEV-TASK-165 范围；须单独立项、评审和授权，不得在本 Task 内实现。

**协调方建议（非决定）：** 暂以 A 作为架构兼容性候选进行设计，不等于已经接受 localStorage 的安全风险；在安全审查、部署拓扑和 IAM/私有 registry 验证完成前，不得把 Connected 认证标记为可实施或已验收。C 若更符合 Owner 的安全目标，应另立后端/BFF 任务。

**Owner 正式决定：** **A — 兼容现有 Bearer 会话模型。**  
**裁决日期：** 2026-12-26  
**Owner 原文：**「a」  
**决定落实边界：**
- React Connected 模式以现有 Bearer access/refresh token 与 IAM refresh 流程作为兼容性设计方向。
- 修正架构候选中「绝不持久化任何凭据」的绝对化表述；明确区分会话令牌与其他敏感授权上下文。
- 优先评估同源、不同路径部署，降低 React/Vue 并行期会话割裂。
- 必须补充并验证 XSS 风险缓解、令牌生命周期、登出/租户切换清理、跨应用会话行为，以及私有 SDK/CI 依赖获取方案。
- 在威胁模型、安全审查、部署拓扑、IAM 行为及私有 registry/CI 验证完成前，不得将 Connected 认证标记为可实施或已验收；本决定不构成对 localStorage 安全性的无条件背书。
- httpOnly Cookie/BFF 不属于本决定范围；若未来采用，须另立后端/网关任务并独立授权。

本决定仅确定架构兼容方向及必须完成的验证条件，不授权认证实现、后端改造、部署或 Connected Alpha 上线。

**Owner 补充说明：** 未提供。

---

## 5. OD-03 — DEV-TASK-166 React-native Shell 是否取代 V1 基线

**关联 Finding：** R-05（MAJOR）  
**事实基线：**
- `docs/设计/AI-协作-工作区-交互-基线-V1.md` 明确标记为 Owner 确认的产品/UI 决策基线，其中包含 Project 绑定的持久 AI Chat 区域。
- DEV-TASK-166 的 React-native V0.2 是 Owner 授权下形成的设计候选，仍待独立 UX 评审和 Owner 验收；其中提出不采用永久占据屏幕宽度的 AI Chat 侧栏。
- 已验收 Product-centric IA V0.2 对该 Chat rail 冲突没有作出裁决。DEV-TASK-166 API Capability Map 也明确要求冲突提交 Owner，不得静默覆盖。

**Owner 需要裁决：**

V1 Shell 基线是否由 DEV-决策-020 与 DEV-TASK-166 React-native V0.2 正式取代？此裁决影响 App Shell、跨路由 AI Chat 状态所有权，以及「无需全局状态管理器」的前提。

**可选决策：**

- **A — 维持 V1 Shell 基线**：保留 Owner 已确认的持久 AI Chat 区域；DEV-TASK-166 V0.2 作为待调整候选，独立 UX 评审应围绕冲突提出修订方案。
- **B — 正式以 React-native V0.2 取代 V1**：明确批准不设全局常驻 AI Chat rail；由此更新 V1 基线状态和相关决策记录，并要求 DEV-TASK-166 独立 UX 评审及其余文档统一引用新的已接受基线。
- **C — 暂不裁决，双方案保持兼容**：架构文档不得宣称任一方案已取代另一方案；必须说明两种 Shell 下的运行时状态托管差异，暂缓依赖该结论的全局状态管理决策与相关实现。

**协调方建议（非决定）：** 在 Owner 明确选择前采用 C 作为治理状态；不得将待评审 V0.2 标记为 accepted，也不得将 V1 标记为 superseded。

**Owner 正式决定：** **A — 维持已确认的 V1 Shell 基线。**  
**裁决日期：** 2026-12-26  
**Owner 原文：**「a」  
**决定落实边界：**
- 已确认的 V1 Shell 继续作为 React 新前端的正式产品/UI 决策基线，包括 Project 绑定的持久 AI Chat 区域。
- DEV-TASK-166 React-native V0.2 不取代 V1；作为设计候选，须围绕与 V1 的冲突进行调整，并接受独立 UX 评审及 Owner 验收。
- 不得将 V0.2 中取消全局常驻 AI Chat rail 的方案视为已接受决策。
- 本决定不改变整体迁移方向：现有 Vue 前端 `Idevance/ai-pm-frontend` 的功能将逐步迁移至 `Idevance/frontend`，并在迁移与验收完成后退役；该迁移/退役仍须遵循相应任务、验收和发布治理。
- 本决定仅确定 Shell 设计基线，不授权实现、切流、发布或 Vue 前端退役。

**Owner 补充说明：** 明确 Vue 到 React 的全量迁移方向；本项选择 A 只表示保留 V1 Shell，不表示保留 Vue 前端。

---

## 6. OD-04 — Goal-chat 受保护写操作的审计缺口

**关联 Finding：** R-15（NOTE）  
**事实基线：** 评审在 Goal-chat 应用/路由代码中未发现 audit 调用；现有 `governance.audit_log.project_id` 为 NOT NULL，而当前 Product-scoped Goal-chat 没有可直接对应的审计表示路径。前端不得声称 Goal 确认、Output retain、Domain Object activate、handoff 等操作已被审计，除非服务端提供可验证事实。

**Owner 需要裁决：**

- 是否接受当前审计缺口作为 Alpha 明确限制，并要求前端只展示服务端确证的审计事实；
- 是否单独建立后端设计/实现任务，定义 Product-scoped Goal-chat 操作的审计主体、归属、保留策略和查询面；
- 是否将特定受保护动作列为上线阻塞项。

**可选决策：**

- **A — 作为明确限制接受，另立后端任务**：前端不显示「已审计」或虚构审计记录；后端审计设计与实现独立立项。可按动作风险另行定义上线门槛。
- **B — 审计能力作为 Goal-chat Connected Alpha 前置条件**：先完成后端审计模型与可查询证据，再开放相关受保护写操作。
- **C — 对不同动作分级**：只对 Owner 指定的高风险动作设为上线阻塞，其余动作以明确限制上线；必须由后端契约说明哪些动作确实被记录。

**协调方建议（非决定）：** A 作为默认保守处理，并对高风险受保护动作保留单独的上线门槛评估。无论选择哪项，前端均不得把「请求成功」等同于「审计已记录」。

**Owner 正式决定：** **B — 审计能力作为 Goal-chat Connected Alpha 前置条件。**  
**裁决日期：** 2026-12-26  
**Owner 原文：**「B」  
**决定落实边界：**
- 在开放相关 Goal-chat 受保护写操作之前，必须先完成后端审计模型，并提供可查询、可验证的审计证据。
- 后端设计须明确审计主体、操作对象/归属、操作结果、时间、关联标识、保留策略及查询能力；Product-scoped Goal-chat 的归属问题必须得到明确处理，不能假设现有 project-scoped audit_log 可直接覆盖。
- 相关受保护写操作在审计能力完成并通过独立评审/验收前，属于 Connected Alpha 上线阻塞项。
- React 前端不得将请求成功、普通业务记录或 UI 展示等同于审计成功；只有服务端提供可验证事实时，才能显示审计已记录。
- 需要另立后端设计/实现任务，按治理流程定义范围、契约、测试和验收；本裁决本身不启动该任务，也不授权后端实现、部署或开放相关操作。

**Owner 补充说明：** 未提供。

---

## 7. Owner 裁决后的执行边界

Owner 对上述事项作出决定后：

1. 协调方把决定原文、日期和关联 Finding 写入本记录，不擅自扩展其含义。
2. 架构整改 Agent 依据独立评审报告修订 V0.2 候选文档；其余 R-01、R-03、R-06 等设计缺口可并行处理，但不得越过 Owner 决策边界。
3. R-07 至 R-20 的 MINOR/NOTE 事项一并建立整改追踪表，逐项记录修复、接受限制或另立 Task 的理由。
4. 新 Reviewer 必须独立于原作者与整改 Agent，对新候选和每个 MAJOR finding 进行复核。
5. 独立复核通过后再提交 Owner 架构验收。Owner 验收不自动授权任何新的实现范围。
6. 本记录未完成前，DEV-TASK-165 不得标记为 Completed；DEV-TASK-167 PR #7 不得因本记录自动合并或部署。

## 8. 证据

- 独立评审报告（固定评审归档）：[INDEPENDENT-ARCHITECTURE-REVIEW-REPORT-V0.1.md](./INDEPENDENT-ARCHITECTURE-REVIEW-REPORT-V0.1.md)
- 评审提交：[634eefdb4ff89b846fabbe7e593900b85b33f2f3](https://github.com/Idevance/dev-ai-om/commit/634eefdb4ff89b846fabbe7e593900b85b33f2f3)
- 任务治理 Issue：[DEV-TASK-165 / #54](https://github.com/Idevance/dev-ai-om/issues/54)
