# DEV-TASK-122 — KB / PC / ProjC V1 Service-Owned Read Contracts

- Task ID: `DEV-TASK-122`
- Goal: `DEV-GOAL-001`
- Type: **DISCOVERY + SOURCE AUDIT + ANALYSIS + DESIGN + DOCUMENTATION**
- Status: **In Progress**
- Authorization: **Authorized — bounded read-only source inspection and central design/documentation in `Idevance/dev-ai-om` only**. No implementation, API/schema creation or service-repository writes are authorized.
- Last Updated: `2026-12-23`
- Owner: Idevance Owner / Project Control Session
- Parent / consumer: [DEV-TASK-121 — Cognition Explorer V1 implementation](./DEV-TASK-121-Cognition-Explorer-V1实现.md)
- Governing architecture: [IV-COG-REWRITE-001](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md)
- Accepted logical UI contract: [DEV-TASK-120 / Cognition Explorer V1 D1 V0.2](../../设计/Cognition-Explorer-V1-只读读取契约候选-V0.2.md)
- Source repository: `Idevance/congition`; legacy repositories are evidence only, never a porting template.

## 1. Objective

Define three service-owned V1 read contracts required by Cognition Explorer. Each contract is designed by its owning domain and preserves independent authority, domain vocabulary, authorization and exact Git provenance. The result is a set of reviewable logical/service contracts, not an API implementation or wire-level freeze.

## 2. Workstreams

### 2.1 KB read contract

Use the Owner-confirmed [KB V1 design baseline](../../认知/KB-V1-设计-基线.md). Preserve Document as the only KB knowledge object, Markdown/Git as canonical content/history, LLM-managed Tags, and rebuildable `INDEX.md`. Define:
- Document discovery/search candidate listing and supported filters;
- Document metadata and canonical Markdown retrieval;
- exact source revision / Git commit provenance and citation identity;
- current-vs-historical/deleted-document semantics, preserving KB V1 open details as explicit TBDs;
- authorization scope, bounded pagination, errors and unavailable behavior.

Logical candidate delivered: [KB V1 服务读取契约候选 V0.1](../../认知/KB-V1-服务读取契约候选-V0.1.md), blob `d440e3e09c43737ccb30e6ba302ec8f584458226`; DRAFT, pending independent review and Owner acceptance. Review request: [DEV-REVIEW-081](../评审/DEV-REVIEW-081-KB-V1-服务读取契约-独立评审请求-2026-12-23.md), reviewer assignment pending.
Do not introduce Memory, Source, Evidence or Revision as new KB domain objects; provenance/revision fields in a read response do not create such objects.

### 2.2 PC read contract

PC service design is owned by [DEV-TASK-067](./DEV-TASK-067-产品-认知-v1-服务-设计.md). Current candidate blob `c6e0e6f0bcfbae63a3fd861b0caa0249c8fe3ac5` is DRAFT; source baseline is congition/main `4cfb019dc68e16a24d22d857da4e26b599bd5d46`. DEV-REVIEW-067 remains CHANGES REQUIRED / NOT INDEPENDENT for its historical target; [refreshed review request](../评审/DEV-REVIEW-067-PC-v1-服务-设计-候选-评审-请求-2026-12-17.md) now pins the current candidate/source baseline and awaits a genuinely independent reviewer. Do not treat the candidate as approved. After the independent review and Owner decision, define Product-scoped discovery, Product/object detail, typed PC relationships, published/current/historical revision visibility and exact Git provenance. Preserve PC's Product ownership and protected human decision/publication gates. PC may expose references to ProjC objects but must not redefine or copy ProjC technical authority.

### 2.3 ProjC read contract

Use the central [ProjC data model and governance baseline](../../认知/PROJC-数据-模型-与-治理-基线-V1.md) as a domain input, while retaining its explicit open decisions and historical implementation qualifications. Define Project/repository-scoped discovery, technical DomainObject detail, ProjC-owned relationships (including implements), evidence/source references, exact Git provenance, and reference-resolution semantics. Do not infer general retrieval or cross-Project traversal from legacy read-only reference channels.

