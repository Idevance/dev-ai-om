# Idevance Cross-Repository Documentation Migration Register

- Date: 2026-12-16
- Status: **Initial inventory; migration in progress**
- Governing policy: [Documentation Authority and Migration Policy](../governance/DOCUMENTATION-AUTHORITY-AND-MIGRATION-POLICY.md)
- Scope: project-level documents in AI-PM, SEM, Windows Runner, Linux Runner and MCP.

This register tracks document-by-document review. Updating a repository's `AGENTS.md` does not mean its other documents have been migrated.

| Source repository | Source path / document family | Initial classification | Central destination / disposition | Status |
|---|---|---|---|---|
| `Idevance/ai-pm` | `docs/architecture/server-execution-management/decision-record.md` — ADR-SEM-26 only | Resource-aware same-Computer multi-Run admission; owner decision source | Rewritten/reaffirmed in [DEV-DECISION-008](../dev/decisions/DEV-DECISION-008-multi-task-parallel-execution.md). Source revision reviewed: `Idevance/ai-pm@48b6bc04b6917c660ef5fbf4ce2d43cc02519796`. Other ADRs in the same file remain separate migration items. | MIGRATED |
| `Idevance/dev-ai-om` | `docs/designs/REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md` | Central lifecycle design; append-only D2 concurrency amendment | Reconciled with DEV-DECISION-008; preserves the 2026-12-12 baseline and explicitly supersedes its single-slot clause. | MIGRATED | 
| `Idevance/ai-pm` | `docs/architecture/server-execution-management/adr-sem-26-owner-reaffirmation-multi-run-2026-12-16.md` | Owner reaffirmation of same-Computer concurrent Task/Run admission | Reconciled with DEV-DECISION-008 and central Workspace Lifecycle Design. Source blob `20aaed6eef687c85f33bf7abfbaeaf829afdbdbb`; current source tree baseline `master@a439adda81641dc140eee01c7d8e6cc9c559676e`. Historical WSS transport wording is not adopted; provider protocol reconciliation remains pending. | MIGRATED |
| `Idevance/ai-pm` | PA-06, PA-07 Task/Run orchestration, PA-07 Agent Team/Runtime, `00-design-principles.md`, `ai-pm-five-stage-business-architecture-v1.md` | Product/system architecture baselines | Partial rewrite published in [AI-PM Product and System Architecture Baseline V1](../architecture/IDEVANCE-AI-PM-PRODUCT-AND-SYSTEM-ARCHITECTURE-BASELINE-V1.md). Source statuses and blob SHAs recorded in the document. Detailed PA-07 implementation contract and source sections remain to be reviewed. | PARTIAL_MIGRATION |
| `Idevance/ai-pm` | `docs/product/ai-pm-ai-collaboration-workspace-v1.md` + `docs/ui/ai-collab/smark-pm-aic-95-decision-record-v1.md` | Approved-with-conditions UI baseline; DR-C1…C8 confirmed | Rewritten in [AI Collaboration Workspace Interaction Baseline V1](../designs/AI-COLLABORATION-WORKSPACE-INTERACTION-BASELINE-V1.md). Figma prompt packs, detailed page specs and implementation evidence remain local migration items. | PARTIAL_MIGRATION |
| `Idevance/ai-pm` | `docs/architecture/ai-pm-architecture-principles.md` | 1,847-line V2 AI-led architecture; mixed principle, proposal and technical detail | Trust-model language conflicts with later DR-C2 protected formal human-approval rules; document contains mixed-age design content. See [AI-PM migration review](reviews/AI-PM-PRODUCT-AND-ARCHITECTURE-MIGRATION-REVIEW-2026-12-16.md). No wholesale migration. | CONFLICT_BLOCKED |
| `Idevance/ai-pm` | `docs/architecture/ai-pm-hybrid-workspace-design.md` | Hybrid Workspace product/UI/runtime design | Key sections scanned; contains older approval/runtime assumptions and overlaps the migrated UI baseline. Requires full section-by-section review before migration. | IN_REVIEW |
| `Idevance/ai-pm` | `docs/architecture/ai-pm-multi-repo-model-v1.md` | Multi-repository Task/Workspace/Worktree model | Key sections scanned; reconcile Task-scoped wording with central per-Run Attempt Workspace lifecycle and D2 parallel execution. | IN_REVIEW |
| `Idevance/ai-pm` | `docs/architecture/ai-pm-mcp-executor-positioning-v1.md` | Historical Executor/MCP task execution proposal | Contains legacy task-claim, Task content and Workspace assumptions that conflict with current TaskId-only Harness bootstrap and SEM/Runner/MCP boundary. See migration review. | CONFLICT_BLOCKED |
| `Idevance/ai-pm` | `docs/architecture/server-execution-management/` (12 substantive docs reviewed; 24 files total) | SEM architecture, lifecycle, security, protocol and implementation evidence | Partial migration review published in [AI-PM SEM Architecture Migration Review](reviews/AI-PM-SEM-ARCHITECTURE-MIGRATION-REVIEW-2026-12-16.md). Core safety/resource admission/D2 semantics align; WSS data-plane, PromptBody relay and Harness MCP credential assumptions are blocked pending central protocol/identity reconciliation. Remaining SEM files still require individual review. | PARTIAL_MIGRATION |
| `Idevance/ai-pm` | KB/PC/ProjC architecture family: `knowledge-services/kb-pc-independent-services-architecture-v1.1.md`, `four-domain/authority-matrix-v1.md`, `four-domain/decision-register-v1.md`, `four-domain/object-registry-v1.1-projc-addendum.md`, `product-cognition/pc-01b/*`, `pc-phase1-domain-model-baseline-v1.md`, `product/pc-kb-operation-v1.md` | Cognition domain ownership, data model, governance, implementation evidence and retrieval | Reviewed selected key documents; existing central `docs/cognition/{kb,product-cognition,project-cognition}.md` remain canonical. See [KB/PC/ProjC migration review](reviews/AI-PM-KB-PC-PROJC-ARCHITECTURE-MIGRATION-REVIEW-2026-12-16.md). Retrieval and PC-01B detailed models remain in review; implementation audits stay local. | PARTIAL_MIGRATION |
| `Idevance/ai-pm` | `docs/architecture/knowledge-services/ai-pm-markdown-knowledge-space.md` | V2 Markdown/PageIndex knowledge authority design | Claims automatic formal knowledge finalization that conflicts with current DR-C2 mandatory human confirmation for protected formal Knowledge. Do not migrate wholesale; see KB/PC/ProjC migration review. | CONFLICT_BLOCKED |
| `Idevance/ai-pm` | `docs/architecture/knowledge-services/pc-kb-retrieval-technical-design-baseline-v1.md` | Cross-domain retrieval design baseline V1.1 | Unique retrieval decisions require separate central Retrieval Architecture Baseline after complete decision/evidence review; do not merge into cognition ownership document. | IN_REVIEW |
| `Idevance/ai-pm` | `docs/architecture/pa-07-implementation/*`, `pa-08-implementation/*`, `docs/audit/**`, `docs/acceptance/**` | Implementation evidence, audits and acceptance records | Retain implementation-specific evidence locally; centralize only concise summaries and indexes with exact commit/test references. | NOT_REVIEWED |

