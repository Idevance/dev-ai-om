# HCI-01 Goal-chat Domain Object 可视化技术设计与 View Model 契约 V0.1

- 日期：2026-12-22
- 状态：**PROPOSED — 技术设计候选（依据 Owner 2026-12-22 下达的《Domain Object Visualization 技术预研与实现规范》）**
- 关联任务：[DEV-TASK-118](../开发/任务/DEV-TASK-118-HCI-01-Goal-chat-Domain-Object可视化技术预研与实现.md)
- 上位基线：[HCI-01 Goal-chat 1.0 Alpha UI 交互规范 V1.0](HCI-01-Goal-chat-1.0-Alpha-UI-交互规范-V1.0.md)（§7.2 Domain Context、§13 后端依赖边界）；[HCI-01 Goal-chat 独立领域模型 V0.1](HCI-01-Goal-chat-独立领域模型-V0.1.md)；[开发交付要求与验收标准 V1.0](HCI-01-Goal-chat-1.0-Alpha-开发交付要求与验收标准-V1.0.md) §6
- 实现仓库：`Idevance/ai-pm-frontend`
- 文档性质：技术设计与前端契约；不定义数据库 schema、不改正式领域对象权威结构、不授权后端实现
- 权威边界（Owner 明确，2026-12-22）：**ProjC 是领域对象的唯一权威来源/管理归属**；KB、PC 不与 ProjC 并列构成领域对象权威，不设计多权威源冲突检测或冲突解决流程。

## 1. 目标与范围

为目标是：Domain Object 是权威领域对象；Renderer 只是可视化层。SVG / Three.js 不得成为领域对象的数据来源或业务状态管理者。

- **MVP 范围（本设计 + D2 实现）**：四层架构、View Model 契约（类型 + 纯函数）、SVG Renderer（零新增依赖）、统一视觉规范映射、状态展示示例、Subject 切换测试、激活隔离测试、降级显示测试、Three.js 适配方案（仅设计）。
- **非目标**：Three.js 代码实现与依赖引入；Workspace（S6 工作台）正式集成；后端激活 API / 持久化实现；修改正式 Domain Object 权威数据结构；引入新的领域生命周期；Goal/Output/Subject 等 GoalChat 内部对象的可视化（属「扩大实现范围」，待产品验收）。

## 2. 四层架构总览

```text
┌─────────────────────────────────────────────────────────────────┐
│ ④ Interaction（意图）                                            │
│    Hover / Select / Activate / Deactivate / Inspect              │
│    渲染器只发意图事件；激活必须经应用服务与授权流程                │
├─────────────────────────────────────────────────────────────────┤
│ ③ Renderer（可视化层，可插拔）                                    │
│    SVG Renderer（MVP）   Three.js Renderer（仅适配方案）          │
│    输入同一 RenderModel；无自身业务状态                           │
├─────────────────────────────────────────────────────────────────┤
│ ② View Model（本契约核心）                                       │
│    纯 TypeScript 类型 + 纯函数；四态分离；availability；降级     │
├─────────────────────────────────────────────────────────────────┤
│ ① Domain Object Data（权威数据）                                 │
│    对象身份/类型/权威业务状态/正式关联；来源=后端权威 API          │
└─────────────────────────────────────────────────────────────────┘

数据流（单向）：① 权威数据 → ② 推导 View Model → ③ 渲染
意图流（单向）：④ 用户意图 → 应用服务（授权/持久化）→ ① 权威数据更新 → 重新推导 → 重渲染
禁止：③ → ①② 的反向写入；禁止渲染器直连数据；禁止视觉状态反向修改领域状态。
```

各层职责与禁止事项：

| 层 | 职责 | 明确禁止 |
|---|---|---|
| ① Domain Object Data | 权威对象身份、类型、lifecycleStatus、正式关联、激活记录（经应用服务） | 前端不得从 cognition_digest 推断正式对象（UI 规范 §13） |
| ② View Model | 数据→可视化模型的纯推导；承载当前 Subject 激活态、选择与显示状态 | 不做 I/O；不持有渲染坐标；不解释 lifecycleStatus 语义 |
| ③ Renderer | 将 RenderModel 绘制为 SVG（未来 Three.js）；转发交互意图 | 不变更业务状态；不访问数据库/API；不以元素 ID 当领域身份 |
| ④ Interaction | Hover/Select/Activate/Deactivate/Inspect 意图定义与流转 | Activate/Deactivate 不落渲染器内；必须经应用服务授权 |