The relationship portion is represented by the DRAFT [ProjC 技术关系逻辑与读取契约 V0.1](../../认知/ProjC-技术关系逻辑与读取契约-V0.1.md), exact blob `aad3865cf686e16ce208663f872fccb8dbf9b1e5`. It is a logical sub-contract candidate, not the complete ProjC read API. It explicitly defers O-01, O-02, O-07 and O-09; those items remain open and must not be reported as closed.

The provider-level logical contract candidate is now [ProjC V1 服务读取契约候选 V0.1](../../认知/ProjC-V1-服务读取契约候选-V0.1.md), blob `4689b52ad2c64f1b94ac1f7181b629c19a1c87c7`. It explicitly separates ProjC inventory from Explorer membership and does not replace the future ProjC V1 domain service design task. Review request: [DEV-REVIEW-082](../评审/DEV-REVIEW-082-ProjC-V1-服务读取契约-独立评审请求-2026-12-23.md), reviewer assignment pending.

### 2.4 Cognition Explorer membership dependency

The consumer-side P1-01 requirement is recorded in [HCI-01 Goal-chat 统一 Domain Object 集合成员契约 V0.1](../../设计/HCI-01-Goal-chat-统一-Domain-Object-集合成员契约-V0.1.md). It separates ProjC-owned technical object facts and authorized Project scope from Goal-chat membership policy. A ProjC inventory may be a candidate input to a future Owner-approved membership policy, but its contents do not automatically become Explorer members. The membership source, lifecycle, scope-change behavior, cross-Project deduplication and visibility of objects without Subject activation remain Owner/design decisions. This is a logical consumer requirement only; it does not assert that ProjC currently exposes an inventory API or define its wire representation.

## 3. Shared contract dimensions (without shared domain schema)

Each service contract must independently specify:
1. Caller identity and authorization context; tenant/team plus Product or Project/repository scope as applicable; default-deny behavior.
2. Operations and domain-owned request/response semantics, including exact object identity and exact source revision.
3. Pagination, limits, filtering, sorting and deterministic ordering where needed.
4. Not-found, forbidden, invalid-reference, stale-revision, partial/unavailable and internal-error semantics.
5. Cross-domain reference resolution: ownership remains with the target service; a reference never grants access.
6. Git provenance fields and how the service guarantees that returned revision identity maps to immutable canonical content.
7. Read consistency, cache/index behavior and explicit distinction between authoritative content and rebuildable projections.
8. Compatibility/versioning and observability requirements at logical contract level.

These dimensions are a checklist, not a shared DTO, common object model, global lifecycle or central authorization bypass.

## 4. Aggregation and frontend boundary

After provider contracts and authorization are individually clear, record the minimum integration decision needed by DEV-TASK-121:
- whether aggregation belongs in an AI-PM backend/BFF or in controlled provider requests;
- how caller identity and scope are propagated without credential widening;
- how partial provider failure is represented without implying complete results;
- how Overview recent updates preserve source domain, object identity and exact revision;
- frontend never reads Git directly and has no domain mutation or CUT lifecycle surface.

Do not freeze transport, HTTP routes, DTO field names, token formats, deployment topology or machine credentials unless separately proposed and Owner-decided. P3-04 machine identity / Team credentials remains deferred.

## 5. Deliverables

