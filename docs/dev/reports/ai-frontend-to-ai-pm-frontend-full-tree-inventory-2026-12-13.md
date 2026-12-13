# `ai-frontend` → `ai-pm-frontend` 全量迁移盘点（2026-12-13）

## 结论

**全量前端源码的路径迁移已经基本完成，不需要把 1,230 个文件重新复制一遍。** 当前 `Idevance/ai-pm-frontend` 已包含 PR #55 指定源快照中 `ai-frontend/` 的全部 1,230 个文件路径；其中 1,190 个文件的 Git blob SHA 完全相同，40 个同路径文件存在内容差异，目标仓库另有 40 个前端专属文件。

因此，后续工作的正确表述是：**完成全量迁移的差异核对与契约收敛**，不是重新搬运整个目录，也不是只处理 TEAM-COLLAB 的 17 个核心差异。

## 1. 精确基线

| 项目 | 精确基线 |
|---|---|
| 源仓库 | `Idevance/ai-pm` |
| 源快照 | `3b77345739ae92ae43459f151d8026ccc079e078` |
| 源路径 | `ai-frontend/` |
| 目标仓库 | `Idevance/ai-pm-frontend` |
| 目标分支 | `main` |
| 目标 HEAD | `6fccd56be681adbe5b63442adf475a9711846598` |
| 比较方式 | Git tree recursive + 相对路径与 Git blob SHA 比较 |
| Tree 截断 | 源、目标均未截断 |

本报告是静态 Git 对象盘点，不代表运行时兼容、构建通过或 API 契约已经兼容。

## 2. 全量文件统计

| 指标 | 数量 | 含义 |
|---|---:|---|
| 源 `ai-frontend/` 文件 | **1,230** | 源快照完整 blob 数 |
| 目标仓库文件 | **1,270** | 目标 main 完整 blob 数 |
| 同路径且 blob 完全相同 | **1,190** | 已逐字节保持相同 |
| 同路径但 blob 不同 | **40** | 需要逐项审查差异 |
| 源文件在目标中缺失 | **0** | 没有发现路径缺失 |
| 目标独有文件 | **40** | 目标仓库新增能力，必须保留并单独维护 |

1,190 / 1,230 = **96.75%** 的源文件与目标仓库同路径、同 blob。源树 1,230 个文件均在目标仓库找到同路径对应项。

## 3. 40 个内容不同的同路径文件

以下文件不是“缺失文件”，而是目标仓库已经有对应路径，但内容与源快照不同。必须在目标仓库当前架构中审查差异，不得直接覆盖。

```text
.gitignore
.npmrc
AGENTS.md
README.md
build/release-guard.ts
e2e/flow/global-setup.ts
e2e/flow/stack.ts
e2e/p0/global-setup.ts
e2e/p0/helpers.ts
e2e/pa07/jwks-server.mjs
e2e/team/global-setup.ts
e2e/team/stack.ts
locales/en/s01/project-create.yaml
locales/en/settings.yaml
locales/en/team/products.yaml
locales/zh-CN/s01/project-create.yaml
locales/zh-CN/settings.yaml
locales/zh-CN/team/products.yaml
package.json
packages/contracts/README.md
playwright.chain.config.ts
playwright.config.ts
playwright.flow.config.ts
playwright.p0.config.ts
playwright.p1.config.ts
playwright.team.config.ts
src/api/pm.ts
src/api/products.ts
src/api/projects.ts
src/entry.ts
src/router/index.ts
src/views/project/create/ProjectCreateView.test.ts
src/views/project/create/ProjectCreateView.vue
src/views/project/list/ProjectListView.vue
src/views/project/settings/SettingsProjectGeneralView.vue
src/views/project/settings/SettingsProjectMembersView.vue
src/views/settings/team/products/ProductCreateView.test.ts
src/views/settings/team/products/ProductCreateView.vue
src/views/settings/team/products/ProductsListView.test.ts
src/views/settings/team/products/ProductsListView.vue
```

其中 TEAM-COLLAB 相关差异集中在 Project 创建、Team Product、项目归属展示和 API 类型。此前准备报告中的“17 个核心文件”是这一轮契约移植范围，不是全量前端迁移的总文件数，也不是目标仓库缺少这些路径。