## 3. 层①：Domain Object Data

### 3.1 对象身份

对象身份使用稳定三元组，与任何渲染元素无关：

```ts
export type AuthorityDomain = "PROJC";
export interface DomainObjectRef {
  authority: AuthorityDomain;   // 固定为 PROJC：领域对象由 ProjC 统一提供权威身份与管理
  objectType: string;           // 权威领域内的对象类型
  objectId: string;             // 权威领域内稳定 ID
}
```

- 规范字符串形如 `projc/requirement/<uuid>`（`refToString` / `refFromString` 由契约模块提供并负责规整）。
- 本 View Model 的 `AuthorityDomain = "PROJC"` 是 Explorer 技术 DomainObject 的封闭身份域；canonical authority 前缀固定为小写 `projc/`。DEV-TASK-119 的通用 Domain Context resolver 可包含 `delivery/...`，但该命名空间不属于本 Explorer 的 DomainObject membership，不得映射、转换或与 `projc/...` 去重。该限制不宣称 ProjC 当前已可解析，也不证明 objectId 跨 Project 全局唯一；后者由 ProjC 提供方契约证明。
- **SVG Element ID / Three.js Mesh ID 不得作为领域身份**：渲染器内部元素 ID 一律派生自节点序号（如 `dov-node-7`），并以 `Map<canonicalRef, elementId>` 维护反向映射；同一对象在不同 Renderer 中元素 ID 可以不同，领域身份不变。
- 同一对象可被多个 Subject 引用；身份三元组本身不携带 Subject 信息。

### 3.2 权威数据内容

```ts
export interface DomainObjectData {
  ref: DomainObjectRef;
  title: string;
  summary?: string | null;
  /** 对象自身业务生命周期——只读透传权威领域的 code/label，前端不解释、不推导 */
  lifecycleStatus?: { code: string; label?: string | null } | null;
  /** 正式关联（权威领域维护），仅含目标 ref 与关系种类 */
  relations?: Array<{ target: DomainObjectRef; kind: string; label?: string | null }>;
  /** 权威版本/修订信息（可空；仅透传展示，不参与前端状态机） */
  authorityVersion?: string | null;
  /** 权威侧显式声明单对象可用性（如引用对象已不可达）；缺省视为 available，前端不自行推断 */
  availability?: "available" | "unavailable";
}
```

### 3.3 激活记录（权威）

激活记录绑定 `(subjectId, DomainObjectRef)`，是 Goal-chat 侧的独立事实（**不修改正式领域对象**）：

```ts
export type ActivationState = "active" | "inactive";   // 权威持久化状态
export interface ActivationRecord {
  ref: DomainObjectRef;
  state: ActivationState;
  updatedAt?: string;            // 透传展示
}
export interface SubjectActivationSnapshot {
  subjectId: string;
  records: ActivationRecord[];
  /** 激活数据通道完整性：complete=已完整加载；partial=部分缺失；unavailable=不可用 */
  integrity: "complete" | "partial" | "unavailable";
}
```

设计提议（待 Owner 复核）：deactivate 落显式 `inactive` 记录而非删除行，保留激活历史与刷新恢复的明确性；「无记录」仅在数据通道 `complete` 时才可推导为 inactive（见 §5 判定表）。

### 3.4 数据来源与现状缺口（重要披露）

- 正式领域对象统一由 **ProjC 提供权威身份、对象数据与正式关系**，由后端提供引用、详情与刷新比较；KB、PC 不作为并列的领域对象权威来源，也不参与权威冲突裁决。具体数据契约仍以已批准的后端契约为准；激活记录的持久化与 API 缺口见 [DEV-TASK-118 §3](../开发/任务/DEV-TASK-118-HCI-01-Goal-chat-Domain-Object可视化技术预研与实现.md) 与 §10。
- S6 候选分支中的 `WorkspaceView.cognition.objects[]` 是 LLM 维护的**工作认知展示形状**（UI 规范 §7.2A），不是本架构层①的数据来源；**禁止通过 cognition_digest 推断正式领域对象或其激活状态**。
- MVP 处理：应用服务接口（§9.2）+ 夹具数据驱动 demo；权威数据缺失时按 §5 判定表降级为 Unknown / Unavailable，不伪造 Inactive（验收测试 7）。

