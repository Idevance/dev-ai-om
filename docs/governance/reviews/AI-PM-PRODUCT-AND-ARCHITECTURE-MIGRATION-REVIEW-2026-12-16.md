# AI-PM Product and Architecture Documentation Inventory & First Migration Review

- Date: 2026-12-16
- Status: **Inventory complete; first architecture/UI baseline migrations published; remaining families in progress**
- Source repository: `Idevance/ai-pm`
- Source branch / commit: `master@a439adda81641dc140eee01c7d8e6cc9c559676e`
- Source commit time: 2026-12-15T16:17:28Z
- Governing policy: [Documentation Authority and Migration Policy](../DOCUMENTATION-AUTHORITY-AND-MIGRATION-POLICY.md)
- Register: [Cross-Repository Documentation Migration Register](../CROSS-REPOSITORY-DOCUMENTATION-MIGRATION-REGISTER.md)

## 1. Executive result

The AI-PM documentation tree was inventoried from the Git tree at the exact source commit above. The inventory contains **1,261 files** under `docs/`, including 142 architecture files, 17 product files, 623 audit files, 51 development records, 135 scenario files and 33 UI files.

This was a complete path inventory, not a full-text review of all 1,261 files. The first full-text review focused on the project-level architecture entry points, PA-06/PA-07, five-stage business baseline, AI Collaboration Workspace decision record, and the highest-impact execution/workspace documents.

Two central rewrites were published:

1. [AI-PM Product and System Architecture Baseline V1](../../architecture/IDEVANCE-AI-PM-PRODUCT-AND-SYSTEM-ARCHITECTURE-BASELINE-V1.md)
2. [AI Collaboration Workspace Interaction Baseline V1](../../designs/AI-COLLABORATION-WORKSPACE-INTERACTION-BASELINE-V1.md)

Both are explicitly partial migrations. They preserve original decision statuses, source blob SHAs and the source HEAD. They do not claim all source implementation details have moved.

## 2. Inventory counts

Counts are derived from the recursive Git tree for `docs/` at `a439adda81641dc140eee01c7d8e6cc9c559676e`.

| Top-level family | Files | Initial disposition |
|---|---:|---|
| `audit/` | 623 | Evidence archive; retain locally as source evidence, review selected high-value reports when a central decision depends on them |
| `architecture/` | 142 | Highest-priority migration family; project-level rules migrate, code evidence remains local |
| `scenarios/` | 135 | Product/behavior specifications; migrate by domain and status, preserve scenario-level test evidence |
| `dev/` | 51 | Project management artifacts; migrate current project-level records and preserve historical records with provenance |
| `acceptance/` | 44 | Historical acceptance evidence; retain locally and link from central capability/audit records when relevant |
| `figures/` | 44 | Assets; retain where implementation/design tooling requires, no standalone architecture authority |
| `ui/` | 33 | UI/product interaction design; migrate confirmed decisions and current baselines, retain prompt packs and evidence as implementation-local references |
| `project-ai-team-v2/` | 25 | Historical design, decisions and acceptance; review supersession links, do not wholesale migrate |
| `product/` | 17 | Product requirements and interaction baselines; migrate current approved product-level rules |
| `product-cognition-knowledge-base/` | 14 | Product cognition/KB material; reconcile with central cognition baselines and current KB/PC/ProjC decisions |
| `e2e-spec/` | 13 | Behavioral/test specifications; retain detailed test contracts locally unless cross-repository |
| `superpowers/` | 12 | Plans/specs; preserve status and map only active plans to central Tasks |
| `tasks/` | 11 | Domain/implementation task designs; reconcile against current central Tasks and decisions |
| `executor/` | 10 | Runner/executor design; reconcile with central execution boundary and Runner repositories |
| `slice-d/` | 9 | Historical execution pipeline design; preserve provenance and mark superseded where confirmed |
| `implementation/` | 9 | Implementation evidence and reports; retain locally, centralize summary/index only |
| `reference/` | 7 | Reference material; retain locally unless a reusable central baseline is warranted |
| `governance/` | 6 | Local governance source documents; project-wide rules move centrally, repository-specific instructions remain local |
| `runbooks/` | 4 | AI-PM implementation/operations instructions; retain locally with central parent links |
| `standards/` | 4 | Markdown/content standards; reconcile with central cognition/documentation standards |
| `team-onboarding/` | 3 | Product/team domain material; review against central Team/Access baselines |
| `design/` | 2 | Small cross-theme design family; review individually |
| `adr/` | 2 | Formal ADR family; migrate one ADR at a time with status and supersession preserved |
| Other one-file root | 1 | `docs/README.md`; updated as a local migration pointer |

