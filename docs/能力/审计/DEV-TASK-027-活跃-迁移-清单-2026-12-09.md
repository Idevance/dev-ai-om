# DEV-TASK-027 Active Migration Inventory — Pinned Baseline 2026-12-09

- Source: [Idevance/ai-pm @ 1e85c77d75cf145838f1068f3c1850fe07261f3d](https://github.com/Idevance/ai-pm/commit/1e85c77d75cf145838f1068f3c1850fe07261f3d)
- Inventory method: GitHub path search for migrations/*.sql, followed by exact-ref fetch of each result at the pinned commit.
- Verification result: **62 migration files total** — 0001_baseline.sql plus 61 numbered migrations 0002–0062.
- Version sequence: **contiguous 0001–0062; no missing versions or duplicate version numbers**.
- Runtime migration application was not executed in this inventory pass.

## 1. Correct interpretation of the count

The former DEV-TASK-027 phrase “62 migration files (0001–0062)” is numerically correct for the active directory at this pinned baseline, but its historical interpretation needs precision:

- 0001_baseline.sql is a squashed pg_dump baseline. Its header says it consolidates the historical old chain 0001–0065 (64 files, with historical 0029 absent).
- Current active migration files 0002–0062 are the post-baseline incremental chain.
- Therefore, current active directory count = 1 squash baseline + 61 post-baseline migrations = 62 files.
- Current migration number 0025 is the ProjC bootstrap, and 0037 is the ProjC FK completion. These are post-baseline migrations, not the historical old-chain 0025/0037 artifacts.

Do not describe the active directory as 62 un-squashed historical migrations. Conversely, do not call the current active file count obsolete: it is 62 at this source baseline.

## 2. Active migration files

| Version | File |
|---:|---|
| 0001 | [0001_baseline.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0001_baseline.sql) |
| 0002 | [0002_conversation_discovery_link.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0002_conversation_discovery_link.sql) |
| 0003 | [0003_conversation_context_anchor.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0003_conversation_context_anchor.sql) |
| 0004 | [0004_llm_call_record_metadata.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0004_llm_call_record_metadata.sql) |
| 0005 | [0005_conversation_interaction.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0005_conversation_interaction.sql) |
| 0006 | [0006_kb_revision_confirm_columns.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0006_kb_revision_confirm_columns.sql) |
| 0007 | [0007_relationship_owner_domain_seeds.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0007_relationship_owner_domain_seeds.sql) |
| 0008 | [0008_kb_section_index.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0008_kb_section_index.sql) |
| 0009 | [0009_pc_revision_fts.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0009_pc_revision_fts.sql) |
| 0010 | [0010_design_domain.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0010_design_domain.sql) |
| 0011 | [0011_task_plan_domain.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0011_task_plan_domain.sql) |
| 0012 | [0012_system_embedding_config.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0012_system_embedding_config.sql) |
| 0013 | [0013_task_run_event.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0013_task_run_event.sql) |
| 0014 | [0014_task_knowledge_pin.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0014_task_knowledge_pin.sql) |
| 0015 | [0015_task_schedule.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0015_task_schedule.sql) |
| 0016 | [0016_docproc_domain.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0016_docproc_domain.sql) |
| 0017 | [0017_kb_docproc_source_ref.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0017_kb_docproc_source_ref.sql) |
| 0018 | [0018_team_llm_catalog.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0018_team_llm_catalog.sql) |
| 0019 | [0019_conversation_context_item.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0019_conversation_context_item.sql) |
| 0020 | [0020_visualization_artifact.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0020_visualization_artifact.sql) |
| 0021 | [0021_ssh_key_key_type.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0021_ssh_key_key_type.sql) |
| 0022 | [0022_ssh_key_multi.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0022_ssh_key_multi.sql) |
| 0023 | [0023_repo_analysis_report.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0023_repo_analysis_report.sql) |
| 0024 | [0024_analysis_report_run_mode.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0024_analysis_report_run_mode.sql) |
| 0025 | [0025_projc_domain_bootstrap.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0025_projc_domain_bootstrap.sql) |
| 0026 | [0026_projc_formal_chain.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0026_projc_formal_chain.sql) |
| 0027 | [0027_pc_snapshot_dictionary_deprecated.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0027_pc_snapshot_dictionary_deprecated.sql) |
| 0028 | [0028_projc_object_key_unique.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0028_projc_object_key_unique.sql) |
| 0029 | [0029_cognition_revision_no_unique.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0029_cognition_revision_no_unique.sql) |
| 0030 | [0030_projc_mirror_guards.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0030_projc_mirror_guards.sql) |
| 0031 | [0031_proposal_expire_columns.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0031_proposal_expire_columns.sql) |
| 0032 | [0032_write_operation_request_fingerprint.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0032_write_operation_request_fingerprint.sql) |
| 0033 | [0033_pc_propose_identity_command.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0033_pc_propose_identity_command.sql) |
| 0034 | [0034_proposal_transition_guard.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0034_proposal_transition_guard.sql) |
| 0035 | [0035_projc_version_delete_guard.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0035_projc_version_delete_guard.sql) |
| 0036 | [0036_projc_pk_business_unique.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0036_projc_pk_business_unique.sql) |
| 0037 | [0037_projc_foreign_keys.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0037_projc_foreign_keys.sql) |
| 0038 | [0038_org_model_phase1.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0038_org_model_phase1.sql) |
| 0039 | [0039_org_model_phase2.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0039_org_model_phase2.sql) |
| 0040 | [0040_product_membership.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0040_product_membership.sql) |
| 0041 | [0041_agent_registry.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0041_agent_registry.sql) |
| 0042 | [0042_task_revision.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0042_task_revision.sql) |
| 0043 | [0043_task_dependency_conditions.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0043_task_dependency_conditions.sql) |
| 0044 | [0044_run_start_gates.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0044_run_start_gates.sql) |
| 0045 | [0045_task_product_acceptance.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0045_task_product_acceptance.sql) |
| 0046 | [0046_human_consultation.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0046_human_consultation.sql) |
| 0047 | [0047_product_link_withdraw.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0047_product_link_withdraw.sql) |
| 0048 | [0048_project_lifecycle_closed.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0048_project_lifecycle_closed.sql) |
| 0049 | [0049_product_key.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0049_product_key.sql) |
| 0050 | [0050_task_code.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0050_task_code.sql) |
| 0051 | [0051_pa05_work_item.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0051_pa05_work_item.sql) |
| 0052 | [0052_issue_risk_blocker.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0052_issue_risk_blocker.sql) |
| 0053 | [0053_device_single_active_run.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0053_device_single_active_run.sql) |
| 0054 | [0054_task_run_cleanup_claim_fencing.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0054_task_run_cleanup_claim_fencing.sql) |
| 0055 | [0055_workspace_reclamation_ledger.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0055_workspace_reclamation_ledger.sql) |
| 0056 | [0056_workspace_reclamation_bytes.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0056_workspace_reclamation_bytes.sql) |
| 0057 | [0057_workspace_reclamation_totals.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0057_workspace_reclamation_totals.sql) |
| 0058 | [0058_external_commit_adoption.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0058_external_commit_adoption.sql) |
| 0059 | [0059_discovery_round_error.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0059_discovery_round_error.sql) |
| 0060 | [0060_sem_dispatch.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0060_sem_dispatch.sql) |
| 0061 | [0061_viz_artifact_service_ref.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0061_viz_artifact_service_ref.sql) |
| 0062 | [0062_project_lifecycle_deleted.sql](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/migrations/0062_project_lifecycle_deleted.sql) |

## 3. Ledger discrepancy

The migration ledger at this source baseline documents the baseline squash and says new migrations start at 0002. However, its §0.2 current-directory table lists only through 0022, while the active migration directory continues through 0062.

The following current migration families therefore require registration/reconciliation in the ledger's current-directory section: 0023–0037 (repo analysis / ProjC / PC proposal and integrity guards), 0038–0049 (Team / Product / organization and lifecycle), and 0050–0062 (Task/Product/Work Item, workspace reclamation, external commit adoption, SEM dispatch, visualization service references and project lifecycle).

This is a documentation discrepancy, not evidence that the migrations are absent or unapplied. The source files and SQLx migrator input are the source of truth. The audit did not change the AI-PM migration ledger because this task is read-only against implementation repositories.

## 4. Migrator source and boundaries

- [pm-api startup](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/apps/pm-api/src/main.rs) invokes SQLx migration execution against the repository migrations directory.
- [Parallel development discipline](https://github.com/Idevance/ai-pm/blob/1e85c77d75cf145838f1068f3c1850fe07261f3d/docs/reference/parallel-development-discipline.md) documents compile-time migration-list behavior: adding migration files requires a rebuild of the SQLx migrator/test binaries.
- The exact source tree is pinned above. No migration was applied to any database in this inventory pass.

## 5. Verification limits

- Every one of the 61 numbered migration paths returned successfully when fetched at the pinned source SHA; 0001_baseline.sql was also fetched and verified.
- This inventory proves file presence and version sequence, not that a fresh database successfully migrates, that every migration has a corresponding passing integration test, or that a production database has applied the same chain.
- Migration semantics and DDL effects must still be reconciled with schema objects, Rust writers, API contracts and runtime state as part of DEV-TASK-027.