## 4. 层②：View Model 契约

### 4.1 类型定义

View Model 是纯 TypeScript 类型 + 纯函数，零框架依赖、零 I/O；SVG 与 Three.js 渲染器消费同一模型。

```ts
/**
 * 对象可用性——对象数据本身的权威可用性，仅二值，不含 "unknown"：
 * - available：对象数据本身的权威可用性默认态；对象数据通道完整可用时
 *   即为此态，无权威侧显式 unavailable 声明（缺省）亦视为 available；
 * - unavailable：仅当权威对象数据明确声明该对象不可用时才成立
 *   （DomainObjectData.availability === "unavailable"）。
 * 激活通道为 partial / unavailable 或缺失时：availability 仍为 available，
 * 节点 activation 呈现 unknown——不得从激活通道的不完整推导对象不可用，
 * 也不得将 unknown 重新加入本类型（勘误⑥/R3，见 §5.3 判定表）。
 */
export type AvailabilityState = "available" | "unavailable";

/**
 * 激活呈现态 = 权威态 + pending 过渡态 + unknown（激活通道缺失/不可判定时）。
 * 与 AvailabilityState 分属两个独立状态维度，不得互相推导：
 * - active/inactive：由 complete 激活通道的权威记录推导；
 * - pending：客户端过渡呈现态——意图已提交、未收到权威结果（§5.2，不持久化）；
 * - unknown：无法从当前权威激活信息得出确定状态（通道非 complete、快照
 *   缺失或与当前 Subject 不匹配），不伪造 inactive；对象权威不可用时
 *   同样呈现 unknown（§5.3 判定表第 4 行）。
 */
export type ActivationPresentationState = ActivationState | "pending" | "unknown";

export interface DomainObjectNodeVM {
  ref: DomainObjectRef;
  display: {
    title: string;
    typeLabel: string;
    authorityLabel: string;      // 固定表达 ProjC 权威归属（如「ProjC」），不显示多权威源分类
    lifecycleLabel: string | null;
  };
  availability: AvailabilityState;
  /** 节点激活呈现态；激活通道不可判定或对象权威不可用时呈现 unknown（不伪造 inactive，见 §5.2/§5.3） */
  activation: ActivationPresentationState;
  relationTargets: Array<{ target: DomainObjectRef; kind: string; label?: string | null }>;
}

export interface DomainObjectGraphVM {
  subjectId: string;
  nodes: DomainObjectNodeVM[];
  edges: Array<{ source: DomainObjectRef; target: DomainObjectRef; kind: string; label?: string | null }>;
  /** 任一数据通道（对象/激活）非 complete、或激活快照与 Subject 不匹配时为 true；渲染层据此呈现降级提示（节点级 availability=unavailable 属对象事实，不触发图级降级） */
  degraded: boolean;
  /** 降级说明（i18n key 列表，由组件层解析文案） */
  notices: string[];
}

/** 选择 / 悬停 / pending 都是交互瞬态，独立于权威数据 */
export interface InteractionOverlay {
  selected?: DomainObjectRef;
  hovered?: DomainObjectRef;
  /** 在途激活请求的对象集合（activate/deactivate 已提交、未收到权威结果） */
  pending?: DomainObjectRef[];
}

/** 渲染器唯一输入 */
export interface RenderModel {
  vm: DomainObjectGraphVM;
  overlay: InteractionOverlay;
}
```

### 4.2 推导规则（纯函数）

```ts
/** 层①数据 → 当前 Subject 的 View Model；返回新对象，不改入参 */
export function buildGraphVM(input: {
  subjectId: string;
  objects: DomainObjectData[] | null;              // null/失败 = 对象通道不可用
  objectsIntegrity: "complete" | "partial" | "unavailable";
  activations: SubjectActivationSnapshot | null;
}): DomainObjectGraphVM;
```

推导不变量：

