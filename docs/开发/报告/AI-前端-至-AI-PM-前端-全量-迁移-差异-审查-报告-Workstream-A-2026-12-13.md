# ai-frontend → ai-pm-frontend 全量迁移差异审查报告（Workstream A，2026-12-13）

- Status: **Draft — 审查证据报告（只读审查，未做任何代码/配置修改）**
- 审查类型: Workstream A（全量迁移核对；不依赖 PR #55 合并）
- 触发: `Idevance/ai-pm-frontend#5`「Workstream A — full migration audit」执行简报
- 执行会话: dev-ai-om Project Control Session（ZCode Agent，2026-12-13）
- 本文件当前位于 `docs/reports/`（按执行简报指定路径，**未提交**）；按 AGENTS.md §6，归档至 `docs/dev/reports/` 需经文档维护者主线工作流。

---

## 1. 审查基线

| 项目 | 值 | 核对方式 |
|---|---|---|
| 源仓库 / 源快照 | `Idevance/ai-pm` @ `3b77345739ae92ae43459f151d8026ccc079e078`，路径 `ai-frontend/` | 该 SHA 即 PR #55（`feat/team-wide-collaboration-greenfield`）HEAD；本地检出 `C:\projects\ai-pm` 恰在该 commit，`git fetch` 后复核存在 |
| 目标仓库 / 基线 | `Idevance/ai-pm-frontend` `origin/main` @ `6fccd56be681adbe5b63442adf475a9711846598` | 2026-12-13 重新 `git fetch origin --prune` 后实测，与历史基线一致、**未漂移** |
| 验证运行树 | 本地检出 HEAD `8fc62785392cc211c1cd54cb7c249352735c8906`（分支 `feat/fsr-standalone-e2e-acceptance`） | `tree(8fc6278) = tree(6fccd56) = cd27f7f39c2431c08b02515b8f5a35740b9c975a`（实测相等）→ 验证运行内容与 `origin/main` **零差异**；未改动用户检出 |
| 审查时间 | 2026-12-13 | — |
| 参考文档 | 全量迁移盘点 + TEAM-COLLAB 准备报告（均按 `dev-ai-om origin/main@89fcf94` 版本读取）+ Issue #5 全文 | 见文末关联 |
| 方法 | Git plumbing（`ls-tree -r` / `cat-file` / blob SHA 逐对比较）+ Python difflib 归一化 EOL 后逐文件 diff + `git grep` 调用链取证 + 目标仓库真实命令运行 | 全程只读；未修改两仓库任何文件、未提交、未建 PR |

环境：Windows 10.0.26300 / Git Bash；Node v24.16.0；pnpm 11.29.1（`packageManager` 钉定）；Playwright `channel=msedge` headless；内部 Verdaccio `http://10.1.1.12:14873/`。

## 2. 全量文件统计（本轮重算）

| 指标 | 本轮实测 | 历史盘点 | 一致 |
|---|---:|---:|---|
| 源 `ai-frontend/` 文件 | 1,230 | 1,230 | ✓ |
| 目标仓库文件 | 1,270 | 1,270 | ✓ |
| 同路径同 blob | 1,190 | 1,190 | ✓ |
| 同路径不同 blob | **40** | 40 | ✓ |
| 源路径在目标缺失 | **0** | 0 | ✓ |
| 目标独有文件 | **40** | 40 | ✓ |
| Git mode 差异（同 blob） | 0 | （未记） | — |

补充事实：40 个差异全部为**真实内容差异**（EOL 归一化后 0 个纯换行符差异，双侧均无 CRLF 行）。40 文件清单与历史盘点逐项吻合；差异清单与逐对 blob SHA 存档于审查工作区 `tmp-migration-audit-20261213/tree-diff.json`（源/目标 blob 全量 40 对）。

## 3. 40 个差异文件逐项审查表

### 3.1 处置汇总

| 处置 | 数量 | 文件 |
|---|---:|---|
| **Retain**（目标实现更适合独立仓库，保留） | **23** | 01–12, 19, 20, 21–26, 27, 30, 31 |
| **Port**（源端仍有价值行为待移植 → Workstream B） | **17** | 13–18, 28, 29, 32–40 |
| Adapt / Replace / Drop | 0 | —（无适用项；无任何 Drop，故无 Drop 理由义务） |

Port 的 17 个文件与准备报告 §3「17 文件不兼容清单」**完全重合**（交叉验证一致）。所有 Port 处置的实施均被 **Workstream B 门禁阻塞**（PR #55 未合并），本轮未做任何实现。

### 3.2 总表

`+`/`-` 为目标侧相对源侧的增/删行数（EOL 归一化后）。Src/Tgt blob 为 12 位缩写。

