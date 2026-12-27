# AI-PM SDK V1 — SDK API 设计

- 文档状态：**Accepted（Owner 2026-12-27 接受目标架构与 5 包边界；Phase 1+ 实施另行授权）**
- 日期：2026-12-27
- 定位：目标使用体验与公开接口设计；所有方法必须对应 `BACKEND-CAPABILITY-MAPPING.md` 中列出的真实后端能力，未验证能力不得纳入稳定 API。
- 说明：本设计中的入口/方法为**规划提案**，不是当前已实现接口。

## 1. 设计原则

1. **最小惊讶**：SDK 面向外部 TS 消费者，类型即文档；不泄漏 Rust/SQL 内部模型。
2. **provider-owned 契约**：请求/响应/错误字段以后端正式契约为准；在 AI-PM 契约源补齐前，只冻结有源码证据且经契约测试的稳定域。
3. **传输可替换**：默认 `fetch`；允许注入 transport，不强制 axios/Vue/Pinia。
4. **认证与安全留在宿主/后端**：SDK 只注入 token；权限、Human Gate、Goal Chat 只读边界由后端强制；SDK 不做安全决策。
5. **显式资源域**：不同业务对象分开命名；不把 Goal Chat 与项目 `Conversation` 混成一个接口。
6. **可取消、可幂等**：所有请求接受 `AbortSignal`；有幂等键契约的写操作（Goal Chat 消息 `client_submission_id`）由调用方提供并由 SDK 原样发送。
7. **错误可编程**：统一 `AiPmError`，调用方可按 HTTP 状态与后端错误信息处理，不依赖中文文案匹配。

## 2. 初始化与认证集成

### 2.1 `createAiPmClient`

```ts
import { createAiPmClient } from '@idevance/ai-pm-sdk';

const aiPm = createAiPmClient({
  baseUrl: 'https://api.example.com/api', // 含网关前缀；SDK 不加隐式全局前缀
  authProvider,
  // 可选：
  fetch,                                  // 自定义 fetch 兼容实现
  transport,                              // 或注入更高层 transport 适配器
  headers: async () => ({ 'X-Trace-Id': traceId }),
  timeoutMs: 30_000,
  hooks: { onRequest, onResponse, onError },
});
```

- `baseUrl`：调用方传入完整前缀（生产经网关 `/api`；开发 `/api` 或 `/gw`）。不读取 `import.meta.env`。
- `timeoutMs`：默认值由实现阶段确定；超时归为 `AiPmError`（`kind: 'transport'`、`retryable: true` 视语义）。
- `hooks`：只读观测（发送前/响应后/异常后），不得在 hook 中修改请求体；不得吞错。
- 不提供隐式单例；`aiPm` 实例由调用方创建并注入 Vue SDK。

### 2.2 `AuthProvider`

```ts
export interface AuthProvider {
  /** 当前访问令牌；无令牌返回 null（SDK 不带 Authorization 头） */
  getAccessToken(): string | null | Promise<string | null>;
  /**
   * 可选：当服务端返回 401 时由 SDK 调用一次，获取新令牌后重试一次。
   * 热路径上的并发单飞刷新由宿主实现（apps/web 复用 session.ts）。
   */
  refreshAccessToken?(): Promise<string | null>;
  /** 可选：刷新失败或仍 401 时通知宿主清理会话 */
  onUnauthorized?(): void | Promise<void>;
}
```

规则：

- `apps/web` 适配器直接包装现有 `token-storage`/`session.ts`；单飞刷新仍是宿主的唯一实现，SDK 不维护刷新锁。
- 收到 401：若提供 `refreshAccessToken`，调用一次并最多重试原请求一次；重试仍 401 或刷新失败 → 调 `onUnauthorized` 并抛 `AiPmError`（`status: 401`）。**不重试 403/404/409/422；不对网络错误/5xx 自动重试写请求**；安全读请求是否重试由宿主或未来显式选项决定（V1 默认不自动重试）。
- `authProvider` 抛错 → 包装为 `AiPmError`（`kind: 'auth'`），不发起网络请求。
- SDK 不调用 IAM 登录接口；登录/刷新/登出属于 `infra-sdk.iam.auth` 或宿主认证模块。

### 2.3 错误模型

```ts
export class AiPmError extends Error {
  readonly kind: 'http' | 'transport' | 'parse' | 'auth' | 'aborted';
  readonly status?: number;        // HTTP 状态码（http 错误）
  readonly code?: string;          // 后端业务码（若存在）
  readonly requestId?: string;     // 若响应提供（header 或 body）
  readonly details?: unknown;      // 结构化详情（字段校验等）
  readonly retryable?: boolean;    // 仅提示；SDK 不据此自动重试写请求
}
```