Architecture subfamilies include: root architecture 11 files; server execution management 24; knowledge services 22; PA decision family 15; product cognition 13; four-domain 12; Phase 4 17; organization/access 9; PA-07 implementation 5; PA-08 implementation 7; SEM deployment audit 6; and additional implementation/review subtrees. These groups require separate source-by-source review.

## 3. Documents read in the first review

| Source | Blob SHA | Review outcome |
|---|---|---|
| `architecture/smark-pm-architecture-decisions/00-design-principles.md` | `722a01fe5fa50ca1f6b4f11116ace6595289f297` | Core small-team/product-project principles rewritten centrally |
| `architecture/smark-pm-architecture-decisions/PA-06-agent-human-collaboration.md` | `96ff01c612ac07b11413cebd4fd9b9b0ba0b7545` | Human/Agent authority boundary rewritten; reconciled to current DR-C2 |
| `architecture/ai-pm-five-stage-business-architecture-v1.md` | `46548f8205aa6803423b5788566510c0dd625437` | S01–S05 lifecycle rewritten centrally |
| `architecture/smark-pm-architecture-decisions/PA-07-task-execution-orchestration-cross-product-collaboration-v1.0.md` | `69058359e8fbadb0040cb1f4eae7114cf70f777a` | Core orchestration/dependency rules summarized; detailed technical sections remain in review |
| `architecture/smark-pm-architecture-decisions/PA-07-agent-team-and-execution-runtime-v1.0.md` | `c5f67232465e464cec5c504231bed27ef63f97d6` | Single logical Project AI-PM and specialist Agent/runtime separation summarized; detailed execution path reconciled to central boundary |
| `product/ai-pm-ai-collaboration-workspace-v1.md` | `571f4b1288aff4f36b1022b80361fb52e4b4c829` | UI interaction baseline rewritten centrally |
| `ui/ai-collab/smark-pm-aic-95-decision-record-v1.md` | `9bec50f7d08398912b9f2373757d9b639682063f` | DR-C1…C8 read; confirmed decisions carried into central UI baseline |
| `architecture/server-execution-management/resource-aware-runner-scheduling.md` | `52985382da79a32645b273f6ce365ec60d02f421` | ADR-SEM-26 resource admission semantics reviewed; historical WSS transport wording must not override current HTTP long-poll protocol |
| `architecture/server-execution-management/adr-sem-26-owner-reaffirmation-multi-run-2026-12-16.md` | `20aaed6eef687c85f33bf7abfbaeaf829afdbdbb` | Reaffirmed D2; aligns with central DEV-DECISION-008, with protocol reconciliation still pending |
| `architecture/ai-pm-hybrid-workspace-design.md` | `3c341a69ba9e873d3759771b823d1147dc3bc798` | Key sections scanned; full detailed migration remains open |
| `architecture/ai-pm-multi-repo-model-v1.md` | `f122dea8b91ec0e0957754eaaece7141eb8fa5e9` | Key workspace/worktree sections scanned; detailed migration remains open |
| `architecture/ai-pm-mcp-executor-positioning-v1.md` | `d08555d9e7f3eda528bd7786472179c94b923fd0` | Key MCP/executor sections scanned; old task claim/prompt/workspace model conflicts with current execution boundary |
| `architecture/ai-pm-architecture-principles.md` | `57e46b5f1a32b12ec6cc415fe4d2464e49b5319d` | 1,847-line V2 document scanned for trust model, approval, MCP, Task and authorization claims; not migrated wholesale due mixed historical/target content |

## 4. Key reconciliation findings

### 4.1 PA-06 and AI-led V2 trust model

The V2 architecture principles broadly describe default AI execution and treat formal Requirement/Task state updates as AI-writable except for listed red-line actions. The later Owner-confirmed AI Collaboration Workspace DR-C2 is more explicit: protected formal Requirement approval/revision confirmation, formal Knowledge confirmation and formal Decision approval require a human; default deny and permission intersection apply; `auto_accept` cannot bypass these controls.

