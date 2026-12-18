# Idevance Cognition System

- Status: **Proposed baseline / documentation consolidation in progress**
- Owner: AI-PM product governance
- Implementation repository: [Idevance/congition](https://github.com/Idevance/congition) (independent rewrite; implementation not yet started)
- Legacy implementation evidence: [Idevance/ai-pm](https://github.com/Idevance/ai-pm) (historical reference only for the new rewrite)
- Last reviewed against: `Idevance/ai-pm/master` at `f040e94126f29132b48e8d1fde293a328c12ec42` (2026-12-16 documentation-authority alignment; not a code/runtime verification baseline)

This directory defines the product-level meaning, boundaries, source-of-truth rules and loading workflow for the three cognition domains. The independent rewrite target is `Idevance/congition`; legacy implementation details in `Idevance/ai-pm` are historical evidence, not constraints on the new design.

## The three domains

| Domain | Canonical short name | Purpose | Primary authority |
|---|---|---|---|
| Knowledge Base | **KB** | Shared knowledge assets, documents, revisions, memories, references and retrieval evidence | KB-owned Markdown/Git content; DB is governance/operational state and derived projection |
| Product Cognition | **PC** | What a product is: vision, business domains, capabilities, modules, features, actors, scenarios, processes, rules and product decisions | PC-owned Markdown/Git cognition facts; DB is governance/operational state and derived projection |
| Project Cognition | **ProjC** | What a specific project/repository is: repositories, technology stack, repository modules and their evidence/relations | ProjC-owned Markdown/Git cognition facts; DB is governance/operational state and derived projection |

**Terminology warning:** PC means Product Cognition, not Project Cognition. Project Cognition is ProjC. Do not collapse PC and ProjC or use the ambiguous abbreviation “PC” for a project.

**Historical naming clarification (Owner context, 2026-12-09):** The abbreviation was not unambiguous throughout the product's history. Early AI-PM/S01-04 materials used **PC** for *Project Cognition* before Product Cognition became a separate concept. Product Cognition was introduced later and the dedicated `pc.*` implementation uses PC for *Product Cognition*. Project technical cognition was subsequently separated into `projc.*` (ProjC). This historical overlap explains why older documents, legacy `ai.cognition_*` / `ai.project_knowledge` paths and newer `pc.*` / `projc.*` terminology can appear inconsistent.

Canonical interpretation from the split onward:
- `pc.*` = **Product Cognition (PC)**.
- `projc.*` = **Project Cognition (ProjC)**.
- Legacy `ai.cognition_*` / `ai.project_knowledge` references must be interpreted from their document/code date and context; do not mechanically rename or migrate them based on the abbreviation alone.
- Historical documents retain their original wording; new documents and APIs must use the unambiguous names PC and ProjC.


## Documents

- [KB / PC / ProjC Independent Rewrite Architecture Baseline V1](KB-PC-PROJC-独立-重构-架构-基线-V1.md) — Owner-confirmed direction for a clean rewrite in `Idevance/congition`; three independent authorities, Markdown/Git canonical content, CUT integration and legacy-evidence boundary. Design baseline only; no implementation authorization.

- [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md) — Owner-confirmed cross-domain work-item contract for AI-PM → KB / PC / ProjC cognition updates; independent domain decisions and Markdown/Git persistence. Proposed design baseline; wire-level bindings remain TBD.

- [AI-PM Product and System Architecture Baseline V1](../架构/Idevance-AI-PM-产品-与-系统-架构-基线-V1.md) — AI-PM's responsibility boundary, including CUT lifecycle, dispatch and Task creation.
- [KB Markdown + Git Storage Topology V1](../设计/KB-Markdown-Git-存储-拓扑-V1.md) — KB canonical-content target and Git/projection migration dependencies, including the CUT accepted-result requirement.

- [Idevance Five Parallel Development Tracks Architecture V1](../开发/决策/Idevance-五-并行-开发-轨道-架构-V1.md) — five parallel development tracks and the target independence of KB, PC and ProjC; architecture proposal, not implementation authorization.

- [KB V1 Domain Model Proposal](KB-V1-领域-模型-提案.md) — first-pass KB-owned concepts, provenance, immutable revisions, Team ownership, Memory boundaries and retrieval semantics; Proposed for Owner review, not implementation-approved.
- [KB — Knowledge Base](KB.md)
- [Cognition Retrieval Architecture Baseline V1](../架构/认知-检索-架构-基线-V1.md) — cross-domain retrieval contract; does not merge KB/PC/ProjC/S02 ownership.
- [Orca 与 Idevance：Agent 编排、执行边界及可借鉴能力对照研究](研究/ORCA-智能体-编排-对比-2026-12-11.md) — Orca Worker / Worktree / Review / Bot 能力对照；Research / Proposed，不构成架构决策或实现授权。
- [Idevance Attempt → Workspace → Runner 生命周期对照研究](研究/Idevance-尝试-工作区-运行器-生命周期-研究-2026-12-11.md) — 对照 AI-PM Attempt、SEM Execution、Runner Process 与 Workspace 的身份、生命周期、Git 证据及恢复边界；Research / Proposed，不构成架构决策或实现授权。
- [Windows / Linux Runner Workspace 能力差距审计](研究/Idevance-Windows-Linux-运行器-工作区-缺口-审计-2026-12-11.md) — 基于默认分支源码与测试审计两端 Workspace 实现、清理风险及 Git 能力差距；Research / Proposed，不构成实现授权。
- [KB Markdown + Git Storage Topology and Front Matter Design V1](../设计/KB-Markdown-Git-存储-拓扑-V1.md) — proposed storage topology, Front Matter, Git/DB projection and failure-recovery design; not approved for implementation.
- [KB Memory Freshness and Context Assembly Design V1](../设计/KB-记忆-新鲜度-与-上下文-组装-V1.md) — proposed working-memory freshness, source invalidation, refresh lifecycle and cross-domain context assembly; design only.
- [KB Memory Freshness Source Contract Audit — 2026-12-09](../能力/审计/KB-记忆-新鲜度-来源-契约-审计-2026-12-09.md) — source-level version tokens, exact revision pins, event coverage and implementation gaps.
- [Product Cognition — PC](产品-认知.md)
- [PC V1 Service Design — First-Principles Candidate](PC-V1-服务-设计-候选-2026-12-17.md) — DRAFT under DEV-TASK-067; Product-owned PC service design, Markdown/Git content authority, governance, relationships and optional supporting persistence; not approved for implementation.
- [RoomKit Cognition Service Integration Contract Design](../开发/任务/DEV-TASK-068-RoomKit-认知-服务-集成-契约-设计.md) — DEV-TASK-068 WP-0; shared filesystem/service adapter, trusted Workspace context, mutation evidence, Writer/queue and Git boundary design; design-only, no implementation authorization.
- [RoomKit Cognition Service Integration Contract Candidate V0.1](RoomKit-认知-服务-集成-契约-候选-V0.1.md) — DRAFT under DEV-TASK-068; independent review requested, not approved for implementation.
- [RoomKit Cognition Service Integration Contract Candidate V0.3](RoomKit-认知-服务-集成-契约-候选-V0.3.md) — historical DRAFT under DEV-TASK-068; independent incremental review completed PASS WITH CONDITIONS; superseded for future review by V0.4; not approved for implementation.
- [RoomKit Cognition Service Integration Contract Candidate V0.4](RoomKit-认知-服务-集成-契约-候选-V0.4.md) — historical DRAFT under DEV-TASK-068; multi-host Writer coordination candidate, superseded for future review by V0.5; no implementation authorization.
- [RoomKit Cognition Service Integration Contract Candidate V0.5](RoomKit-认知-服务-集成-契约-候选-V0.5.md) — **Owner-accepted design baseline (2026-12-18)** under DEV-TASK-068; Single-Product / Single-Directory / Single-Writer V1 scope, Git-only cross-network synchronization, local journal/recovery and fail-closed integrity; R1 uses one process-lifetime OS exclusive lock plus orderly drain; R2 retains exact move before/after pairs; previous WriterQuiesced/finalization-guard/generation/watermark design superseded; independent R1/R2 re-review final PASS after three MINOR fixes and same-reviewer targeted re-review (reviewed candidate blob `f99cdfe6b3a3ed2c8f187ee98682c38de2f06d18`; Owner-acceptance status update blob `c4a42e4dfb5f06e50e78bd5a86b49196a4e48901`); **not authorized for implementation** — implementation, database/schema, API/MCP, CUT freeze and deployment require separate Tasks and explicit authorization.
- [ProjC Data Model and Governance Baseline V1](PROJC-数据-模型-与-治理-基线-V1.md) — Project-scoped object taxonomy, relationship authority, evidence, proposal/publication, conflict and implementation evidence.
- [Idevance Product Cognition Architecture V1](../设计/Idevance-产品-认知-架构-V1.md) — approved PC Product-scope boundary; detailed data model and governance remain in progress.
- [AI-PM KB / PC / ProjC Architecture Migration Review](../治理/评审/AI-PM-KB-PC-PROJC-架构-迁移-REVIEW-2026-12-16.md) — reconciliation of legacy KB/PC service architecture, ProjC object registry, retrieval design and historical implementation audits against these central cognition baselines.
- [Idevance AI Knowledge and Access Baseline V1.1](../设计/Idevance-AI-知识-与-访问-基线-V1.md) — governing Team-wide human collaboration policy, unified LLM understanding across PC/ProjC/KB/business records/ADR, one-human confirmation and no routine object-level ACLs.
- [Team-wide Access Gap Audit V1](../审计/Idevance-团队-全域-访问-缺口-审计-V1.md) — static source audit of current PC/ProjC/KB/Project gates, Team membership and the missing Project→Team ownership relation; no runtime changes.
- [Team-wide Collaboration Implementation Plan V1](../设计/Idevance-团队-全域-协作-实施-计划-V1.md) — phased target plan for Project→Team ownership, shared human authorization, PC/ProjC/KB migration, retrieval and Agent isolation; design only.
- [Project Team Ownership Model V1](../设计/PROJECT-团队-归属-模型-V1.md) — recommended one-owning-Team model for Projects, including same-Tenant integrity, ownership reconciliation and why Product–Project links must not act as ACLs.
- [Team-wide Collaboration Decision](../决策/Idevance-DEC-访问-团队-全域-2026-12-08.md) — Owner-directed decision superseding Product/Project membership gates and dual-owner link authorization for ordinary collaboration, while preserving Team/Agent/security boundaries.
- [Project Team Ownership Dry-run SQL](../审计/PROJECT-TEAM-OWNERSHIP-DRY-RUN-V1.sql) — read-only Project→Team candidate mapping report; prepared, not executed.
- [Team/Product/Project Tenant Integrity Dry-run SQL](../审计/TEAM-PRODUCT-PROJECT-TENANT-INTEGRITY-DRY-RUN-V1.sql) — read-only report for existing same-Tenant FK violations before adding composite constraints; prepared, not executed.
- [Product-scoped PC Data Model V1](../设计/产品-范围限定-PC-数据-模型-V1.md) — proposed logical data model for Product-owned PC objects, revisions, versions, proposals, evidence and PC↔ProjC relationships; detailed decisions remain pending.
- [Product-scoped PC Governance and Approval V1](../设计/PC-生产-治理-与-审批-V1.md) — Historical PC-PROD-14A–14C Product-Member-only rule superseded by Team-wide baseline: any active human Team Member in the owning Team may approve/reject/publish ordinary PC; one confirmation, author self-confirmation allowed.
- [PC-PROD Context and Reference Contract V1](../设计/PC-生产-上下文-与-REFERENCE-契约-V1.md) — PC-PROD-15A–15F context/reference contract; Product-Member-only access assumptions superseded by Team-wide baseline, while explicit Product context, multi-Product selection, typed ProjC resolution, Product-addressed events and association semantics remain target constraints.
- [PC-PROD Legacy Migration Plan V1](../设计/PC-生产-遗留-迁移-计划-V1.md) — proposed historical PC migration strategy; design only, no runtime inventory or migration execution authorized.
- [PC-PROD Static Schema Inventory V1](../审计/PC-生产-静态-模式-清单-V1.md) — repository-only table/constraint inventory, ownership implications and schema/taxonomy discrepancies; no database access.
- [PC-PROD Table Migration Mapping V1](../审计/PC-生产-数据表-迁移-映射-V1.md) — per-table migration disposition, 79-FK dependency graph and target constraint/trigger requirements; design only.
- [PC-PROD Consumer Impact Inventory V1](../审计/PC-生产-消费者-影响-清单-V1.md) — static impact inventory for PC writes, AI context, retrieval, indexing, visualization, cross-domain references, events and tests.
- [Project Cognition — ProjC](project-认知.md)
- [Cognition Authoring Standard](编写-规范.md) — proposed common rules for authoring, evidence, provenance, relationships and review
- Templates:
  - [PC object template](模板/PC-对象-template.md)
  - [ProjC object template](模板/PROJC-对象-template.md)
  - [KB document template](模板/KB-文档-template.md)
- [Cognition loading policy](加载-策略.md)
- [Feature development workflow](../治理/feature-开发-workflow.md)
- [AI-PM implemented capability baseline](../能力/AI-PM-capability-基线.md)
- [PC / ProjC / KB Implementation Baseline (2026-12-09)](../能力/审计/Idevance-PC-PROJC-KB-实施-基线-2026-12-09.md) — static source audit distinguishing existing implementations from target migrations and remaining gaps.

## Access policy

Team-wide human collaboration is the target default: active human Team Members can read and collaborate across Products and Projects owned by their Team without Product Member or Project Member grants. Agent/Runner access remains explicitly Project-bound. Tenant and Team isolation remain mandatory. See [AI Knowledge and Access Baseline V1.1](../设计/Idevance-AI-知识-与-访问-基线-V1.md).

## Cross-domain relationship

- KB holds reusable knowledge and evidence. It is not a substitute for structured product or project cognition.
- PC describes product semantics and product structure.
- ProjC describes the technical/project environment and repository facts.
- Requirements, Design, ADR, Tasks and execution records remain their own business domains. They may link to KB, PC and ProjC; they must not be silently reclassified as cognition objects.
- Unified Retrieval is a cross-domain read/assembly capability. It does not merge ownership or formal confirmation authority.

## Status vocabulary

Use the following labels in all capability documentation:

- `IMPLEMENTED`: current default-branch source and tests provide direct evidence for the stated behavior.
- `PARTIALLY_IMPLEMENTED`: a meaningful subset exists; explicitly list missing paths or constraints.
- `DESIGNED`: an approved or stable design exists, but implementation is not proven.
- `PROPOSED`: an option or draft awaiting decision/approval.
- `UNKNOWN`: evidence has not been inspected sufficiently.
- `DEPRECATED`: explicitly retired; retain provenance and replacement.

A merged document, schema table, route, PR description or passing isolated test is not by itself proof of end-to-end capability. Every implementation claim must identify its evidence and scope.

## Authority and maintenance

- `Idevance/dev-ai-om` owns the project-level cognition contract, terminology, cross-domain boundaries, CUT protocol and Owner decisions.
- `Idevance/congition` will own KB/PC/ProjC implementation code, service-local technical documentation, tests, build configuration and runtime evidence.
- `Idevance/ai-pm` remains a legacy implementation/evidence source during the independent rewrite; its existing code, database migrations and API behavior do not constrain the new design.
- Detailed legacy design records remain linked to their source with exact revision and original status until a separately reviewed migration explicitly moves or rewrites them. The central [AI-PM Product and System Architecture Baseline](../架构/Idevance-AI-PM-产品-与-系统-架构-基线-V1.md) and [AI Collaboration Workspace Interaction Baseline](../设计/AI-协作-工作区-交互-基线-V1.md) are the first partial rewrites; remaining AI-PM documents are tracked in the [central migration register](../治理/跨-仓库-DOCUMENTATION-迁移-REGISTER.md).
- Human confirmation remains mandatory for formal knowledge publication, formal cognition decisions/publication, product/architecture decisions and final acceptance as defined by the relevant domain contract.

- [Execution Boundary: SEM, Runner, Harness and MCP](执行-边界-SEM-运行器-执行框架-MCP.md) — Owner-confirmed cross-domain execution responsibility chain, MCP Delivery submission decision boundary, and distinction between process exit, accepted submission and human acceptance.

## CUT integration — cross-domain work-item contract

The [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md) is the canonical cross-domain contract for cognition-update candidates.

- Every user-confirmed CUT is dispatched by AI-PM to **all three** independent cognition authorities: KB, PC and ProjC.
- AI-PM/LLM do not select target services or determine domain value. Each owning service decides whether the CUT belongs to its domain and whether to absorb or discard it.
- KB, PC and ProjC independently own their domain decisions, canonical Markdown/Git facts, processing and final result. No cross-service transaction, global acceptance decision or rollback exists.
- Each service-generated request UUID identifies one immutable consumption work item. Submission ACK means durable receipt, not acceptance.
- `accepted` requires the domain-owned Markdown update to be committed to authoritative Git and the commit SHA to be recorded; `discarded` is a normal completed decision; `failed` is reserved for an unrecoverable processing outcome.
- A service may independently request an AI-PM Task for a follow-up issue. Its own `todo.md` tracks those Task IDs; AI-PM remains authoritative for Task identity and lifecycle.
- CUT is immutable after user confirmation and is a one-time work item. Later corrections require a new CUT.

This protocol is a **Proposed design baseline**, not evidence that the asynchronous APIs, Git write path or migration to Git-canonical content are already implemented. Existing domain governance remains in force: CUT confirmation does not itself replace a domain's required formal human approval/publication gate. Current PostgreSQL-backed content paths are recorded as migration gaps where applicable.