- 错误信封差异：AI-PM `pm-api` 当前主要返回 `{"message": "..."}`（如 404 `"not found"`、400 `"invalid decision"`、403 人工校验提示），而 infra 服务返回 `{code, message, data, request_id}`。`AiPmError` 必须兼容两者：优先读取结构化字段，否则回退 `message`，再回退 HTTP 文本摘要；不得把 HTML 页面当 JSON 解析。
- Goal Chat 常见冲突 409（如后端 `GoalChatError::Conflict("goal_chat_not_active")` 的序列化形态在契约明确前不承诺对齐到某个字符串字段）→ SDK 保留 `status=409` 与响应体可解析字段；调用方按状态 +（契约确认后的）`code` 处理。
- 取消：`AbortSignal` 触发归为 `kind: 'aborted'`，不调用 `onUnauthorized`，不重试。
- 不内置中文文案映射（本地化留在 `apps/web`，可用 `@idevance/http`/现有 `translateError` 适配层）。

### 2.4 请求生命周期与分页

- 每次资源方法接受尾部 `options?: RequestOptions`：`{ signal?: AbortSignal; headers?: Record<string,string>; requestId?: string }`。
- 分页：按后端实际形态返回 `{ items, nextCursor? }` 或 `{ items, total, page, size }`，不自行把不透明 cursor 当数字解析；`listAll` 辅助仅在后端支持稳定分页且无副作用时提供。
- 写操作幂等：仅发送契约定义字段；SDK 不自动生成/替换 `client_submission_id`，由调用方为重试复用同一 UUID。

## 3. AI-PM SDK 资源面（V1 提案）

> 原则：方法名使用 camelCase；路径参数转对象字段；返回解包后的资源或分页对象（解包规则在契约源补齐后冻结）。下表"后端依据"均为 `ai-pm` @ `05cbe10f` 路由证据。

### 3.1 `projects`

| 方法（提案） | 后端依据 | 备注 |
|---|---|---|
| `list(query?)` → `Page<Project>` | `GET /v1/pm/projects` | 支持现有 query 过滤 |
| `get(projectId)` | `GET /v1/pm/projects/{pid}` | |
| `create(input)` | `POST /v1/pm/projects` | 入参按现有 DTO |
| `listMembers(projectId)` | `GET /v1/pm/projects/{pid}/members` | |
| `listProducts` / Product 关联通过 `products` 域 | 见 `products` | 不重复造 |

V1 是否包含 create/update/close/reopen 等写方法，由 Phase 3 按后端契约与 web 实际调用决定；本表只声明列表/详情/成员读为最低集合。`project_members` 写方法（add/remove/transfer owner）可随后续版本加入。

### 3.2 `products` 与 `teams`

| 方法（提案） | 后端依据 |
|---|---|
| `products.list(teamId)` / `products.get(productId)` | `GET /v1/pm/teams/{tid}/products`、`GET .../products/{pid}` |
| `products.listMembers(productId)` | `GET .../products/{pid}/members` |
| `products.listProjects(productId)` | `GET .../products/{pid}/projects` |
| `products.listTasks(productId)` / `products.listWorkPackages(productId)` | `GET .../products/{pid}/tasks`、`GET .../work-packages` |
| `teams.get(teamId)` | `GET /v1/pm/teams/{tid}` |

V1 以读能力起步；写能力（创建产品/成员任命/生命周期/关联项目）按 Phase 3 逐项纳入，不一次性暴露全部 363 条路由。

### 3.3 `goalChats`（当前主线模型；V0.4 HTTP 契约接受/登记前标记实验性）

> 状态注（2026-12-27 最新主线）：V0.4 领域语义已 Owner-accepted candidate（尚未合入 main），Vue 3 UI V2.1 已 Owner-accepted 并合并入 main，DEV-TASK-174 Backend baseline 已接受、DEV-TASK-176 已激活；Owner 已接受修订轮 6 的 V0.4 HTTP 契约 accepted baseline blob `ba3af590…`（候选文档自身仍标 DRAFT），但中央 `IVP-AI-PM-HTTP-001` 增量仍 PROPOSAL/DRAFT，`DEV-TASK-174` 完整设计包未 COMPLETED、`DEV-TASK-177` 仍 `Proposed / Not Authorized`。因此本节按当前 `ai-pm` master 过渡模型设计仅作 `/experimental` 参考，稳定导出须等中央协议增量登记与后端实现可验证。