## 4. 目标仓库独有的 40 个文件

这些文件不在源树中，属于目标仓库新增或独立化后的内容。迁移审查必须保留，不能用旧源目录覆盖：

```text
.dockerignore
.github/workflows-paused/frontend-ci.yml
Dockerfile
REPOSITORY-BOUNDARY.md
build/release-guard.test.ts
docs/architecture/ADR-FE-001-frontend-independent-interaction.md
docs/architecture/FSR-api-mock-coverage-and-reset-design.md
docs/architecture/FSR-phase1-current-state-audit.md
docs/architecture/frontend-simulation-runtime.md
docs/reports/independent-repository-audit-2026-12-12.md
e2e/fsr-standalone/connected-isolation.spec.ts
e2e/fsr-standalone/task-core.spec.ts
locales/en/fsr.yaml
locales/zh-CN/fsr.yaml
playwright.fsr-connected.config.ts
playwright.fsr.config.ts
scripts/audit-fsr-bundle.mjs
scripts/check-i18n-hardcode.js
scripts/check-i18n-namespace.js
scripts/check-prism-tokens.js
scripts/i18n-hardcode-baseline.json
scripts/sync-vditor-assets.js
src/fsr/fsr-routes.ts
src/fsr/runtime/create-runtime.ts
src/fsr/runtime/mode.test.ts
src/fsr/runtime/mode.ts
src/fsr/runtime/provider-wiring.test.ts
src/fsr/task-core/api-provider.test.ts
src/fsr/task-core/api-provider.ts
src/fsr/task-core/contracts.ts
src/fsr/task-core/errors.ts
src/fsr/task-core/mock-provider.test.ts
src/fsr/task-core/mock-provider.ts
src/fsr/task-core/scenario.test.ts
src/fsr/task-core/scenario.ts
src/fsr/task-core/task-transition.test.ts
src/fsr/task-core/task-transition.ts
src/fsr/task-core/use-cases.ts
src/fsr/views/TaskCoreView.test.ts
src/fsr/views/TaskCoreView.vue
```

## 5. 后续执行规则

1. **源树定位**：把 `3b77345739ae92ae43459f151d8026ccc079e078:ai-frontend/` 作为本次迁移的完整历史源快照；即使后续 PR #55 合并时旧目录从后端仓库消失，仍以该 commit SHA 追溯。
2. **不重复搬运**：不得把 1,230 个文件整体覆盖到 `ai-pm-frontend`。
3. **逐项审查 40 个差异文件**：区分源端新增业务行为、目标端独立化改造、后端契约变化和纯环境/配置差异；按目标仓库当前结构合并。
4. **保留 40 个目标独有文件**：尤其是 FSR、独立仓库边界、Docker、CI 暂停说明和新增测试/脚本。
5. **完成 TEAM-COLLAB 契约移植**：Project 创建必须发送 `team_id`；Team Product 创建不再要求 `first_owner_principal_id`；所有授权和文案以 PR #55 最终合并契约为准。
6. **后端依赖门禁**：PR #55 合并前只做源码盘点和不依赖最终 API 的安全工作；契约相关实现以最终 backend merge SHA 为锚。
7. **验收**：完整执行目标仓库 typecheck、unit tests、lint、build；对真实后端 E2E 单独记录环境依赖和结果，不把未运行当作通过。

## 6. 关联工作

- Backend PR: https://github.com/Idevance/ai-pm/pull/55
- Frontend tracker: https://github.com/Idevance/ai-pm-frontend/issues/5
- Frontend repository: https://github.com/Idevance/ai-pm-frontend
- Prior TEAM-COLLAB preparation: https://github.com/Idevance/dev-ai-om/blob/main/docs/dev/reports/ai-pm-frontend-team-collab-port-preparation-2026-12-13.md

## 最终判定

**路径层面的全量迁移已完成（1,230/1,230 路径存在）；内容层面尚有 40 个同路径差异需要审查，TEAM-COLLAB 契约兼容尚未完成。** 在差异核对和最终后端契约验证通过前，不得宣称前端已达到 TEAM-COLLAB compatible 或 release-ready。
