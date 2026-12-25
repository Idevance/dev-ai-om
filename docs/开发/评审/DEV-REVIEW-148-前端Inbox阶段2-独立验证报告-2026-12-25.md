# DEV-REVIEW-148 前端 Inbox 阶段 2 独立验证报告（DEV-TASK-142）

- **状态**：已完成（独立验证轮；结论 = PASS）
- **日期**：2026-12-25
- **验证者**：独立验证会话（fresh session，与实现会话无关）
- **验证对象**：`Idevance/ai-pm-frontend` main @ `b095726`（阶段 2 squash commit，15 文件 +2373/−139）
- **依据**：
  - 契约：dev-ai-om《Product-wide 人工介入聚合读契约设计候选 V0.3》§3/§3.4/§4/§5（工作区文档，blob 与实现会话登记的 `12ad69cf` 同源）
  - 授权：DEV-决策-023 D23-4；归并口径 D22-3；分页组件口径 D21-2
  - 后端实现事实：`Idevance/ai-pm` master @ `f94c6227`（`apps/pm-api/src/human_attention.rs` + `crates/pm-application/src/human_attention.rs`，亲读抽查）
  - 实现登记：dev-ai-om `8cb4cb6e`（DEV-TASK-142 任务文件阶段 2 交付条目，含偏离披露五项）
- **方法**：全部验证动作独立重做——亲跑六项门槛、逐文件亲读实现代码、grep 越界扫描、后端契约事实按代码抽查；不采信实现会话的任何未复核声明。

---

## 1. Verdict：PASS

实现与契约 V0.3 §3/§3.4/§4/§5 落点一致，六项门槛独立复跑全绿且数字与实现登记完全一致，越界检查干净，五项偏离均成立且登记充分，诚实性核验通过。未发现 MAJOR/MINOR 级问题；3 条 NOTE 级观察（§7），均不阻断。

## 2. 亲跑门槛（main @ `b095726` 工作区，2026-12-25）

| # | 门槛 | 结果 | 数字 |
|---|---|---|---|
| 1 | `pnpm install` | 绿（exit 0） | 4 workspace projects，Already up to date |
| 2 | eslint 变更文件 `--max-warnings 0` | 绿（exit 0） | 11 个变更 ts/vue 文件 |
| 3 | `vue-tsc --noEmit --skipLibCheck` | 绿（exit 0） | 零错误输出 |
| 4 | vitest 全量 | 绿（exit 0） | **259 文件 / 1764 用例全过**（Duration 81.04s） |
| 5 | `pnpm build` | 绿（exit 0） | built in 2.19s |
| 6 | `check:i18n` | 绿（exit 0） | 54 命名空间 / 6671 key 双语对齐；687 源文件无新增硬编码中文 |

与实现登记（`8cb4cb6e`）声称的数字逐项一致：vitest 259/1764 ✓、eslint 变更 11 文件 ✓、check:i18n 54/6671 ✓。新增测试用例数亲点核实：`humanAttention.test.ts` 8、`inbox-merge.test.ts` 8、`inbox-deadline.test.ts` 10、`CursorPagination.test.ts` 9、`ProductInboxView.test.ts` 13——与登记一致。

## 3. 契约落点核验（七项，独立重做）