后端依据：`pm_goal_chat.rs` 的 30 条 Goal Chat 路由 + `pm-application/src/goal_chat/*`。

| 方法（提案） | 后端依据 | 约束 |
|---|---|---|
| `list({ ownerScope })` | `GET /v1/pm/goal-chats?owner_scope_kind=&owner_scope_id=` | 必须提供 project/product scope；缺失/非法 → 400，不可访问 → 404 |
| `create({ ownerScope, collaborationMode? })` | `POST /v1/pm/goal-chats` | **无 title/subject 入参**；DB 强制 project/product 二选一；不可写非 human principal |
| `get(goalChatId)` | `GET /v1/pm/goal-chats/{id}` | 返回 `GoalChatView`（无 `conversationId`） |
| `complete(goalChatId)` / `cancel(goalChatId)` | `POST .../{id}/complete`、`.../cancel` | 仅 active → terminal |
| `subjects.list(goalChatId)` / `create(...)` / `select(goalChatId, subjectId)` / `fork(...)` | `GET/POST .../{id}/subjects`、`POST .../subjects/{sid}/select`、前端另见 forkSubject | 以契约确认 fork 的当前路由/动作 |
| `goals.list/create/update/confirm` | `GET/POST .../{id}/goals`、`PUT .../{goal_id}`、`POST .../{goal_id}/confirm` | 确认属于人类动作（后端校验） |
| `messages.listSubject(goalChatId, subjectId, { cursor? })` | `GET .../{id}/subjects/{sid}/messages` | 不透明游标，服务端顺序 |
| `messages.append(goalChatId, { subjectId, clientSubmissionId, content, metadata?, attachments? })` | `POST .../{id}/messages` | 幂等键必填；重试必须复用同一 `clientSubmissionId`；返回 message + execution（或幂等重放） |
| `getWorkspace(goalChatId, subjectId)` | `GET .../{id}/subjects/{sid}/workspace` | 返回 `outputs/cognition/goals` 聚合视图 |
| `outputs.create/get/list/retain` | `POST .../{id}/outputs`、`GET .../{oid}`、`POST .../{oid}/retain` | `retain` 当前仅拒绝 cancelled；`maturity` 仅为元数据 |
| `handoffs.create/list/markSubmitted` | `POST/GET .../{id}/handoffs`、`POST .../handoffs/{hid}/mark-submitted` | `create` 要求 Goal Chat `completed` |
| `getExecution(goalChatId, executionId)` | `GET .../{id}/executions/{eid}` | 安全子集视图 |
| `discoverOutputs(query)` | `GET /v1/pm/goal-chat-outputs/discover` | 输出发现 |

**不在 V1 稳定 API 中承诺**：`getDomainObjects`/`activate` 等实验性领域对象可视化路由、cognition refresh、团队协作内部细节（在 V0.4 正式 HTTP 契约尚未复核接受/登记前，若需要只通过 `@idevance/ai-pm-sdk/experimental` 子路径提供，并注明可能破坏性变化）。

### 3.4 `projectConversations`（旧项目会话域）

后端依据：`ai_conversations.rs`、`ai_context_items.rs`、`pm_interactions.rs`。

| 方法（提案） | 后端依据 |
|---|---|
| `list(projectId)` / `create(projectId, input?)` / `get`（若后端仅有列表/详情路由，按实际补齐） | `GET/POST /v1/pm/projects/{project_id}/conversations` |
| `messages.list(projectId, conversationId, query?)` / `messages.append(projectId, conversationId, input)` | `GET/POST .../conversations/{cid}/messages`（追加消息 role 恒为 `user`） |
| `conversations.undoHandoff(projectId, conversationId)` | `POST .../conversations/{cid}/handoff/undo` |
| `contextItems.list(projectId, conversationId)` / `attach(...)` / `detach(projectId, itemId)` / `updateLifecycle(projectId, itemId, input)` | `GET/POST .../conversations/{cid}/context-items`、`DELETE /v1/pm/projects/{pid}/context-items/{iid}`、`PATCH .../lifecycle` |
| `interactions.list(projectId, conversationId)` | `GET .../conversations/{cid}/interactions`（Actions/History 权威读源） |
| `contextCandidates.list(projectId, query?)` | `GET /v1/pm/projects/{pid}/context-candidates`（服务端聚合） |