1. **单一数据来源**：nodes 只来自 `objects`（ProjC 提供的权威对象集合）；activations 只影响 activation 字段。
2. **Subject 绑定**：`activations.subjectId !== subjectId` 的快照不得参与推导（防御性丢弃并记 notice）。
3. **无副作用**：任何 Subject 的推导/更新不得读写其他 Subject 的快照（验收测试 2/3 的结构性保证：跨 Subject 同步逻辑在模块内不存在）。
4. **edges 去重与存在性过滤**：关系目标不在 objects 集合内时保留节点侧提示、不渲染悬空边（目标以 notice 列出），不伪造节点。
5. **degraded**：`objectsIntegrity !== "complete"` 或 `activations.integrity !== "complete"` 时置 true 并附对应 notice；激活快照与 Subject 不匹配时同样置 true（不变量 2 的防御性丢弃伴随降级提示）。节点级 `availability === "unavailable"` 是对象事实呈现，不触发图级 degraded。

```ts
/** VM + 交互瞬态 → 渲染输入；纯组合，无推导逻辑 */
export function composeRenderModel(vm: DomainObjectGraphVM, overlay: InteractionOverlay): RenderModel;

/** 布局纯函数：节点/边 → 坐标；可整体替换（MVP 用确定性网格布局） */
export function computeLayout(nodes: DomainObjectNodeVM[], edges: RenderModel["vm"]["edges"], viewport: { width: number; height: number }): PositionedGraph;
```

### 4.3 身份与选择

- 选择、Hover 以 `DomainObjectRef` 表达；渲染层以 canonical ref 字符串映射元素（`data-object-ref` 属性），选中/悬停查找一律走 ref，不依赖元素 ID 稳定性。
- **Active 与 Selected 独立**：一个节点可同时处于 active + selected，两态在视觉通道上分离（§8.2），在数据上分属 activations（权威）与 overlay（瞬态）。

## 5. 状态语义

### 5.1 四态分离（Owner 规范 §二）

| 状态 | 含义 | 权威来源 | 前端可写？ |
|---|---|---|---|
| lifecycleStatus | 对象自身业务生命周期 | 外部权威领域，只读透传 | 否（永不） |
| activationState | 对象在当前 Subject 下的激活状态 | 激活记录（应用服务持久化） | 仅经应用服务意图 |
| selectionState | 用户当前选择 | 客户端交互瞬态（overlay） | 是（纯 UI） |
| visibilityState | 视图显示状态（availability + 展示过滤） | 数据通道事实 + 视图策略 | 是（纯 UI） |

禁止将 Active 与 Selected 混为一谈：两者数据源不同（激活记录 vs overlay）、视觉通道不同（填充/徽标 vs 选择轮廓）、生命周期不同（持久化 vs 瞬时）。

### 5.2 activationState 的 pending

- `pending` 是**客户端过渡态**：Activate/Deactivate 意图已提交应用服务、尚未收到权威结果。
- pending 不持久化：刷新后不存在 pending；权威结果返回后落到 active/inactive；失败/超时后重新查询权威记录，按结果落到 active/inactive 或（通道不可用时）unknown——**绝不将 pending 当成功，也不伪造结果**（对齐 UI 规范 §13「不得伪造成功结果」与 HCI-22「失败反馈不混淆」精神）。
- 同一对象存在在途请求时，重复意图排队/去重，不并发写。

### 5.3 Unknown ≠ Inactive 判定表（验收测试 7）

| 对象集合 | 激活通道 | availability（对象通道） | activation（激活呈现） |
|---|---|---|---|
| complete（有数据） | complete 且有 active 记录 | available | active |
| complete（有数据） | complete 且无记录/记录 inactive | available | inactive（合法推导） |
| complete（有数据） | partial / unavailable / null | **available** | **unknown（不伪造 inactive）** |
| complete（有数据） | complete | unavailable（权威显式声明） | unknown |
| partial / unavailable / null | 任意 | 整图降级：空图 + 明确说明（不伪造节点） | — |

勘误⑥（PR #13 独立评审 R3）：availability 只由对象数据通道与权威显式可用性声明决定；激活通道缺陷**不改变 availability**，仅使 activation 呈现 unknown——两个通道独立推导，unknown 永不解释为 inactive。