1. **Product 级端点唯一封装** ✓——`src/api/humanAttention.ts` L200-207 唯一请求函数 `listProductHumanAttention`，路径 `/v1/pm/products/{id}/human-attention`；grep 全 `src/`，租户级 `/v1/pm/human-attention` 仅出现于 L13 注释（明示不接线，D21-1 排期未到 UI 授权）；调用点仅 `ProductInboxView.vue` L118。后端路由事实（`human_attention.rs` L41-44）与前端一致。
2. **未知枚举白名单防呆** ✓——`filterWhitelist`（L186-194）发请求前 drop 白名单外值；空列表不发送参数（L167-173，规避服务端空 CSV 400）；`limit` 客户端同步 clamp 1..200（L174-179）。测试覆盖未知值丢弃/全未知不发/空数组不发三例。后端 `validate_reason_classes`（`human_attention.rs` 应用层 L169-177）确认服务端 400 fail-closed 兜底存在。
3. **键集游标分页** ✓——服务端只给 `next_cursor`（后端 `human_attention.rs` 应用层 L539-555 确认无 prev）；前端 prev 由客户端游标栈回退（`ProductInboxView.vue` L88-93、L150-164）；`total` 非稳态提示文案（`CursorPagination.vue` L62-66，"total is computed per page … not a stable grand total"）+ `truncated` 显式标注（L103-109，测试断言有/无两态）；过滤/limit 变更重置游标回第一页。后端 `truncated = total > 本页行数`（API 层 L124）一致。
4. **deadline 派生（§5）** ✓——`inbox-deadline.ts`：无服务端 derived expired 字段，客户端按 `deadline_at < generated_at`（严格小于，L55）派生；时钟权威 = 服务端 `generated_at`，取页时计算偏移 `serverMs − clientMs` 补偿客户端时钟偏差（L62-68）；approval `deadline_at=null` → `hasDeadline=false`，与「未超时」区分呈现（L44-45 + 视图 `noDeadline` 文案"this is not 'not timed out'"）；waiting 过期行如实标注"deadline 已过"且不伪造服务端 `timed_out`（模块注释 L13-16 + 视图文案按 interaction/waiting 分型）。过期判定式未检查 `status` 字段，见 §7 NOTE-1。
5. **D22-3 归并** ✓——`inbox-merge.ts`：纯呈现层投影（输入 items 不修改，输出新 `InboxCard[]`）；仅本页归并（`interactionIds` 集合限定）；支撑 interaction 不在本页时 waiting 独立成卡（L59-63，不跨页拼合）；孤立标注（视图 `isOrphanBacked` L271-277 + `unbackedWaitingNote` 文案 + 测试钩子 `inbox-orphan-*`）；零数据层去重（`countBackedWaiting` 覆盖披露；归并展开区默认折叠、底层行 item_id/requested_from/created_at/reason_class 保留可见）。服务端行序保留、主行后置的支撑行延迟附着（L44-81）实现正确。
6. **needs_approval 治理级披露（§4）** ✓——视图 L546-556 警示条（`pi-card__gate`），文案明示"requires Project Lead / an authorized Approver … 403"；测试断言 gate 文案含 "Project Lead" 与 "403"。waiting/approval 卡无回复控件（§3.3 无响应契约不展示操作控件，测试断言两型均无）。
7. **回复跳既有 per-project UI（§4 零改造）** ✓——`openReplyContext` 仅 `router.push('/project/execution/intervention?project_id=')`（L198-203）；grep 全 `src/`：`POST /v1/pm/interactions/{id}/responses` 调用仅存在于既有 `src/api/execution-plans.ts` L352；Inbox 视图内无 textarea/`<form`/回复提交函数（grep 零命中）；无新回复端点、无新授权分支。

**后端实现事实抽查（按代码，不采信转述）**：路由双端点（L41-44）、`limit.clamp(1, MAX_LIMIT)` 默认 50（L71/L90）、`backed_by_interaction_id` jsonb 提取派生（应用层 L441）、信封 total/next_cursor/project_count/truncated、`validate_*` 未知值 BadRequest——全部与前端适配层的类型与防呆假设一致。

## 4. 四态纪律核验 ✓

- `zone-state.ts`：401/403/404 → `no-access`（存在性掩蔽口径，注释明示"前端不区分无权限与不存在"）；其余 → `failed`；empty 与 ready 严格分相。
- `ProductInboxView.vue`：产品上下文相位与队列相位独立（上下文 no-access → `TeamRestrictedState`；队列 404 → 队列 no-access 文案）；empty 分型三文案互斥（纯空 / 过滤无匹配 / 零可见项目，由真实信封 `project_count` 与过滤器状态驱动，不把失败解释为零）。
- 测试互斥断言：队列 404 → `["no-access"]`、500 → `["failed"]`（可重试）、挂载即 `["loading"]`、上下文 404 → 受限态——四态互斥均有断言。

## 5. 越界检查 ✓

- `git show b095726 --name-status` 全量过目：15 文件（9 增 6 改）与登记一致；**零后端文件**（前端仓）；Goal-chat / Execution / Resources 区组件零变更；无密钥/凭据（完整 diff 扫描 `api_key|secret|password|credential|private key|token` 零命中）、无无关文件。
- 偏离①落点核实：`ProductOverviewView.vue` 本身未动（diff 空）；仅 `locales/{en,zh-CN}/pm/productWorkspace.yaml` 中 `overview.inboxGapNote` 与 `overview.zones.inbox` 两处文案更新；Overview 测试对这两处文案无断言（grep 零命中）——与偏离①声明逐字吻合。旧文案宣称"聚合数据面待后端契约"在阶段 2 接线后已失实，更新是诚实性要求而非越权。
- 阶段 1 过渡文案 key 删除（`inbox.gapTitle/gapDetail/projectsTitle/projectsNote/projectsEmpty*/perProjectBadge/openQueue`）：全 `src/` 零残留引用（grep 验证）。

## 6. 偏离评估（五项逐条）