1. [KB V1 service-owned logical read contract candidate](../../认知/KB-V1-服务读取契约候选-V0.1.md) — DRAFT @ `d440e3e09c43737ccb30e6ba302ec8f584458226`.
2. PC V1 service-owned logical read contract candidate, after DEV-TASK-067 review/Owner decision prerequisites.
3. [ProjC V1 service-owned logical read contract candidate](../../认知/ProjC-V1-服务读取契约候选-V0.1.md) — DRAFT @ `4689b52ad2c64f1b94ac1f7181b629c19a1c87c7`; includes and preserves the open items in the relationship sub-contract.
4. Per-service authorization and exact-provenance matrices.
5. [Cognition Explorer V1 读取聚合与身份传播候选 V0.1](../../设计/Cognition-Explorer-V1-读取聚合与身份传播候选-V0.1.md) — DRAFT @ `58dc2058dbf3314c4c6404eb29fb8b915430fef3`; recommends AI-PM backend read composition/BFF, pending independent review and Owner decision.
6. Traceability from each contract capability to the four accepted Explorer views.
7. Open-decision register and review requests: [DEV-REVIEW-081 KB](../评审/DEV-REVIEW-081-KB-V1-服务读取契约-独立评审请求-2026-12-23.md), [DEV-REVIEW-082 ProjC](../评审/DEV-REVIEW-082-ProjC-V1-服务读取契约-独立评审请求-2026-12-23.md), [DEV-REVIEW-083 aggregation/identity](../评审/DEV-REVIEW-083-Cognition-Explorer-读取聚合与身份传播-独立评审请求-2026-12-23.md); all await independent reviewer assignment.

## 6. Acceptance criteria

- [ ] KB contract is consistent with the Owner-confirmed KB V1 baseline and does not invent new KB domain objects.
- [ ] PC contract is based on a reviewed/Owner-decided PC V1 service design, not the current DRAFT candidate alone.
- [ ] ProjC contract preserves ProjC ownership and resolves or explicitly defers every relevant open decision. The current relationship candidate explicitly defers O-01/O-02/O-07/O-09 and does not claim those items closed.
- [ ] Each provider independently defines caller identity, scope enforcement, denial and failure behavior.
- [ ] Exact source revision and Git provenance are unambiguous; no synthesized revision is presented as authoritative.
- [ ] Cross-domain references do not transfer ownership or grant access.
- [ ] No shared cognition schema/lifecycle, global conflict resolver or fourth authority is introduced.
- [ ] Aggregation preserves partial availability and exact source provenance.
- [ ] Each service contract receives independent review and explicit Owner decision before being treated as accepted.
- [ ] DEV-TASK-121 remains blocked until the required provider contracts and authorization decisions are accepted.

## 7. Dependencies and constraints

- DEV-TASK-120 D1 V0.2 and Owner acceptance record.
- IV-COG-REWRITE-001 and CUT Protocol V1 behavioral boundary.
- KB V1 Owner-confirmed design baseline.
- DEV-TASK-067 PC V1 design review and Owner decision.
- ProjC data model/governance baseline and its O-01…O-09 ledger.
- Fresh read-only baselines of `Idevance/congition`, `Idevance/ai-pm` and `Idevance/ai-pm-frontend` before any future integration dispatch.

## 8. Authorization boundary

Authorized now:
- read-only inspection of central design documents and repository metadata/source;
- author and revise logical contract/design/review documentation in `Idevance/dev-ai-om`;
- prepare review requests and evidence records.

Not authorized:
- source, test, API, schema, migration, config or deployment changes in `Idevance/congition`, `Idevance/ai-pm` or `Idevance/ai-pm-frontend`;
- direct writes to KB/PC/ProjC canonical content;
- CUT creation, confirmation, dispatch or consumption;
- Figma changes, branches/PRs in implementation repositories, merge, release or deployment;
- credential creation or authorization relaxation.

Any implementation or wire-level API work requires a separately named Task and explicit Owner activation.

## 9. Status log

- 2026-12-23: Registered and activated for bounded read-only discovery, contract design and central documentation only, following Owner instruction “go”. No implementation or service-authority writes authorized.
- 2026-12-23: Work split into three domain-owned contract tracks under one coordination Task to avoid duplicating domain design Tasks; DEV-TASK-067 remains the PC design/review authority.