## 6. Subject 隔离与切换（Owner 规范 §三）

- 激活记录必须绑定 SubjectId 与 DomainObjectId；同一 DomainObject 可被多个 Subject 引用，各 Subject 激活状态独立。
- 切换 Subject 流程（全部经应用服务，不跨 Subject 就地改写）：
  1. 以目标 subjectId 获取其领域对象集合与激活快照（各自独立数据通道，可分别失败）。
  2. `buildGraphVM` 重建目标 Subject 的 View Model（新对象，复用旧 VM 不变异）。
  3. Renderer 以新 RenderModel 重渲染；选择/悬停 overlay 清空（跨 Subject 不保留选择）。
  4. 不修改其他 Subject 的激活记录；在途激活请求绑定发起时的 subjectId，切换后其结果只写回原 Subject 快照。
- 禁止自动跨 ChildSubject 同步激活状态：模块中不存在任何「父激活→子传播」路径（验收测试 2/3）。

## 7. 层③：Renderer 契约

```ts
export interface DomainObjectVizIntents {
  onActivate(ref: DomainObjectRef): void;
  onDeactivate(ref: DomainObjectRef): void;
  onSelect(ref: DomainObjectRef | null): void;
  onInspect(ref: DomainObjectRef): void;
  onHoverChange?(ref: DomainObjectRef | null): void;
}

export interface DomainObjectVizRenderer {
  readonly rendererId: "svg" | "three";   // 扩展点：新 Renderer 不改契约
  mount(container: HTMLElement, intents: DomainObjectVizIntents): void;
  render(model: RenderModel): void;       // 全量替换渲染（MVP 不做增量 diff）
  destroy(): void;
}
```

- 渲染器**无自身业务状态**：持有 DOM/canvas 句柄与布局缓存，不缓存权威数据副本；每次 `render(model)` 以传入模型为准。
- 渲染器**不发请求、不读 store**；交互一律经 intents 上抛。
- 错误行为：渲染异常不得吞掉；降级模型（degraded）必须可见呈现（§8.2 徽标 + notices 区）。

### 7.1 SVG Renderer MVP 设计

- **零新增运行时依赖**：不引入 d3/@svgdotjs/three；布局用确定性纯函数（MVP：按 objectType 分组的网格布局，`computeLayout` 可整体替换），边为 `<path>`/`<line>`。
- **Vue 集成**：`DomainObjectVizCanvas.vue` 包装 renderer 实例；props：`vm`、`selected`、`pendingRefs`；emits：`activate/deactivate/select/inspect`。pending 逻辑属调用方应用服务层，组件只呈现。
- **测试与可达性钩子**：节点携带 `data-object-ref`（canonical ref 字符串）、`aria-pressed`（active）、`role="button"`、`tabindex`；文本不截断关键状态词（激活/等待/未知/不可用）。这些钩子同时是验收测试的选择器基础（不依赖像素断言）。
- 与既有 `src/lib/viz/` 层的关系：ADR-VIZ-003（spec 零渲染器专属字段）的分层精神与本契约一致；但本 VM 是**领域语义契约**（激活/可用性等业务态），不是通用图 spec，不并入 `VizSpec` 通道，也不复用 G6（其状态机语义与「渲染器无业务状态」约束相抵触）。两套并存，未来是否收敛由独立决策另行评估。

## 8. 统一视觉规范映射（Owner 规范 §五）

### 8.1 语义等价要求

SVG 与 Three.js 对同一 RenderModel 必须表达相同状态语义；语义由「视觉通道组合」定义，不由具体颜色值定义。

### 8.2 状态 → 视觉通道映射（MVP，颜色取 prism tokens，禁裸 hex）

| 状态 | 填充 | 描边 | 形状/徽标（非颜色冗余通道） | 文字 |
|---|---|---|---|---|
| inactive | 中性灰 token | 常规 | 类型图形 | 标题 + authorityLabel |
| active | 高亮 token | 高亮描边 | 实心激活徽标（图标） | 「已激活」徽标文字 + `aria-pressed="true"` |
| pending | 原状态填充 | **虚线**描边 | 旋转等待徽标 | 「等待」徽标文字 |
| selected | 不变 | 不变 | **外扩选择轮廓（双环）**，独立于激活色 | `aria-selected` |
| hover | 不变 | 增强描边（宽度） | 光标指针 | — |
| unknown | 斜纹中性填充 | 中性 | 问号徽标 | 「未知」 |
| unavailable | 中性灰半透明 | 中性 | 断链徽标 | 「不可用」 |