| `Idevance/ai-pm` | `docs/architecture/engineering-lifecycle-policy.md` and root `AGENTS.md` references | Engineering policy | Consolidate project-level policy centrally; keep local AI-PM-specific commands and test instructions local. | IN_REVIEW |
| `Idevance/sem` | `docs/architecture/SEM-AUTHORITY-BOUNDARY-AND-EXECUTION-MESSAGE-MODEL.md` | Cross-repository authority model, execution flow, security and transport proposals | Reviewed against the central execution boundary. Do not wholesale migrate: conflicts include prompt relay vs TaskId-only bootstrap, delegated per-execution grant proposal vs unresolved simpler internal identity direction, and mixed HTTP/HTTPS/WSS transport statements. See [migration review](reviews/SEM-AUTHORITY-BOUNDARY-DOCUMENT-MIGRATION-REVIEW-2026-12-16.md). | CONFLICT_BLOCKED |
| `Idevance/sem` | `docs/architecture/**` (remaining documents), `docs/protocol/**`, `docs/integration/**` | Provider architecture, protocol proposals, implementation design and evidence | Centralize behavioral contracts and cross-repository architecture; keep provider-owned schemas, SDK details, implementation evidence and runbooks local with central links. | NOT_REVIEWED |
| `Idevance/window-runner` | `docs/architecture/**`, `docs/decisions/**`, `docs/protocol/**`, `plan.md` | Platform-specific design, decisions, protocol client details and implementation plan | Migrate project-level decisions/design; retain Windows-specific implementation and test instructions locally. | NOT_REVIEWED |
| `Idevance/linux-runner` | `docs/architecture/**`, `docs/protocol/**`, `plan.md` | Platform-specific design, protocol details and implementation plan | Migrate project-level decisions/design; retain Linux-specific implementation and test instructions locally. | NOT_REVIEWED |
| `Idevance/mcp` | `docs/architecture/**`, `docs/security/**`, `docs/protocol/**` | MCP architecture, identity/security model, upstream contracts and open decisions | Migrate project-level MCP semantics and security decisions; retain MCP provider schemas, implementation evidence and local runbooks. | NOT_REVIEWED |

## First migration batch

1. Reconcile AI-PM ADR-SEM-26 with DEV-DECISION-008 and the central Workspace Lifecycle Design amendment. This is a bounded cross-reference task; it does not migrate every SEM ADR.
2. AI-PM documentation tree inventory completed (1,261 files); first PA-06/PA-07/five-stage and AI Collaboration Workspace rewrites published. Continue with SEM, Knowledge Services, multi-repo/Workspace and remaining product/UI families using the review report.
3. Inventory SEM protocol and architecture documents; distinguish provider implementation facts from cross-repository behavioral contracts.
4. Inventory Windows and Linux Runner design/plan documents; remove stale single-slot wording only through central supersession references and evidence-backed local updates.
5. Inventory MCP design/security documents and reconcile the current internal-team identity direction only after its exact owner decision is recorded centrally.

## Migration record requirements

For each migrated document, add a row or a linked migration report containing:
- source repository, path, branch and exact commit SHA;
- source status, owner/date and intended scope;
- central destination and rewrite disposition;
- decisions/requirements/protocol IDs affected;
- conflicts, unresolved questions and evidence checked;
- local pointer update and verification result.

Do not delete source documents. Do not upgrade Draft/Proposed material to Approved through migration.
