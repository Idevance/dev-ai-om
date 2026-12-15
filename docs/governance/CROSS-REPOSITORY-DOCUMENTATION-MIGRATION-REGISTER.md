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
| `Idevance/ai-pm` | `docs/architecture/server-execution-management/*` (remaining documents) | Architecture, lifecycle, security, operational design and review material | Review each document; migrate approved project-level semantics to `docs/architecture/`, `docs/designs/`, `docs/security/` or `docs/dev/`; retain implementation evidence locally. | NOT_REVIEWED |
| `Idevance/ai-pm` | `docs/architecture/engineering-lifecycle-policy.md` and root `AGENTS.md` references | Engineering policy | Consolidate project-level policy centrally; keep local AI-PM-specific commands and test instructions local. | IN_REVIEW |
| `Idevance/sem` | `docs/architecture/SEM-AUTHORITY-BOUNDARY-AND-EXECUTION-MESSAGE-MODEL.md` | Cross-repository authority model, execution flow, security and transport proposals | Reviewed against the central execution boundary. Do not wholesale migrate: conflicts include prompt relay vs TaskId-only bootstrap, delegated per-execution grant proposal vs unresolved simpler internal identity direction, and mixed HTTP/HTTPS/WSS transport statements. See [migration review](reviews/SEM-AUTHORITY-BOUNDARY-DOCUMENT-MIGRATION-REVIEW-2026-12-16.md). | CONFLICT_BLOCKED |
| `Idevance/sem` | `docs/architecture/**` (remaining documents), `docs/protocol/**`, `docs/integration/**` | Provider architecture, protocol proposals, implementation design and evidence | Centralize behavioral contracts and cross-repository architecture; keep provider-owned schemas, SDK details, implementation evidence and runbooks local with central links. | NOT_REVIEWED |
| `Idevance/window-runner` | `docs/architecture/**`, `docs/decisions/**`, `docs/protocol/**`, `plan.md` | Platform-specific design, decisions, protocol client details and implementation plan | Migrate project-level decisions/design; retain Windows-specific implementation and test instructions locally. | NOT_REVIEWED |
| `Idevance/linux-runner` | `docs/architecture/**`, `docs/protocol/**`, `plan.md` | Platform-specific design, protocol details and implementation plan | Migrate project-level decisions/design; retain Linux-specific implementation and test instructions locally. | NOT_REVIEWED |
| `Idevance/mcp` | `docs/architecture/**`, `docs/security/**`, `docs/protocol/**` | MCP architecture, identity/security model, upstream contracts and open decisions | Migrate project-level MCP semantics and security decisions; retain MCP provider schemas, implementation evidence and local runbooks. | NOT_REVIEWED |

## First migration batch

1. Reconcile AI-PM ADR-SEM-26 with DEV-DECISION-008 and the central Workspace Lifecycle Design amendment. This is a bounded cross-reference task; it does not migrate every SEM ADR.
2. Inventory AI-PM architecture and product document trees, identify authoritative indexes and dependencies, then migrate by domain and status.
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