- lifecycleStatus：节点角标文字透传 ProjC 权威 label（无 label 时显示 code；两者皆无则不显示角标）。
- 颜色永远不是唯一提示：每个状态至少具备 徽标文字 / 轮廓形状 / aria 属性 之一以上的冗余通道。

## 9. 层④：Interaction 与应用服务缝隙

### 9.1 意图流转

```text
用户操作 → Renderer 意图事件 → 组件层 → 应用服务
  Hover/Select：纯 UI（overlay 更新 → composeRenderModel → render）
  Inspect：打开对象详情视图（未来 Workspace 集成须满足 TB-015 独立寻址；MVP demo 用侧栏轻量预览，无记录级操作，符合 TB-015 抽屉/弹层豁免）
  Activate/Deactivate：应用服务提交 → pending → 权威结果 → 更新快照 → 重建 VM → 重渲染
```

### 9.2 应用服务接口（MVP 契约缝隙）

```ts
export interface DomainObjectAppService {
  listObjects(subjectId: string): Promise<{ data: DomainObjectData[] | null; integrity: "complete" | "partial" | "unavailable" }>;
  getActivationSnapshot(subjectId: string): Promise<SubjectActivationSnapshot | null>;
  /** 权威变更唯一入口；后端契约就绪前实现返回「契约未提供」的明确失败，不伪造成功 */
  activate(subjectId: string, ref: DomainObjectRef): Promise<ActivationRecord | { unavailable: string }>;
  deactivate(subjectId: string, ref: DomainObjectRef): Promise<ActivationRecord | { unavailable: string }>;
}
```

- **授权在服务端**：真实实现的 activate/deactivate 必须经 ai-pm 应用服务与授权流程（Owner 规范 §六）；前端不本地判定权限，仅呈现服务端结果。
- MVP 提供 `FixtureDomainObjectAppService`（夹具数据 + 可切换降级场景），用于 demo 与测试；真实实现属后端契约任务（§10）。

## 10. 激活记录后端契约缺口登记（未来任务输入，本设计不冻结线协议）

> **2026-12-22 更新**：本节登记的缺口已由 [DEV-TASK-119](../开发/任务/DEV-TASK-119-HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新.md) 承接设计——[Domain Context 数据契约与工作认知刷新 V0.1](HCI-01-Goal-chat-Domain-Context-数据契约与工作认知刷新-V0.1.md) 将正式对象引用/详情/刷新比较契约与激活持久化（`goal_chat.subject_domain_object_activation`；deactivate 落显式 inactive＝O-2 提议、普通交互操作＋OwnerScope 授权＝O-3 提议，均被引用为**待 Owner 确认的提议**）一并设计；后端实现任务（ai-pm 分支 `feat/goal-chat-domain-context`）已 Active。以下原文保留为缺口登记历史。

以下为**缺口登记与建议形态**，不是协议规范；实施前须按 TB-006 协议纪律在 `protocol/` 或对应 API 契约中定案，并经 Owner 批准：

1. 持久化：Goal-chat 侧新增激活记录存储（设计建议：`goal_chat.subject_domain_object_activation`，绑定 `(tenant_id, goal_chat_id, subject_id, ref)`，state ∈ {active, inactive}；不修改正式领域对象权威结构）。物理设计属实现准备设计 V0.2 的后续增量。
2. REST 面建议（TBD）：`GET /v1/pm/goal-chats/{gc}/subjects/{sid}/domain-objects`（对象引用 + 权威来源）、`GET .../activations`（激活快照含 integrity）、`POST .../domain-objects/activate|deactivate`（幂等，绑定 ref）。字段、错误语义、幂等键、授权谓词均 TBD。
3. 正式领域对象引用/详情/刷新比较契约（UI 规范 §13 已声明缺失）与激活契约应一并设计，避免两套口径。
4. 授权：沿用 Goal-chat OwnerScope 授权规则（实现准备设计 V0.2 §7.1）；激活属于普通交互操作还是需确认门，由 Owner 在后端契约任务中裁决（本设计按普通交互操作处理，pending 只表示请求在途）。

