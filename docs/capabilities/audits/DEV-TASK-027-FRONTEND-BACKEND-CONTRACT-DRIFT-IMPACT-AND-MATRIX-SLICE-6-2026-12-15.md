# DEV-TASK-027 — 前后端契约漂移影响分析与统一矩阵（Slice 6）

- 日期：2026-12-15
- 状态：**PARTIAL — 对前五轮已确认差异做影响分层；不是完整 REST/SDK acceptance**
- 授权：沿用 DEV-TASK-027 当前授权。固定实施源码只读；仅在 `dev-ai-om` 写入审计文档与进度登记。

## 1. 固定基线

| 仓库 | 固定 commit |
|---|---|
| `Idevance/ai-pm` | `44bd2be64838032f409708d817d80c7959c0ded3` |
| `Idevance/ai-pm-frontend` | `26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c` |

本轮不移动基线，不用当前远端 HEAD 替代固定 pin。

## 2. 本轮目的与方法

本轮对 Slice 1–5 已记录的 drift 进行二次校准，回答：
1. 后端 wire 实际返回什么；
2. 前端类型/HTTP 层承诺什么；
3. 是否能证明生产调用点受影响；
4. 是否可将风险描述为确定运行故障。

只做源码静态阅读。未执行测试、build、typecheck、CI、HTTP、服务、数据库或 runtime。GitHub code search 对该仓库未返回可用命中，因此调用点结论严格限制为已直接读取的文件/目录面；不把搜索无结果当作“零调用方”证明。

## 3. 统一发现矩阵

| ID | 契约面 | 观察到的差异 | 影响分类 | 运行时影响证明 | 结论 |
|---|---|---|---|---|---|
| CF-01 | Design unlink | 前端 `http.delete<{removed:boolean}>`；后端 204 No Content | 明确 wire/类型漂移 | 未证明消费方读取 body；Axios 204 通常无响应体 | CONFIRMED DRIFT；调用影响 NOT VERIFIED |
| CF-02 | Import error | 后端领域错误 `{error, detail?}`；通用 HTTP 层 rawMessage 读取 message/msg | 错误呈现兼容风险 | 原始响应体保存在 HttpError.data；未证明具体 UI 丢码 | CONFIRMED envelope divergence；loss 不成立 |
| CF-03 | Requirement legacy exports | `pm.ts` 的 createRevision/approveRevision 仍调用旧路由；新 requirements.ts 使用新治理生命周期 | 旧客户端入口/路由漂移 | 未证明页面仍调用旧导出；code search 不可用 | CONFIRMED stale export；reachability NOT VERIFIED |
| CF-04 | Retrieval ValidationCheck.reason | 后端 nullable；前端只声明 optional string | JSON 类型漂移 | 字段存在且为 null 时，严格消费可能不兼容；未证明运行时崩溃 | CONFIRMED type drift |
| CF-05 | Retrieval Evidence/Traversal | 前端声明是后端对象的不完整投影 | 类型/信息投影不完整 | 未证明 UI 依赖遗漏字段 | CONFIRMED projection gap |
| CF-06 | Run DTO duplication | execution.ts / execution-plans.ts 重复声明，字段轻微不同 | 漂移放大风险 | 未证明任一具体调用错误 | CONFIRMED duplication; runtime impact NOT VERIFIED |
| CF-07 | PC approval comment | 前端注释将 approve 描述为即时发布；后端实际在报告关闭阶段发布 | 文档语义漂移 | 代码路径已有 Slice 4 证据；非 wire mismatch | CONFIRMED documentation drift |
| CF-08 | Task/Run errors | Task/Run 有专用错误形状，与通用 message envelope 不同 | 错误解释一致性风险 | Slice 2 已确认多个特殊 envelope；HTTP raw data 保留 | CONFIRMED envelope variants |
| CF-09 | Issue/Risk/Blocker | 后端有独立项目级 CRUD/transition routes；前端 API tree 没有同名 issue/risk/blocker CRUD module，review.ts 是验收 review read/decision API | 前端功能映射缺口候选 | 未证明页面不经其他聚合 API/adapter 调用 | PARTIAL; consumer coverage NOT VERIFIED |
| CF-10 | Repository delete | 前端和后端均返回/声明 `{id}` | 对照项 | 已逐项读取 | MATCH |