| # | 文件 | Src blob | Tgt blob | ± | 处置 |
|---|---|---|---|---|---|
| 01 | .gitignore | 037ca2be7f43 | 743a8a21d70c | +5/−2 | Retain |
| 02 | .npmrc | c7745d3fe8b7 | 08aa97834b1e | +1/−1 | Retain |
| 03 | AGENTS.md | 1069fc215e94 | c80e8d2e46e5 | +28/−8 | Retain |
| 04 | README.md | db22c8866137 | b9548ffdf33f | +66/−38 | Retain |
| 05 | build/release-guard.ts | 04a2a78fc0fa | 933ac1f2d4b8 | +127/−4 | Retain |
| 06 | e2e/flow/global-setup.ts | 65e0874062c1 | 5f76bd3e5ef5 | +14/−3 | Retain |
| 07 | e2e/flow/stack.ts | f95713724388 | fab859011a7a | +9/−7 | Retain |
| 08 | e2e/p0/global-setup.ts | 8ae0664980b3 | 2623bdbe8cad | +23/−7 | Retain |
| 09 | e2e/p0/helpers.ts | 56ebe0e171f6 | 7d016022ef68 | +5/−3 | Retain（含 R-3） |
| 10 | e2e/pa07/jwks-server.mjs | e37efbb0cbf5 | 1832fb32c293 | +6/−3 | Retain（含 R-3） |
| 11 | e2e/team/global-setup.ts | f78cce678a19 | 56f764370abf | +14/−3 | Retain |
| 12 | e2e/team/stack.ts | 6146bb5cf731 | e07c97008f38 | +8/−4 | Retain |
| 13 | locales/en/s01/project-create.yaml | 27d061a802d5 | d3cb08f2ef77 | +1/−5 | Port |
| 14 | locales/en/settings.yaml | 2e862447452d | 54a2875a8ab4 | +1/−1 | Port |
| 15 | locales/en/team/products.yaml | ef5024e30542 | 1cacf89e81c0 | +14/−13 | Port |
| 16 | locales/zh-CN/s01/project-create.yaml | 15f7e84ab6e7 | 79470ce879ec | +1/−5 | Port |
| 17 | locales/zh-CN/settings.yaml | dc5509e2a814 | bc81c7c20aa2 | +1/−1 | Port |
| 18 | locales/zh-CN/team/products.yaml | 77056b954701 | 970a882ad722 | +13/−12 | Port |
| 19 | package.json | 29c2acff270f | 336ce41d7559 | +9/−8 | Retain |
| 20 | packages/contracts/README.md | f68cf57d0483 | 970241c785f9 | +11/−8 | Retain |
| 21 | playwright.chain.config.ts | b681fed51d9a | 149abd5f1b9e | +4/−4 | Retain |
| 22 | playwright.config.ts | c43acc7b5df5 | 95fc699a8c22 | +1/−1 | Retain（含 O-2） |
| 23 | playwright.flow.config.ts | ff7d4f8da27c | 7db1c938489b | +4/−4 | Retain（含 O-2） |
| 24 | playwright.p0.config.ts | 00fcfcdbcdff | 4e122d355264 | +4/−4 | Retain |
| 25 | playwright.p1.config.ts | 1de64b8301bc | f4174c756899 | +4/−4 | Retain |
| 26 | playwright.team.config.ts | 1401a0a614d2 | 39c2d9861f24 | +4/−4 | Retain（含 O-2） |
| 27 | src/api/pm.ts | 3a0afa728fa9 | a73ca57210b5 | +4/−2 | Retain |
| 28 | src/api/products.ts | 67ac8243e612 | 6fc826416f6c | +16/−17 | Port |
| 29 | src/api/projects.ts | 7aee65263a0a | 808e3911c316 | +4/−10 | Port |
| 30 | src/entry.ts | 294fddb6407b | 334bb7046890 | +19/−2 | Retain |
| 31 | src/router/index.ts | 37e57c0592d5 | 9dd6abe9564c | +42/−0 | Retain |
| 32 | src/views/project/create/ProjectCreateView.test.ts | cd4ef25cb3e7 | 9889e5dd7831 | +2/−48 | Port |
| 33 | src/views/project/create/ProjectCreateView.vue | 6ab69790c15d | 66c37b3b816d | +6/−74 | Port |
| 34 | src/views/project/list/ProjectListView.vue | dcf3b77534f2 | 9063fdc2b13c | +3/−3 | Port（注释级） |
| 35 | src/views/project/settings/SettingsProjectGeneralView.vue | 9943e005eecf | 40abbcab23b8 | +3/−3 | Port（含 R-2 修复） |
| 36 | src/views/project/settings/SettingsProjectMembersView.vue | b4adedb936d1 | 03b0584e06ed | +2/−3 | Port（注释级） |
| 37 | src/views/settings/team/products/ProductCreateView.test.ts | 6fa878302bff | e2af6551ed4b | +63/−24 | Port |
| 38 | src/views/settings/team/products/ProductCreateView.vue | 7eab5c933b45 | 4f937940aa5e | +170/−26 | Port（含 R-2 修复） |
| 39 | src/views/settings/team/products/ProductsListView.test.ts | 50b7699a3000 | bc5826e30e84 | +2/−2 | Port |
| 40 | src/views/settings/team/products/ProductsListView.vue | 957163399f2b | 7d88248677d3 | +5/−3 | Port |

### 3.3 Retain 组逐文件记录（23 个）

共同背景：目标仓库 2026-12-12 经 `git filter-repo` 自 `ai-pm@d0182563` 提取独立（DEV-TASK-053），其后在独立仓库内完成独立化改造（提交 `d4cb871`→`1ee7227`/`73ce2b2`/`b23d87f`/`e5759f0`/`944bb44`/`3a24f66`/`66425e7`/`3ba93e0` 等，FE git log 实测）；源侧 `ai-frontend/` 则继续留在后端仓库内演进。本组差异 = 目标侧独立化改造，**源侧无任何目标缺失的业务行为**。