## 10. Completion

Complete only after all three service contracts have independent review and explicit Owner decisions, and the aggregation/authentication dependency is documented. Completion does not activate DEV-TASK-121 implementation.

- 2026-12-23: Cognition Explorer P1-01/P1-02 logical candidates were delivered under DEV-TASK-123 and are now linked as inputs to this provider-contract task:
  - P1-01 consumer requirement: [HCI-01 Goal-chat 统一 Domain Object 集合成员契约 V0.1](../../设计/HCI-01-Goal-chat-统一-Domain-Object-集合成员契约-V0.1.md), blob `84375edab2bfadf8787a79eb7033a4d2bc2a923f`.
  - ProjC relationship sub-contract: [ProjC 技术关系逻辑与读取契约 V0.1](../../认知/ProjC-技术关系逻辑与读取契约-V0.1.md), blob `aad3865cf686e16ce208663f872fccb8dbf9b1e5`.
  - DEV-REVIEW-080 requests non-author review of both exact candidates. The ProjC sub-contract is not the complete ProjC read contract; O-01/O-07/O-09 remain deferred and O-02 is partially decided: default whole-relationship hiding is fixed, while internal failure classification/diagnostics and consistency semantics remain open; anonymous dangling representation requires separate security review and explicit Owner approval. No service code, API, schema, database or canonical cognition content was changed.
- 2026-12-23: DEV-REVIEW-080 author-side review returned CHANGES REQUIRED / NOT INDEPENDENT; the findings were remediated in the revised exact candidates now pinned above. A non-author independent review remains required before either candidate can be accepted or used to authorize implementation.

- 2026-12-23: DEV-REVIEW-080 author-side review of the ProjC relationship sub-contract returned CHANGES REQUIRED / NOT INDEPENDENT. Follow-up design items to retain in this task: (F-02) distinguish Unknown direction from explicitly Undirected in Explorer presentation; (F-03) settle endpoint multiplicity semantics; (F-04) bind each relationship revision to an immutable kind-definition revision/compatibility rule; (F-05) define cross-Project/cross-domain endpoint non-disclosure policy. These are design gates, not authorization to freeze wire/API details. See [review report](../评审/DEV-REVIEW-080-作者参与审查报告-2026-12-23.md).

- 2026-12-23: DEV-REVIEW-080 second author-participated adversarial pass found F-06 (P1), F-07/F-08 (P2). Remediation aligned Explorer §3.3 and ProjC relationship contract §§5/10/12.1: dangling relations are hidden end-to-end by default; internal endpoint resolution/authorization states are not exposed as caller-enumerable signals; O-02 default hiding is decided while internal diagnostics/consistency remain deferred. Independent non-author review is still required.
- 2026-12-23: DEV-TASK-125 在 P1-01 上完成 DEV-REVIEW-080 IR-02 消费侧关系过滤防旁路补充。P1-01 消费方依赖当前权威 blob 为 `7a5a9cf63f2ccf8e118b742d9f80e910dc7c4011`（上文 2026-12-23 记录所 pin 的 `84375eda…` 及后续 `31c3cb73…` / `c8fbd413…` 均已被取代）。消费方依赖语义更新：ProjC 提供方端点可见性门槛（P1-02）与 Goal-chat 消费方 membership 门槛是两个独立且须同时满足的门槛——即使 ProjC 返回关系，任一端点不属于当前 Goal-chat 已解析 membership 时，Explorer 隐藏整条关系，且消费侧过滤必须先于任何外部可观察的选择/聚合/排序/分页/缓存投影/呈现结果（显式覆盖分页总数、页边界、游标/续接、空页模式、排序/排名效应，关系元数据/摘要/分面/徽标/标签，以及缓存键/缓存复用/过期缓存投影）；membership 过滤是消费侧呈现规则，不是 ProjC 授权规则/ACL，不得要求 ProjC 接收 Goal-chat membership（P1-02 保持 `aad3865cf686e16ce208663f872fccb8dbf9b1e5` 未变）。M-07（membership 来源）与 M-09（组合规则及例外）保持 Owner 待决。DEV-TASK-124（IR-01/IR-02 有界契约修订）因 §2 基线漂移（P1-01 已被作者侧提交 `7e360d06` 取代）记 STOPPED，由 DEV-TASK-125 取代。定向复核待执行；原独立评审 CHANGES REQUIRED 结论未被关闭；本记录不构成 Owner 接受或实现授权。