## 4. 关键影响分析

### 4.1 CF-01 Design unlink：确定类型承诺与 wire 响应不一致

前端固定文件 `src/api/designs.ts` 的 `unlinkDesignRequirement` 声明返回 `http.delete<{ removed: boolean }>`。后端固定文件 `apps/pm-api/src/pm_designs.rs` 的 `unlink_requirement` 返回 `StatusCode::NO_CONTENT`，无 JSON body。

这意味着前端泛型不是服务端实际 wire contract。若调用方把结果当作 `{removed:boolean}` 使用，运行时不会得到该结构；但本轮没有证明调用方实际读取结果，因此不把它升级为已复现 UI 故障。建议未来修复时统一选择 204/void 或后端明确返回 body，不能只改注释。

### 4.2 CF-02 Import：领域错误码不等于 message 丢失

后端 `pm_imports.rs` 的领域错误映射明确返回 `{error: "..."}`，个别错误还带 `detail`。前端 `packages/http/src/client.ts` 的 `readErrorBody` / `buildError` 只把 `code/message/msg/data` 作为标准字段；raw payload 被放入 `HttpError.data`（`body.data ?? error.response?.data`），所以 `error` 字段仍可从原始 data 访问。

但标准 message 选择不会读取 `body.error`；没有 message/msg 时会退回 Axios error.message。由此可以确认**错误 envelope 形状不统一及标准文案提取不覆盖 error 字段**，不能确认错误码被彻底丢弃，也不能确认用户必然只看到网络错误。实际展示影响需继续追踪 Import 页面的 catch/错误映射。

### 4.3 CF-03 Requirement 旧导出：接口残留，不等于页面仍调用

`src/api/pm.ts` 仍导出 `createRevision` 和 `approveRevision`，分别指向旧 revision POST 与 `/approve` 路由；当前 `src/api/requirements.ts` 已实现 draft/submit/confirm/reject 的新流程。

这证明仓库内存在过时 API surface。由于固定基线的 GitHub code search 未提供可用调用点结果，本轮不声称其无调用方，也不声称页面一定会触发旧路由。后续应在可检索本地 checkout 中做全仓引用追踪；在此之前保留为 **stale export / reachability NOT VERIFIED**。

### 4.4 CF-04/05/06 Retrieval 与 Run：类型面风险

Retrieval nullable 字段和不完整 Evidence/Traversal projection 是静态类型差异；若消费端把不完整声明当作完整协议，可能隐藏后端提供的字段，或在 nullable 值上产生假设。当前没有证明运行时异常。Run 重复 DTO 使修订时产生不一致的风险增加，但不能据此推断已有请求失败。

### 4.5 CF-09 Issue/Risk/Blocker：映射覆盖未闭合

后端 `issue_risk.rs` 有项目级 issues/risks/blockers 列表和创建路由，以及 resolve/cancel/mitigate/close/clear transitions。前端 API 树中存在 `review.ts`，但该文件定义的是任务验收 ReviewFinding、CriterionVerdict、ReviewApproval 与 decision，不等同 Issue/Risk/Blocker CRUD。当前 API 文件列表未见同名专用模块；这只是前端 API surface 盘点，不能证明视图层没有通过其它聚合 API 或适配器覆盖这些能力。

## 5. 严重度与处理优先级（审计建议，不是实施授权）