**Disposition:** The central rewrite preserves AI autonomy inside explicit authorization while enforcing DR-C2 for protected formal actions. Do not copy older broad default-write language without its current human-approval constraints.

### 4.2 PA-07 execution runtime versus current Runner → Harness → MCP boundary

Older Executor/MCP descriptions contain task-content delivery and task-claim semantics that are no longer the current execution boundary. The central Owner-confirmed rule requires Runner to launch Harness with TaskId bootstrap only; Harness retrieves Task content and authorized context directly through `idevance-mcp`. Runner supervises local runtime/process facts, not business work.

**Disposition:** Central rewrite links to the execution boundary and explicitly excludes old prompt-relay assumptions. Detailed old MCP/Executor designs remain conflict review items.

### 4.3 Multi-Run concurrency

The newly added AI-PM ADR-SEM-26 Owner reaffirmation selects concurrent independent Task/Run executions on one Computer and requires separate Workspaces, Worktrees, branches, Sessions, process identities and journals. It also preserves one active execution instance per Task and requires resource thresholds to be calibrated before production.

**Disposition:** Align with central DEV-DECISION-008 and Workspace Lifecycle Design. Historical WSS wording in the ADR-SEM-26 resource document is not current transport authority; HTTP long-poll V1 remains the current SEM↔Runner data-channel direction.

### 4.4 MCP identity model

AI-PM and SEM documents still describe per-execution delegated grants. The Owner has expressed a preference for a simpler internal-team identity model with broad team permissions, but no precise central decision has yet replaced the current authentication/authorization contract.

**Disposition:** Do not migrate per-execution grant designs as approved. Keep identity simplification as an unresolved decision; do not interpret broad internal permissions as anonymous or unaudited access.

### 4.5 Product/Project and Cognition terminology

The AI-PM corpus contains historical uses of “PC” for Project Cognition, while the current central cognition model uses PC = Product Cognition and ProjC = Project Cognition. Historical documents must retain their original terminology with contextual clarification; new central documents use PC/ProjC unambiguously.

## 5. First migration outputs

- [AI-PM Product and System Architecture Baseline V1](../../architecture/IDEVANCE-AI-PM-PRODUCT-AND-SYSTEM-ARCHITECTURE-BASELINE-V1.md)
- [AI Collaboration Workspace Interaction Baseline V1](../../designs/AI-COLLABORATION-WORKSPACE-INTERACTION-BASELINE-V1.md)
- [Central Architecture Index](../../architecture/README.md)
- [Central Design Index](../../designs/README.md)

AI-PM local documentation governance and `docs/README.md` were updated to declare central authority and identify not-yet-migrated local project documents as migration sources. No source documents were deleted.

## 6. Remaining AI-PM migration queue

1. **Server Execution Management** — 24 files: review decision record ADR-SEM-01…26, lifecycle, domain model, state machines, protocol contracts, security, failure recovery, code-contract mapping, operational runbook and testing/acceptance. Migrate only the current non-conflicting decisions; preserve provider implementation details locally.
2. **Knowledge Services / KB / PC / ProjC** — 22 files plus four-domain/product-cognition families: reconcile against central KB/PC/ProjC architecture and recent schema-to-Rust audits; distinguish product semantics, technical evidence and historical naming.
3. **PA-07 implementation specification and PA-07/PA-08 implementation evidence** — migrate current implementation contract summaries and evidence indexes; do not duplicate source code facts.
4. **Multi-repository and Workspace designs** — complete section-by-section comparison with the central Workspace Lifecycle Design; explicitly disposition per-Task vs per-Run workspace wording.
5. **MCP/Executor positioning and Runner integration** — resolve TaskId-only bootstrap, business MCP flow, identity model and transport Protocol IDs.
6. **Product and UI specifications** — migrate approved current decisions; retain page prompts, Figma artifacts, screenshots and historical review evidence locally.
7. **Governance, standards, scenario and task families** — review by current owner/status and map only active reusable project-level rules.

## 7. Scope and verification limits

- The Git tree inventory was complete (`truncated=false`, 1,261 files).
- The full-text review was limited to the documents explicitly listed in §3; other files remain NOT_REVIEWED.
- No code, database schema, migration, test, CI, deployment, runtime, or PR merge was changed or performed as part of this migration.
- No claim is made that DEF-P0-01 / DEF-P0-02, multi-Run runtime support, or any other designed capability is implemented.