**明确不做**：不提供 `aiPm.conversations.get(goalChat.conversationId)`。当前 `GoalChatView` 不返回 `conversationId`；即使后端内部存在 `goal_chat.main_conversation.id`，也属于内部实现细节，是否对外暴露需由 V0.4 provider 契约决定。SDK 侧使用 `goalChats.*` 操作 Goal Chat。

### 3.5 `actions` / Human Gate（提案）

| 方法（提案） | 后端依据（已存在路由） | 安全说明 |
|---|---|---|
| `approvals.decide(approvalId, { decision: 'approved'\|'rejected', reason })` | `POST /v1/pm/approvals/{id}/decide`（`pm_writes::decide_handler`） | 后端顺序：存在性 404 → 项目可见性 404 → `require_human_decision_context` 403 → pending 409 → decision/reason 校验；SDK 原样暴露，不绕过 |
| `reviews.decide(reviewId, ...)` / `designs.decideApproval(...)` | `pm_reviews.rs`、`pm_designs.rs` 等现有 decide 路由 | 逐项按契约确认具体路径与 DTO 后加入 |
| `interactions.respond(interactionId, input)` | `POST /v1/pm/interactions/{iid}/responses` | 后端要求 human principal 且 `idempotency_key` 必填（空 → 校验错误），必须由调用方提供幂等键 |

V1 只纳入已验证且属于 human 决策的写动作；不做"AI 自动批准"辅助方法，不在 SDK 提供伪造审批身份能力。

### 3.6 Context / Sources / Results 关系在 API 中的表达

- Goal Chat：`goalChats.getWorkspace()` → `{ outputs, cognition, goals }`；Output 携带 `sources: string[]`、`maturity`、`retained_at` 等（以当前 View 为准）；V0.4 的显式 Context Reference / Context Manifest 落地后再增加对应读取方法。
- 项目 Conversation：`projectConversations.contextItems` + `interactions` + `contextCandidates` 组成 Context Panel 的读面；它们是附着到项目 Conversation 的上下文对象，不是 Goal Chat 的 Context。
- 两域之间当前没有统一上下文或交叉读取端点；SDK 不虚构 `aiPm.context.*` 全局 API。是否未来提供跨域只读聚合由后端契约决定。

## 4. 目标使用体验（按后端现实修正）

### 4.1 框架无关 SDK

```ts
import { createAiPmClient } from '@idevance/ai-pm-sdk';

const aiPm = createAiPmClient({ baseUrl: AI_PM_API_URL, authProvider });

// 选择 Project 或 Product（二选一由调用方决定，SDK 不猜测）
const projects = await aiPm.projects.list();

const goalChat = await aiPm.goalChats.create({
  ownerScope: { kind: 'project', id: projectId },
});

// 说明：当前后端创建入参没有 subject/title；先创建，再按需创建/选择 Subject
const subjects = await aiPm.goalChats.subjects.list(goalChat.id);
const goalChatWithSubject = await aiPm.goalChats.get(goalChat.id);

const workspace = await aiPm.goalChats.getWorkspace(
  goalChat.id,
  goalChat.currentSubjectId,
);

// 项目 Conversation 是独立业务对象，必须带 projectId
const conversations = await aiPm.projectConversations.list(projectId);
const conversation = conversations.items[0];
if (conversation) {
  const contextItems = await aiPm.projectConversations.contextItems.list(
    projectId,
    conversation.id,
  );
}
```

与任务原始示例的差异（必须如实告知消费者）：

| 原始示例 | 现实 | SDK 处理 |
|---|---|---|
| `goalChats.create({ projectId, subject })` | 仅 `owner_scope` + 可选 `collaboration_mode` | 使用 `ownerScope`；subject 另行创建/选择 |
| `conversations.get(goalChat.conversationId)` | `GoalChatView` 无 `conversationId`；项目 Conversation 另一 API | 改名为 `projectConversations`，不提供该调用 |
| `goalChats.getContext(goalChat.id)` | 现有读聚合为 `GET .../{id}/subjects/{sid}/workspace`；上下文读取在 V0.4 重新设计 | V1 使用 `getWorkspace(goalChatId, subjectId)`；V0.4 契约落地后再定 `getContext` |

### 4.2 Vue SDK

```ts
import { createApp } from 'vue';
import { createAiPmVue } from '@idevance/ai-pm-vue';
import { createAiPmClient } from '@idevance/ai-pm-sdk';

const aiPm = createAiPmClient({ baseUrl: AI_PM_API_URL, authProvider });
const aiPmVue = createAiPmVue({ client: aiPm });

createApp(App).use(aiPmVue).mount('#app');
```