| 优先级 | 发现 | 建议处理 |
|---|---|---|
| P1（先确认消费路径） | CF-01 Design unlink | 追踪返回值消费点；确认后统一 void/204 或 JSON body |
| P1（先确认 UI 展示） | CF-02 Import error | 追踪 Import 页面 catch path；统一领域错误解析，保留原始 data |
| P2 | CF-03 Requirement stale exports | 本地全仓引用追踪；若无调用再移除/隔离旧导出 |
| P2 | CF-04 Retrieval nullable + CF-05 projection | 统一前端 DTO 与后端序列化语义 |
| P2 | CF-06 Run DTO duplication | 提取唯一 Run contract source，减少双份声明 |
| P2 | CF-09 Issue/Risk/Blocker coverage | 确认产品是否要求前端暴露后端能力；建立 API/页面映射 |
| P3 | CF-07 PC comment drift / CF-08 envelope variants | 修正文档，建立可枚举的错误 envelope 契约 |
| 已通过 | CF-10 Repository delete | 不需处理 |

以上仅是审计分流建议，不构成 Owner severity acceptance，不创建实施任务，也不授权修改代码。

## 6. 证据定位

### Frontend 固定 commit `26a0d913`
- `src/api/designs.ts` — blob `cb37212b86af656bc02482543646e701d9526c54`：unlink 声明 L503–510。
- `src/api/pm.ts` — blob `a73ca57210b5a0e1c3703a4bc1ae9a63135e6d27`：旧 create/approve exports L92–104。
- `src/api/imports.ts` — blob `f48fc58802ccd82d0cc9443d41ca0aee56157fb8`：Import 请求/响应类型调用 L1–82。
- `packages/http/src/client.ts` — blob `b6c39a95167cc7fc63e9d6f07aba5057660cb89c`：ErrorBody L17–22；readErrorBody/buildError L31–46；HttpError raw data 赋值 L46。
- `src/api/review.ts` — blob `f68748491477bd1b809382d494aa7a7dc84f5cfa`：验收 review API 定义 L1–103。
- `src/api/types.ts` — blob `433c7aa997401761407762008aad548fa9c31439`：Import 数据模型 L192–337。

### AI-PM 固定 commit `44bd2be6`
- `apps/pm-api/src/pm_designs.rs` — blob `b2200812ab57db6639b8ada1d3ae724640cebbaa`：unlink 204 L214–231。
- `apps/pm-api/src/pm_imports.rs` — blob `b65edf9898ea897659b03914e75cb7770214eaa3`：领域错误 envelope L52–122；handlers L136–304。
- `apps/pm-api/src/issue_risk.rs` — blob `82d6c45c98d45c173c635feda862521c71a0180e`：Issue/Risk/Blocker 路由 L46–86；请求结构 L104–140；human gate 见 L88–102 及创建 handler。

## 7. 与前五轮报告的关系

本报告是前五轮发现的影响分层与校准，不替代原始逐域报告：
- REST/MCP/SDK surface inventory — Slice 1；
- REST DTO/response reconciliation — Slice 2；
- Frontend–AI-PM REST DTO compatibility — Slice 3；
- Run/KB/PC/ProjC/Cognition/Retrieval — Slice 4；
- Requirement/Design/Acceptance/Task/Import/Repository — Slice 5。

Slice 1–5 中未完成的完整字段矩阵、前端调用点追踪和 SDK parity 均仍然开放。没有将 PARTIAL 改写为 PASS。

## 8. 结论与治理状态

已把确认的 wire drift、错误 envelope 差异、旧导出、DTO projection gap 与尚未证明的调用影响分开。当前没有足够证据宣称任何一项已造成生产 UI 故障；同样也不能宣称全部兼容。

DEV-TASK-027 保持 **In Progress / Authorized**。REST/SDK acceptance 仍 open。未修改 AI-PM 或前端实施仓库；未运行测试、构建、CI、服务、HTTP、数据库或 runtime。无修复授权。

## 9. Follow-up call-site / error-adapter verification (2026-12-15)

This section supersedes the preliminary impact wording in §3–5 for CF-01 and CF-02. It uses the same frozen frontend and backend pins.

### CF-01 Design unlink — call site confirmed; returned body unused

