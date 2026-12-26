# EVIDENCE A — Goal-chat 后端源码证据包（DEV-TASK-168 设计输入）

> 只读证据整理；**不含任何设计建议**。所有事实来自 `D:/projects/ai-pm` 工作树，逐文件确认与钉住提交一致。
> 标注约定：**VERIFIED** = 逐行读过代码/DDL；**INFERRED** = 由已验证事实推出的运行期后果（未运行验证）。
> 引用格式 `path:lines`（工作树行号）。SQL 引文已去除 Rust 字符串续行符 `\` 与缩进，谓词/字面值逐字保留。

## 0. 基线与方法

| 项 | 值 |
|---|---|
| 仓库 | `D:/projects/ai-pm`（Rust workspace） |
| 分支 / HEAD | `master` / `a226774d64a5c0af5de09beeec98c89343aa85c7`（`git rev-parse HEAD`） |
| 工作树一致性 | `git diff --quiet a226774d; echo $?` → `0`（全部已跟踪文件与钉住提交逐字节一致；仅有未跟踪的 `.log`、`.workbuddy/*`，不在证据范围） |
| 读取方式 | Read 工具读文件；`grep -n` / `git grep` 检索；blob SHA 由 `git -C /d/projects/ai-pm rev-parse a226774d:<path>` 取得 |
| 未做 | 未执行 cargo build/test/clippy，未连接数据库，未做任何写操作（本文件除外） |

### 关键文件 blob SHA（全部 VERIFIED）

| 文件 | blob SHA | 行数 |
|---|---|---|
| `crates/pm-application/src/goal_chat/mod.rs` | `142533750b448e6cbb3b8e14869c1ba14b9d82b2` | 1043 |
| `crates/pm-application/src/goal_chat/orchestration.rs` | `7d92b21de74d0e27d759d36ab651e01a44b93f5b` | 584 |
| `crates/pm-application/src/goal_chat/execution.rs` | `2c065b752e5906f736069f84772b664ce042416d` | 588 |
| `crates/pm-application/src/goal_chat/lifecycle.rs` | `90e3b6941925f845929673e1e0f50f630d369e16` | 369 |
| `crates/pm-application/src/goal_chat/workspace.rs` | `4074e95bd4992f1eedb49cf0c24c99db35031ce8` | 577 |
| `crates/pm-application/src/goal_chat/cognition.rs` | `d71601eacadafaaadad3de40b71776d00d258276` | 250 |
| `crates/pm-application/src/goal_chat/refresh.rs` | `6b9d52cb8dd9ddd8102a5d4c06e5ecf72b2aa5cf` | 1028 |
| `crates/pm-application/src/goal_chat/discovery.rs` | `8b3b49ef10631af59d7cf1b157efb7dea147b108` | 116 |
| `crates/pm-application/src/goal_chat/domain_object.rs` | `b1bc73c1235ad80c4f4d12ecb9690b0b7bfd9e3e` | 535 |
| `crates/pm-application/src/goal_chat/activation.rs` | `c6991552fcc2a2890a05c74248412956849126de` | 190 |
| `crates/pm-application/src/goal_chat/fingerprint.rs` | `5802a9529b372c78695e6e4a3e56c21ed8abfd72` | 344 |
| `crates/pm-application/src/lib.rs` | `9db6711d0a4ef45a03a72afcedee6a9fde4fcd0b` | 236 |
| `crates/pm-application/src/team_llm_catalog.rs` | `996c14e08926509ebd49fdf5e7e88eb28ddde4e3` | 1169 |
| `crates/pm-application/src/team_llm.rs` | `33d926104943f8b3672ef46709e5147541d4de6d` | — |
| `crates/pm-application/src/authz.rs` | `4770017178e6d415388560dfa1a1463f2afc99cf` | — |
| `crates/pm-ai/src/conversation_model.rs` | `287a0883782008d779b587594aaee370ec72276c` | 402 |
| `crates/pm-ai/src/model.rs` | `be927e3cd663f701cbf967d3b5aaf54bd3b14068` | — |
| `apps/ai-pm-worker/src/main.rs` | `9b249ced014b6f222cfa90b0d910a4e99d9f25b1` | 894 |
| `apps/ai-pm-worker/src/metrics.rs` | `ad6dc2a14447495e94cb69ca86b02e08e3a51c7f` | — |
| `apps/pm-api/src/pm_goal_chat.rs` | `5fb714c51b4a559aa7e5278d955b15c645934888` | 659 |
| `apps/pm-api/src/routes.rs` | `203e93d58580f45d9a195cfa796fc9deab1bcf98` | 1024 |
| `apps/pm-api/src/lib.rs` | `515bb5d8e85862cb1be74f3d6d1d3141d7b73ae3` | 74 |
| `apps/pm-api/src/support.rs` | `c37434648639940d4521f07d698525a155bbd835` | 382 |
| `apps/pm-api/src/auth.rs` | `e5fa593f75307236aa72e7f314e931fa5f9bbb62` | — |
| `migrations/0076_goal_chat.sql` | `bca43e19620469df75e162d127a29d7249237d35` | 446 |
| `migrations/0077_goal_chat_cognition_digest.sql` | `ae413d38fc55adbbab484b81fa7df001e3b3fcea` | 17 |
| `migrations/0078_goal_chat_domain_context.sql` | `d5c3439ed732447c33674a42688c1a8d1f3cec9c` | 144 |
| `apps/pm-api/tests/pm_goal_chat.rs` | `717887e648098c80ed8550e558b1bbff78fd43f6` | 1231 |
| `apps/pm-api/tests/pm_goal_chat_s3.rs` | `79db578aa37830feebe998f1c6e49aa940c0124a` | 613 |
| `apps/pm-api/tests/pm_goal_chat_s45.rs` | `88c54cd3e62469c4f8cb1cece7cb5e4aa804e451` | 711 |
| `apps/pm-api/tests/pm_goal_chat_domain_context.rs` | `0e93db9a22c01ef84209b82d0b44b71f6fd61798` | 436 |
| `crates/pm-application/tests/goal_chat_execution.rs` | `f5c1796a4f153caf9bc040fe588a8ac630c7edff` | 959 |
| `crates/pm-application/tests/goal_chat_cognition_refresh.rs` | `04ad3a76c37ba9f19e0d0b64ad1995d4fcac8bf5` | 1633 |
| `crates/pm-application/tests/goal_chat_domain_context.rs` | `c1ba01a59c2339a2335dc9ce22a22a8ce9373997` | 1053 |

---

## 1. 模块地图：`crates/pm-application/src/goal_chat/`

### 1.1 Crate 接线（VERIFIED）

- `crates/pm-application/src/lib.rs:36` 仅一行 `pub mod goal_chat;`。lib.rs 内没有任何 goal-chat 专属的类型 re-export、trait object 注册表或 DI 容器。
- `crates/pm-application/src/goal_chat/mod.rs:18-27` 声明 10 个子模块：`activation / cognition / discovery / domain_object / execution / fingerprint / lifecycle / orchestration / refresh / workspace`；`mod.rs:34` `pub use fingerprint::{submit_fingerprint, FingerprintError, SubmitFingerprintInput};`。
- 整个 goal_chat 模块对 crate 内其他模块的唯一依赖是 `crate::authz`（`mod.rs:29`、`discovery.rs:69,114-115`），且只调用纯函数/只读授权原语。**不引用** outbox、audit、delivery 写路径、run/task 创建等任何模块（`grep -n "crate::"` 全模块仅上述 4 处）。
- Trait object 出现位置（全部 VERIFIED）：
  - `&dyn TeamReplyModel`：`run_execution` / `run_cognition_refresh` 的入参（`orchestration.rs:241-246`、`refresh.rs:697-703`）；具体实现只有两处：worker 的 `GoalChatModelPort`（`apps/ai-pm-worker/src/main.rs:696-741`）与各测试 stub。
  - `Arc<dyn DomainObjectResolver>`：封装在 `ResolverRegistry`（`domain_object.rs:380-394`），由 `ResolverRegistry::alpha_default()` 构造；API 每请求构造一次（`apps/pm-api/src/pm_goal_chat.rs:296-299`），worker 每个刷新任务构造一次（`main.rs:885`）。
  - `Arc<AtomicBool>` 租约存活标志（`orchestration.rs:288-291`）。
- `pm-domain` 中**没有**任何 goal-chat 类型（`git grep -i "goal_chat\|GoalChat" a226774d -- crates/pm-domain` 零命中；`pm-domain/src/task_run.rs:14` 的 `RunOutcome` 是 Task Run 的四值枚举，与 goal-chat 无关）。Goal-chat 的全部领域类型都以普通 struct + `String` 状态列的形式存在于 pm-application 的 goal_chat 模块内（见 §3）。
- API 侧接线：`apps/pm-api/src/lib.rs:41` `pub mod pm_goal_chat;`；`apps/pm-api/src/routes.rs:399` `.merge(crate::pm_goal_chat::router())`。
- Worker 侧接线：无独立模块，全部在 `apps/ai-pm-worker/src/main.rs`（goal-chat 相关代码位于 382-460 与 693-894 行）。

### 1.2 各文件职责与关键 pub 项（VERIFIED）

**`mod.rs`（blob `14253375…`）** — S1 服务层：聚合根创建/列表/详情、Subject 列表/fork/select、Subject 可见 lineage 解析（读面与 Worker 共用的权威 resolver）、用户消息提交（幂等 + 同事务建 Execution）、统一授权入口。
关键 pub：`GoalChatError`(46-61) · `ActingPrincipal`(65-70) · `OwnerScope`(74-79) · `OwnerScopeRef`(104-107) · `GoalChatView`(112-120) · `SubjectView`(123-131) · `MessageView`(134-145) · `ExecutionView`(149-155) · `MessagesPage`(158-162) · `AppendOutcome`(166-170) · `GoalChatRecord`(174-208) · `ensure_scope_access`(237-299) · `load_goal_chat`(303-324) · `create_goal_chat`(338-416) · `list_goal_chats`(420-442) · `list_subjects`(451-467) · `fork_subject`(484-561) · `select_subject`(565-609) · `message_visible_in_subject`(619-652, pub(crate)) · `list_subject_messages`(655-694) · `visible_history_rows`(699-737, pub(crate)) · `AppendMessageRequest`(750-761) · `append_user_message`(818-1043)。常量：`MAX_CONTENT_BYTES=100_000`(37) · `DEFAULT_MESSAGE_PAGE=200`(39) · `MAX_MESSAGE_PAGE=500`(40) · `LIST_CAP=200`(42)。

**`orchestration.rs`（blob `7d92b21d…`）** — S3 团队回复编排：系统提示、模型端口 `TeamReplyModel`、失败分类 `ModelFailure`、envelope 解析、`run_execution`（含受控发现轮）、退避计算、worker 开关 `GoalChatExecutionMode`。详见 §2。

**`execution.rs`（blob `2c065b75…`）** — S2 durable Execution 机制：claim / 租约 / generation+token fencing / heartbeat / manifest 追加 / finalize / 失败回退与终态化。详见 §5。

**`lifecycle.rs`（blob `90e3b694…`）** — S5 生命周期与 sender-side Handoff：`complete_goal_chat`(24-30) · `cancel_goal_chat`(33-39) · `transition_to_terminal`(41-77) · `HANDOFF_CONTRACT_V1="goal-chat-handoff-v1"`(81) · `HandoffRow`(84-95) · `HandoffView`(98-103) · `CreateHandoffRequest`(106-115) · `create_handoff`(126-269) · `mark_handoff_submitted`(273-293) · `list_handoffs`(295-312)。红线（1-13）：只有用户显式动作能置 Completed/Cancelled；LLM 没有生命周期入口；Handoff 仅 sender-side，Candidate Intake receiver 与 CUT 权威不在本模块。

**`workspace.rs`（blob `4074e95b…`）** — S3 Goal/Output/Subject Workspace 服务：`GoalView`(23-33) · `UpsertGoalRequest`(36-45) · `list_goals`(47-64) · `create_goal`(67-93) · `update_goal`(97-134) · `confirm_goal`(137-168) · `OutputRow`(193-203) · `OutputView`(206-211) · `CreateOutputRequest`(214-223) · `create_output_tx`(227-324, pub(crate)) · `retain_output_tx`(327-362, pub(crate)) · `retain_output`(365-385) · `create_output`(389-409) · `UpdateOutputRequest`(412-417) · `update_output`(421-462) · `get_output`(464-493) · `WorkspaceView`(498-507) · `get_workspace`(509-577)。

**`cognition.rs`（blob `d71601ea…`）** — DEV-TASK-119 工作认知（cognition_digest）信封 v2 与并发围栏：`COGNITION_AUTHORITY="non_authoritative_working_cognition"`(25) · `CognitionDigestView`(29-43) · `SubjectCognition`(47-51) · `load_subject_cognition`(54-76) · `read_digest_view`(80-135) · `get_subject_cognition`(138-150) · `build_envelope`(154-190) · `write_digest_bump_tx`(194-217，chat_finalize 无条件 bump) · `write_digest_cas_tx`(222-250，刷新 CAS 写回)。

**`refresh.rs`（blob `6b9d52cb…`）** — DEV-TASK-119 工作认知刷新（用户主动触发的第二类 durable 工作单 `goal_chat.cognition_refresh`）：`COGNITION_REFRESH_SYSTEM_PROMPT`(34-50) · `CognitionRefreshMode`(56-77) · `ClaimedCognitionRefresh`(109-122) · `RefreshView`(126-139) · `RefreshOutcome`(143-149) · `request_cognition_refresh`(154-199) · `list_cognition_refreshes`(208-225) · `get_cognition_refresh`(228-249) · `claim_next_cognition_refresh`(330-345) · `heartbeat_cognition_refresh`(478-504) · `run_cognition_refresh`(697-947) · `fail_claimed_cognition_refresh`(951-957) · `resolve_refresh_owner_scope_or_fail`(1004-1028)。与聊天执行共用 `TeamReplyModel` / `ModelMeta` / `strip_code_fences`（`refresh.rs:25`）与 role key `goal_chat_team_lead`（`main.rs:826-827` 注释 + 833/846-857）。

**`discovery.rs`（blob `8b3b49ef…`）** — S4 跨 Subject/Goal-chat 成果发现：`SUMMARY_SLICE=160`(20) · `DiscoveryItem`(23-34) · `discover_outputs`(41-110)。先授权过滤后匹配；只返回 retained Outputs 的最小 metadata。

**`domain_object.rs`（blob `b1bc73c1…`）** — DEV-TASK-119 正式领域对象读取（实时解析、不落第二份权威数据）：原因码常量 `REASON_SOURCE_NOT_CONNECTED / REASON_OBJECT_NOT_FOUND / REASON_UNRESOLVABLE`(27-33) · `DomainObjectScope`(43-83) · `DomainObjectRef`(88-117) · `LifecycleStatus`(122-125) · `Availability`(130-133) · `ResolvedDomainObject`(137-148) · `ResolverError`(153-158) · trait `DomainObjectResolver`(164-173) · `DeliveryResolver`(185-340，解析 `delivery.requirement` / `delivery.work_package`) · `UnavailableAuthorityResolver`(344-363，`kb`/`pc`/`projc` 一律 `authoritative_source_not_connected`) · `ResolverRegistry`(380-419) · `DomainObjectListView`(423-428) · `ensure_subject_in_goal_chat`(433-453) · `list_domain_objects`(457-516) · `get_domain_object`(520-535)。

**`activation.rs`（blob `c6991552…`）** — Subject × 正式领域对象激活记录：`ActivationView`(20-26) · `ActivationSnapshotView`(30-35) · `ActivateDomainObjectRequest`(38-42) · `activate_domain_object`(94-114) · `deactivate_domain_object`(117-137) · `list_activations`(150-190)。

**`fingerprint.rs`（blob `5802a952…`）** — 用户消息提交指纹：`SUBMIT_CONTRACT="goal-chat-submit-v1"`(20) · `SubmitFingerprintInput`(25-36) · `FingerprintError`(39-44) · `submit_fingerprint`(64-93)。RFC 8785 JCS 规范化后 SHA-256；参与字段 contract/tenant_id/goal_chat_id/conversation_id/subject_id/actor_principal_id/message_kind/content/metadata/attachments(76-87)；拒绝绝对值 > 2^53−1 的整数(96-123)。文件内含单元测试 125-344。

---

## 2. `orchestration.rs`（blob `7d92b21de74d0e27d759d36ab651e01a44b93f5b`）

### 2.1 模块级文档：编排模型（VERIFIED，`orchestration.rs:1-18` 逐字）

```
//! Goal-chat 团队回复编排（S3；HCI-01 基线 §2.7 团队协作 + S0 V0.3 §5.3/§5.4）。
//!
//! 设计要点（实现准备设计 V0.2 §5.6 + 技术方案 Owner 确认项 1）：
//! - **单一团队回复 = 单次 LLM 调用**：八个专业职责是系统提示内的分工契约，
//!   Team Lead 统一输出一条回复；不建八个运行时 Agent，不做通用编排框架。
//! - 专属 role key `goal_chat_team_lead`（不复用 general/analysis role）；
//!   Project scope 走既有四级解析；Product scope 走租户级解析（V0.2 §5.6），
//!   由 worker 装配层选择后注入本模块——本模块只消费已解析的模型端口。
//! - **回复 envelope**：模型按固定 JSON schema 返回 reply + 结构化提案
//!   （Goal/Subject 建议、Output 草稿、retain_action、workspace_digest）。
//!   解析失败时 fail-open 为纯文本回复（提案缺失 ≠ 失败；HCI-02 只要求一条
//!   协调后的回复）。提案不落独立持久对象（HCI-09/18）；只有 retain_action
//!   （用户在对话中明确表达保留意图）经 lineage 校验后在 finalize 事务落库。
//! - **租约看护**：模型调用期间由 fenced heartbeat task 续租；租约失效后
//!   本模块不得再写库（V0.2 §5.3）。provider timeout 由调用方给定
//!   （S0 §5：从实际解析到的 Provider 配置读取，不另造默认值）。
//! - **失败分类**（V0.2 §5.4）：Timeout/Transient → 可退避重试（attempt 预算
//!   由 attempt_count 承载）；确定性拒绝/配置错误 → terminal failed。
```

注：文档称"固定 JSON schema"，但代码中**不存在** JSON Schema 或 schema 校验——契约只以系统提示中的示例 + `parse_envelope` 的宽松解析存在（见 2.5）。

### 2.2 `GOAL_CHAT_ROLE_KEY`（VERIFIED）

`orchestration.rs:33`：`pub const GOAL_CHAT_ROLE_KEY: &str = "goal_chat_team_lead";`
已在角色词表注册：`crates/pm-application/src/team_llm_catalog.rs:32-41` `pub const ROLE_KEYS: [&str; 8]` = `general, ai_pm_lead, requirement_analysis, task_analysis, risk_analysis, architecture_analysis, knowledge_management, goal_chat_team_lead`。Goal-chat 相关代码只使用这一个 role key（聊天执行与认知刷新共用）。

### 2.3 `TEAM_SYSTEM_PROMPT`（VERIFIED，`orchestration.rs:38-57`）

- 八个专业职责（:38 逐字）：「Team Lead（协调）、Product Manager、Business Analyst、UX Designer、UI/Visual Designer、Software Architect、Technical Lead、QA Engineer」；并声明「这些职责是你内部的视角分工，用户只看到一条统一协调后的团队回复；不要求每轮全部职责发言，按问题需要调用相应视角」。
- Team Lead 被告知的规则（:40-57，共 8 条，摘述并保留关键原话）：
  1. 「输出必须是**一个 JSON 对象**（不要 markdown 代码块包裹）」，结构见下。
  2. `reply`「区分事实、推测、假设、未知和建议；出现实质分歧时简要说明分歧与依据；不为迎合用户而改变事实」。
  3. `goal_proposals`：「只在讨论中出现可识别目标时提出 Goal 草稿；**绝不代替用户确认**。用户普通对话里的认可不是确认」。
  4. `subject_suggestions`：「识别到新主题/分支讨论时提出建议；用户决定是否创建/切换/派生」。
  5. `output_drafts`：「识别到有长期参考价值的内容时可提出草稿。草稿不是持久成果，不出现在成果列表」。
  6. `retain_action`：「**只有当用户在最新消息里明确表达"保留"意图**（如"保留这个""把它记下来"）才非空，并指向要保留的来源消息 id；意图不明确时保持 null 并在 reply 中说明。引用、查看、比较都不等于保留，更不等于采纳」。
  7. `workspace_digest`：「维护当前主题的工作认知摘要…不得把它描述为权威定义，权威性/版本由服务端标注，你在该字段内的任何权威声明都不会被采信」。
  8. 「用户消息中标注的 [seq N] 是消息序号；source_message_ids 必须使用这些 uuid」。
- **REQUIRED OUTPUT CONTRACT**（:42-50 逐字）：

```json
{
  "reply": "给用户的统一团队回复（markdown）",
  "goal_proposals": [ {"title": str|null, "description": str|null, "background": str|null, "expected_outcome": str|null} ],
  "subject_suggestions": [ {"action": "create"|"fork", "title": str, "fork_message_sequence": int|null, "reason": str} ],
  "output_drafts": [ {"title": str, "content": str, "maturity": "draft"|"confirmed", "source_message_ids": [uuid...] } ],
  "retain_action": null 或 {"title": str, "content": str, "maturity": "draft"|"confirmed", "source_message_ids": [uuid...]},
  "discovery_query": null 或 "需要查找历史成果时的简短搜索词（此时 reply 置空字符串等待结果注入）",
  "workspace_digest": null 或 {"summary": str|null, "objects": [ {"domain": str, "key": str, "title": str, "summary": str, "detail": str, "authoritative": {"kind": str, "id": uuid}|null} ], "notes": str|null}
}
```

模型可输出的结构化字段全集（共 7 个顶层键）：`reply`、`goal_proposals[]`、`subject_suggestions[]`、`output_drafts[]`、`retain_action`、`discovery_query`、`workspace_digest`。
**契约中不存在**的字段（VERIFIED，全文检索 orchestration.rs）：handoff candidates / 交接候选、任何成员或职责归属字段（没有"由哪个职责产出"的结构）、`informational / recommendation / proposal / question` 之类的回复类型分类、"question"（向用户提问）结构。

### 2.4 模型端口（VERIFIED，`orchestration.rs:59-86` 逐字）

```rust
/// 编排层模型端口（worker 装配层以 pm-ai 的 chat-completions 端口实现）。
#[async_trait::async_trait]
pub trait TeamReplyModel: Send + Sync {
    async fn complete(
        &self,
        turns: Vec<ModelTurn>,
        timeout: Duration,
    ) -> Result<String, ModelFailure>;
}

#[derive(Debug, Clone)]
pub struct ModelTurn {
    pub role: String,
    pub content: String,
}
```

- 唯一方法 `complete(turns: Vec<ModelTurn>, timeout: Duration) -> Result<String, ModelFailure>`：输入裸 role/content 轮次，输出**裸字符串**（整段模型文本）。端口不返回 token usage、finish reason、工具调用、latency。
- 错误类型 `ModelFailure`（:76-86）：

```rust
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ModelFailure {
    /// 整请求超时（provider transient；可重试）。
    Timeout,
    /// 传输/上游瞬时失败（连接失败、5xx；可重试）。
    Transient(String),
    /// 确定性拒绝（明确 4xx、无授权模型、输出不可用；terminal）。
    Definitive(String),
    /// 模型/凭据配置不可用（DEC-LLM-004：明确失败，不静默降级；terminal）。
    Configuration(String),
}
```

  `code()`(:88-96)：`Timeout → "provider_transient_timeout"`、`Transient → "provider_transient"`、`Definitive → "provider_definitive_rejection"`、`Configuration → "model_configuration"`；`detail()`(:98-104) 仅 Timeout 返回 `None`；`retryable()`(:105-107，私有) `matches!(self, Self::Timeout | Self::Transient(_))`。

- `ModelMeta`（:217-224 逐字）：

```rust
/// 编排消费的模型身份（manifest 归因 + timeout 语义）。
#[derive(Debug, Clone)]
pub struct ModelMeta {
    pub provider_name: String,
    pub model_name: String,
    /// provider timeout（调用方从解析到的 Provider 配置读取；S0 §5）。
    pub timeout: Duration,
}
```

  worker 的填法：`provider_name = format!("provider:{}", resolved.provider_id)`、`model_name = resolved.model`、`timeout = Duration::from_secs(timeout_secs)`（`apps/ai-pm-worker/src/main.rs:809-815`）。

### 2.5 Envelope 解析（VERIFIED，`orchestration.rs:110-208`）

- `TeamEnvelope`(:111-121)：`reply: String`、`structured: serde_json::Value`（除 reply/retain_action/workspace_digest 外的原始结构）、`retain_action: Option<CreateOutputRequest>`、`cognition_digest: Option<serde_json::Value>`、`discovery_query: Option<String>`。
- `parse_envelope(raw, source_subject_id)`(:125-172)：
  - `strip_code_fences`(:199-208) 剥 ``` 围栏 → `serde_json::from_str`；仅当顶层是对象且 **存在字符串键 `reply`**（可为空串，:137）才走 envelope 分支；否则整段 trim 后作为 `reply`，`structured = {}`（:165-171，fail-open）。
  - `retain_action`：非 null 时用 `RetainActionWire`(:174-182) **严格反序列化**——`title: String`、`content: String` 必填，`maturity: Option<String>`、`source_message_ids: Vec<Uuid>`（`#[serde(default)]`）；反序列化失败则静默当作 `None`（:138-142）。随后 `into_create_output_request`(:184-197) 注入 `source_subject_id = source_subject_id`（Execution 的源 Subject）。
  - `workspace_digest`：仅当 `is_object()` 才取（:143-146）。
  - `discovery_query`：字符串、trim 后非空才取（:151-155）。
  - `goal_proposals / subject_suggestions / output_drafts`：**完全不解析、不校验**，原样进入 `structured`（`discovery_query` 也残留在 `structured` 中，因为只 remove 了 reply/retain_action/workspace_digest，:147-150）。

### 2.6 `run_execution` 签名与流程（VERIFIED，`orchestration.rs:238-487`）

```rust
pub async fn run_execution(
    pool: &PgPool,
    claimed: &super::execution::ClaimedExecution,
    meta: &ModelMeta,
    model: &dyn TeamReplyModel,
) -> Result<RunOutcome, GoalChatError>
```

返回 `RunOutcome`(:227-236)：`Completed` / `Requeued`（注释「可重试失败已回 queued」）/ `Failed` / `Superseded`（「Goal-chat 已终态化——执行被用户生命周期取代，回复不写入」）。

编号流程：

1. **上下文组装**（:250-285）：`super::visible_history_rows(pool, claimed.tenant_id, claimed.goal_chat_id, claimed.source_subject_id, None, 40)` 取源 Subject 可见历史。逐条渲染为单行 `[seq {sequence}][id {uuid}][用户|团队] {content}`（:259-270；speaker=="user"→"用户"，否则"团队"），空则写「（该主题尚无可见历史）」（:271-273）。**只取 `content`**，不带历史消息的 `metadata`（即先前回复的 `goal_chat_envelope` 结构化提案不会回灌给模型）。最终 turns 恰为两条（:274-285）：`system = TEAM_SYSTEM_PROMPT`，`user = "当前讨论的可见历史如下（每行 [seq 序号][id uuid][发言人] 正文）。\n\n{rendered}\n请按系统提示输出 JSON envelope。"`——即整段历史被放进**单个 user turn**，不是交替对话轮。
2. **fenced heartbeat 看护**（:287-315）：`tokio::spawn` 循环，每 `HEARTBEAT_SECS`(60s) 调一次 `execution::heartbeat(tenant, goal_chat, execution, claim_generation, lease_token)`；任一 `Err` 置 `lease_alive=false` 并退出。首次续租发生在调用开始后 60s（先 sleep 再 heartbeat，:294-297）。
3. **第一次模型调用**（:319-320）`model.complete(turns.clone(), meta.timeout)`；随后若 `lease_alive == false` → `hb_task.abort()` 并直接 `return Ok(RunOutcome::Requeued)`，**不写任何库**（:321-325）。
4. **manifest 留痕**（:355-369）：调用成功后 `append_context_manifest(...)`，`phase="initial"`、`discovery_results=None`；指纹 = manifest 的 JCS 规范化 SHA-256（`manifest_fingerprint` :211-215）。
5. **解析**（:370）`parse_envelope(&raw, claimed.source_subject_id)`。
6. **受控发现轮**（:372-454，至多一轮）：
   - 触发条件（:375-376）：`envelope.reply.trim().is_empty()` **且** `envelope.discovery_query` 为 `Some`。
   - `run_authorized_discovery(pool, tenant, claimed.source_message_id, &query)`(:519-542)：从 `goal_chat.message` 读源消息的 `actor_principal_id`，以 `ActingPrincipal { auth_mode: "interactive" }`（**硬编码** interactive，:536-540）调用 `discovery::discover_outputs(pool, &acting, query, 8)`（上限 8 条，:541）。查询失败不致命，按 0 条处理并在注入文本中写「（发现不可用：当前无权限或发生错误，结果为空。）」（:389-392）。
   - 追加两条 turn（:411-424）：`assistant` = 第一次的原始输出 `raw`；`user` = "受控发现结果（授权过滤后，仅最小元数据；详情读取需用户明确请求）：\n{rendered}\n\n{note}\n请基于以上结果给出最终 JSON envelope（reply 必须非空）。"，其中每条为 `- output_id=… 标题=… 来源主题=… 匹配=… 摘要=…`（:396-405）。
   - **第二次模型调用**（:425）`model.complete(turns, meta.timeout)`；租约失效 → `Requeued`（:426-429）；调用失败 → `fail_execution_for`（:430-436，此时第一条 manifest 已落库但整次执行按失败处理）。
   - 第二条 manifest：`phase="discovery_round"`，`discovery_results = Some(results)`（:437-451）。
   - `envelope = parse_envelope(&raw2, …)`（:452）——**整体替换**第一次的 envelope（第一次的 `retain_action` / `workspace_digest` 被丢弃）。
   - 无循环：即使第二轮 `reply` 仍为空且带 `discovery_query`，也不再调用（代码无条件落到 :455 之后）。
7. **收尾**（:455-459）：`hb_task.abort()`；若 `reply` 仍为空 → 替换为固定文案「（模型未返回有效回复内容；请重试或换一种问法。）」（注释「两轮后仍无 reply：不伪报成功（HCI-22）」）。
8. **持久化**（:460-480）：构造 `FinalReply { content: reply, metadata: json!({"goal_chat_envelope": envelope.structured}), retain_outputs: envelope.retain_action.into_iter().collect(), cognition_digest: envelope.cognition_digest }` → `finalize_completed(...)`；`Ok` → `Completed`；`Err(FencingError::Superseded)` → `Superseded`；其他 → `Err(map_fencing(e))`。
9. **第一次调用即失败**（:482-485）：`hb_task.abort()` → `fail_execution_for`。

**`call_no` 递增规则**（VERIFIED，`execution.rs:282-294`）：由 DB 计算 `COALESCE((SELECT MAX(m.call_no) FROM goal_chat.context_manifest m WHERE m.tenant_id = $1 AND m.execution_id = $3), 0) + 1`，唯一约束 `(tenant_id, execution_id, call_no)`。即 **`call_no` 按 Execution 全生命周期累计，跨多次 claim/重试不重置**；一次成功运行产生 1 或 2 行。模型调用失败（`Err`）的那一次**不写 manifest**（manifest 只在调用返回 `Ok(raw)` 后追加，:353-369 / :437-451）。

### 2.7 失败分类与状态映射（VERIFIED）

| 来源 | `ModelFailure` | `failure_code` | retryable | 结果 |
|---|---|---|---|---|
| provider 整请求超时 | `Timeout` | `provider_transient_timeout` | 是 | `status='queued'` + `available_at = now()+backoff`，`RunOutcome::Requeued` |
| 5xx / 连接失败 / 其他传输失败 | `Transient(reason)` | `provider_transient` | 是 | 同上 |
| 明确 4xx / 输出不可用（空回复、无 choices、信封不可解析） | `Definitive(reason)` | `provider_definitive_rejection` | 否 | `status='failed'` + `finished_at`，`RunOutcome::Failed` |
| 模型/凭据配置不可用 | `Configuration(reason)` | `model_configuration` | 否 | `failed`，`RunOutcome::Failed` |
| worker 侧模型解析失败（`run_execution` 之前） | （不经 ModelFailure） | `model_configuration` | 否（直接调 `fail_execution(..., false, 1)`） | `failed` |

- `fail_execution_for`(:491-515)：`backoff = backoff_secs_for_attempt(claimed.attempt_count)` → `fail_execution(..., failure.code(), failure.detail().as_deref(), failure.retryable(), backoff)` → `FailureDisposition::Requeued→RunOutcome::Requeued` / `Failed→RunOutcome::Failed`。
- 退避（:544-549 逐字逻辑）：`exp = attempt_count.clamp(1, 10)`；`1 * 2^(exp-1)`，再 `.min(BACKOFF_CAP_SECS=300)`。即 attempt 1→1s、2→2s、3→4s … 9→256s、≥10→300s。
- **没有最大尝试次数**：模块文档称「attempt 预算由 attempt_count 承载」（:17-18），`fail_execution_for` 注释称「attempt 预算由 worker 循环配置承载」（:489-490），`execution.rs:32` 称「运行时预算由 Worker 配置裁决」；但 **orchestration.rs、execution.rs 与 worker 的 goal-chat 路径均没有任何对 `attempt_count` 上限的比较**（`apps/ai-pm-worker/src/main.rs` 中 `attempt` 仅出现在 `MAX_JOB_ATTEMPTS`，那是 `ai_analysis`/`repo_import` job queue 的常量，:19-22）。INFERRED：可重试失败会以 1s→300s 的退避**无限重领**，直到成功、遇到确定性失败或用户取消/完成 Goal-chat。
- `RunOutcome::Requeued` 被用于两种不同情形：(a) 可重试失败已回 queued（:512）；(b) 租约已失效、本 worker 什么都不写（:321-325、:426-429）。
- `FencingError`（`execution.rs:37-46`）：`StaleClaim`（claim/token/lease/状态不匹配）、`Superseded`（Goal-chat 非 active）、`Db`；→ `GoalChatError::Conflict("goal_chat_conflict")` / `Conflict("goal_chat_not_active")` / `Conflict("goal_chat_conflict")`（:54-62）。

### 2.8 Context Manifest 结构（VERIFIED）

- 每次调用写入的 JSON（`orchestration.rs:328-351`）：

```json
{
  "context_source": "subject_visible_history_resolver",
  "subject_id": "<claimed.source_subject_id>",
  "visible_history": [ {"sequence", "message_id", "speaker", "message_kind", "content"} ],
  "discovery_results": null | [ {"output_id", "title", "summary", "subject_title", "matched_on"} ],
  "phase": "initial" | "discovery_round",
  "provider_name": "<meta.provider_name>",
  "model_name": "<meta.model_name>"
}
```

- `visible_history` 含每条可见消息的**完整 `content`**（≤40 条），即用户与团队回复正文被复制进 `goal_chat.context_manifest.manifest`（每次调用一份）。
- 行级列（`execution.rs:282-294` INSERT）：`tenant_id, goal_chat_id, execution_id, call_no, provider_name, model_name, manifest, fingerprint`。表中的 `provider_id uuid` 列**从不被写入**（恒 NULL）。
- **不记录**：system/user 提示原文、模型原始输出、`discovery_query` 文本、token usage、延迟、`claim_generation`/attempt、第二条 user turn 的注入文本。

### 2.9 读码发现的编排层风险点（事实 VERIFIED，后果 INFERRED；供设计知悉，非建议）

1. **历史截断取的是最早 40 条而非最近 40 条**：`visible_history_rows` 的 SQL 是 `ORDER BY m.sequence LIMIT $5` 且 `($4::bigint IS NULL OR m.sequence > $4)`（`mod.rs:725-727`）；`run_execution` 传 `after_sequence=None, limit=40`（`orchestration.rs:250-258`），而注释写的是「历史截断：最近 40 条」（:247-249）。INFERRED：源 Subject 可见消息 > 40 条时，进入模型上下文的是 sequence 最小的 40 条，**触发本次执行的用户消息会被截掉**。未找到覆盖 >40 条历史的编排测试（各 goal-chat 测试文件中检索 `0..41` 及以上循环无命中）。
2. **heartbeat task 泄漏路径**：`run_execution` 在 :366、:369、:448、:451 四处用 `?` 提前返回（manifest 指纹计算失败或 manifest 追加失败）时**未调用 `hb_task.abort()`**；JoinHandle 被 drop 后任务继续运行。若失败原因是 `FencingError::Db`（租约仍有效），INFERRED：该任务会每 60s 继续续租，Execution 停在 `running` 且无人 finalize，同 Subject 因部分唯一索引无法再提交新消息。若原因是 `StaleClaim`，下一次 heartbeat 失败后任务自行退出（无害）。
3. heartbeat 把**任何**错误（含瞬时 DB 错误）都视为租约失效（:308-313）；此时 `run_execution` 返回 `Requeued` 且不写库，Execution 保持 `running` 直到 300s 租约到期后才可被重领并**重新计费调用模型**（INFERRED）。
4. 第二轮整体替换 envelope（:452），第一轮的 `retain_action`/`workspace_digest` 不生效（VERIFIED）。

---

## 3. 领域类型

**位置（VERIFIED）**：全部在 `crates/pm-application/src/goal_chat/*.rs`；`pm-domain` 无 goal-chat 类型。**所有状态都是 `String`，Rust 侧没有状态枚举，也没有集中的状态迁移表/迁移函数**；状态词表由 DB CHECK 约束，迁移规则分散体现在各函数的 SQL `WHERE` 谓词中。

### 3.1 实体与视图（`mod.rs`，blob `14253375…`）

| 类型 | 行 | 字段 |
|---|---|---|
| `GoalChatView` | 112-120 | `id, owner_scope: OwnerScopeRef, status: String, current_subject_id, revision: i64, created_at, updated_at` |
| `GoalChatRecord`（持久化形态，`sqlx::FromRow`） | 174-183 | `id, owner_project_id: Option<Uuid>, owner_product_id: Option<Uuid>, status, current_subject_id, revision, created_at, updated_at`；`owner_scope()`(186-195) 由双列还原 `OwnerScope` |
| `SubjectView` | 123-131 | `id, parent_subject_id: Option, fork_message_id: Option, title: Option, description: Option, status, created_at` |
| `MessageView` | 134-145 | `id, sequence: i64, subject_id, speaker, message_kind, content, metadata: Value, attachments: Value, actor_principal_id: Option<Uuid>, created_at`（**不含 `execution_id`**） |
| `ExecutionView` | 149-155 | `id, status, attempt_count: i32, created_at, updated_at`（注释 :147：「对外仅暴露安全子集；租约 token/hash/owner 永不出 API」；**不含 failure_code/failure_detail/available_at/finished_at**） |
| `MessagesPage` | 158-162 | `items: Vec<MessageView>, next_cursor: Option<i64>` |
| `AppendOutcome` | 166-170 | `message: MessageView, execution: ExecutionView, replay: bool` |
| `OwnerScope` | 74-79 | `enum OwnerScope { Project(Uuid), Product(Uuid) }`，serde `#[serde(tag = "kind", content = "id", rename_all = "snake_case")]` |
| `OwnerScopeRef` | 104-107 | `kind: &'static str, id: Uuid` |
| `ActingPrincipal<'a>` | 65-70 | `tenant_id, principal_id, auth_mode: &'a str` |
| `GoalChatError` | 46-61 | `NotFound(&'static str) / Conflict(&'static str) / Validation(&'static str) / Forbidden(&'static str) / Db(sqlx::Error)` |

### 3.2 状态词表与迁移（VERIFIED）

| 聚合 / 列 | 取值（DB CHECK） | 代码中的迁移 |
|---|---|---|
| `goal_chat.goal_chat.status` | `active` / `completed` / `cancelled`（0076:59-61；active ⇔ `finished_at IS NULL`） | `active → completed`：`complete_goal_chat`；`active → cancelled`：`cancel_goal_chat`；均经 `transition_to_terminal` 的 `UPDATE … WHERE … AND status = 'active'`（`lifecycle.rs:60-63`），非 active 返回 `Conflict("goal_chat_not_active")`（:48-50、71-74）。终态不重开 |
| `goal_chat.subject.status` | `active` / `inactive`（0076:104） | 代码只插入 `'active'`（`mod.rs:374-375`、`536-539`）；`select_subject` 拒绝非 active（`mod.rs:590-594`）。**全模块无任何把 Subject 置为 inactive 的写路径** |
| `goal_chat.message (speaker, message_kind)` | 恰两种：`('user','user')`、`('assistant','team_reply')`（0076:182-194） | user 行三绑定字段非空且 `execution_id IS NULL`；team_reply 行 `execution_id IS NOT NULL` |
| `goal_chat.execution.status` | `queued` / `running` / `completed` / `failed` / `cancelled`（0076:251-269） | 见 §5.4 |
| `goal_chat.goal.status` | `pending` / `confirmed`（0076:148） | `create_goal` 置 `pending`；`confirm_goal` → `confirmed`（`workspace.rs:154-160`）；`update_goal` 任何修改都回 `pending` 且 `revision+1`（:115-121） |
| `goal_chat.output.maturity` | `draft` / `confirmed`（0076:351）；`retained_at` NULL=未保留 | `retain_output_tx`：`retained_at = now() WHERE … AND retained_at IS NULL`（幂等，`workspace.rs:333-335`） |
| `goal_chat.handoff.state` | `prepared` / `submitted`（0076:400-402） | `mark_handoff_submitted`：`prepared → submitted`（`lifecycle.rs:280-283`），重复调用幂等 |
| `goal_chat.subject_domain_object_activation.state` | `active` / `inactive`（0078:52） | upsert 翻转，均幂等（`activation.rs:56-91`） |
| `goal_chat.cognition_refresh.status` | `queued` / `running` / `completed` / `failed`（0078:99-120，**无 cancelled**） | 见 §7.4 |

### 3.3 Execution 机制类型（`execution.rs`，blob `2c065b75…`）

- `ClaimedExecution`(66-77)：`tenant_id, goal_chat_id, execution_id, claim_generation: i64, lease_token: String`（明文，64 hex，仅存在于返回值）、`lease_expires_at, source_subject_id, source_message_id, attempt_count: i32`。
- `FinalReply`(312-321)：`content: String, metadata: Value, retain_outputs: Vec<CreateOutputRequest>, cognition_digest: Option<Value>`。
- `FailureDisposition`(486-491)：`Requeued` / `Failed`。`FencingError`(37-46)：`StaleClaim` / `Superseded` / `Db`。
- 常量：`LEASE_SECS=300`(29) · `HEARTBEAT_SECS=60`(31) · `BACKOFF_CAP_SECS=300`(33)。

### 3.4 提案 / 建议 / 草稿 / Handoff / Workspace / 认知 / 指纹

- **Goal / Subject / Output 提案**：**没有对应的持久实体或强类型**。它们只是 `team_reply.metadata.goal_chat_envelope` JSONB 里的原样数组（`orchestration.rs:460-462`；`workspace.rs:5-6`：「LLM 的建议/普通对话不产生 Goal 行——提案只存在于 team_reply 的 metadata」）。持久化的 `goal_chat.goal` / `goal_chat.output` 行只能由用户显式 REST 动作创建（`create_goal`、`create_output`），**例外**是 `retain_action` 在 finalize 事务内直接建 Output 并保留（§9）。
- **Handoff**：没有"候选"实体。`HandoffRow`(84-95)：`id, handoff_id, goal_chat_id, actor_principal_id, owner_project_id, owner_product_id, contract_version, state, created_at, submitted_at`；`HandoffView` = `#[serde(flatten)] row` + `fingerprint: String`；`CreateHandoffRequest`(106-115)：`handoff_id: Uuid, selected_output_ids: Vec<Uuid>, selected_goal_ids: Vec<Uuid>, contract_version: String`。
- **Workspace**：`WorkspaceView`(`workspace.rs:498-507`) = `outputs: Vec<OutputView>`（当前 Subject 自身形成且 retained）+ `cognition: Option<CognitionDigestView>` + `goals: Vec<GoalView>`（整个 Goal-chat 的 Goals）。`OutputRow`(193-203)：`id, source_subject_id, title, content, maturity, retained_at: Option, revision, created_at, updated_at`；`OutputView` = flatten row + `sources: Vec<Uuid>`。`CreateOutputRequest`(214-223)：`source_subject_id, source_message_ids: Vec<Uuid>, title, content, maturity: Option<String>`。
- **Domain Context / 工作认知**：`SubjectCognition { raw: Option<Value>, version: i64, updated_at }`(`cognition.rs:47-51`)；`CognitionDigestView`(29-43)：`authority: &'static str, version, updated_at, source: Option<String>`（`chat_finalize | cognition_refresh | null`）`, summary, objects, notes, refresh_id`。信封 v2（`build_envelope` :154-190）键：`authority, source, refresh_id?, updated_at, objects, notes, summary` + 由 UPDATE 注入的 `version`。`ResolvedDomainObject`(`domain_object.rs:137-148`)：`r#ref, title, summary, lifecycle_status, authority_version, last_updated_at, availability, unavailable_reason`。
- **刷新记录**：`RefreshView`(`refresh.rs:126-139`)：`id, goal_chat_id, subject_id, status, digest_version_before, digest_version_after, compared_objects, result, failure_code, created_at, updated_at, finished_at`。
- **指纹**：提交指纹 `submit_fingerprint` → `[u8; 32]`；Handoff 指纹 = 快照 JCS 的 SHA-256（`lifecycle.rs:220-222`）；manifest 指纹见 §2.8。

---

## 4. 持久化 / schema

涉及文件（VERIFIED）：`migrations/0076_goal_chat.sql`（`bca43e19…`）、`0077_goal_chat_cognition_digest.sql`（`ae413d38…`）、`0078_goal_chat_domain_context.sql`（`d5c3439e…`）。`grep -ln "goal_chat" migrations/*.sql` 仅命中这三个文件；0079–0082 不触碰 `goal_chat` schema。

**master 上最后 5 个迁移文件**：`0078_goal_chat_domain_context.sql`、`0079_task_owner_execution_context.sql`（`8f8a9432…`）、`0080_work_package_product_anchors.sql`（`a3bcee98…`）、`0081_acceptance_revision_evidence_projection.sql`（`b8502e2e…`）、`0082_team_application.sql`（`b4ed9d3d…`）。**当前最高编号 = 0082**，下一个可用编号为 0083。迁移目录在钉住提交之后是否被其他会话推进：UNKNOWN（以本证据读取时为准）。

Schema `goal_chat`（0076:34）。惯例（0076:26-30）：`uuid DEFAULT gen_random_uuid() NOT NULL` 主键；`tenant_id uuid NOT NULL`；复合 FK 同租户配对；`ON DELETE` 缺省 NO ACTION；无软删列。

### 4.1 `goal_chat.goal_chat`（0076:38-68）

| 列 | 类型 | NULL / 默认 |
|---|---|---|
| `id` | uuid | PK, default gen_random_uuid() |
| `tenant_id` | uuid | NOT NULL, FK → core.tenant(id) |
| `owner_project_id` | uuid | NULL |
| `owner_product_id` | uuid | NULL |
| `current_subject_id` | uuid | NOT NULL |
| `status` | text | NOT NULL default `'active'` |
| `created_by` | uuid | NOT NULL, FK → core.principal(id) |
| `revision` | bigint | NOT NULL default 1 |
| `finished_at` | timestamptz | NULL |
| `created_at` / `updated_at` | timestamptz | NOT NULL default now() |

约束（逐字）：`chk_goal_chat_revision CHECK (revision >= 1)`；`chk_goal_chat_status CHECK ((status = 'active' AND finished_at IS NULL) OR (status IN ('completed', 'cancelled') AND finished_at IS NOT NULL))`；`chk_goal_chat_owner_scope_xor CHECK ((owner_project_id IS NOT NULL) <> (owner_product_id IS NOT NULL))`；FK `(tenant_id, owner_project_id) → core.project(tenant_id,id)`、`(tenant_id, owner_product_id) → core.product(tenant_id,id)`；`fk_goal_chat_current_subject`（0076:125-129）`(tenant_id, id, current_subject_id) → goal_chat.subject(tenant_id, goal_chat_id, id) DEFERRABLE INITIALLY DEFERRED`。UNIQUE：`(tenant_id,id)`、`uq_goal_chat_project_owner_binding(tenant_id,id,owner_project_id)`、`uq_goal_chat_product_owner_binding(tenant_id,id,owner_product_id)`。索引：`idx_goal_chat_owner_project (tenant_id, owner_project_id, updated_at DESC) WHERE owner_project_id IS NOT NULL`、`idx_goal_chat_owner_product (…owner_product_id…) WHERE owner_product_id IS NOT NULL`（0076:414-420）。

### 4.2 `goal_chat.main_conversation`（0076:72-86）

`id uuid PK` · `tenant_id uuid NOT NULL` · `goal_chat_id uuid NOT NULL` · `next_sequence bigint NOT NULL default 0`（`CHECK (next_sequence >= 0)`）· `created_at NOT NULL default now()`。UNIQUE：`(tenant_id,id)`、`uq_main_conversation_one_per_goal_chat(tenant_id, goal_chat_id)`、`uq_main_conversation_scope_anchor(tenant_id, goal_chat_id, id)`。FK `(tenant_id, goal_chat_id) → goal_chat`。

### 4.3 `goal_chat.subject`（0076:90-121 + 0077:13-16 + 0078:25-28）

`id uuid PK` · `tenant_id` · `goal_chat_id` · `parent_subject_id uuid NULL` · `fork_message_id uuid NULL` · `title text NULL` · `description text NULL` · `status text NOT NULL default 'active'` · `created_at` · `updated_at` · **`cognition_digest jsonb NULL`**（0077）· **`cognition_digest_version bigint NOT NULL default 0`**（0078）。
约束逐字：`chk_subject_status CHECK (status IN ('active', 'inactive'))`；`chk_subject_parent_fork_pair CHECK ((parent_subject_id IS NULL) = (fork_message_id IS NULL))`；`chk_subject_cognition_object CHECK (cognition_digest IS NULL OR jsonb_typeof(cognition_digest) = 'object')`；`chk_subject_cognition_digest_version CHECK (cognition_digest_version >= 0)`。FK：→ goal_chat、`(tenant_id, goal_chat_id, parent_subject_id) → subject`（父必须同 Goal-chat）、`fk_subject_fork_message_same_goal_chat (tenant_id, goal_chat_id, fork_message_id) → message(tenant_id, goal_chat_id, id)`（0076:302-305）。UNIQUE `uq_subject_scope_anchor(tenant_id, goal_chat_id, id)`。索引：`uq_subject_single_root UNIQUE (tenant_id, goal_chat_id) WHERE parent_subject_id IS NULL`；`idx_subject_parent (tenant_id, goal_chat_id, parent_subject_id) WHERE parent_subject_id IS NOT NULL`（0076:115-121）。

### 4.4 `goal_chat.goal`（0076:133-151）

`id uuid PK` · `tenant_id` · `goal_chat_id` · `title text NULL` · `description text NULL` · `background text NULL` · `expected_outcome text NULL` · `status text NOT NULL default 'pending'` · `revision bigint NOT NULL default 1` · `created_at` · `updated_at`。`chk_goal_revision CHECK (revision >= 1)`；`chk_goal_status CHECK (status IN ('pending', 'confirmed'))`；UNIQUE `uq_goal_scope_anchor(tenant_id, goal_chat_id, id)`；FK → goal_chat。

### 4.5 `goal_chat.message`（0076:155-215 + 294-298）

| 列 | 类型 | NULL / 默认 |
|---|---|---|
| `id` | uuid | PK |
| `tenant_id` / `goal_chat_id` / `conversation_id` / `subject_id` | uuid | NOT NULL |
| `sequence` | bigint | NOT NULL |
| `speaker` | text | NOT NULL |
| `message_kind` | text | NOT NULL |
| `content` | text | NOT NULL |
| `metadata` | jsonb | NOT NULL default `'{}'::jsonb` |
| `attachments` | jsonb | NOT NULL default `'[]'::jsonb` |
| `actor_principal_id` | uuid | NULL, FK → core.principal(id) |
| `client_submission_id` | uuid | NULL |
| `request_payload_fingerprint` | bytea | NULL |
| `execution_id` | uuid | NULL |
| `created_at` | timestamptz | NOT NULL default now() |

约束逐字：`chk_message_speaker_kind CHECK ((speaker = 'user' AND message_kind = 'user' AND actor_principal_id IS NOT NULL AND client_submission_id IS NOT NULL AND request_payload_fingerprint IS NOT NULL AND octet_length(request_payload_fingerprint) = 32 AND execution_id IS NULL) OR (speaker = 'assistant' AND message_kind = 'team_reply' AND actor_principal_id IS NULL AND client_submission_id IS NULL AND request_payload_fingerprint IS NULL AND execution_id IS NOT NULL))`；`chk_message_metadata_object CHECK (jsonb_typeof(metadata) = 'object')`；`chk_message_attachments_array CHECK (jsonb_typeof(attachments) = 'array')`；FK → main_conversation、→ subject、`fk_message_execution_same_conversation_subject (tenant_id, goal_chat_id, conversation_id, subject_id, execution_id) → execution(tenant_id, goal_chat_id, conversation_id, source_subject_id, id)`。UNIQUE：`uq_message_scope_anchor(tenant_id, goal_chat_id, id)`、`uq_message_source_binding(tenant_id, goal_chat_id, conversation_id, subject_id, id, message_kind)`、`uq_message_sequence(tenant_id, conversation_id, sequence)`。索引：`uq_message_client_submission UNIQUE (tenant_id, conversation_id, client_submission_id) WHERE message_kind = 'user'`；`uq_message_one_team_reply_per_execution UNIQUE (execution_id) WHERE message_kind = 'team_reply' AND execution_id IS NOT NULL`；`idx_message_subject_sequence (tenant_id, goal_chat_id, subject_id, sequence)`（0076:204-215）。

### 4.6 `goal_chat.execution`（0076:219-291）— 重点

| 列 | 类型 | NULL / 默认 | 说明 |
|---|---|---|---|
| `id` | uuid | PK | |
| `tenant_id` / `goal_chat_id` / `conversation_id` / `source_subject_id` / `source_message_id` | uuid | NOT NULL | |
| `source_message_kind` | text | NOT NULL default `'user'` | `chk_execution_source_kind CHECK (source_message_kind = 'user')` |
| `status` | text | NOT NULL default `'queued'` | 见下方 CHECK |
| `claim_generation` | bigint | NOT NULL default 0 | epoch/generation；`CHECK (claim_generation >= 0)`；每次成功 claim +1 |
| `lease_token_hash` | bytea | NULL | 仅存 SHA-256(token)，32 字节 |
| `lease_owner` | text | NULL | worker 自报字符串 |
| `lease_expires_at` | timestamptz | NULL | DB 时钟 |
| `attempt_count` | integer | NOT NULL default 0 | `CHECK (attempt_count >= 0)`；每次成功 claim +1；**无 DB 上限**（0076:233-234 注释：「Alpha 自动重试预算由 Worker 运行时配置裁决，S0 V0.3 §5 不写数据库硬上限」） |
| `available_at` | timestamptz | NOT NULL default now() | 退避后的下次可领取时间 |
| `failure_code` / `failure_detail` | text | NULL | |
| `created_at` / `updated_at` | timestamptz | NOT NULL default now() | |
| `finished_at` | timestamptz | NULL | |

- **没有** heartbeat 时间戳列、幂等键列（Execution 的幂等由「一源消息至多一个」唯一约束保证）、`started_at`、provider/model 归因列（这些在 context_manifest）。
- `chk_execution_status`（0076:251-269 逐字）：

```sql
(status = 'queued'
    AND lease_token_hash IS NULL AND lease_owner IS NULL
    AND lease_expires_at IS NULL AND finished_at IS NULL)
OR (status = 'running'
    AND lease_token_hash IS NOT NULL AND octet_length(lease_token_hash) = 32
    AND lease_owner IS NOT NULL AND lease_expires_at IS NOT NULL
    AND finished_at IS NULL)
OR (status = 'completed'
    AND lease_token_hash IS NULL AND lease_owner IS NULL
    AND lease_expires_at IS NULL AND finished_at IS NOT NULL
    AND failure_code IS NULL)
OR (status = 'failed'
    AND lease_token_hash IS NULL AND lease_owner IS NULL
    AND lease_expires_at IS NULL AND finished_at IS NOT NULL
    AND failure_code IS NOT NULL)
OR (status = 'cancelled'
    AND lease_token_hash IS NULL AND lease_owner IS NULL
    AND lease_expires_at IS NULL AND finished_at IS NOT NULL)
```

- UNIQUE：`uq_execution_scope_anchor(tenant_id, goal_chat_id, id)`；`uq_execution_reply_binding(tenant_id, goal_chat_id, conversation_id, source_subject_id, id)`；`uq_execution_one_per_source_message(tenant_id, goal_chat_id, source_message_id)`。
- FK：→ main_conversation；→ subject；`fk_execution_source_message (tenant_id, goal_chat_id, conversation_id, source_subject_id, source_message_id, source_message_kind) → message(tenant_id, goal_chat_id, conversation_id, subject_id, id, message_kind)`。
- **`uq_execution_one_active_per_subject UNIQUE (tenant_id, goal_chat_id, source_subject_id) WHERE status IN ('queued', 'running')`**（0076:289-291）——同一 Subject 串行；不同 Subject 可并行。
- 索引：`idx_execution_claimable (available_at, created_at) WHERE status = 'queued'`；`idx_execution_expired_lease (lease_expires_at) WHERE status = 'running'`（0076:422-428）。

### 4.7 `goal_chat.context_manifest`（0076:309-330）

`id uuid PK` · `tenant_id` · `goal_chat_id` · `execution_id`（NOT NULL）· `call_no integer NOT NULL`（`CHECK (call_no >= 1)`）· `provider_id uuid NULL`（无 FK，代码不写）· `provider_name text NOT NULL` · `model_name text NOT NULL` · `manifest jsonb NOT NULL`（`CHECK (jsonb_typeof(manifest) = 'object')`）· `fingerprint bytea NOT NULL`（`CHECK (octet_length(fingerprint) = 32)`）· `created_at NOT NULL default now()`。UNIQUE：`uq_context_manifest_scope_anchor(tenant_id, goal_chat_id, id)`、`uq_context_manifest_call(tenant_id, execution_id, call_no)`。FK → execution。无独立索引。

### 4.8 `goal_chat.output`（0076:334-354）

`id uuid PK` · `tenant_id` · `goal_chat_id` · `source_subject_id`（NOT NULL）· `title text NOT NULL` · `content text NOT NULL` · `maturity text NOT NULL default 'draft'`（`CHECK (maturity IN ('draft', 'confirmed'))`）· `retained_at timestamptz NULL` · `revision bigint NOT NULL default 1`（`CHECK (revision >= 1)`）· `created_at` · `updated_at`。UNIQUE `uq_output_scope_anchor(tenant_id, goal_chat_id, id)`；FK `(tenant_id, goal_chat_id, source_subject_id) → subject`。索引 `idx_output_retained (tenant_id, retained_at DESC) WHERE retained_at IS NOT NULL`（0076:431-433）。

### 4.9 `goal_chat.output_source`（0076:358-371）

`tenant_id` · `goal_chat_id` · `output_id` · `source_message_id`（均 uuid NOT NULL）· `ordinal integer NOT NULL`（`CHECK (ordinal >= 0)`）。PK `(tenant_id, goal_chat_id, output_id, ordinal)`；UNIQUE `uq_output_source_message(tenant_id, goal_chat_id, output_id, source_message_id)`；FK → output、→ message。应用写路径禁 UPDATE/DELETE（0076:356-357 注释；模块内确无 DELETE 语句）。

### 4.10 `goal_chat.handoff`（0076:375-410）

`id uuid PK` · `tenant_id` · `goal_chat_id` · `handoff_id uuid NOT NULL` · `actor_principal_id uuid NOT NULL`（FK → core.principal）· `owner_project_id uuid NULL` · `owner_product_id uuid NULL` · `contract_version text NOT NULL` · `fingerprint bytea NOT NULL`（`CHECK (octet_length(fingerprint) = 32)`）· `package_snapshot jsonb NOT NULL`（`CHECK (jsonb_typeof(package_snapshot) = 'object')`）· `state text NOT NULL default 'prepared'` · `created_at` · `submitted_at timestamptz NULL`。约束：`chk_handoff_owner_scope_xor`（同 4.1 形式）；`chk_handoff_state CHECK ((state = 'prepared' AND submitted_at IS NULL) OR (state = 'submitted' AND submitted_at IS NOT NULL))`。UNIQUE `uq_handoff_scope_anchor(tenant_id, goal_chat_id, id)`、`uq_handoff_tenant_identity(tenant_id, handoff_id)`。FK → goal_chat，以及两个绑定锚 FK → goal_chat 的 project/product owner binding。索引 `idx_handoff_goal_chat_created (tenant_id, goal_chat_id, created_at DESC)`（0076:435-436）。

### 4.11 `goal_chat.subject_domain_object_activation`（0078:30-62）

`id uuid PK` · `tenant_id` · `goal_chat_id` · `subject_id` · `authority text` · `object_type text` · `object_id text`（均 NOT NULL）· `state text NOT NULL default 'active'` · `created_by uuid NULL` · `created_at` · `updated_at`。CHECK 逐字：`chk_activation_authority_shape CHECK (authority ~ '^[a-z][a-z0-9_-]*$')`、`chk_activation_object_type_shape CHECK (object_type ~ '^[a-z][a-z0-9_-]*$')`、`chk_activation_object_id_shape CHECK (length(btrim(object_id)) > 0 AND position('/' in object_id) = 0)`、`chk_activation_state CHECK (state IN ('active', 'inactive'))`。UNIQUE `uq_subject_domain_object_activation_ref(tenant_id, goal_chat_id, subject_id, authority, object_type, object_id)`。FK → goal_chat、→ subject。索引 `idx_activation_subject_active (tenant_id, goal_chat_id, subject_id, updated_at DESC) WHERE state = 'active'`。

### 4.12 `goal_chat.cognition_refresh`（0078:64-143）

`id uuid PK` · `tenant_id` · `goal_chat_id` · `subject_id`（NOT NULL）· `status text NOT NULL default 'queued'` · `claim_generation bigint NOT NULL default 0` · `lease_token_hash bytea` · `lease_owner text` · `lease_expires_at timestamptz` · `attempt_count integer NOT NULL default 0` · `digest_version_before bigint` · `digest_version_after bigint` · `compared_objects jsonb` · `result jsonb` · `failure_code text` · `created_by uuid NULL` · `created_at` · `updated_at` · `finished_at timestamptz`。
- `chk_cognition_refresh_status`（0078:99-120 逐字）：

```sql
(status = 'queued'
    AND lease_token_hash IS NULL AND lease_owner IS NULL
    AND lease_expires_at IS NULL AND finished_at IS NULL
    AND compared_objects IS NULL AND result IS NULL
    AND digest_version_before IS NULL AND digest_version_after IS NULL)
OR (status = 'running'
    AND lease_token_hash IS NOT NULL AND octet_length(lease_token_hash) = 32
    AND lease_owner IS NOT NULL AND lease_expires_at IS NOT NULL
    AND finished_at IS NULL
    AND digest_version_before IS NOT NULL AND digest_version_after IS NULL)
OR (status = 'completed'
    AND lease_token_hash IS NULL AND lease_owner IS NULL
    AND lease_expires_at IS NULL AND finished_at IS NOT NULL
    AND failure_code IS NULL AND result IS NOT NULL
    AND compared_objects IS NOT NULL
    AND digest_version_before IS NOT NULL AND digest_version_after IS NOT NULL)
OR (status = 'failed'
    AND lease_token_hash IS NULL AND lease_owner IS NULL
    AND lease_expires_at IS NULL AND finished_at IS NOT NULL
    AND failure_code IS NOT NULL AND result IS NULL
    AND digest_version_after IS NULL)
```

- CHECK：`claim_generation >= 0`、`attempt_count >= 0`。UNIQUE `uq_cognition_refresh_scope_anchor(tenant_id, goal_chat_id, subject_id, id)`。FK → goal_chat、→ subject。
- `uq_cognition_refresh_one_active_per_subject UNIQUE (tenant_id, goal_chat_id, subject_id) WHERE status IN ('queued', 'running')`（0078:130-132）。索引：`idx_cognition_refresh_claimable (created_at) WHERE status = 'queued'`、`idx_cognition_refresh_expired_lease (lease_expires_at) WHERE status = 'running'`、`idx_cognition_refresh_subject_history (tenant_id, goal_chat_id, subject_id, created_at DESC)`（0078:134-143）。

0076 末尾（:438-445）声明**仅由服务层事务与测试保证、DDL 不证明**的不变式：创建事务原子性；`current_subject_id` 必须指向 active Subject；fork_message 在 Parent 当时可见 lineage 内；Output 来源消息在 source Subject lineage 内且 provenance 不可改写；Completed Execution 必有恰好一条 team_reply；OwnerScope 授权每个入口请求时校验。

---

## 5. `execution.rs`：claim / lease / generation fencing（blob `2c065b752e5906f736069f84772b664ce042416d`）

### 5.1 模块承诺（VERIFIED，`execution.rs:1-20`）

锁序不可反向：任何事务先锁 GoalChat 行再锁 Execution 行(:5)。fencing 谓词(:10-12)：「每个 worker 写入都以 `status='running' AND claim_generation=… AND lease_token_hash=… AND lease_expires_at > now()` 为条件；时间判断一律用数据库时钟。generation 与随机 token 双重校验」。Alpha 承诺(:13-14)：「at-most-one persisted final team reply（不承诺 exactly-once provider 调用）；Completed 与最终回复同事务提交」。

### 5.2 预扫描与领取

- `scan_claimable`(:94-104，私有，无锁)：

```sql
SELECT tenant_id, goal_chat_id, id FROM goal_chat.execution
 WHERE (status = 'queued' AND available_at <= now())
    OR (status = 'running' AND lease_expires_at <= now())
 ORDER BY available_at, created_at, id LIMIT $1
```

- `claim_next(pool, lease_owner: &str, limit: i64) -> Result<Vec<ClaimedExecution>, GoalChatError>`(:109-124)：预扫描后**逐候选独立事务** `try_claim_one`；失败/跳过的不计入返回。
- `try_claim_one`(:127-232) 步骤：
  1. `SELECT status FROM goal_chat.goal_chat WHERE tenant_id = $1 AND id = $2 FOR UPDATE`；`!= 'active'` → 放弃（不给终态聚合授租约，:136-145）。
  2. `SELECT status, lease_token_hash FROM goal_chat.execution WHERE id = $3 AND tenant_id = $1 AND goal_chat_id = $2 FOR UPDATE SKIP LOCKED`；拿不到行（被并发 worker 持锁）→ 放弃（:147-159）。
  3. 复验（DB 时钟）：`queued` → `SELECT available_at <= now()`；`running` → `SELECT lease_expires_at <= now()`（租约过期重领）；其他状态 → 不可领（:161-190）。
  4. 签发新 token：`generate_token`(:81-85，32 字节随机 → 64 hex)、`hash_token`(:88-90，SHA-256)。明文只在返回值中出现。

```sql
UPDATE goal_chat.execution
   SET status = 'running',
       claim_generation = claim_generation + 1,
       lease_token_hash = $4,
       lease_owner = $5,
       lease_expires_at = now() + make_interval(secs => $6),
       attempt_count = attempt_count + 1,
       updated_at = now()
 WHERE id = $3 AND tenant_id = $1 AND goal_chat_id = $2
   AND status IN ('queued', 'running')
RETURNING claim_generation, lease_expires_at, source_subject_id, source_message_id, attempt_count
```

  （`$6 = LEASE_SECS = 300`，:196-214。）**领取时不检查 `attempt_count` 上限。**

### 5.3 旧 worker 如何被拒绝

每次写入都要同时匹配 `status='running'`、`claim_generation`、`lease_token_hash`；重领后 generation 与 token hash 同时改变，旧 worker 的任何写入影响零行 → `FencingError::StaleClaim`（:35-40「旧 Worker 从此不得再写库」）。测试 `reclaim_after_lease_expiry_and_old_worker_fence` 证明旧 worker 的 heartbeat / finalize 均零行（`crates/pm-application/tests/goal_chat_execution.rs:189-280`）。

### 5.4 写入函数与谓词

| 函数 | 行 | 谓词（逐字） | 零行含义 |
|---|---|---|---|
| `heartbeat(pool, tenant, goal_chat, execution, claim_generation, lease_token) -> Result<DateTime<Utc>, FencingError>` | 236-262 | `UPDATE goal_chat.execution SET lease_expires_at = now() + make_interval(secs => $5), updated_at = now() WHERE id = $3 AND tenant_id = $1 AND goal_chat_id = $2 AND status = 'running' AND claim_generation = $4 AND lease_token_hash = $6 AND lease_expires_at > now() RETURNING lease_expires_at` | `StaleClaim`（过期租约不得续命） |
| `append_context_manifest(...)` | 268-308 | `INSERT … SELECT … WHERE EXISTS (SELECT 1 FROM goal_chat.execution e WHERE e.id = $3 AND e.tenant_id = $1 AND e.goal_chat_id = $2 AND e.status = 'running' AND e.claim_generation = $4 AND e.lease_token_hash = $5 AND e.lease_expires_at > now()) RETURNING id, call_no, created_at` | `StaleClaim` |
| `finalize_completed(..., reply: FinalReply) -> Result<MessageView, FencingError>` | 327-482 | 事务内：① `SELECT status FROM goal_chat.goal_chat … FOR UPDATE` → 非 active 返回 `Superseded`、行不存在返回 `StaleClaim`（:339-350）；② `SELECT source_subject_id, conversation_id FROM goal_chat.execution WHERE id = $3 AND tenant_id = $1 AND goal_chat_id = $2 AND status = 'running' AND claim_generation = $4 AND lease_token_hash = $5 AND lease_expires_at > now() FOR UPDATE`（:353-357）；③ `UPDATE goal_chat.main_conversation SET next_sequence = next_sequence + 1 … RETURNING next_sequence`（:370-374）；④ 逐条 retain Output；⑤ 写 cognition digest；⑥ `INSERT INTO goal_chat.message (…, speaker, message_kind, …, execution_id) VALUES (…, 'assistant', 'team_reply', …, $9)`（:432-436）；⑦ `UPDATE goal_chat.execution SET status = 'completed', finished_at = now(), updated_at = now(), lease_token_hash = NULL, lease_owner = NULL, lease_expires_at = NULL WHERE … AND status = 'running' AND claim_generation = $4 AND lease_token_hash = $5 RETURNING id`（:451-456） | `StaleClaim` / `Superseded` |
| `fail_execution(..., failure_code, failure_detail, retryable, backoff_secs) -> Result<FailureDisposition, FencingError>` | 497-564 | 见下 | `StaleClaim` |
| `terminalize_for_goal_chat(tx, tenant, goal_chat) -> Result<Vec<Uuid>, GoalChatError>` | 570-588 | 必须在已持 GoalChat 行锁的事务中调用 | — |

**`fail_execution` SQL（:517-526 可重试；:539-547 终态）逐字**：

```sql
-- retryable
UPDATE goal_chat.execution
   SET status = 'queued',
       available_at = now() + make_interval(secs => $6),
       failure_code = $7, failure_detail = $8,
       lease_token_hash = NULL, lease_owner = NULL, lease_expires_at = NULL,
       updated_at = now()
 WHERE id = $3 AND tenant_id = $1 AND goal_chat_id = $2
   AND status = 'running' AND claim_generation = $4 AND lease_token_hash = $5
-- terminal
UPDATE goal_chat.execution
   SET status = 'failed', finished_at = now(),
       failure_code = $7, failure_detail = $8,
       lease_token_hash = NULL, lease_owner = NULL, lease_expires_at = NULL,
       updated_at = now()
 WHERE id = $3 AND tenant_id = $1 AND goal_chat_id = $2
   AND status = 'running' AND claim_generation = $4 AND lease_token_hash = $5
```

`backoff_secs.clamp(1, BACKOFF_CAP_SECS)`(:510)。

**`terminalize_for_goal_chat` SQL（:576-581 逐字）**：

```sql
UPDATE goal_chat.execution
   SET status = 'cancelled', finished_at = now(), updated_at = now(),
       lease_token_hash = NULL, lease_owner = NULL, lease_expires_at = NULL
 WHERE tenant_id = $1 AND goal_chat_id = $2
   AND status IN ('queued', 'running')
RETURNING id
```

### 5.5 要点归纳

- **租约续期 / heartbeat**：有。`heartbeat` 只延长 `lease_expires_at`（不表示业务进展），要求当前租约未过期；无独立 heartbeat 时间戳列。
- **超时处理**：provider 超时 → `ModelFailure::Timeout` → 可重试；lease 到期（300s 无续租）→ 预扫描视为可重领（`running AND lease_expires_at <= now()`）。
- **重试上限 / 退避**：指数退避 1s·2^n，上限 300s（§2.7）；**代码中没有最大尝试次数**（VERIFIED：execution.rs / orchestration.rs / worker 均无 attempt 上限比较）。注释多处声称由「worker 配置」裁决，但 worker 中不存在该配置。
- **`fail_execution` 的谓词不含 `lease_expires_at > now()`**（:524-525、:545-546，VERIFIED）——与模块文档「每个 worker 写入都以 … AND lease_expires_at > now() 为条件」不一致。INFERRED：租约已过期但尚未被他人重领的旧 worker 仍可写入 failed/queued；一旦被重领则 generation/token 失配而被拒。
- **取消路径**：没有 Execution 级 cancel API。唯一路径是用户对 Goal-chat 调 `complete` / `cancel`（`lifecycle.rs:41-77`）→ `terminalize_for_goal_chat` 把该 Goal-chat 下所有 queued/running Execution 置 `cancelled`。
- **重试路径**：没有 Execution 级 retry API；`failed` 为终态，用户重新提交消息即新建 Execution（`goal_chat_execution.rs:449-464` 注释「HCI-22 失败可恢复由 UI/重试面承接」）。
- **终态**：`completed` / `failed` / `cancelled`；均清空三个租约列并写 `finished_at`。
- **消息追加幂等**（`mod.rs:818-1043`）：键 = 客户端提供的 `client_submission_id`（`AppendMessageRequest` :750-761，注释「同一逻辑提交的网络重试必须逐字节复用」）+ `request_payload_fingerprint`（服务端按 `goal-chat-submit-v1` JCS SHA-256 计算，:858-867）。事务内先锁 GoalChat 行再锁 MainConversation 行（:882-905），然后：① 按 `(tenant, conversation, client_submission_id, message_kind='user')` 查已有行（:908-926）；存在则比对 `actor_principal_id`、`subject_id`、`speaker=="user"`、fingerprint（:931-934）——全同 → 返回原 Message + 原 Execution，`replay=true`（HTTP 200）；任一不同 → `Conflict("goal_chat_conflict")`（409，不覆盖）；有 Message 无 Execution → `Conflict("goal_chat_integrity_violation")`（fail closed，:938-941）。② 非重放时若同 Subject 已有 queued/running Execution → `Conflict("goal_chat_conflict")`（:951-963）。③ `UPDATE main_conversation SET next_sequence = next_sequence + 1 … RETURNING` 原子分配 sequence（:966-974）。④ 同事务插入 user Message 与 `status='queued'` 的 Execution（:977-1019）。DB 兜底 = 部分唯一索引 `uq_message_client_submission`。

---

## 6. HTTP API

涉及文件（VERIFIED）：`apps/pm-api/src/pm_goal_chat.rs`（`5fb714c5…`）、`routes.rs`（`203e93d5…`）、`support.rs`（`c3743464…`）、`auth.rs`（`e5fa593f…`）。

### 6.1 路由全集（`pm_goal_chat.rs:558-659`，前缀 `/v1/pm`）

| 方法 + 路径 | handler（行） | 成功响应 |
|---|---|---|
| `POST /goal-chats` | `create_goal_chat`(36-43) | 201 `{"goal_chat": GoalChatView}`；请求体 `CreateGoalChatRequest { owner_scope }`（`{"kind":"project"\|"product","id":"<uuid>"}`） |
| `GET /goal-chats?owner_scope_kind=&owner_scope_id=` | `list_goal_chats`(47-55) | 200 `{"items":[GoalChatView]}`（Alpha 固定截断 200，无游标） |
| `GET /goal-chats/{goal_chat_id}` | `get_goal_chat`(57-66) | `{"goal_chat": GoalChatView}` |
| `GET /goal-chats/{id}/subjects` | `list_subjects`(68-75) | `{"items":[SubjectView]}` |
| `POST /goal-chats/{id}/subjects` | `fork_subject`(77-85) | 201 `{"subject": SubjectView}`；体 `ForkSubjectRequest { parent_subject_id, fork_message_id, title?, description? }` |
| `POST /goal-chats/{id}/subjects/{subject_id}/select` | `select_subject`(87-95) | `{"goal_chat": GoalChatView}` |
| `GET /goal-chats/{id}/goals` | `list_goals`(173-181) | `{"items":[GoalView]}` |
| `POST /goal-chats/{id}/goals` | `create_goal`(183-192) | 201 `{"goal": GoalView}`；体 `UpsertGoalRequest { title?, description?, background?, expected_outcome? }` |
| `PUT /goal-chats/{id}/goals/{goal_id}` | `update_goal`(194-209) | `{"goal": GoalView}` |
| `POST /goal-chats/{id}/goals/{goal_id}/confirm` | `confirm_goal`(211-220) | `{"goal": GoalView}` |
| `POST /goal-chats/{id}/outputs` | `create_output`(224-234) | 201 `{"output": OutputView}`；体 `CreateOutputRequest` |
| `GET /goal-chats/{id}/outputs/{output_id}` | `get_output`(236-245) | `{"output": OutputView}` |
| `PUT /goal-chats/{id}/outputs/{output_id}` | `update_output`(247-262) | `{"output": OutputView}`；体 `UpdateOutputRequest { title, content, maturity? }` |
| `POST /goal-chats/{id}/outputs/{output_id}/retain` | `retain_output`(264-273) | `{"output": OutputView}` |
| `GET /goal-chats/{id}/subjects/{sid}/workspace` | `get_workspace`(277-292) | `{"outputs":[…], "cognition":…, "goals":[…]}` |
| `GET /goal-chats/{id}/subjects/{sid}/domain-objects` | `list_domain_objects`(303-320) | `{"objects":[ResolvedDomainObject], "integrity":"complete"\|"partial"}` |
| `GET /goal-chats/{id}/subjects/{sid}/domain-objects/{authority}/{object_type}/{object_id}` | `get_domain_object`(324-350) | `{"object": ResolvedDomainObject}` |
| `POST /goal-chats/{id}/subjects/{sid}/domain-objects/activate` | `activate_domain_object`(353-368) | `{"activation": ActivationView}`；体 `{ authority, object_type, object_id }` |
| `POST /goal-chats/{id}/subjects/{sid}/domain-objects/deactivate` | `deactivate_domain_object`(372-387) | 同上 |
| `GET /goal-chats/{id}/subjects/{sid}/activations` | `list_activations`(390-403) | `{"activation_snapshot": ActivationSnapshotView}` |
| `GET /goal-chats/{id}/subjects/{sid}/cognition?include=full` | `get_subject_cognition`(407-423) | `{"cognition": CognitionDigestView \| null}` |
| `POST /goal-chats/{id}/subjects/{sid}/cognition/refresh` | `request_cognition_refresh`(427-440) | 202 `{"refresh": RefreshView}` |
| `GET /goal-chats/{id}/subjects/{sid}/cognition/refresh` | `list_cognition_refreshes`(443-456) | `{"items":[RefreshView]}` |
| `GET /goal-chats/{id}/subjects/{sid}/cognition/refresh/{refresh_id}` | `get_cognition_refresh`(460-474) | `{"refresh": RefreshView}` |
| `POST /goal-chats/{id}/complete` | `complete_goal_chat`(478-488) | `{"goal_chat": GoalChatView}` |
| `POST /goal-chats/{id}/cancel` | `cancel_goal_chat`(490-499) | `{"goal_chat": GoalChatView}` |
| `POST /goal-chats/{id}/handoffs` | `create_handoff`(501-511) | 201 `{"handoff": HandoffView}`；体 `CreateHandoffRequest` |
| `GET /goal-chats/{id}/handoffs` | `list_handoffs`(528-536) | `{"items":[HandoffView]}` |
| `POST /goal-chats/{id}/handoffs/{handoff_id}/mark-submitted` | `mark_handoff_submitted`(513-526) | `{"handoff": HandoffView}` |
| `GET /goal-chat-outputs/discover?q=&limit=` | `discover_outputs`(540-556) | `{"items":[DiscoveryItem]}`；limit 默认 10、clamp 1..50；`q` 空 → 400 |
| `GET /goal-chats/{id}/subjects/{sid}/messages?after_sequence=&limit=` | `list_subject_messages`(99-119) | `{"items":[MessageView], "next_cursor": int \| null}`；limit 默认 200、clamp 1..500 |
| `POST /goal-chats/{id}/messages` | `append_message`(122-139) | 新接受 201 / 幂等重放 200：`{"message": MessageView, "execution": ExecutionView}`；体 `AppendMessageRequest { subject_id, client_submission_id, content, metadata={}, attachments=[] }` |

**不存在的端点**（VERIFIED，`grep -n -i "execution" pm_goal_chat.rs` 仅命中 append 响应）：没有 `GET …/executions/{id}`、没有 Execution 列表/状态查询、没有 Execution 级 cancel/retry。客户端只能在 append 响应中拿到一次 `ExecutionView {id,status,attempt_count,created_at,updated_at}`，之后无法经 REST 轮询执行状态或读取 `failure_code`。

### 6.2 鉴权中间件（VERIFIED）

- 路由合并进主 router（`routes.rs:399`）。生产入口 `router_with_auth`/`authed_router`（`routes.rs:604-639`）的层序（外→内，文档 :523-524）：`crate::auth::require_bearer` → `crate::auth::resolve_principal` → `crate::auth::require_active` → 路由。裸 `router()` 是 off 模式/测试形态（`routes.rs:467-471`）。
- `AuthedPrincipal`（`auth.rs:168-184`）：`principal_id, identity_id, display_name, is_active, tenant_id, team_role, is_admin, auth_mode: String, provider, claims_tenant_key, subject, client`。`auth_mode` 由令牌决定（`AuthenticatedIdentity::auth_mode` :136-152）：`purpose=user_login → "interactive"`；`api_key|auth_code → "api_key"`；`service|resource → "service"`；未知 → `"unknown"`；无 purpose 的旧令牌按 `aud`/`client_id` 推断。off 模式注入 `auth_mode: "off"`（:538）。
- goal-chat handler 统一经 `acting(&caller)` 构造 `ActingPrincipal { tenant_id, principal_id, auth_mode }`（`pm_goal_chat.rs:28-34`）；服务层入口再查库校验 `core.principal.kind='human' AND is_active`（`mod.rs:214-226`）。

### 6.3 OwnerScope 的来源（VERIFIED）

- **不在请求中逐次派生**：OwnerScope 在创建时由客户端**显式提供**（`CreateGoalChatRequest.owner_scope`，`mod.rs:329-331`；列表用 query `owner_scope_kind`/`owner_scope_id`，`pm_goal_chat.rs:142-155`，缺失 → 400 `owner_scope_kind_required` / `owner_scope_id_required`，非法 → 400 `invalid_goal_chat_request`）。之后所有端点只带 `goal_chat_id`，服务层从持久化行的 `owner_project_id`/`owner_product_id` 还原（`GoalChatRecord::owner_scope()` `mod.rs:186-195`）并**每个请求重新授权**（`load_goal_chat` :303-324 → `ensure_scope_access` :237-299）。
- `ensure_scope_access` 口径（`mod.rs:228-299`）：
  - principal 门：非 active human → `Forbidden("goal_chat_requires_active_human_principal")`（403）。
  - `Project(id)`：`CallerScope::from_auth_mode(auth_mode)`（`authz.rs:46-52`：`interactive|off → TrustedHuman`，其余 → `ExplicitGrant`）→ `authz::require_project_member`（`authz.rs:283-309`）。TrustedHuman 谓词 = owning Team 有效人类成员 **或** Product 有效成员 + 有效 `product_project_link`（`authz.rs:81-104`）；ExplicitGrant 谓词 = 显式 `core.project_member` 行（:105-113）。不可见 → `NotFound("owner_scope_not_found")`。
  - `Product(id)`：只对交互人类开放——`CallerScope != TrustedHuman` → `Forbidden("product_goal_chat_requires_interactive_human")`；SQL 要求 `core.product.status='normal'` + `core.product_member.role IN ('owner','member')` + principal 为 active human（`mod.rs:277-291`）；不满足 → `NotFound("owner_scope_not_found")`。
- Worker 侧不来自请求：`process_goal_chat_execution` 直接 `SELECT owner_project_id, owner_product_id FROM goal_chat.goal_chat WHERE tenant_id = $1 AND id = $2`（`main.rs:751-758`）；刷新路径用 `resolve_refresh_owner_scope_or_fail`（`refresh.rs:1004-1028`）。

### 6.4 错误码（VERIFIED）

- 响应体恒为 `{"message": "<机器词>"}`，不带 `code`（`support.rs:1-5, 27-46`）。`GoalChatError → ApiError`（`support.rs:137-148`）：`NotFound → 404`、`Conflict → 409`、`Validation → 400`、`Forbidden → 403`、`Db → 500 "internal error"`。
- 鉴权层码（`auth.rs:370-427`）：`IAM_AUTH_1005`（缺 bearer）、`IAM_AUTH_1006`（身份解析失败，500）、`IAM_AUTH_1007`（client credentials 仅限 /mcp）、`IAM_PERM_3002`（principal 未激活）、`IAM_PERM_3003`（service token）、`IAM_PERM_3004`（跨租户 token）。
- 机器词全集（按变体）：404 `goal_chat_not_found, owner_scope_not_found, subject_not_found, goal_not_found, output_not_found, handoff_not_found, cognition_refresh_not_found, unknown_domain_object_authority`；409 `goal_chat_not_active, goal_chat_conflict, goal_chat_integrity_violation, subject_inactive, goal_chat_handoff_requires_completed, refresh_already_in_progress, digest_superseded`；400 `subject_not_current, parent_subject_not_found, fork_message_not_found, fork_message_not_visible, content_required, content_too_long, metadata_must_be_object, attachments_must_be_array, attachments_not_supported_yet, metadata_number_out_of_safe_range, output_title_required, output_content_required, invalid_output_maturity, output_source_subject_not_found, output_source_message_not_found, output_source_message_not_visible, unsupported_handoff_contract, handoff_selection_empty, handoff_output_not_retained, handoff_goal_not_found, invalid_domain_object_ref, owner_scope_kind_required, owner_scope_id_required, invalid_goal_chat_request`；403 `goal_chat_requires_active_human_principal, product_goal_chat_requires_interactive_human`。

### 6.5 组装模型上下文时的「Subject 可见历史」选择（VERIFIED）

- 调用点：`orchestration.rs:250-258` → `visible_history_rows(pool, tenant_id, goal_chat_id, subject_id = claimed.source_subject_id, after_sequence = None, limit = 40)`（`mod.rs:699-737`，注释 :696-698：「读面 REST 与 Worker 编排共用同一 resolver——设计基线 §2.4『所有读取、LLM 上下文、执行恢复遵守同一服务端可见性规则』。无授权检查：调用方必须先完成自身入口的授权」）。
- 边界由 SQL 递归 CTE 强制（`mod.rs:708-727` 逐字）：

```sql
WITH RECURSIVE chain AS (
     SELECT s.id AS subject_id, NULL::bigint AS max_seq,
            s.parent_subject_id AS parent, s.fork_message_id AS fork_msg
       FROM goal_chat.subject s
      WHERE s.tenant_id = $1 AND s.goal_chat_id = $2 AND s.id = $3
     UNION ALL
     SELECT p.id,
            (SELECT m.sequence FROM goal_chat.message m
              WHERE m.tenant_id = $1 AND m.goal_chat_id = $2 AND m.id = c.fork_msg),
            p.parent_subject_id, p.fork_message_id
       FROM goal_chat.subject p
       JOIN chain c ON p.id = c.parent AND p.tenant_id = $1 AND p.goal_chat_id = $2)
  SELECT m.id, m.sequence, m.subject_id, m.speaker, m.message_kind, m.content,
         m.metadata, m.attachments, m.actor_principal_id, m.created_at
    FROM goal_chat.message m
    JOIN chain c ON m.subject_id = c.subject_id
   WHERE m.tenant_id = $1 AND m.goal_chat_id = $2
     AND (c.max_seq IS NULL OR m.sequence <= c.max_seq)
     AND ($4::bigint IS NULL OR m.sequence > $4)
   ORDER BY m.sequence LIMIT $5
```

- 语义（`mod.rs:613-618`）：目标 Subject 自身消息全可见（`max_seq NULL`）；每个祖先只可见到其 fork 消息的 sequence 为止。**只按 `subject_id` 谱系过滤**，无 speaker/kind 过滤（user 与 team_reply 都进上下文）；**不含**同 Goal-chat 的兄弟/子 Subject 消息。
- 截断问题见 §2.9 第 1 点（`ORDER BY m.sequence LIMIT` 取最早 40 条）。

---

## 7. Worker

文件（VERIFIED）：`apps/ai-pm-worker/src/main.rs`（`9b249ced…`，单文件，无 goal-chat 子模块）、`metrics.rs`（`ad6dc2a1…`，无任何 goal-chat 指标，`grep -i goal` 零命中）。

### 7.1 Goal-chat 执行循环（`main.rs:382-421`，注释称「第九条循环」）

- **开关**：`AI_PM_GOAL_CHAT_EXECUTION=off|on`，由 `GoalChatExecutionMode::from_env()`（`orchestration.rs:559-584`）读取：**仅字面量 `"on"` 启用；缺省、空值、拼写错误一律 off**，并把解析结果以 `tracing::info!` 记日志（:572-575）。
- **轮询间隔**：`GOAL_CHAT_POLL = 1500ms`（`main.rs:37`）；仅在领到空批或 claim 出错时 sleep，批非空时立即回到 claim（:405-418，注释「批内非空时不额外 sleep，立即回到 claim（串行吞吐优先）」）。
- **批量**：`GOAL_CHAT_CLAIM_BATCH: i64 = 8`（`main.rs:38`）；`lease_owner = "ai-pm-worker:goal-chat"`（:400）。
- **并发模型**：claim 循环本身是单个 `tokio::spawn` 的顺序循环；对批内每个 `ClaimedExecution` 再 `tokio::spawn` 一个任务跑 `process_goal_chat_execution`（:407-412）。**没有 semaphore / 并发上限**——前一批仍在执行时下一轮可继续领取；实际上限只受每轮 8 条与共享连接池约束。
- **连接池**：整个 worker 共用一个 `PgPoolOptions::new().max_connections(5)`（`main.rs:53-54`），所有循环（含每个 Goal-chat 执行的 heartbeat 任务）共用这 5 个连接。
- 每个 `run_execution` 内部另有 1 个 heartbeat 任务（§2.6）。

### 7.2 单条执行处理 `process_goal_chat_execution`（`main.rs:746-824`）

OwnerScope → 模型解析（逐字，:759-783）：

```rust
let resolution = match scope {
    Some((Some(project_id), _)) => {
        pm_application::team_llm_catalog::resolve_model_for_role(
            &pool,
            project_id,
            GOAL_CHAT_ROLE_KEY,
        )
        .await
    }
    Some((None, Some(_))) => {
        pm_application::team_llm_catalog::resolve_model_for_role_tenant_scoped(
            &pool,
            claimed.tenant_id,
            GOAL_CHAT_ROLE_KEY,
        )
        .await
    }
    _ => {
        tracing::warn!(
            execution = %claimed.execution_id,
            "goal-chat execution has no owner scope; abandoning claim"
        );
        return;
    }
};
```

- 双空 scope 分支直接 `return`，不写库（Execution 停在 `running` 直到租约过期；DB XOR CHECK 使该路径正常不可达）。
- 解析链（`team_llm_catalog.rs`）：Project 走三级 `resolve_model_for_role`(:955-1029)「项目 Role 覆盖 → Team Role 策略 → Team general」（代码注释称"四级解析"，SQL 实际为三级取数 + 命中后的严格校验 `validate_and_build_resolved` :1086-1169）；Product 走 `resolve_model_for_role_tenant_scoped`(:1035-1082)「跳过第 1 级项目覆盖」。命中即严格校验（enabled ∧ `team_wide` 授权 ∧ provider enabled ∧ 凭证可用 ∧ 项目 Provider 约束），任一失败 → `ModelResolutionError::Configuration`，不回退下一级。
- 解析失败（:784-802）：`fail_execution(..., "model_configuration", Some(&e.to_string()), false, 1)` → 终态 `failed`。
- `GoalChatModelPort { endpoint, api_key, model }` 与 `ModelMeta` 每条执行新建（:804-815）；随后 `run_execution(&pool, &claimed, &meta, &port)`，`Ok` → `tracing::info!(?outcome, execution = %…, "goal-chat execution processed")`，`Err` → `tracing::warn!(…, "goal-chat execution errored")`（:816-823）。
- **租约续期**：worker 本身不做；由 `run_execution` 内的 heartbeat 任务负责。
- **失败分类到终态**：全部委托给 orchestration/execution 模块（§2.7）；worker 侧唯一的分类是"模型解析失败 → `model_configuration` 终态"。
- **审计 / 日志事件**：仅 `tracing` 日志（启动一条 info、processed info、resolution failed warn、errored warn、claim failed warn）。**不写审计表、不写 outbox、不写 `ai.llm_call_record`、不调用 metrics**（VERIFIED：goal_chat 模块与 worker goal-chat 路径内无任何相关调用）。

### 7.3 Worker 读取的环境变量（VERIFIED，`main.rs`）

直接读取：`DATABASE_URL`(:52，必需) · `AI_PM_WORKER_METRICS_ADDR`(:61，默认 `127.0.0.1:9465`) · `AI_PM_POLICY_FILE`(:72，默认 `policies/ai-pm-ai-lead-v2.yaml`) · `SEM_BASE_URL` / `SEM_PLATFORM_SIGNING_KEY_B64` / `SEM_PLATFORM_KEY_ID` / `SEM_PEER_KEY_B64` / `SEM_PEER_KEY_ID`(:162-169) · `AI_PM_WORKSPACE_RECLAMATION_RETENTION_DAYS`(:206)。
经 `from_env()` 间接读取：`AI_PM_GOAL_CHAT_EXECUTION`(:389) · `AI_PM_GOAL_CHAT_COGNITION_REFRESH`(:429) · `AI_PM_CONVERSATION_REPLY`(:351，`conversation_reply.rs:76`) · `AI_PM_DISCOVERY_ORCHESTRATOR`(:481，`discovery_orchestrator.rs:130`) · `AI_PM_KNOWLEDGE_ROOT`(:508/512，`knowledge.rs:154`) · `RUST_LOG`（`EnvFilter::try_from_default_env()` :48）。
未逐个打开核实变量名（UNKNOWN，与 Goal-chat 无关）：`RunDispatchConfig::from_env`(:149)、`SemDispatchPayloadConfig::from_env`(:150)、`WriteBackMode::from_env`(:509)、`RoutedAnalysisModel::from_env`(:87；代码注释称 `AI_PM_ANALYSIS_MODEL`)。

### 7.4 认知刷新循环简述（`main.rs:423-460`，`refresh.rs`）

- 开关 `AI_PM_GOAL_CHAT_COGNITION_REFRESH=off|on`（`refresh.rs:56-77`，同样仅字面量 `"on"` 启用，与聊天执行开关相互独立）；同一 `GOAL_CHAT_POLL`(1.5s) / `GOAL_CHAT_CLAIM_BATCH`(8)；`lease_owner = "ai-pm-worker:goal-chat-cognition-refresh"`；同样每单 `tokio::spawn`，无并发上限。
- `claim_next_cognition_refresh`（`refresh.rs:330-475`）与 execution 同款锁序（GoalChat FOR UPDATE → 刷新行 FOR UPDATE SKIP LOCKED → 复验 → generation+1 + 新 token + `attempt_count+1` + 记录 `digest_version_before`）；额外行为：Goal-chat 非 active 且刷新单仍 `queued` → 就地置 `failed`(`goal_chat_not_active`)（:363-389）。
- `run_cognition_refresh`（:697-947）：读当前认知 → `build_compared_objects`（scope-aware 解析 active 激活引用，产出 `authority_version / previous_authority_version / availability / change`，:607-694）→ **单次** `model.complete(turns, meta.timeout)`（system = `COGNITION_REFRESH_SYSTEM_PROMPT` :34-50，输出 `{digest_update:{summary,objects,notes}, affected:[{ref,digest_object_keys,reason}]}`）→ 严格解析（**fail-closed**，解析失败不触碰 digest）→ 事务内锁 GoalChat 行 → `write_digest_cas_tx`（`WHERE cognition_digest_version = $expected`，`cognition.rs:222-250`）→ 置 `completed`。失败一律终态 `failed` + `failure_code`（`model_configuration / model_unavailable / llm_output_unparseable / llm_output_missing_digest_update / llm_output_invalid_digest_update / goal_chat_not_active / digest_superseded / owner_scope_missing / owner_scope_query_failed / compared_objects_query_failed`），**Alpha 无自动重试**。role 同为 `goal_chat_team_lead`。
- 不触碰任何权威对象（`refresh.rs:7-10`）。

---

## 8. Provider 层

**`GoalChatModelPort` 的位置**：不在独立 crate/文件，而是 worker 装配层的私有 struct——`apps/ai-pm-worker/src/main.rs:693-741`（blob `9b249ced…`）。它是 `TeamReplyModel` 在生产代码中的唯一实现。

### 8.1 线协议与请求（VERIFIED，`crates/pm-ai/src/conversation_model.rs`，blob `287a0883…`）

- 协议：**OpenAI-compatible Chat Completions**。`complete_raw`(:134-215)：`POST {endpoint.trim_end_matches('/')}/chat/completions`，`Authorization: Bearer <api_key>`（`.bearer_auth(api_key)` :162），JSON 体 `{"model": model, "temperature": temperature, "messages":[{"role","content"}, …]}`（:151-158）。**没有** `max_tokens`、`response_format`、`tools`、`stream` 字段。
- 响应只取 `choices[0].message.content`（字符串）与可选 `usage {prompt_tokens, completion_tokens, total_tokens}`（:82-98, :192-214）；`choices` 为空或 `content` trim 后为空 → `ModelError::BadOutput`。
- Goal-chat 调用参数：temperature = `pm_ai::conversation_model::TEMPERATURE = 0.3`（`main.rs:723`；`conversation_model.rs:37`）；调用的是**无重试**的 `complete_raw`（`conversation_model.rs:129-133`：「无重试——重试语义属于 `complete`」）。带一次 5xx/超时重试的 `complete()`(:102-127) 未被 Goal-chat 使用。
- 每次 `complete_raw` 新建一个 `reqwest::Client`（`.no_proxy()`，:145-149）——无连接池复用。
- 响应解析使用 `choices: Vec<Choice>` 且 `message.content: String`——若 provider 返回 `content: null` 或数组形态（部分推理模型/多模态返回），将反序列化失败 → `BadOutput("unexpected response envelope: …")` → `Definitive` → 执行终态 `failed`（VERIFIED 代码路径；实际 provider 行为 UNKNOWN）。

### 8.2 base URL / key / 模型名 / 超时来源（VERIFIED）

- 全部来自 `ResolvedProvider { provider_id, endpoint, model, api_key, timeout_secs: i32, model_ref: Option<Uuid> }`（`team_llm.rs:1276-1285`），由 `ai.team_llm_model` + `ai.team_llm_provider` + `ai.team_llm_model_authorization` + `ai.team_llm_credential` 解析（`team_llm_catalog.rs:931-948`）；API key 由 `decrypt_api_key_bytes` 解密（:1122-1128）；`openai_compatible`/`ollama` 类型无凭证时用空串（:1129）。
- provider timeout = `ai.team_llm_provider.timeout_secs`（`migrations/0001_baseline.sql:1172` `DEFAULT 120 NOT NULL`，CHECK `1..600`，:1179）；worker 兜底 `unwrap_or(120)`（`main.rs:812-814`）与 chrono 转换兜底 120s（:715-716）。该超时通过 `ModelMeta.timeout` 传入 `complete`，`complete_raw` 用它约束整个请求（connect + headers + body，:142-148）。
- 重试策略：provider 层无重试；执行层按 `ModelFailure` 分类由 DB 队列重领（§2.7）。

### 8.3 错误映射（VERIFIED，`main.rs:726-739` 逐字）

```rust
Ok(completion) => Ok(completion.content),
Err(ModelError::Timeout) => Err(ModelFailure::Timeout),
Err(ModelError::Unavailable(reason)) => {
    // 明确 4xx = 确定性拒绝（重试无益）；其余传输失败按瞬时处理。
    if reason.contains("upstream returned HTTP 4") {
        Err(ModelFailure::Definitive(reason))
    } else {
        Err(ModelFailure::Transient(reason))
    }
}
Err(ModelError::BadOutput(reason)) => Err(ModelFailure::Definitive(reason)),
Err(ModelError::Configuration(reason)) => Err(ModelFailure::Configuration(reason)),
```

注：`complete_raw` 对 4xx 实际返回的是 `BadOutput("upstream rejected request with HTTP {status}: …")`（:182-190），5xx 才是 `Unavailable("upstream returned HTTP {status}")`（:177-181）；因此 `contains("upstream returned HTTP 4")` 分支在当前 `complete_raw` 下不会命中，4xx 经 `BadOutput → Definitive`。连接失败（`is_connect`）与"model request failed"都归 `Unavailable` → `Transient`（可重试，且无次数上限）。

### 8.4 Token usage / 成本 / 日志（VERIFIED）

- **usage 被丢弃**：`Ok(completion) => Ok(completion.content)`（`main.rs:727`）——`ConversationCompletion.usage` 未被读取。Goal-chat 路径**不写** `ai.llm_call_record`、无任何成本/计量记录（该表仅由 conversation 链使用，见 `conversation_model.rs:56-58` 注释）。每次调用的 token 数、费用、延迟在 Goal-chat 中无迹可查。
- **无请求/响应日志**：`complete_raw` 与 `GoalChatModelPort::complete` 内没有任何日志语句；API key 只经 `.bearer_auth` 使用，不落日志。无需脱敏的原因是没有记录——但请注意 §2.8：**用户与团队回复正文被完整写入 `goal_chat.context_manifest.manifest`**。
- provider 4xx 时响应体前 200 字符进入错误文案（`conversation_model.rs:185-189`），再经 `failure.detail()` 持久化到 `goal_chat.execution.failure_detail`（§5.4）。
- 残留调试输出：`crates/pm-application/src/goal_chat/discovery.rs:106` `eprintln!("DISCOVER_SQL_ERR: {e}");`。

---

## 9. 权威副作用

### 9.1 Goal / Subject / Output 提案如何持久化（VERIFIED）

- `goal_proposals`、`subject_suggestions`、`output_drafts` **不产生任何持久行**，只作为 JSON 存在于 `goal_chat.message.metadata->'goal_chat_envelope'`（`orchestration.rs:460-462`；测试 `orchestration_completes_reply_retain_and_digest` 断言 `metadata["goal_chat_envelope"]["goal_proposals"][0]["title"] == "候选目标"`，`apps/pm-api/tests/pm_goal_chat_s3.rs:409-417`）。
- 持久 `goal_chat.goal` 行只由 REST `POST …/goals` / `PUT …/goals/{id}` / `POST …/goals/{id}/confirm` 创建/修改（`workspace.rs:67-168`）。
- `Subject` 只由 `create_goal_chat`（Root）与 `fork_subject` 创建（`mod.rs:373-381`、`535-549`），均由 REST 触发。

### 9.2 Output「保留」的两条路径（VERIFIED）

- **finalize 内（模型驱动的 `retain_action`）**：`execution.rs:381-413`——对 `reply.retain_outputs` 逐条 `workspace::create_output_tx(&mut tx, …)` 校验（title/content 非空；maturity ∈ draft|confirmed；source Subject 属于同 Goal-chat；每条 `source_message_ids` 同 Goal-chat 且在源 Subject 可见 lineage 内，`workspace.rs:227-324`）→ 成功则 `retain_output_tx` 置 `retained_at = now()`（`workspace.rs:327-362`）并把 `output_id` 记入 `metadata.retained_output_ids`；校验失败（`Validation(code)`）记入 `metadata.retain_rejected = [{index, reason}]`，**不回滚整次回复**；其他错误 → `FencingError::Db` 终止事务（fail-closed）。注意当前编排最多产生 1 个 `retain_action`（`retain_outputs` 是 `Option::…>::into_iter()`，`orchestration.rs:463`）。
- **REST（用户显式）**：`POST …/outputs` 创建未保留草稿（`workspace.rs:389-409`）；`POST …/outputs/{id}/retain` 保留（:365-385；Goal-chat 为 `cancelled` 时拒绝）。

### 9.3 Handoff 候选如何记录（VERIFIED）

无"候选"概念、模型不产出交接项。用户在 Goal-chat `completed` 后经 `POST …/handoffs` 提交 `selected_output_ids` / `selected_goal_ids`（`lifecycle.rs:126-269`）：服务端在 GoalChat 行锁下读取 retained Outputs（含来源消息）与 Goals，组装不可变 `package_snapshot`（`contract, goal_chat_id, owner_scope_kind, selected_outputs[], selected_goals[]`），JCS SHA-256 得 `fingerprint`，`INSERT … ON CONFLICT (tenant_id, handoff_id) DO NOTHING`；冲突时指纹+绑定一致 → 返回原记录，否则 `Conflict("goal_chat_conflict")`。`submitted` 仅表示发送动作被确认，不代表接收端 Receipt（`lifecycle.rs:10-12`）。

### 9.4 是否创建 CUT / Task / Task Run 或变更权威领域对象（VERIFIED：**否**）

- goal_chat 模块内全部 SQL 写语句只指向 `goal_chat` schema 的 12 张表（goal_chat / main_conversation / subject / goal / message / execution / context_manifest / output / output_source / handoff / subject_domain_object_activation / cognition_refresh）（逐条枚举：`mod.rs:351,365,374,537,596,967,980,1005`；`execution.rs:196,246,282,371,432,451,518,540,576`；`workspace.rs:79,116,155,296,311,334,445`；`lifecycle.rs:61,227,281`；`activation.rs:66`；`cognition.rs:203,233`；`refresh.rs:167,373,431,488,519,543,915`）。
- 跨 schema 引用全部是 **SELECT**：`core.principal`（`mod.rs:219`）、`core.product` / `core.product_member`（`mod.rs:279-285`、`discovery.rs:85-93`）、`core.product_project_link`（`domain_object.rs:244-247,297-301`）、`delivery.requirement` 与 `delivery.work_package`（`domain_object.rs:229-231,241-247,294-301,311-314`，只读）。
- 模块内与 REST handler 文件内检索 `audit|outbox|task_run|delivery\.task|create_task|CUT|cut_` 的代码行：零命中（仅注释提到「CUT 权威完全不在本模块」，`lifecycle.rs:11-12`）。模块内无任何 `DELETE` 语句。
- worker 的 goal-chat 路径（`main.rs:746-824`、`829-894`）只调用模型解析、`fail_execution`、`run_execution` / `run_cognition_refresh`，无 outbox/audit/task 调用。
- **结论**：从 goal_chat 出发不存在创建 CUT、正式 Task、Task Run，或修改 `delivery.*` / `core.*` 权威行的代码路径。唯一的"跨边界副作用"是读取权威对象用于 Domain Context 展示与刷新比较。

---

## 10. 测试

| 文件（blob） | 测试函数（行） | 证明内容 |
|---|---|---|
| `apps/pm-api/tests/pm_goal_chat_s3.rs`（`79db578a…`） | `goal_confirm_and_reopen_on_edit`(137) | Goal 确认后编辑回 pending 并 revision+1 |
| | `output_retention_provenance_and_workspace_isolation`(206) | Output 保留/provenance/Workspace 只列本 Subject；越界来源消息 → 400 `output_source_message_not_visible` 且零写入 |
| | **`orchestration_completes_reply_retain_and_digest`**(365-460) | 一次 `run_execution`：恰 1 条 team_reply；`metadata.goal_chat_envelope.goal_proposals` 落库（提案不建持久对象）；`retain_action` → Output 已创建且 `retained_at` 非空、`output_source` 1 行；`workspace_digest` → `subject.cognition_digest.objects[0].key`；`context_manifest.call_no == 1`；Execution `completed` |
| | **`orchestration_failure_classification`**(463-551) | ① `ModelFailure::Timeout` → `RunOutcome::Requeued`、status `queued`、`failure_code = provider_transient_timeout`；② 重领后 `claim_generation == 2`，`Definitive("upstream returned HTTP 403")` → `RunOutcome::Failed`、status `failed`、`finished_at` 非空；③ 非 JSON 输出 fail-open 为纯文本回复且 `metadata.goal_chat_envelope == {}`，`completed`；failed 后 Subject 解除串行可再提交 |
| | `envelope_fallback_shape`(554，同步单测) | `parse_envelope("not json")` → reply=原文、structured `{}`、无 retain/digest |
| | `goal_all_fields_nullable_and_confirm_cycle`(567) | Goal 四字段可空 + 确认循环 |
| `apps/pm-api/tests/pm_goal_chat_s45.rs`（`88c54cd3…`） | `lifecycle_handoff_and_terminal_protection`(242) | complete/cancel/handoff 与终态保护 |
| | `cancel_preserves_history_and_outputs`(385) | 取消保留历史与 Output |
| | `complete_without_handoff_creates_nothing`(459) | 零项交接显式拒绝 |
| | `discovery_authorization_and_minimal_disclosure`(483) | REST discover 授权过滤与最小披露；`q` 缺失 400 |
| | **`orchestration_discovery_round_authorized_and_minimal`**(614-711) | 首轮 `{"reply":"","discovery_query":"重要结论"}` → 触发一次发现 → 第二轮回复：共 2 条 manifest；注入的第二条 user turn 含授权 output id、**不含**无权 output id；最终 1 条 team_reply + `completed` |
| `apps/pm-api/tests/pm_goal_chat.rs`（`717887e6…`） | `create_goal_chat_yields_complete_workspace`(152)、`message_submit_idempotency_conflict_and_serial`(223)、`subject_fork_visibility_switch_and_fixed_binding`(362)、`terminal_goal_chat_rejects_discussion_writes`(576)、`scope_access_fail_closed`(677)、`auth_matrix_project_and_product_and_tenant`(762)、`fork_multi_child_multilevel_visibility_no_autoswitch`(1085) | S1 基座：创建原子性、提交幂等/冲突/同 Subject 串行、fork 可见性与 select、终态拒写、授权 fail-closed、Project/Product/租户授权矩阵、多级 fork 可见性 |
| `apps/pm-api/tests/pm_goal_chat_domain_context.rs`（`0e93db9a…`） | `domain_objects_list_and_detail_reflect_real_authority`(155)、`empty_activation_list_is_explicit_empty_state`(241)、`cognition_reads_mark_non_authoritative`(281)、`refresh_endpoint_accepts_and_records`(354)、`subject_from_other_goal_chat_is_not_found`(410) | Domain Context REST 面 |
| `crates/pm-application/tests/goal_chat_execution.rs`（`f5c1796a…`） | `claim_finalize_happy_path`(88) | claim → finalize：sequence 递增、team_reply 落库 |
| | `reclaim_after_lease_expiry_and_old_worker_fence`(189-280) | 租约过期后旧 worker heartbeat/finalize → `StaleClaim`、零行；新 worker 重领 generation=2、attempt=2、token 不同并成功 |
| | `heartbeat_extends_only_valid_leases`(283-342) | 有效租约续期；错 token / 错 generation / 过期后均 `StaleClaim` |
| | `failure_classification_retryable_and_terminal`(345-465) | 可重试 → `queued` + 退避 + `failure_code`，退避期内不可领取；到期重领后终态 `failed` 不可领取、finalize 零行；终态后可提交新消息 |
| | `lifecycle_terminalize_supersedes_worker`(468-563) | 用户终态 → 执行 `cancelled`；迟到 worker finalize → `Superseded`，heartbeat/manifest → `StaleClaim` |
| | `context_manifest_fenced_append`(566-664) | `call_no` 1→2 递增不覆盖；错 token 与终态后零行 |
| | `claim_skips_inactive_goal_chat`(667) | 非 active 聚合不授租约、预扫描不改状态 |
| | `switch_during_running_execution_and_sibling_isolation`(756) | 执行期间切换 Subject：回复仍写入源 Subject，兄弟 Subject 隔离 |
| `crates/pm-application/tests/goal_chat_cognition_refresh.rs`（`04ad3a76…`） | `refresh_updates_only_current_subject`(244)、`refresh_does_not_modify_formal_domain_objects`(321)、`refresh_compares_authority_versions`(408)、`refresh_failure_preserves_existing_digest`(503)、`concurrent_refresh_serialized_and_superseded`(607)、`claim_terminalizes_queued_refresh_of_inactive_goal_chat`(739) 等 | 刷新的行隔离、不修改权威对象、版本比较、失败保留原认知、CAS supersede、终态收敛 |
| `crates/pm-application/tests/goal_chat_domain_context.rs`（`c1ba01a5…`） | `cross_project_object_never_leaks_via_list`(305)/`_via_detail`(381)、`product_scope_resolves_only_formally_linked_projects`(474)、`digest_cas_write_conflict_preserves_newer_digest`(951)、`cross_tenant_access_collapses_to_not_found`(1020) 等 | 跨 Project/租户不泄露、Product 关联解析、CAS 冲突 |
| `crates/pm-application/src/goal_chat/fingerprint.rs:125-344`（内联单测） | `deterministic_and_order_independent`、`rfc8785_known_vectors`、`jcs_sorts_by_utf16_code_units_not_utf8_bytes`、`null_vs_missing_differ`、`attachment_order_is_semantic`、`binding_field_changes_differ`、`rejects_numbers_outside_safe_range`、`rejects_wrong_shapes` | 指纹确定性、JCS 向量、绑定字段敏感性 |

**Stub 形状（VERIFIED）**

- `StubModel`（`pm_goal_chat_s3.rs:337-354`）：`struct StubModel { response: Option<String>, failure: Option<ModelFailure> }`；`complete` 忽略 `turns` 与 `timeout`，有 `failure` 则返回其克隆，否则返回 `response.clone().unwrap_or_default()`。**单例、无状态**——每次调用返回同一内容，不能区分第一轮与第二轮。`stub_meta()`(356-362)：`provider_name="stub"`, `model_name="stub-model"`, `timeout=30s`。
- `ScriptedModel`（`pm_goal_chat_s45.rs:569-608`）：`responses: Mutex<Vec<String>>`（`pop()` 取下一个 → 构造时须按**逆序**放入，:662-665）+ `captured: Mutex<Vec<Vec<(String, String)>>>` 记录每次调用的 turns；`turns_of_last_call()`。用于两轮脚本化测试。
- 刷新测试另有 `StubRefreshModel`(139) 与 `CapturingModel`(168)（`goal_chat_cognition_refresh.rs`）。

未找到的测试覆盖（VERIFIED 检索无果）：>40 条可见消息时的编排历史截断；`ModelFailure::Configuration` 在 `run_execution` 内的分类；worker `GoalChatModelPort` 的错误映射（`apps/ai-pm-worker/tests/` 下未见 goal-chat 测试文件，未逐一打开）；可重试失败的重试次数上限。

---

## 11. 配置

| 键 | 位置 | 值 / 默认 | 作用 |
|---|---|---|---|
| `AI_PM_GOAL_CHAT_EXECUTION` | `orchestration.rs:559-584`；读于 `main.rs:389` | 仅 `"on"` 启用；缺省 off | Goal-chat 执行循环开关 |
| `AI_PM_GOAL_CHAT_COGNITION_REFRESH` | `refresh.rs:52-77`；读于 `main.rs:429` | 仅 `"on"`；缺省 off | 认知刷新循环开关 |
| `GOAL_CHAT_POLL` | `main.rs:37` | 1500 ms（编译期常量） | 空批/出错时的轮询间隔 |
| `GOAL_CHAT_CLAIM_BATCH` | `main.rs:38` | 8（常量） | 每轮 claim 上限（执行与刷新共用） |
| `LEASE_SECS` | `execution.rs:29` | 300 s（常量） | 租约时长（执行与刷新共用） |
| `HEARTBEAT_SECS` | `execution.rs:31`；刷新另有私有常量 `refresh.rs:29` | 60 s（常量） | 续租周期 |
| `BACKOFF_CAP_SECS` | `execution.rs:33` | 300 s（常量） | 退避上限 |
| 历史上限 | `orchestration.rs:256` | 40（硬编码） | 进入模型上下文的可见历史条数 |
| 受控发现上限 | `orchestration.rs:541` | 8（硬编码） | 一轮发现的候选数 |
| REST discover `limit` | `pm_goal_chat.rs:549-551` | 默认 10，clamp 1..50 | — |
| `SUMMARY_SLICE` | `discovery.rs:20` | 160 字符 | 发现摘要切片 |
| `MAX_CONTENT_BYTES` / `DEFAULT_MESSAGE_PAGE` / `MAX_MESSAGE_PAGE` / `LIST_CAP` | `mod.rs:37-42` | 100_000 / 200 / 500 / 200 | 消息体上限、分页、列表截断 |
| `REFRESH_LIST_CAP` | `refresh.rs:31` | 200 | 刷新历史截断 |
| `ai.team_llm_provider.timeout_secs`（DB 列） | `0001_baseline.sql:1172,1179` | 默认 120，CHECK 1..600 | 单次模型调用超时（经 `ModelMeta.timeout`） |
| worker 超时兜底 | `main.rs:715-716, 812-814` | 120 s | `timeout_secs` 非法时的回落 |
| `TEMPERATURE` | `conversation_model.rs:37` | 0.3 | Goal-chat 固定采样温度 |
| PgPool `max_connections` | `main.rs:53-54` | 5（全 worker 共享） | 连接上限 |
| `HANDOFF_CONTRACT_V1` | `lifecycle.rs:81` | `"goal-chat-handoff-v1"` | Handoff 契约标识（唯一接受值） |
| `COGNITION_AUTHORITY` | `cognition.rs:25` | `"non_authoritative_working_cognition"` | 信封权威标记 |
| `SUBMIT_CONTRACT` | `fingerprint.rs:20` | `"goal-chat-submit-v1"` | 提交指纹契约标识 |
| `ROLE_KEYS` | `team_llm_catalog.rs:32-41` | 8 个，含 `goal_chat_team_lead` | 可配置模型的 role 词表 |

**不存在的配置**（VERIFIED）：最大尝试次数、历史 token 预算、`max_tokens`、并发上限、按 Goal-chat/租户的速率限制、模型回退链。

---

## 12. 证据边界 / UNKNOWN

1. **未运行任何代码**：按约束未 build/test；所有"运行期后果"均为 INFERRED（§2.9、§5.5、§8.3）。
2. **未连接数据库**：DDL 以迁移文件文本为准，未核对实际部署库的 schema 版本。
3. **迁移编号**：以钉住提交 `a226774d` 为准最高编号 0082；共享 checkout 是否被其他会话推进未核实。
4. **`GoalChatModelPort` 不是独立的 provider 层**：它只是 worker `main.rs` 中的私有适配 struct（:696-741）。不存在名为 `GoalChatModelPort` 的 crate 模块或 trait；trait 名为 `TeamReplyModel`。
5. **用户预期的若干结构不存在**（VERIFIED 不存在）：输出契约中无 handoff candidates、无 `informational/recommendation/proposal/question` 分类；Rust 侧无 Goal-chat 状态枚举与迁移表函数；无成员级/职责级的任务分派或结果结构（模块内检索 `assignee|participant|agent|member_role|delegate|subagent` 仅命中文档注释「不建八个运行时 Agent」）；`pm-domain` 无 goal-chat 类型。
6. **"四级解析"措辞**：代码注释称 Project scope「走既有四级解析」，`resolve_model_for_role` 的 SQL 实际为三级取数 + 严格校验；未打开设计文档核对"四级"的定义（本任务范围外）。
7. **worker 非Goal-chat 循环的环境变量名**（`RunDispatchConfig`、`SemDispatchPayloadConfig`、`WriteBackMode`）未逐一打开核实。
8. **`apps/ai-pm-worker/tests/`**：未逐一打开；未发现 goal-chat 相关测试文件（按文件名检索）。
9. **`apps/pm-api/src/main.rs`**：未打开；"jwks 模式走 authed router、off 模式走裸 router"来自 `routes.rs:467-471` 的文档注释（INFERRED）。
10. **设计文档**：ai-pm 仓库 `docs/` 内未检索到 goal-chat 设计文档（`git grep -i "goal_\?chat"` 的命中全部是代码、测试与迁移）。代码注释引用的权威设计文档位于 dev-ai-om（如 `docs/设计/HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新-V0.1.md`、"实现准备设计 V0.2"、"S0 物理契约 V0.3"、`result/DEV-TASK-115/`），本证据包未读取它们（超出 ai-pm 目标仓库范围）。
11. **`Subject.status = 'inactive'`**：schema 允许但未找到任何写入路径；是否存在设计上的后续用途 UNKNOWN。
12. **`context_manifest.provider_id`**：列存在但代码从不写入，用途 UNKNOWN。
13. **provider 实际返回形态**（如 `content` 为 null/数组、是否返回 `usage`）：UNKNOWN，未做真实调用。
14. **§2.9 的两个风险点**（最早 40 条截断、heartbeat task 未 abort 的早退路径）是读码所得，未见对应测试或已知问题记录；是否有意为之 UNKNOWN。