| # | 文件 | 差异摘要 | 影响功能 | 目标是否保持源行为 | 影响面 | 证据 | 后续建议 |
|---|---|---|---|---|---|---|---|
| 01 | .gitignore | 注释从 `../scripts/…`、`../test-case/evidence/…`（后端仓库 sibling 路径）改为仓库内路径；新增忽略 `e2e-artifacts/` | 构建/E2E 产物落点 | 是（源行为=忽略规则，语义等价） | 构建 | commit `e5759f0` | 无 |
| 02 | .npmrc | registry `http://192.168.2.12:14873/`（已死）→ `http://10.1.1.12:14873/`（现行 Verdaccio） | 依赖安装 | 是 | 构建 | Verdaccio 迁移为基础设施事实；与 Dockerfile `COREPACK_NPM_REGISTRY` 一致 | 无 |
| 03 | AGENTS.md | 目标加「仓库出处 + 7 条当前仓库边界规则」（品牌、唯一前端/后端仓库、无 sibling 依赖、CI 暂停、术语优先级、指向 REPOSITORY-BOUNDARY.md）；门禁脚本路径改仓库内 | 仓库治理文档 | 是 | 文档 | `1ee7227`、`73ce2b2` | 无（注意：其边界表述与 R-3 两处代码矛盾，见 §8） |
| 04 | README.md | 目标整体重写：边界表、命令、真实后端 E2E 前置、CI 暂停说明、Docker 用法、真源规则；源侧内容为已废弃的 PRISM 壳历史说明 | 仓库治理文档 | 是（源 README 无独有行为） | 文档 | `1ee7227`、`73ce2b2` | 无（同 R-3 注意） |
| 05 | build/release-guard.ts | 目标在源 mock 两道闸之上新增：① FSR Standalone 构建闸（任何 build mode 禁止 `VITE_FSR_MODE=standalone`，configResolved+generateBundle 双重）；② FSR 产物闸（任何 build mode 产物 chunk 禁含 `src/fsr/` 模块，豁免清单精确到 `runtime/mode.ts` 文件级）；③ `collectChunkModuleIds` 取 `moduleIds ∪ modules` 键集——修复源实现 `moduleIds ?? keys(modules)` 对**空数组 `moduleIds=[]` 不回退**的静默放行缺口 | 发布构建门禁 | 是（严格超集；且修复了源侧守卫自身缺口） | 构建 | `9c4be1d`、`01ffad1`、`7ba5d1c`；本轮 `pnpm build` exit 0（门禁静默通过）、`pnpm audit:fsr` exit 0（136 chunk 0 命中） | 无 |
| 06 | e2e/flow/global-setup.ts | 二进制来源：env 优先，或经 `AI_PM_BACKEND_REPO` 显式指向后端检出自动定位（target/release、debug，.exe/.posix 双形态）；不再假设源侧「上三级=后端仓库根」的目录布局 | E2E flow 套件 | 是 | E2E | `b23d87f` | 无 |
| 07 | e2e/flow/stack.ts | 测试签名 keys 改 `AI_PM_BACKEND_REPO` **硬性要求**（缺失即抛错）；`cwd` 同步改指后端根 | E2E flow 套件 | 是 | E2E | `b23d87f`、`1ee7227` | 无 |
| 08 | e2e/p0/global-setup.ts | 同 06 模式（pm-api/ai-pm-worker 二进制 env 优先 + 显式后端根自动定位）；policy 文件与 worker cwd 经 `BACKEND_ROOT` | P0/P1 E2E | 是 | E2E | `b23d87f`、`1ee7227` | 无 |
| 09 | e2e/p0/helpers.ts | `BACKEND_ROOT = AI_PM_BACKEND_REPO ?? resolve(HERE, "../../../ai-pm")`；keys 与 `cargo run` cwd 经其解析 | P0/P1 E2E | 是 | E2E | `b23d87f` | **R-3**：保留了隐式 sibling fallback，与边界文档矛盾（§8）；建议 Owner 裁决改硬性要求或修文档 |
| 10 | e2e/pa07/jwks-server.mjs | 同 09 模式（keys/BIN 经 `BACKEND_ROOT`，含 sibling fallback） | PA-07 E2E | 是 | E2E | `b23d87f` | 同 R-3 |
| 11 | e2e/team/global-setup.ts | 同 06 模式 | Team QA E2E | 是 | E2E | `b23d87f` | 无 |
| 12 | e2e/team/stack.ts | 同 07 模式（keys 硬性要求 env） | Team QA E2E | 是 | E2E | `b23d87f`、`1ee7227` | 无 |
| 19 | package.json | 脚本路径 `../scripts/…` → `scripts/…`；`description` 更新；**新增 `packageManager: pnpm@11.29.1`**（DEV-TASK-053 F-1，corepack 钉定）；新增 `audit:fsr`；移除 `check:viz`（指向后端仓库 `../scripts/check-viz.sh`，前端仓库无此脚本，属后端资产） | 全部脚本入口 | 是（`check:viz` 在独立仓库无实现基础，非前端能力） | 构建/工具 | `944bb44`、`3a24f66`、`4b0adf2` | 无 |
| 20 | packages/contracts/README.md | 目标明确：契约真源=后端仓库，前端仅保留生成产物、不复制第二份生成源；发布由后端管线管理 | 契约包文档 | 是 | 文档/契约边界 | `66425e7` | 无 |
| 21–26 | playwright.{chain,config,flow,p0,p1,team}.config.ts（6 个） | 证据输出从后端仓库 `../test-case/evidence/<suite>/` 改本仓库忽略目录 `e2e-artifacts/<suite>/`；测试逻辑/端口/代理不变 | 6 个 E2E 套件报告 | 是 | E2E | `e5759f0` | O-2：22/23/26 注释把「入口脚本」写成 `e2e-artifacts/…`（实为输出目录；真实入口脚本留在后端 `test-case/evidence/`）——见 §8 附加观察 |
| 27 | src/api/pm.ts | 注释订正：`createTask` status 由过期 fixtures 词汇 `backlog` 改 `draft`（注明「2026-12-12 依 Idevance/ai-pm create_task 实现订正」） | 任务创建 API 文档 | 是（纯注释，无代码差异） | API 文档 | `3ba93e0` | 无 |
| 30 | src/entry.ts | Standalone（`DEV && isStandaloneModeDeclaration`）分支：`app.use(router)` 后 `await router.isReady()` 再 mount——首航先于挂载，杜绝 WorkspaceShell 抢跑一帧发起真实 `GET /v1/pm/projects`（2026-12-13 Standalone E2E 实测问题）；**Connected 分支时序逐字未动** | 应用启动/FSR 隔离 | 是 | 运行时入口 | `8fc6278`；本轮 FSR Standalone E2E 10/10、Connected 2/2 绿 | 无 |
| 31 | src/router/index.ts | 纯新增（+42/−0）：① `fsrRoutesReady`（仅 `import.meta.env.DEV && isStandaloneModeDeclaration(...)` 内联形态下动态 `import("@/fsr/fsr-routes")` 注册 `/_fsr` 路由；发布构建常量折叠后分支整体剔除）；② `beforeEach` 头部 Standalone 分流（`/_fsr` 免凭据放行，其余路由重定向 Task Core；Connected 零变化）。静态路由表与源完全一致（本轮实测 `path:` 90=90、`component:` 78=78） | 路由 / FSR 隔离 | 是 | 路由 | `0aaeb2e`、`e1a1673`；`provider-wiring.test.ts` 绿（unit 1632 全绿内） | 无 |

### 3.4 Port 组逐文件记录（17 个 = Workstream B 范围）

共同背景：源侧这批差异由后端仓库内 TEAM-COLLAB 前端适配提交 `7bdd8d85`（test(team-collab): fixture sweep…，`ai-pm` git log 实测）及 `de8dce21`（zh key 同步 + defined design tokens）产生，后端契约依据 = PR #55 @ `3b773457`（`migrations/0063_team_project_ownership.sql` 等）。**方向判定：目标侧为旧契约（P4-ORG Owner-only），源侧为新契约（TEAM-COLLAB Team-wide）**——不迁移则 PR #55 合并后 Project 创建必败（缺必填 `team_id`）。实施被 WS-B 门禁阻塞，本轮零实现。