Frontend src/views/project/design/designs/TechnicalDesignDetailView.vue imports and calls unlinkDesignRequirement at L24 and L295–303. The caller awaits the Promise, then reloads the revision side; it does not read or destructure the returned value. Thus:
- the generic response type {removed:boolean} remains a false promise about the wire body;
- the identified production view does not depend on that body;
- no current runtime break is demonstrated by this call site.

Classification is narrowed to CONFIRMED TYPE DECLARATION DRIFT / NO BODY-CONSUMER IMPACT IN THE IDENTIFIED VIEW. Other repository-wide call sites are not claimed absent.

### CF-02 Import error — the domain adapter explicitly handles {error}

The prior matrix correctly identified the backend envelope difference but did not trace the feature-specific adapter far enough. Frontend src/lib/import-analysis.ts:
- importErrorCode reads error.data.error (L76–84);
- importErrorMessage reads the Error.message (L87–93);
- describeImportError maps known codes and sends unknown codes plus message to a generic translation (L100–134).

The shared HTTP client stores the raw response in HttpError.data; the repository settings view imports startImport, cancelImport, and describeImportError (L36–39), and calls the adapter in the start-import catch path (L541) and manual analysis catch path (L591). Therefore the known {error} contract is intentionally parsed and surfaced. The initial assertion that standard extraction alone implied a user-facing loss is too broad.

Classification is now BACKEND ENVELOPE DIVERGENCE WITH A VERIFIED FEATURE-SPECIFIC COMPATIBILITY ADAPTER. No Import error-code loss is demonstrated for the traced settings view. This is not a recommendation to normalize the backend envelope as part of this audit.

### CF-03 Requirement legacy exports — new lifecycle path verified; global deadness not established

The current requirement command adapter src/views/project/requirements/requirement-commands.ts imports createDraftRevision and submitRevision from @/api/requirements (L13–19), and its draft/submit functions call those methods (L40–67). The new API file explicitly states that the old approveRevision endpoint is retired and implements submit/confirm/reject (L5–7, L220–270).

The six targeted Requirement view files (requirements list, detail, history, review, baseline, impact) yielded no direct createRevision / approveRevision reference. This confirms the inspected requirement workflow uses the new API path, but does not prove the old exports have no references elsewhere in all 677 non-test TS/TSX/Vue source files. Keep status LEGACY EXPORT PRESENT / NO CALL IN THE INSPECTED REQUIREMENT WORKFLOW / GLOBAL REACHABILITY NOT VERIFIED.

### Evidence blobs and locations

Frontend pin 26a0d913e5fc1dcb88d2ed8acbed5329e2582d2c:
- src/views/project/design/designs/TechnicalDesignDetailView.vue — blob 809bfa4ba5349878f1316b92fdda37c6bccfdf47, import L24; call and ignored result L290–303.
- src/lib/import-analysis.ts — blob bc35bb37f3ef054e03cfad34af8ce0aeb69d9f1a, raw {error} extraction L76–84; message L87–93; mapped presentation L100–134.
- src/views/project/settings/SettingsProjectRepositoriesView.vue — blob 604f8db3fafde847118d230ff385b1b063c4f62e, API/helper imports L36–39; cancel L438–455; import error handling L525–600.
- src/views/project/requirements/requirement-commands.ts — blob 2ff0074006a99a3d8335ea79c2fd03290209166a, new API imports L13–19; draft/submit calls L40–67.
- src/api/requirements.ts — blob 9758010b9a21c8bfe6dae179f7ed905ef37b5a52, retired endpoint note L5–7; new lifecycle methods L220–270.

Updated disposition:
- CF-01 remains a type-level drift, but identified caller ignores the response body.
- CF-02 is adapter-compatible for the traced feature; no user-facing error-code loss found.
- CF-03 new workflow use is confirmed in the inspected requirement command path; global old-export reachability remains NOT VERIFIED.

No implementation code was changed. No tests/build/CI/services/HTTP/database/runtime were run.