- 2026-12-23: 在 DEV-TASK-122 授权范围内交付两个提供方逻辑契约候选：KB V1 @ blob `d440e3e09c43737ccb30e6ba302ec8f584458226`、ProjC V1 @ blob `4689b52ad2c64f1b94ac1f7181b629c19a1c87c7)。两者均为 DRAFT，未获独立评审或 Owner 接受；不冻结 API/DTO/Schema/Protocol，不授权实现。
- 2026-12-23: PC 提供方契约继续受 DEV-TASK-067 前置门禁约束。当前 PC 候选 blob `785f1cb1bdcca8fe7056d51d700db77c32bfc325`；DEV-REVIEW-067 报告为 CHANGES REQUIRED / NOT INDEPENDENT，后续文档整改尚待真正独立复审与 Owner 接受。不得将 PC V1 DRAFT 当作已批准契约。


- 2026-12-23: Read-only source rebaseline completed. Current heads: congition/main `4cfb019dc68e16a24d22d857da4e26b599bd5d46`; ai-pm/master `277ff0b1922eb575d683e40dbe50e9477ebc1f26`; ai-pm-frontend/main `2d0967860f4d5982a134b0fac0f8cae438e243ff`. The three-commit congition delta adds pc-catalog (content-model library, not PC service/API); ai-pm delta is AGENTS-only IV-ACCESS-001 documentation; frontend delta is primarily Runner/SEM and leaves the legacy mutable Cognition page/client in place. No KB/PC/ProjC provider read API was found.
- 2026-12-23: Delivered the aggregation/identity-propagation candidate @ blob `58dc2058dbf3314c4c6404eb29fb8b915430fef3`. It recommends AI-PM backend read composition/BFF as a candidate only; current legacy pm_cognition endpoints and frontend CognitionPage are explicitly excluded as the new Explorer foundation. IV-ACCESS-001 runtime alignment remains unverified.
- 2026-12-23: Prepared independent review requests DEV-REVIEW-081 (KB), DEV-REVIEW-082 (ProjC) and DEV-REVIEW-083 (aggregation/identity). All are ready for an independent reviewer; no reviewer assignment or review result is claimed.


- 2026-12-23: Corrected the IV-ACCESS-001 runtime status in the aggregation candidate. DEV-TASK-126 is Owner-Activated for HCI-01 authorization remediation; PR #81 and #83 are OPEN / unmerged at heads `37fbe0f0f4af53e95cd8559c92e7c91979fea28e` and `2a9ea04336b320e1384ebc6ac2ea410faf246a04`. Current ai-pm master remains `277ff0b1922eb575d683e40dbe50e9477ebc1f26` and its project visibility helper still uses the existing CallerScope predicate. The access policy is Owner-approved; runtime alignment is in progress, not yet proven on main. This Task does not authorize Explorer/provider implementation.


- 2026-12-23: DEV-TASK-127 supporting pc-catalog content-model library is In Review after independent review final PASS and CI run `51296176622` success; Owner final acceptance pending. PC candidate now records this as library evidence only, not PC service/API acceptance. Current PC candidate blob: `c6e0e6f0bcfbae63a3fd861b0caa0249c8fe3ac5`; DEV-REVIEW-067 refreshed request pins this exact blob and the current congition source baseline.