| # | 文件 | 差异摘要 | 影响功能 | 目标当前行为 vs PR #55 契约 | 影响面 | 证据 | 后续建议（WS-B） |
|---|---|---|---|---|---|---|---|
| 13 | locales/en/s01/project-create.yaml | 源有 `teamLabel/teamPlaceholder/teamHelp/teamRequired` + `ownerHelp` TEAM-COLLAB 措辞；目标缺这 4 键 | Project 创建文案 | 缺键 → Team 选择器无文案 | i18n | diff 13 | 随 #33 一并移植 |
| 14 | locales/en/settings.yaml | `project.general.authNote`：源=「成员资格是责任记录（TEAM-COLLAB），读取协作跟随 owning Team」；目标=旧 P4-ORG「Product Member 授权面」 | Project Members 设置文案 | 文案与 PR #55 语义不符 | i18n | diff 14 | 移植源文案 |
| 15 | locales/en/team/products.yaml | 源：`emptyHint`/`discoveryDetail` Team-wide 措辞、`identityTeamMemberCreator`、`identityAuthorityShared`、两步流 `stepConfirmShort`（删 `stepOwner/stepOwnerTitle`）、review 措辞「创建人即初始 Owner」 | Team Product 全部文案 | 目标为 Owner-only 三步流文案 | i18n | diff 15 | 移植源键集；增补测试要求的新状态键 |
| 16 | locales/zh-CN/s01/project-create.yaml | 同 13（zh） | 同 13 | 同 13 | i18n | diff 16 | 同 13 |
| 17 | locales/zh-CN/settings.yaml | 同 14（zh） | 同 14 | 同 14 | i18n | diff 17 | 同 14 |
| 18 | locales/zh-CN/team/products.yaml | 同 15（zh）；另目标 zh 文件残留英文 `identityTeamMember: Team Member`（源已修正为「团队成员」） | 同 15 | 同 15 | i18n | diff 18 | 同 15 |
| 28 | src/api/products.ts | 源 `CreateProductBody = {name, description?}`（**无 `first_owner_principal_id`**）；错误码表含 `team_member_required`；`createProduct/listProducts/fetchProduct/listProjectProducts/listProductTasks` 注释为 Team-wide 口径。目标=旧契约：body 含 `first_owner_principal_id`、`team_owner_required`、Product-Member 读口径 | Team Product 创建/读取 | **类型级不兼容**：多传字段（serde 忽略不致 500，但违反契约且掩盖创建者语义）；注释口径全部过时 | API 契约 | diff 28；准备报告 §2.3/§2.4 | 删 `first_owner_principal_id`；错误码表/注释按合并后后端订正 |
| 29 | src/api/projects.ts | 源 `createProject` body **必填 `team_id`**；`ProjectInfo` 含 `team_id`；PATCH/close/reopen 注释改 owning-Team 守卫口径。目标=无 `team_id`、旧守卫注释 | Project 创建/详情/生命周期 | **致命不兼容**：缺 `team_id` → axum Json 提取器拒绝（400/422 非业务错误），PR #55 后创建必败 | API 契约 | diff 29；准备报告 §2.1（bootstrap.rs:289-320 资格核验） | `createProject` 增必填 `team_id`；`ProjectInfo.team_id`；注释按合并后契约 |
| 32 | src/views/project/create/ProjectCreateView.test.ts | 源：`fetchTeamContext` mock + 「携带 owning team_id」断言 + 「无 Team 成员行时提交被阻断」用例（目标缺全部 Team 分支覆盖） | Project 创建测试 | 4 例不覆盖 Team 分支；成功用例与 PR #55 必败 | 测试 | diff 32；准备报告 §4.7 | 按 WS-B 十二项重写（含零团队 spy 零调用断言；`first_owner` 负断言在 Product 侧） |
| 33 | src/views/project/create/ProjectCreateView.vue | 源：Team 选择器（单队自动选定、多队显式选择、零队 `teamRequired` 阻断不发请求）+ 提交恒带 `team_id` + `useTeamStore` 装配 + 对应样式；目标=无 Team 概念 | Project 创建（S01-02） | 与 PR #55 不兼容（提交必败）；用户可见功能=旧单仓语义 | 视图/路由可达（路由同注册） | diff 33；依赖 `src/api/team.ts`、`stores/team.ts`（双侧同 blob，实测 `7e0fb349…`/`94310ce6…`，**移植无新增依赖缺口**） | 按准备报告 §4.3 实施（零团队 Alert 分支为其增强项，源实现为基线） |
| 34 | src/views/project/list/ProjectListView.vue | 注释级：删除/归档守卫说明由「Product Owner」改「owning Team Owner」 | 项目列表文档注释 | 注释与 PR #55 不符（零运行时影响） | 注释 | diff 34 | 随 WS-B 文案订正 |
| 35 | src/views/project/settings/SettingsProjectGeneralView.vue | 注释级 + **CSS 一行**：源 `border-color: var(--ws-color-danger-border)`（tokens.css:55/580 **已定义**）；目标 `var(--status-danger-border, var(--ws-border))`——`--status-danger-border` 全仓库未定义（实测 0 定义），**恒回退中性边框** → 危险操作卡失去 danger 色边框（真实视觉弱化） | 项目 General 设置危险区 | 视觉回归（目标侧） | 样式 | diff 35；`git grep` 0 定义；tokens.css 实测 | 随 WS-B 移植源行（即修复 R-2 该处） |
| 36 | src/views/project/settings/SettingsProjectMembersView.vue | 注释级：成员资格语义 TEAM-COLLAB vs P4-ORG | 项目成员设置文档注释 | 注释过时（零运行时影响） | 注释 | diff 36 | 随 WS-B 文案订正 |
| 37 | src/views/settings/team/products/ProductCreateView.test.ts | 源：两步流（提交 `{name}`，创建人即 Owner）+「plain member 可进入」用例；目标：三步流（`{name, first_owner_principal_id}`）+「plain member 被重定向回列表」 | Team Product 创建测试 | 用例语义与 PR #55 全部相反 | 测试 | diff 37 | 全量重写为创建者即 Owner + 非 Owner 可进入 + 提交体负断言 |
| 38 | src/views/settings/team/products/ProductCreateView.vue | 源：两步向导、无 `isOwner` 重定向、无 First Owner 步、提交 `{name}`；目标：三步向导 + `isOwner` 重定向门控 + `listTeamMembers` 选 Owner + 提交 `first_owner_principal_id`。**另**：源 CSS `font-size: var(--ws-font-size-section)`（tokens.css:75 **已定义**），目标 `var(--font-size-section)` **未定义** → 步骤卡标题字号计算值失效（继承父级字号） | Team Product 创建（Team settings） | 与 PR #55 不兼容（提交废弃字段 + Owner-only 门控违反 Team-wide）；另有目标侧视觉回归 | 视图/样式 | diff 38；源侧修复出处 `de8dce21`（"sync zh-CN product keys … and use defined design tokens"） | 按 WS-B 实施；移植顺带修复该文件 R-2 实例 |
| 39 | src/views/settings/team/products/ProductsListView.test.ts | 「shows Create Product for plain team members too (TEAM-COLLAB)」 vs 目标「hides Create Product for plain team members」——语义完全反转 | Team Product 列表测试 | 用例与 PR #55 相反 | 测试 | diff 39 | 反转重写 |
| 40 | src/views/settings/team/products/ProductsListView.vue | 源：Create 按钮**无** `v-if="isOwner"`（所有 active 成员可见）+ `authority` 脚注恒 `identityAuthorityShared`；目标：`v-if="isOwner"` 门控 + Owner/Member 分化脚注 | Team Product 列表创建入口 | 与 PR #55 Team-wide 授权矛盾 | 视图 | diff 40 | 移除 Owner-only 门控（准备报告 §4.5；404/受限态重映射一并以合并后契约为准） |

## 4. 40 个目标独有文件保护表

**存在性：40/40 全部在 `origin/main@6fccd56` tree `cd27f7f3` 中实测存在**（§2 tree diff）。下表逐个给出作用与验证状态。运行证据汇总：7 个 FSR 单测文件在 `pnpm test:unit`（242 文件/1632 用例全绿）内执行；`pnpm build`（release-guard FSR+mock 门禁）与 `pnpm audit:fsr`（136 chunk 0 泄漏）证明 FSR 不进产物；Playwright FSR Standalone 10/10、Connected 隔离 2/2 绿。