## 11. Three.js 适配方案（仅设计，不实现）

- **触发条件**（Owner 规范 §四）：仅在需要三维空间、地理位置、三维模型或复杂空间交互时实现；不为简单状态高亮引入 Three.js。MVP 不引入依赖。
- **适配要点**：
  1. 消费同一 `RenderModel`；节点=Mesh，状态语义映射复用 §8.2 的通道组合（高亮材质 ↔ active、虚线/轮廓几何 ↔ pending/selected、徽标 Sprite 文字 ↔ 非颜色冗余通道）。
  2. 身份映射：`mesh.userData.objectRef = canonicalRef`；拾取（raycaster）经映射回 ref 后上抛同一 `DomainObjectVizIntents`；Mesh ID/UUID 不作为领域身份。
  3. 坐标：`computeLayout` 输出供给 3D 布局转换层；对象数据与渲染坐标分离原则不变。
  4. `rendererId: "three"` 独立注册；不修改 SVG 渲染器与契约。
- **验收测试 8 的适用时机**：「SVG 与 Three.js 使用相同 View Model 时表达相同状态」是适配器实现任务的验收项；本任务交付契约与等价性要求本身，并在验收映射中显式登记延后（DEV-TASK-118 §7）。

## 12. 验收测试映射（Owner 规范 §七 8 条）

| # | Owner 验收测试 | MVP 测试落点（vitest + happy-dom） |
|---|---|---|
| 1 | 同一对象在不同 Subject 具不同激活状态 | `viewmodel.test.ts`：两份 Subject 快照 → 同一 ref 不同 activation |
| 2 | Parent 激活不自动激活 Child | `viewmodel.test.ts`：对 Subject A 快照应用激活更新，断言 B 快照字节级不变；模块内无跨 Subject 传播函数（结构断言） |
| 3 | Child A 激活不改变 Child B | 同上（A/B 互为兄弟） |
| 4 | 切换 Subject 后 Renderer 显示正确状态 | 组件/流程测试：`switchSubject` → 以目标快照重建 VM → `data-object-ref` 节点状态断言 |
| 5 | Active 与 Selected 可同时区分 | 组件测试：active+selected 节点同时具备激活徽标通道与选择轮廓通道；单态节点互不携带对方通道 |
| 6 | 刷新后恢复权威激活记录 | MVP 边界：验证「状态仅来自 service 权威快照、无本地持久化旁路」（重新挂载同实例 service → 状态恢复）；浏览器刷新级的完整恢复随后端激活契约任务落地（激活记录的真实持久化属 §10 缺口） |
| 7 | 缺失权威数据显示 Unknown/Unavailable，不伪造 Inactive | `viewmodel.test.ts` §5.3 判定表逐行断言 + degraded/notices 断言 |
| 8 | SVG 与 Three.js 同 VM 同语义 | 本任务交付契约与等价性要求；实际验证随 Three.js 适配器任务（显式延后登记） |

附加：pending 过渡与失败反馈测试（意图→pending→权威结果/明确失败，不伪造成功）；降级场景 demo 夹具（对象通道不可用 / 激活通道 partial）。

## 13. 前端工程落点（ai-pm-frontend）

- 分支：`feat/goal-chat-domain-object-viz-svg-mvp`（**基于 main，独立于 PR #12/S6**）；交付 Draft PR，合并须 Owner 批准。
- 模块：`src/lib/domain-object-viz/`（types / viewmodel / layout / rendererSvg / service + fixtures，命名遵循仓库 `g6Adapter.ts` 式 camelCase 惯例）；组件 `src/components/goalchat/DomainObjectVizCanvas.vue`；示例 `src/views/goalchat/DomainObjectVizDemoView.vue` + 路由 `/goal-chat/domain-object-viz-demo`（MVP 示例入口；正式 Workspace 集成待产品验收后另做）。
- i18n：独立命名空间（zh-CN/en），不暴露 Execution/CUT 等实现术语（UI 规范 §5.1 同口径）。
- 质量门：eslint --max-warnings 0 / vue-tsc / prettier / check:i18n / check:prism-tokens / vitest 全量。
- 提交纪律：逐文件 add，禁 `git add -A`；提交前核对 diff 清单。