```vue
<script setup lang="ts">
import { useGoalChatWorkspace } from '@idevance/ai-pm-vue';

const props = defineProps<{ goalChatId: string; subjectId: string }>();
const { data, loading, error, refresh, abort } =
  useGoalChatWorkspace(() => props.goalChatId, () => props.subjectId);
</script>
```

- 所有 composable 返回只读响应式状态（`data`/`error`/`loading`）与显式动作（`refresh`/`abort`），不隐式轮询；执行状态轮询由调用方按后端契约决定。
- Injection key 使用 `Symbol`；未安装插件时 `useAiPmClient()` 给出明确错误（不返回全局隐式客户端）。

### 4.3 Infra SDK

```ts
import { createInfraClient } from '@idevance/infra-sdk';

const infra = createInfraClient({ baseUrl: INFRA_API_URL, authProvider });
const users = await infra.iam.users.page({ page: 1, size: 20 });
const announcements = await infra.notifications.announcements.listMine();
```

- 服务端文件场景从子路径导入，避免浏览器打包带出 Node 专属能力：

```ts
import { createInfraFileClient } from '@idevance/infra-sdk/file';
// 仅 Node >= 22 内部服务端，使用 aud=file-service 的 service-jwt
```

### 4.4 外部应用 / AI Agent

- 其他应用：仅安装所需包（`@idevance/ai-pm-sdk` 或 `@idevance/infra-sdk`），不依赖 `ai-pm-frontend` 仓库或 web 应用。
- AI Agent：可使用 SDK 的框架无关客户端，但**能否调用取决于后端 principal 能力**：当前 Goal Chat 所有入口与人工决策入口要求 DB 核验 active human，Product-scope 还要求交互式人类通道；非 human/agent 主体将被 403。Agent 是否应具备 Goal Chat 权限按 Owner Q4 决策：V1 SDK 不绕过 human gate；如要 Agent 使用 Goal Chat，先由后端完成身份/审计设计。

## 5. 版本、兼容与发布接口约定

- 包版本独立 SemVer：
  - `ai-pm-sdk`、`infra-sdk`：稳定前 `0.x`；Goal Chat 在 V0.4 契约接受前不进入稳定导出（放 `/experimental`，变更不承诺破坏兼容）。
  - `ai-pm-contracts`、`infra-contracts`：与对应 provider 契约版本建立映射表（如 `contractVersion` 常量或文档），契约破坏性变更需 major。
  - `ai-pm-vue`：与 `ai-pm-sdk` 兼容范围在 `peerDependencies`/`dependencies` 中声明；`vue` 仅 `peerDependencies`（`^3.5`）。
- 所有包：`type: "module"`，`exports` 同时提供 `types` 与 `import`；不提供 CJS（目标为现代浏览器 + Node ≥ 18 ESM；如需 CJS 另行决策）。
- 废弃策略：旧入口保留至少一个 minor 周期并给出 JS 警告（仅开发态）与迁移说明；不静默改变响应解包形状。
- API 文档：后续 `docs/sdk/*.md` 从类型/契约生成或同步，避免手写漂移。

## 6. 测试策略（供 Phase 3+ 验收）

| 层级 | 内容 | 环境 |
|---|---|---|
| 类型/构建 | `tsc -p tsconfig.build.json` 生成 `.d.ts`；`exports` 可解析；tree-shaking 静态检查（无 Vue/DOM 被打进 core SDK） | 本地 workspace |
| 单元测试 | 错误归一化、401 单次刷新重试、Abort、分页游标透传、幂等键原样发送、URL/query 编码、hook 顺序 | Vitest / node |
| 契约测试 | 用 provider 契约样例/JSON Schema 校验请求/响应；与后端提交的 OpenAPI（Phase 2 后）做 consumer-driven 校验 | 本地/CI（CI 启用前手动门禁） |
| 集成测试 | 对真实 `pm-api`/infra 测试实例（wiremock 或测试库）跑最低冒烟：Goal Chat 创建/消息/409、审批 human gate 403、Conversation context-items | Phase 7 前完成；需环境授权 |
| 边界测试 | 禁止依赖静态扫描（`ai-pm-sdk` 无 vue/pinia/window；`infra-sdk` 无 `@idevance/ai-pm-*`） | Phase 1+ |

**状态：Accepted（Owner 2026-12-27 接受目标架构与 5 包边界）；本文件不构成实现或发布授权。**