| # | 偏离 | 评估 |
|---|---|---|
| ① | Overview 区两处 Inbox 文案随阶段 2 更新 | **成立且必要**：阶段 1 文案宣称聚合面未接线，阶段 2 已接线，保留即与事实相悖（违反诚实性纪律）。组件逻辑与测试零改动已独立验证。 |
| ② | 上下文切换监听 `watch(links)` → `watch(productId)` | **成立**：`use-product-context.ts` L72 在 reload 内整体替换 `links.value` 引用，`watch(links)` 会在挂载后首次 reload 即误触发二次拉取；`productId` 才是路由变化的真源。改法正确。 |
| ③ | 新增 `CursorPagination` 而非改造既有 `Pagination.vue` | **成立且登记充分**：既有组件为数字页码形态，键集游标无页码跳转语义，「缺项」判断成立；D21-2 字面缺项时建议 shadcn/兼容开源组件，但 shadcn-vue pagination 同为页码形态、引入亦不适配——自建（同目录 + 复用视觉基座 + 零新依赖）是合理落位。既有 `Pagination.vue` 未动（diff 空已验证）。属对 D21-2 字面选择的偏离，已如实登记，非语义偏离。 |
| ④ | 独立 prettier 与 eslint 内嵌 prettier 版本性分歧 | **属实**：抽样验证——本提交新文件与父提交既存文件（`ProductOverviewView.vue` 等）均被独立 `prettier --check`（3.6.2）warn，而 eslint（内嵌 prettier）`--max-warnings 0` 绿；属仓内既存状态非本次引入，以仓库门禁 eslint 为准与阶段 1 口径一致。披露诚实。 |
| ⑤ | 键集分页行流转固有语义（prev 回退可能空页/重复） | **非偏离、属契约预期**：§3.4 明文"翻页间不保证快照稳定……不得假设跨页全序"；UI 以 total 非稳态提示 + generated_at 时点披露。登记为披露项恰当。 |

## 7. Findings（全部 NOTE 级，不阻断）

- **NOTE-1**（演进注意点）：`inbox-deadline.ts` `deriveDeadlineView` 不检查 `item.status`（契约 §5 判定式含 `status='pending'`）。当前四源表数据形态下语义正确：interaction_required 入队恒 pending、waiting 恒 active（其过期 deadline 标注正是 §5「超时后果」行要求的唯一痕迹）、approval 恒 null 不进入过期逻辑；且 sweep 后 interaction 离队，「已 sweep 仍在队列」形态当前不可达。若未来队列引入新的 status 形态，需补充 status 判定。
- **NOTE-2**（防御性降级，已披露）：`computeClockOffsetMs` 在 `generated_at` 不可解析时退化为 0 偏移（客户端时钟基准），此时钟偏差保护失效——代码注释已如实声明（"退化为客户端时钟，不挂死"）。服务端 `generated_at` 为 timestamptz，触发概率极低。
- **NOTE-3**（边缘 UX，不违反契约）：翻页/过滤请求失败时 `page.value=null` 且相位转 failed——旧页数据清空，重试自当前 cursor 续；若需回看上一页需先 prev。键集分页固有约束下的取舍，行为一致且可重试。

## 8. 诚实性核验 ✓

- 生产代码零 mock 数据路径、零伪造聚合能力：卡片/覆盖披露/total/分页全部由真实信封驱动；覆盖范围显式 `{linked} ∩ {scanned}` + `generated_at` 时点。
- 测试 mock 仅在 API 传输层边界（`vi.mock('@/api/base')`、`vi.mock('@/api/humanAttention')` 局部替换单一函数）——合法单元测试边界，非伪造业务能力；视图测试用真实 `HttpError` 状态对象驱动 404/500 分类。
- 空态/无权限态真实可达：empty 分型由信封字段驱动；no-access 由真实 HTTP 状态分类驱动；均非硬编码演示态。
- 提交信息与实现登记中的契约引用、门槛数字、偏离描述经逐项独立复核，未发现虚增或不实声明。

## 9. 局限声明

- 本轮为静态代码核验 + 本地门槛亲跑；未启动 dev server 做浏览器端到端手工验证（测试层 happy-dom 覆盖四态与交互断言）。
- 后端事实按 `f94c6227` 代码抽查关键面（路由/limit/校验/信封/backed_by/truncated），未复跑后端测试套件（DEV-REVIEW-147 已覆盖后端独立验证）。
- 契约文档本轮以治理仓工作区版本阅读（HEAD `8cb4cb6e`，文档内容与实现登记所引 blob `12ad69cf` 同源；工作区对该文档无实质 diff）。
- CI 处于暂停状态（`.github/workflows-paused/`），本地门槛为当前权威证据——与实现登记口径一致。