| 文件 | 作用 | 本轮验证 | 风险 |
|---|---|---|---|
| .dockerignore | 容器构建上下文裁剪 | 在位；`docker build` 本轮 Not Run（R-6） | 低 |
| .github/workflows-paused/frontend-ci.yml | 暂停的前端 CI（65 行，含原 workflow 内容） | 在位；仓库**不存在** `.github/workflows/` 目录（实测）→ GitHub Actions 不会执行任何 workflow，暂停保护有效 | 低 |
| Dockerfile | 独立生产镜像（Node24+pnpm11 build 阶段 → nginx；仅引用仓库内文件与内部 Verdaccio；不 clone/不构建后端） | 在位；静态审读通过（层缓存、workspace 包 prepare 脚本依赖已按 DEV-TASK-053 F-1 处理）；`docker build` Not Run | 低 |
| REPOSITORY-BOUNDARY.md | 仓库边界决策 + 依赖分类 + E2E/CI 边界 | 在位；内容审读通过；**其「隐式 sibling fallback 已移除」表述与 R-3 两处代码矛盾** | 中（文档一致性） |
| build/release-guard.test.ts | release-guard 门禁单测（455 行：standalone 闸、FSR 产物闸、moduleIds 空数组回退等） | 在位；随 `test:unit` 全绿执行 | 低 |
| docs/architecture/ADR-FE-001-frontend-independent-interaction.md | 前端独立交互 ADR（PR #1 合入） | 在位 | 低 |
| docs/architecture/FSR-api-mock-coverage-and-reset-design.md | FSR API/Mock 覆盖与重置设计 | 在位 | 低 |
| docs/architecture/FSR-phase1-current-state-audit.md | FSR Phase 1 现状审计 | 在位 | 低 |
| docs/architecture/frontend-simulation-runtime.md | FSR 总体设计（343 行） | 在位 | 低 |
| docs/reports/independent-repository-audit-2026-12-12.md | 独立仓库审计报告 | 在位 | 低 |
| e2e/fsr-standalone/connected-isolation.spec.ts | Connected 隔离**负向**验收：`/_fsr` 未注册、登录墙、Mock Provider 零装配 | **本轮实测 2/2 绿**（`playwright.fsr-connected.config.ts`，:8853） | 低 |
| e2e/fsr-standalone/task-core.spec.ts | Standalone Task Core 真实浏览器验收（S1–S10：零后端调用、内存场景、刷新重置、导航/页面隔离、冲突反馈等） | **本轮实测 10/10 绿**（:8852，`VITE_FSR_MODE=standalone` dev server） | 低 |
| locales/en/fsr.yaml、locales/zh-CN/fsr.yaml | FSR 命名空间文案（en 73 行 / zh 71 行） | 在位；`check-i18n-namespace` 阶段通过（check:i18n 失败发生在后续 hardcode 阶段，与命名空间对齐无关） | 低 |
| playwright.fsr-connected.config.ts | Connected 负向套件配置（:8853，`VITE_FSR_MODE=connected`，与 Standalone :8852、真实后端 :8850 互斥） | **本轮实测运行成功** | 低 |
| playwright.fsr.config.ts | Standalone 套件配置（:8852，webServer 显式注入 standalone env） | **本轮实测运行成功** | 低 |
| scripts/audit-fsr-bundle.mjs | 产物 FSR 泄漏审计 | **本轮实测 exit 0**（136 chunk，0 命中；1 白名单观察项 `mode.ts` 路由常量） | 低 |
| scripts/check-i18n-hardcode.js | 硬编码中文门禁（含 95 条存量基线豁免） | 在位且有效——**当前红**：33 处新违规，全部位于目标独有 `src/fsr/`（R-1） | 中 |
| scripts/check-i18n-namespace.js | locale 命名空间对齐门禁 | 在位；本轮该阶段通过 | 低 |
| scripts/check-prism-tokens.js | token 单源门禁（禁裸 hex/px/ms + 未定义变量检测） | 在位且有效——**当前红**：64 处未定义变量引用（R-2） | 中 |
| scripts/i18n-hardcode-baseline.json | 硬编码存量基线（95 条） | 在位；被 check-i18n-hardcode 消费；**不含 FSR 33 条**（R-1 根因） | 中 |
| scripts/sync-vditor-assets.js | Vditor 运行时资源同步（`public/vditor/`） | 在位；`pnpm build`/`dev` 链路自动执行（build exit 0 证明可运行） | 低 |
| src/fsr/fsr-routes.ts（26 行） | `/_fsr` 路由表（由 router 动态 import，仅 standalone dev） | 在位；router/index.ts 引用；发布构建经静态折叠剔除（audit:fsr 0 泄漏实证） | 低 |
| src/fsr/runtime/create-runtime.ts | FSR Runtime 装配（getFsrRuntime，standalone-only fail loud） | 在位；provider-wiring 测试固化边界；unit 全绿 | 低 |
| src/fsr/runtime/mode.ts | 模式判定单源（`resolveFsrMode`/`isStandaloneModeDeclaration`/`standaloneNavigationTarget`；env-only 声明、fail loud `FsrModeError`） | 在位；被 router/entry/release-guard 三方复用（trim 口径单源） | 低 |
| src/fsr/runtime/mode.test.ts | 模式判定单测 | 在位；unit 全绿 | 低 |
| src/fsr/runtime/provider-wiring.test.ts | Provider 装配边界测试（connected 真 router 无 `/_fsr` 路由等） | 在位；unit 全绿 | 低 |
| src/fsr/task-core/api-provider.ts / mock-provider.ts / contracts.ts / errors.ts / scenario.ts / task-transition.ts / use-cases.ts（7 文件） | FSR Task Core 领域核：API Provider、内存 Mock Provider、契约、错误类别、场景状态机、任务状态机、用例层 | 全部在位；对应 6 个单测文件全绿（api-provider/mock-provider/scenario/task-transition/mode/provider-wiring） | 低 |
| src/fsr/task-core/*.test.ts（6 文件） | 上述领域核单测 | unit 全绿内执行 | 低 |
| src/fsr/views/TaskCoreView.vue | FSR Task Core 页面（730 行；standalone 专属） | 在位；Standalone E2E 10/10 直达验证；**其样式含 16 处未定义 `--prism-*` 变量引用（R-2 目标独有份额）** | 中（视觉） |
| src/fsr/views/TaskCoreView.test.ts | TaskCoreView 单测 | unit 全绿内执行 | 低 |

保护结论：**40/40 在位、无被旧实现覆盖迹象；FSR Standalone/Connected 隔离、独立构建边界、CI 暂停保护全部有效且本轮有新鲜运行证据。** 已识别的两个质量缺口（R-1 i18n、R-2 prism tokens）均为目标独有代码或迁移前既存内容的**门禁违规/视觉缺陷**，不构成「被迁移破坏」。

## 5. 完整功能覆盖矩阵

方法：1190 个同 blob 文件逐字节一致 ⇒ 功能差异只可能来自 40 个差异文件（§3 已逐个审查）与构建/路由可达性。路由层本轮实测静态 `path:`=90、`component:`=78 **双侧完全一致**（目标仅多 FSR dev-only 动态路由）。

| 类别 | 源 | 目标 | Δ | 结论 |
|---|---:|---:|---|---|
| 1. Routes / Router | 13 文件；90 path / 78 component | 13；90/78 | 0 | 完全一致 + 目标增 FSR dev-only 路由（审计通过） |
| 2. Views / Pages（.vue） | 247 | 247 | 0 | 无缺页；Team/Project/Products/Settings/Collaboration/Analysis/Knowledge/Dashboard 等全部同 blob 或属 §3 已审差异 |
| 3. Components | 387 | 387 | 0 | 全部一致 |
| 4. Stores / State | 10 | 10 | 0 | 全部一致（`stores/team.ts` 同 blob，WS-B 可直接复用） |
| 5. API Client / Contracts | 66+5（mock） | 66+5 | 0 | 同 blob；仅 28/29 契约差异（Port/WS-B）；`packages/contracts` 生成产物在位、真源留后端 |
| 6. Styles / Design Tokens | 6 | 6 | 0 | tokens.css 同 blob；R-2 未定义变量为**双侧共有的存量缺陷**（源 20 文件同 blob 含同样引用），非迁移丢失 |
| 7. Locales / i18n | 108 | 110 | +2（fsr.yaml×2） | 无缺失；Port 6 个为 TEAM-COLLAB 文案（WS-B）；命名空间对齐门禁通过 |
| 8. Public Assets | 121 | 121 | 0 | 完全一致（含 vditor 同步产物规则） |
| 9. Scripts | 1（shot-s01.mjs） | 7 | +6 | 源脚本保留；+6 为目标独有门禁/审计/同步脚本（§4 已逐个验证；两个门禁当前红 = R-1/R-2） |
| 10. Build / Release | vite/build/release-guard 10 | 11（+Dockerfile） | +1 | release-guard 为源严格超集且修复源侧缺口；Docker 独立构建就绪（build 未跑，R-6） |
| 11. Unit Tests（src/**） | 233 | 240 | +7（FSR） | **零删除**；vitest 实收 242 文件/1632 用例全绿（含 packages/ 2 文件） |
| 12. Playwright / E2E | 33 | 35 | +2（FSR） | 零删除；Standalone 10/10 + Connected 2/2 本轮绿；真实后端套件 Not Run（R-6） |

逐问回答：

- **原前端有哪些用户可见功能？** 登录/Team onboarding、项目全生命周期（创建/列表/详情/General/Members/关闭/重开/软删）、Team 产品（列表/创建/概览/成员/生命周期/Link）、需求/任务/审批/审计、协作与决策中心、知识库、分析报表、仪表盘、个人首页、系统设置、可视化。→ 全部 1190 同 blob + §3 已审差异承载。
- **是否有功能被隐藏、删除或弱化？** 无删除/隐藏。弱化两处（均登记）：① R-2 token 缺失致 Project General 危险卡边框中性化、ProductCreate 步骤标题字号失效（目标侧，Port 后即修复）；② TEAM-COLLAB 相关 UI 语义仍是旧契约形态（= WS-B 待办，非迁移丢失）。
- **是否有 API 调用失去对应类型或错误处理？** 无丢失；28/29 为新旧契约差异（待 WS-B 对齐），其余 API 层同 blob。
- **是否有路由、权限或状态逻辑不再可达？** 无。路由表逐项一致；权限逻辑（auth guard、session-guard、dirty-guard）同 blob；FSR 分流仅 standalone dev 生效（Connected 零变化，负向 E2E 实证）。
- **是否存在测试删除后没有替代覆盖？** 无任何删除；目标净增 7 个单测文件 + 2 个 E2E 文件。
- **代码路径存在 ≠ 可达 / 测试存在 ≠ 执行**的专项核对：S02 UI 套件当前**不可运行**（.env.development `VITE_USE_MOCK=0` 且 config webServer 未注入 mock env、无后端即失败）→ 已登记 O-1（Not Run），未计入任何通过；真实后端套件入口脚本在后端仓库（边界文档允许），本轮 Not Run。

**结论：Functional Coverage — Complete（结构层无缺口；行为级缺口 = 已显式登记的 WS-B 17 文件 + R-2 视觉弱化，无未解释项）**

## 6. 独立仓库边界审查

| # | 检查项 | 方法与证据 | 结论 |
|---|---|---|---|
| B-1 | src/ 不从后端仓库导入代码 | `git grep "apps/pm-api\|crates/\|\.\./\.\./\.\."` 于 `src/ build/ scripts/ vite.config.ts vitest.config.ts`：src/ 内全部 `ai-pm` 命中均为**注释性契约出处标注**（如 `src/api/team.ts:6`、`src/api/types.ts:2`），零导入语句；`../../../` 零命中 | **PASS** |
| B-2 | 普通 dev/unit/typecheck/build 不依赖 sibling backend checkout | package.json 全部脚本仅引用仓库内路径（19 号 diff 移除 `../scripts/…` 与 `check:viz`）；本轮在无后端进程参与下 typecheck/unit/build/FSR E2E 全部通过 | **PASS** |
| B-3 | API 交互走 HTTP / contracts 边界 | `packages/contracts` 为后端 codegen 产物（README 20 号 diff 明确真源在后端）；`.env.*` + vite 代理为 HTTP 端点配置 | **PASS** |
| B-4 | FSR Standalone 不依赖已连接后端 | `mode.ts`：standalone 仅 dev server 显式 env 启用、fail loud；TaskCore 数据面 = 内存 `mock-provider`/`scenario`；**本轮 Standalone E2E 10/10 在无后端栈下运行**（S1 断言零业务 API 调用） | **PASS** |
| B-5 | Connected 不污染 Standalone 数据/状态 | 模式单源 `mode.ts`（不接受 URL/LocalStorage 注入）；router 动态注册仅 DEV 内联条件；release-guard 双闸 + audit:fsr 产物零泄漏；Connected 负向 E2E 2/2（`/_fsr` 不可达、Mock Provider 零装配）；场景状态仅浏览器内存、每 page 独立（S10 场景隔离用例） | **PASS** |
| B-6 | 真实后端 E2E 的后端依赖为显式 opt-in | `AI_PM_BACKEND_REPO` 出现于且仅出现于 `e2e/` 4 文件 + 3 文档（实测清单）；flow/team stack 与三个 global-setup 为**硬性要求** | PASS，**例外见 R-3** |
| B-7 | R-3：隐式 sibling fallback 与边界文档矛盾 | `e2e/p0/helpers.ts:19` 与 `e2e/pa07/jwks-server.mjs:13` 保留 `?? resolve(…, "../../../ai-pm")` 同级回退；而 `REPOSITORY-BOUNDARY.md` §E2E 称「prior implicit sibling checkout fallback (`../ai-pm`) has been removed」、README 称「deliberately no implicit `../ai-pm` sibling-directory fallback」 | **矛盾确认**（仅真实后端 E2E 生效，不影响开发/构建）→ §8 P2 |
| B-8 | CI 不自动执行 | `.github/workflows/` 目录不存在（实测）；唯一 workflow 位于 `workflows-paused/` | **PASS** |

边界结论：**普通前端工作流（dev/typecheck/unit/lint/build/FSR）不依赖后端检出，独立运行能力成立（Pass）**；唯一违规点是 E2E-only 的两处隐式 sibling 回退与文档表述冲突（R-3），以及 Not Run 的容器构建（R-6，未证伪）。

## 7. 验证结果

执行树：HEAD `8fc6278`，tree `cd27f7f3` ≡ `origin/main@6fccd56` tree（逐对象相等）；Node v24.16.0 / pnpm 11.29.1；均在本机 Windows（非 CI）。

| # | 命令 | 退出码 | 计数 | 结果 |
|---|---|---|---|---|
| V-1 | `pnpm typecheck` | **0** | — | **Pass**（packages 构建 + vue-tsc --noEmit 零错误） |
| V-2 | `pnpm test:unit` | **0** | **242 文件 / 1632 用例：1632 通过，0 失败，0 跳过** | **Pass** |
| V-3 | `pnpm lint` | 1 | eslint **exit 0**；prettier --check 报 923 文件 | **Pass（带本机环境伪缺陷）**：`core.autocrlf=true` 致工作树 CRLF（`git ls-files --eol` 实测 `i/lf w/crlf`）；取 blob 原始 LF 内容 + 仓库 `.prettierrc.js` 复检 **exit 0**（留档 `eol-sample.vue` 验证）。非代码缺陷，与既往会话结论一致；修复环境项=补 `.gitattributes` 或规范 autocrlf |
| V-4 | `pnpm build` | **0** | dist 产出（136 JS chunks）；release-guard（mock+FSR 双闸）静默通过 | **Pass** |
| V-5 | `pnpm check:prism-tokens` | **1** | **64 处未定义变量引用**（`--font-size-section`×25、`--radius-card`×13、`--prism-text-secondary`×9、`--font-family-mono`×4、`--prism-surface`/`--prism-border`×3+3、`--status-danger-border`×2、`--font-size-lg`×2、`--status-danger-text`×1、`--prism-text-primary`×1、`--space-0`×1 动态拼接噪音）；其中 **16 处在目标独有 `src/fsr/views/TaskCoreView.vue`**，其余在迁移前既存同 blob 视图（源树同 blob 实测同样含 `var(--font-size-section)` 20 文件） | **Fail（R-2，门禁红）** |
| V-6 | `pnpm check:i18n` | **1** | 命名空间阶段通过；硬编码阶段：**33 处新违规，100% 位于目标独有 `src/fsr/`**（scenario 13、task-transition 9、mode 5、create-runtime 3、api-provider/contracts/errors 各 1）；另有 95 处基线豁免 | **Fail（R-1，门禁红）** |
| V-7 | `pnpm audit:fsr` | **0** | 136 chunk，禁止特征 0 命中 | **Pass** |
| V-8 | `playwright --config=playwright.fsr.config.ts` | **0** | **10/10 通过**（31.3s，:8852 standalone dev server） | **Pass** |
| V-9 | `playwright --config=playwright.fsr-connected.config.ts` | **0** | **2/2 通过**（8.3s，:8853） | **Pass** |
| V-10 | S02 UI 套件（`playwright.config.ts`，fixtures 演示态） | — | — | **Not Run**：`.env.development` `VITE_USE_MOCK=0`、config webServer 未注入 mock env、无真实后端 → 现状不可运行（O-1）。未计入任何通过 |
| V-11 | 真实后端 E2E（p0/p1/team/flow/pa07/chain） | — | — | **Not Run / Blocked**：需后端 `pm-api`/`ai-pm-worker` 二进制、后端测试签名 keys、一次性 PostgreSQL、入口脚本（后端仓库 `test-case/evidence/`）；且受 **PR #55 未合并**影响，契约敏感场景不具执行前提。未计入任何通过 |
| V-12 | `docker build` | — | — | **Not Run**（需拉取基础镜像；本轮未执行，不作为通过证据） |

## 8. 缺陷与建议清单

**P0（阻塞级缺陷）：无。** 迁移没有造成运行时功能损坏；未发现数据丢失、越权、隔离破坏或构建不可用。

**P1（确定缺陷；实施被外部门禁阻塞）**

- **R-B1 · TEAM-COLLAB 契约不兼容（= §3.4 的 17 个 Port 文件 + 扩展项）**：目标 `createProject` 不提交必填 `team_id`（PR #55 后创建必败，400/422）；`CreateProductBody` 仍提交废弃 `first_owner_principal_id`；Product 创建/入口保留 Owner-only UI 门控，与 Team-wide 授权矛盾。归属 **Workstream B**（PR #55 合并后实施），本轮不实现。**待确认依赖**：最终契约以 backend merge SHA 为锚（PR #55 独立复审 = CHANGES_REQUIRED，合并冻结中）。
- **R-B1-ext（待确认，本轮新发现）**：**源侧 TEAM-COLLAB 移植自身亦不完整**——`src/api/types.ts`（双侧同 blob `433c7aa9…`）`Project` 接口（列表/创建响应类型）**无 `team_id`**，而 PR #55 `ProjectRow`（rows.rs:36）含 `team_id`；`ProjectInfo`（projects.ts，源侧）已含。⇒ WS-B **不得机械限定 17 文件**，`types.ts` 必须并入（Issue #5 要求 5「list types expose team_id」）。此为源快照客观状态，非本轮目标仓库缺陷。

**P2（确定缺陷/矛盾；不阻塞迁移结论）**

- **R-2 · prism token 门禁红（V-5）**：64 处未定义变量引用。构成：① ~47 处为**迁移前既存**（同 blob 双侧共有，属随迁移带入的存量缺陷，涉及 21+ 文件）；② **16 处为目标独有 `TaskCoreView.vue`**（FSR 代码自身违反仓库 token 单源规则）；③ 1 处动态拼接噪音（`--space-0`）。有真实视觉影响的两处恰在 §3.4 Port 文件内（[35] danger 边框中性化、[38] 标题字号失效），Port 后即消；其余需独立整改任务。修复建议见 §9 T-A2。
- **R-1 · i18n 硬编码门禁红（V-6）**：33 处新违规全部为目标独有 FSR 运行时中文文案（错误消息/状态描述）。修复 = 迁入 `locales/{en,zh-CN}/fsr.yaml`（技术性中文可评估 `i18n-ignore` 或经 Owner 批准扩充基线）——**扩基线属政策决定，需 Owner 裁决**。
- **R-3 · E2E 隐式 sibling fallback 与边界文档矛盾（B-7）**：`e2e/p0/helpers.ts:19`、`e2e/pa07/jwks-server.mjs:13`。影响面仅真实后端 E2E；普通开发/构建无影响。修复二选一：改硬性要求 `AI_PM_BACKEND_REPO`（与 flow/team stack 一致），或修订 REPOSITORY-BOUNDARY.md/README 表述——口径需 Owner 定。

**附加观察（O-，不计级，随整改顺手处理）**

- **O-1**：S02 UI 套件休眠（V-10）：config webServer 未注入 `VITE_USE_MOCK=1`，与 FSR 套件（显式注入 env）不一致；现状无后端即不可运行。
- **O-2**：`playwright.config.ts`/`flow`/`team` 配置注释把入口脚本写成 `e2e-artifacts/<suite>/run-*.sh`（该目录实为输出目录，且仓库内无任何 `run-*.sh`，实测 `find` 0 命中）；真实入口脚本留在后端 `test-case/evidence/`（边界允许），注释表述应订正以免误导。
- **O-3**：源侧 `de8dce21`（zh/en key 同步 + defined tokens）中 zh 修正（`identityTeamMember: 团队成员`）随 [18] Port 一并带入。

## 9. 后续执行任务

| 任务 | 范围（涉及文件） | 依赖 | 验收条件 |
|---|---|---|---|
| **T-A1 · TEAM-COLLAB 契约移植（= Workstream B 实施）** | §3.4 全部 17 文件 + `src/api/types.ts`（`Project.team_id`）+ 按合并后契约需扩展的文件 | **PR #55 合并**；记录 backend merge SHA；从当时 FE `origin/main` 建分支 `feat/team-collab-frontend-port` | 准备报告 §4 九步 + Issue #5 测试 1–10 全绿；`pnpm typecheck/test:unit/lint/build` 记录在案；en/zh 逐 key 覆盖 |
| **T-A2 · prism token 存量修复** | `TaskCoreView.vue`（16 处，目标独有，不依赖后端）+ 其余 ~47 处既存文件逐文件替换为 tokens.css 已定义变量 | 无（可立即开工；与 T-A1 写边界不重叠——T-A2 不触碰 §3.4 的 [35]/[38]，该两处由 T-A1 顺带修复） | `pnpm check:prism-tokens` exit 0；视觉回归抽查（danger 卡边框、section 标题字号） |
| **T-A3 · FSR 文案 i18n 化** | `src/fsr/` 7 文件 33 处 → `locales/{en,zh-CN}/fsr.yaml`；或 Owner 批准的基线扩展 | 无（不依赖后端）；基线扩展需 Owner 裁决 | `pnpm check:i18n` exit 0；FSR E2E（V-8/V-9）复跑绿 |
| **T-A4 · E2E 后端依赖口径统一（R-3）** | `e2e/p0/helpers.ts:19`、`e2e/pa07/jwks-server.mjs:13`（改代码）或 `REPOSITORY-BOUNDARY.md`/`README.md`（改文档） | Owner 对「显式 opt-in」口径的裁决 | 代码/文档一致；边界审查 B-7 复核 PASS |
| **T-A5 · 注释与环境修正（O-1/O-2）** | `playwright.config.ts` 等注释订正；S02 套件 mock env 注入或显式标注休眠 | 无 | 注释与实际路径一致；S02 可运行或标注明确 |
| **T-A6 · 环境级验证补全** | `docker build`；真实后端 E2E p0/p1/team/flow/pa07 | 后端可用环境 + PR #55 合并后的契约冻结 | 各套件退出码/计数如实记录；未跑不得计通过 |

## 10. 最终结论

| 维度 | 判定 | 依据 |
|---|---|---|
| **Path Migration** | **Complete** | 1,230/1,230 源路径在位（0 缺失）；mode 无差异 |
| **Content Reconciliation** | **Incomplete** | 40/40 已逐文件审查并给出处置（Retain 23 / Port 17 / Adapt 0 / Replace 0 / Drop 0）；17 个 Port 待 Workstream B 实施（PR #55 未合并，门禁阻塞中） |
| **Functional Coverage** | **Complete** | 12 类矩阵无源侧缺口；路由 90/90、测试零删除；无隐藏/删除的功能；行为级差异全部显式登记（WS-B 17 文件 + R-2 视觉弱化），无未解释项 |
| **Independent Runtime** | **Pass** | B-1…B-6/B-8 PASS 且有本轮无后端运行证据（typecheck/unit/build/FSR E2E 全绿）；R-3 为 E2E-only 文档矛盾，不影响独立运行结论；docker build 未执行（不证伪） |
| **Verification** | **Partial** | V-1/2/4/7/8/9 Pass；V-3 Pass（本机 CRLF 伪缺陷已证实）；V-5/V-6 门禁红（R-2/R-1，目标侧质量缺口）；V-10/11/12 Not Run（如实标注，未计通过） |
| **Overall Migration Audit** | **Complete**（本轮审查任务完成） | 逐文件有证据的报告已产出；审查发现可全部映射到 §9 整改任务 |

**是否具备进入整改阶段的条件：具备。** T-A2/T-A3/T-A4/T-A5 可立即开工（无后端依赖、与 WS-B 写边界不重叠）；T-A1 等待 PR #55 合并与契约锚定；T-A6 依赖后端环境。迁移本身不存在未知缺口——所有「同路径不同内容」与「目标独有」均已逐项解释。

## 关联

- 跟踪 Issue: https://github.com/Idevance/ai-pm-frontend/issues/5
- Backend PR（未合并，契约锚待定）: https://github.com/Idevance/ai-pm/pull/55
- 全量迁移盘点（本报告 §2 与其逐项复核一致）: `dev-ai-om@89fcf94:docs/dev/reports/ai-frontend-to-ai-pm-frontend-full-tree-inventory-2026-12-13.md`
- TEAM-COLLAB 准备报告（§3.4/§9 的 WS-B 依据）: `dev-ai-om@89fcf94:docs/dev/reports/ai-pm-frontend-team-collab-port-preparation-2026-12-13.md`
- 审查工作区存档（脚本与原始 diff/日志，仓库外）: `C:\projects\tmp-migration-audit-20261213\`（tree-diff.json / diff-index.json / diffs\*.patch / verify-*.log）

### 覆盖限制

- 静态审查 + 目标仓库本机命令运行；未运行后端、未发起真实 API 请求、未执行容器构建与真实后端 E2E（§7 如实标注）。
- PR #55 未合并：§3.4 的契约判定以 `3b773457` 后端源码为事实源，最终以 merge commit 复核（Workstream B 前置）。
- 本报告未获任何实现授权；Port/整改任务启动需按治理流程另行授权。