## 14. 开放事项与 Owner 决策点

| # | 事项 | 本设计立场 | 需要 Owner 何时裁决 |
|---|---|---|---|
| O-1 | pending 语义（客户端过渡态、不持久化） | 已按 §5.2 设计提议 | 设计复核时；如有异议仅影响该节与对应测试 |
| O-2 | deactivate 落显式 inactive 记录（非删除） | §3.3 设计提议 | 后端契约任务定案时 |
| O-3 | 激活是否需要用户确认门（对齐 Subject/Goal 创建的确认语义） | 按普通交互操作处理（§10.4） | 后端契约任务 |
| O-4 | 激活记录持久化与对象引用契约的后端任务立项 | 缺口已登记（§10） | MVP 验收后 |
| O-5 | 与 `src/lib/viz` 层是否收敛 | 并存，不收敛（§7.1） | 未来独立决策 |

## 15. 授权边界

本设计是 DEV-TASK-118 的 D1 交付物；它不授权后端实现、数据库变更、协议定案或部署。SVG Renderer MVP（D2）按 Owner 任务规范在 ai-pm-frontend 独立分支交付 Draft PR；PR 合并、产品验收与扩大实现范围为 Owner 门禁。

## 16. 版本记录

- 2026-12-22 V0.1：依据 Owner《Domain Object Visualization 技术预研与实现规范》形成四层架构、View Model 契约、四态语义、Subject 隔离、SVG MVP 设计、视觉映射、Three.js 方案与验收映射；登记激活后端契约缺口（§10）与开放事项（§14）。
- 2026-12-22 V0.1 勘误（随 D2 实现收敛，不改变产品语义）：①`DomainObjectData` 增加 `availability?: "available" | "unavailable"`（权威侧显式单对象可用性）；②节点 `activation` 呈现态并入 `"unknown"`（availability ≠ available 时不伪造激活态）；③`InteractionOverlay` 增加 `pending`（在途激活请求集合，瞬态）；④模块命名 `renderer-svg.ts` → `rendererSvg.ts`（仓库惯例）；⑤验收测试 6 标注 MVP 边界（完整刷新恢复随后端契约）。
- 2026-12-22 V0.1 勘误⑥（PR #13 独立评审 R1–R5 收敛，Owner 确认随 PR 评审进行）：availability 与激活通道解耦（R3）——availability 只由对象数据通道 + 权威显式声明决定，激活通道缺陷仅使 activation=unknown（§5.3 判定表重排）；配套实现修复：请求代次守卫（R1）、在途操作按 (subjectId,ref) 隔离（R2）、SVG 根节点 role=group+名称/描述（R4）、ARIA 逐状态输出（R5）。§10 缺口登记 DEV-TASK-119 承接。
- 2026-12-22 V0.1 勘误⑦（本仓库文档一致性勘误，对齐 ai-pm-frontend PR #13 HEAD `d40c3cd` P2 类型收敛）：§4.1 `AvailabilityState` 收敛为二值 `"available" | "unavailable"`——`unknown` 不属于对象可用性维度，激活通道缺陷不改变 availability（勘误⑥落实到类型层，注释载明六条语义规则）；`ActivationPresentationState` 并入 `"unknown"` 呈现态、节点 `activation` 字段不再叠加 `"unknown"` 并集（与前端实现逐字对齐）；§4.1 `degraded` 注释与 §4.2 不变量 5 改为纯通道完整性 + Subject 匹配表述（`available` 不再作为通道状态词使用）。仅文档修订，不改变产品语义与前端契约。

- 2026-12-22 V0.1 勘误⑧（Owner 权威边界澄清）：领域对象统一以 ProjC 为唯一权威来源；`AuthorityDomain` 收敛为 `"PROJC"`，canonical ref 示例改为 `projc/...`；KB/PC 不再作为并列权威源或冲突参与方。布局分组不再按 authority 分类，节点主要表达对象类型、正式关系与 ProjC 归属。该勘误纠正此前将 KB/PC/ProjC 并列的模型表达，不新增后端能力或授权实现。
