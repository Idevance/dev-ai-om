# result/DEV-TASK-137 — ProjC V1 服务实现（Idevance/congition）

- Task: [DEV-TASK-137](../../docs/开发/任务/DEV-TASK-137-ProjC-V1-服务实现-congition.md)
- 状态：**实现已交付（阶段 1）+ PROJC-CUT 草案已交付（阶段 2），待独立评审 + Owner 验收**（未标记 Completed）
- 交付日期：2026-12-24
- 执行者：DEV-TASK-137 实现代理（单会话）

## 1. 源 SHA 与基线

| 项 | 值 |
|---|---|
| 实现仓基线 | congition main `f4c0027`（136 已合入；含 cognition-fs + pc-catalog + pc-service；从 main 建 `feat/projc-service-task-137`） |
| 功能分支 | `feat/projc-service-task-137`：`2966af4`（主体：拓扑 + DomainObject + 发布协议 + 治理 + 测试） |
| 合并提交 | 待 Owner 验收后按仓库惯例（手动 squash + SSH push 先例，同 136）；**本任务未合并 main** |
| 协议草案 | `protocol/IVP-AI-PM-PROJC-CUT-001.md` **Draft 0.1.0**，blob `8b6f1926` @ commit `d62f2321`（dev-ai-om main 上，含 `protocol/catalog/README.md` 登记） |
| 设计基线 | ProjC V1 设计候选 `4f38a0c0`（批准落地 2f242ff7 版；钉定文本 e3f41c3d 为旧 blob，仅 1 行状态行差异，以批准版为准） |
| PC CUT 判例 | IVP-AI-PM-PC-CUT-001 0.1.1 blob `d3c1ea41`（未改动、未引用其状态） |
| 规模 | 25 文件，新增 crate `crates/projc-service`（+约 11.5k 行，含测试）；Cargo.lock +11 行（仅新增 projc-service 包条目，零新传递依赖） |
| 锚仓库 | ProjC 锚仓库未创建、未写入（Owner GitHub 动作；本任务未做远程创建——任务禁止） |

## 2. 验证证据

| 平台 | 范围 | 结果 | 门禁 |
|---|---|---|---|
| Windows（rustc 1.100.1） | `cargo test -p projc-service` | **92 passed / 0 failed**（单元 85 + e2e 7 + doc-test 0） | `cargo fmt -p projc-service --check` 通过；`cargo clippy -p projc-service --all-targets` 零告警 |
| Linux 容器 `10.1.1.182:8000/builder/rust:1.100.1-slim-musl-v4`，uid 1000 | `cargo test -p projc-service` | **85 + 7 passed / 0 failed** | `cargo clippy -p projc-service --all-targets -- -D warnings` 零告警；`cargo fmt -p projc-service --check` 通过 |
| GitHub Actions | 分支已 push（`origin/feat/projc-service-task-137` @ `2966af4`）；workflow 仅在 main 与 `feat/roomkit-fs-v1-task-02-read-search` 触发，本分支不触发（136 先例同：合并 push main 后运行 `51534420824`） | 待合并 main 后产出 | 工作流 `.github/workflows/roomkit-fs-unix.yml` 覆盖 `cargo test --workspace` + fmt + clippy |

Linux 容器内以 `git archive HEAD` 导出干净树（无 target/），`CARGO_HOME=/tmp/cargo-home`；e2e 7 条在容器内 0.39s 全过（真实 git 行为跨平台一致）。

## 3. 七域覆盖对照（任务 §2.2）

| 域 | 实现面（`crates/projc-service/src/`） | 测试覆盖 | 结果 |
|---|---|---|---|
| 2 锚点拓扑 | `topo/layout.rs`（冻结布局常量 + 形状机械校验）、`topo/project.rs`（Project 目录生命周期：惰性创建/open_existing 失败关闭/delete=typed `ProjectDeletionNotProvided`/O-2 大小写碰撞预检/`exact_entry_exists` 字节级命中）、`topo/writer.rs`（全仓单 Writer：`Arc<Mutex<()>>` + `session()` 唯一变更入口） | `layout` 6 + `project` 7（含碰撞/大写拒绝/删除拒绝/workspace kind）+ `writer` 2（并发序列化 overlap==0） | ✅ |
| 1 DomainObject 定义域 | `object/yaml.rs`（受限 spec-block 解析 + canonical 渲染）、`object/document.rs`（golden 六规则机械校验 + spec_version 双向 + 未知字段拒绝 + D15-4 spec+body）、`object/types.rs`（七类型 schema 表）、`object/registry.rs`（R-01 registry↔代码一致性机械校验）、`object/d15_4.rs`（环境 URL 拒绝）、`object/frontmatter.rs` | `yaml` golden 向量（正反例）、`document` 14 条（含 golden_rule/spec_version 双向/D15-4/workspace round-trip）、`types` 6、`registry` 8（含 drift 拒绝）、`d15_4` 3 | ✅ |
| 2/§5.4 版本序列与发布协议 | `publish/manifest.rs`（CAS 链字段、P-6 JCS 逐字节校验、`head_version`/`check_sequence`/`load_manifest_file`）、`publish/pipeline.rs`（freeze→decision→publish 全管线：双重校验 (a) freeze tree 可达性 (b) 序列 CAS、`parent_commit_oid`=本 Project 前一 publication commit、幂等探测先于 CAS、发布后可达性+OID 漂移校验、`rebuild_receipt`、`seed_registry`）、`jcs.rs`（JCS + 域分离 `PROJC-MANIFEST`/`PROJC-PROPOSAL`）、`gitops.rs`（CliGit：路径语境纪律、OID 校验、真实 git 6 条） | `manifest` 9、`jcs` 7、`gitops` 6；**e2e 7 条**（见 §4） | ✅ |
| 3 CUT 消费（硬前置门） | **仅草案**：`protocol/IVP-AI-PM-PROJC-CUT-001.md` Draft 0.1.0（未实现任何 CUT 消费代码——Owner 批准前禁止） | 草案 C-1…C-27 清单待实现任务消费 | 🟡 待 Owner 批准 |
| 5/6 治理与运行不变量 | `governance.rs`（`TeamAuthority` 接缝 + `FailClosedAuthority` deny-all 默认 + `require_active_human` P-13 发布前复验 + `IMPLEMENTS_SEPARATION` 常量）、`identity.rs`（ULID 铸造/大写规范/小写落盘）、`error.rs`（10 类 ErrorCategory） | `governance` 4 + `identity` 4（大小写/拒绝映射） | ✅ |
| O-14 盯守 | 两份 DRAFT 上游评审反转时的挂接面刷新——本任务范围外（读取实现任务） | — | 备案 |
| 测试（域 7） | 双平台验证见 §2；`e2e` 7 条 = 全管线/跨 Project CAS 隔离/过期 base CAS 冲突/幂等重投/篡改快照拒绝/deny-all 拒绝/跨 Project 中间发布不扰在途提案 | 92 条全绿双平台 | ✅ |

## 4. C-级用例（e2e / 单元 → 契约条款）

| 测试 | 条款 | 断言 |
|---|---|---|
| `full_pipeline_publishes_v1_with_reachable_members` | §5.4 全管线 | v1 manifest JCS 字节、canonical 对象落盘、commit needle 唯一 |
| `cas_is_isolated_per_project` | §5.4 F-2 | A 发布 v1 后 B 仍从 v1 起；A 续 v2 |
| `stale_base_conflicts_at_publish_cas` | §5.4 序列 CAS | 过期 base → `SequenceConflict`（freeze 成功、publish 拒绝） |
| `republish_is_idempotent` | §5.4 item 5 | 同 (proposal, base) 重投 → 同回执（幂等先于 CAS） |
| `tampered_frozen_snapshot_is_refused_at_publish` | §5.4 item 3 + P-5 | 快照被篡改 → 重算哈希不符拒绝 |
| `deny_all_authority_refuses_decision_recording` | P-13 fail-closed | 默认 DenyAll → `GovernanceDenied`，无 decision commit |
| `other_project_publication_does_not_disturb_an_inflight_proposal` | §5.4 parent_commit_oid | A 在途提案（base v1）经 B 两次发布后仍以 A 的 v1 publication commit 为 parent |
| `identity`（4）/ `document`（14）/ `registry`（8）/ `yaml` golden / `manifest`（9）/ `jcs`（7）/ `gitops`（6）/ `layout`（6）/ `project`（7）/ `writer`（2）/ `governance`（4）/ `d15_4`（3）/ `types`（6）+ `error`/`timeutil` | 各域 | 见 §3 |

## 5. 偏差与待裁项（未静默偏离；实现冻结披露见 `crates/projc-service/src/lib.rs`）

| # | 项 | 现状 | 需要谁决定 |
|---|---|---|---|
| DV-1 | **DomainObject 对象 fence 纪律实现冻结** | 全文件**恰好一个** fenced block 且必须为 `yaml`（body 内出现其他 fence 即拒绝）——比设计候选「正文三层分工」更严的机械边界（防止正文 fence 模糊机器权威边界）；已在 `lib.rs` 文档披露 | 评审确认或改判（放宽需改 golden rule 1 实现） |
| DV-2 | **`project_id` 形态（PROJC-CUT Q-11）** | 草案按「Project 目录名（小写 `[a-z0-9._-]`）」承载，`changed_paths` 含 `projects/<project_id>/` 前缀；未采用 ULID `project_id` | 评审 + Owner（随 PROJC-CUT 批准定案） |
| DV-3 | **registry 服务级读写的存储路径** | registry 文件由 Writer 在 writer session 内直接 `std::fs` 操作（cognition-fs Workspace 无 repo-root WorkspaceKind），机械强制 UTF-8/1 MiB 限额；LLM 文件工具永不可达（仅在 `publish.rs`/`seed_registry` 边界）；已在 `lib.rs` 披露 | 评审确认；如需统一走 Workspace 须上游 cognition-fs 扩展（任务禁止改其 API） |
| DV-4 | **manifest 写路径走 Workspace + JCS 字节复核** | manifest 文件经 Workspace（mutation permit）写入后回读复核 == JCS 字节（P-6）；原先的裸 fs 写已废除 | 评审知悉 |
| DV-5 | **`jcs.rs`/`json.rs`/`timeutil.rs`/`frontmatter.rs`/`d15_4.rs` 为 pc-service/pc-catalog 判例复制** | 复制 + 文档声明判例引用（O-12 明确不提取共享 crate；任务禁止动 pc-catalog/cognition-fs API）；projc 侧 `jcs.rs` 前缀为 `PROJC-MANIFEST`/`PROJC-PROPOSAL`（18 字节，含 NUL 分隔） | 评审知悉 |
| DV-6 | **PROJC-CUT 草案 `contract_version` 仍为 `"1.0"`（与 PC 同形）** | 本记录 §10 版本门控与 PC 一致（`"1.0"`；`"2.0"` → 400 `VERSION_UNSUPPORTED`）——**三边界同版本号**使 AI-PM 分发逻辑不分裂（形状复用），但 ProjC 边界与 PC 边界各自的契约版本号耦合 | 评审可改判；若改版号须同步 C-23 场景 |
| DV-7 | **设计基线 blob 钉定文本 e3f41c3d vs 批准版 4f38a0c0** | 设计候选当前 blob 为 `4f38a0c0`（批准落地 2f242ff7 仅改 1 行状态行）；按当前批准版为准；实现与两侧一致 | 评审知悉（同 136 先例） |
| DV-8 | **`cargo deny` 未运行** | congition 无 `deny.toml`（同 136 DV 披露）；零新增直接依赖、零新增传递 crate（Cargo.lock 仅新增 projc-service 条目） | — |

### 偏差提案（建议 Owner/评审裁定）

1. **DV-1 fence 纪律**：确认「恰好一个 fenced block 且必须为 yaml」为 DomainObject golden rule 1 的机械实现冻结；若不接受，改判为「spec block 外的 body fence 允许但必须非 yaml」，实现与 golden vectors 同步更新。
2. **DV-5 共享代码**：确认继续「复制 + 判例引用」（O-12 延后提取共享 crate）；如将来提取，先立独立任务（本任务禁止改 pc-catalog/cognition-fs API）。
3. **DV-6 版本号**：确认三服务边界共享 `contract_version` 命名空间（ProjC 与 PC 均 `"1.0"`），或改为边界独立版本号（ProjC `"1.0"` 仍可接受，语义上无冲突——**建议维持现状**：CUT 基线「三服务同摘要/同行为」要求同形契约，版本号同字面量降低 AI-PM 侧分支复杂度）。

## 6. PROJC-CUT 草案（阶段 2 交付物）

- 文件：`protocol/IVP-AI-PM-PROJC-CUT-001.md`（Draft 0.1.0，blob `8b6f1926` @ `d62f2321`）；目录登记：`protocol/catalog/README.md` 新增行。
- 七项绑定条件对照表见草案 §16（单一摘要复用 / 长期非终态 / `/projc` 路由+`service:"projc"` / 回调定位 `git_commit_sha`+`project_id`+`changed_paths` 无 anchor 维度 / `ref_kind` 扩展 / AMP-1 挂接 + Owner 排序 / `source="projc"` 命名空间隔离）。
- 相对 PC 0.1.1 的字段级差异：① 回调 §5.3 无 `anchor_kind`/`anchor_id`，以 `project_id` 替代（C-26/C-27 新增场景）；② Task 请求 §5.4 `related_refs.ref_kind` 枚举 = `cut`/`proposal`/`projc_object`/`projc_relationship`（不含 `pc_object`）；③ `service` 恒 `"projc"`；④ 路由 `/projc` 后缀；⑤ 回调 `changed_paths` 含 `projects/<project_id>/` 前缀。
- 追加登记（DEV-REVIEW-143 M-5，2026-12-24）：两项未单列差异，追加于此、既有五项条目不变——⑥ Task 请求 `product_id` → `project_id`（wire 级：PC §5.4 为可选可空 `product_id`，本记录 §5.4 为可选可空 `project_id`，并增「一仓多 Project 目录形态；不透明 string」注；DEV-REVIEW-143 §3.2 差异表 ⑥）；⑦ §5.6 域内前缀字面量 `PC-PROPOSAL`/`PC-MANIFEST` → `PROJC-PROPOSAL`/`PROJC-MANIFEST`（引述级：仅用于 ProjC 域内 proposal/manifest 哈希，从不与 `payload_digest` 比较或互换；DEV-REVIEW-143 §3.2 差异表 ⑦）。
- 待裁：Q-11 `project_id` 形态（见 DV-2）；Q-3 AMP-1 冻结时点排序（Owner，同 PC 记录 Q-3）。

## 7. 未做事项（按任务边界）

- **CUT 消费代码**：Owner 批准 PROJC-CUT 前一律未写（硬前置门；本任务止于草案交付）。
- 读取端点、O-14 挂接面刷新、ProjC 锚仓库远端创建、生产部署、ai-pm 侧消费端——全部按任务 Non-goals 未做。
- GitHub Actions CI 链接：分支已 push `origin/feat/projc-service-task-137`（`2966af4`），但工作流只在 main / roomkit 分支触发，本分支无 run；合并 push main 后产出（同 136 先例 run 51534420824）。

## 8. 独立评审材料索引

| 文件 | 用途 | 创建日期 | 来源 | 验证状态 |
|---|---|---|---|---|
| [IVP-AI-PM-PROJC-CUT-001.md](../../protocol/IVP-AI-PM-PROJC-CUT-001.md) | ProjC 边界 CUT 线路契约（Draft 0.1.0，待评审 + Owner 批准） | 2026-12-24 | DEV-TASK-137 会话 | 双平台测试 92 条（代码侧）；草案侧待评审 |
| [DEV-TASK-137 任务文件](../../docs/开发/任务/DEV-TASK-137-ProjC-V1-服务实现-congition.md) | 验收清单与状态回填 | 2026-12-24 | 控制会话 + 本归档回填 | — |
| [DEV-REVIEW-141-实现独立评审-2026-12-24.md](./DEV-REVIEW-141-实现独立评审-2026-12-24.md) | 独立实现评审（全新代理）：代码 + PROJC-CUT 草案 + 本地测试复跑 | 2026-12-24 | DEV-REVIEW-141 评审会话（独立，无实现/草案会话连续性） | **ACCEPT WITH CHANGES**（0 BLOCKER / 1 MAJOR F-1 d15_4 172.16/12 判例复制缺陷 / 4 MINOR；硬前置门核验通过——分支零 CUT 消费代码；DV-1…DV-8 逐项表态；Windows workspace 复跑全绿 92/0，Linux 未复跑披露；评审对象 congition `2966af4`、草案 blob `8b6f1926`、设计 blob `4f38a0c0`、判例 `d3c1ea41`） |
| [DEV-REVIEW-141-定向复核-2026-12-24.md](./DEV-REVIEW-141-定向复核-2026-12-24.md) | 修复轮定向复核（原评审者同会话，非独立全量）：F-1…F-5 逐项 + 越界/门检查 + 测试复跑 | 2026-12-24 | DEV-REVIEW-141 原评审会话 | **定向复核通过**（6/6 CLOSED，无新增发现；复核对象 congition `71f60b8`（d15_4 blob `c5913132`）+ 归档勘误 blob `e8b45f3b` @ `a7b4e9f3`；独立 worktree 复跑 workspace 全绿 projc-service 86+8（+1/+1 对账成立）；达 Owner 验收质量——待裁三项：DV 裁决含 DV-9 / PROJC-CUT 批准 / 锚仓库创建时点） |
| [DEV-REVIEW-143-PROJC-CUT协议草案独立评审-2026-12-24.md](./DEV-REVIEW-143-PROJC-CUT协议草案独立评审-2026-12-24.md) | PROJC-CUT Draft 0.1.0 专门独立协议评审（DEV-REVIEW-143 请求线，独立于 141 评审者）：A–F 六问 + 差异全表 + `71f60b8` 实态绑定核对 | 2026-12-24 | DEV-REVIEW-143 评审会话（独立，非草案作者/141 评审者） | **APPROVE WITH CHANGES**（0 BLOCKER / 0 MAJOR / 6 MINOR M-1…M-6：示例缺 `paths_truncated`、§13 保护句丢失、`project_id` 形态细则不全、1 MiB 理由句平移、归档差异清单补记、版本空间独立声明；七项绑定条件实态核证可绑定、DV-9 对 CUT 无冻结次序耦合；建议 M 修复轮 + 定向复核后 Owner 批准；评审对象草案 blob `8b6f1926` @ `397230ed`、判例 `d3c1ea41`、实态 `71f60b8`） |

## 9. 修复轮（2026-12-24）

DEV-REVIEW-141（blob `2968dc61`）F-1…F-5 修复轮已在实现分支续提交落地（congition `feat/projc-service-task-137` @ `71f60b8`，父 = `2966af4`，plain push 同分支、远端已核验一致；变更 7 文件 +251/−7，全部位于 `crates/projc-service`）。本节为归档勘误与处置对照；F-2 表示偏差同时登记为 **DV-9**（见 §5 偏差表延伸，详下）。

| # | 严重度 | 处置 | 修订位置（提交 `71f60b8`） |
|---|---|---|---|
| F-1 | MAJOR | **已修复**：172.16/12 第二八位组判定 `(128..191)` → `(16..=31)`（RFC 1918 = 172.16.0.0–172.31.255.255）；补成对边界测试 172.15（放行）/172.16（拒绝）/172.31（拒绝，含 .255.254 顶界）/172.32（放行）/172.128（放行），另含 172.17 与 172.16.0.15 环境地址正例。**缺陷来源备案**：经 DV-5 判例复制自 pc-service 原样带入（DEV-REVIEW-139 F-1 同款）；pc-service 源头由 136 线（`feat/pc-service-task-136-fixes`，并行修复中）协同修复，本分支不覆盖源头、两 crate 修复互不替代 | `crates/projc-service/src/object/d15_4.rs`（判定行 + `rfc1918_172_16_slash_12_boundaries`；文件 blob `c5913132`） |
| F-2 | MINOR | **已登记为 DV-9**（见下）；表示冻结（manifest 字段集随评审意见进入 Owner 验收裁定）时一并确认形态；P-11/O-13 跨语言 preimage golden vectors 按确认后形态产出 | `crates/projc-service/src/publish/manifest.rs`（`PublishedMember` 文档 + 模块文档声明） |
| F-3 | MINOR | **已登记显式边界**：两处 `require_active_human` 空租户为 V1 显式边界——DenyAll 默认下无行为风险（无任何证据可产生；提案/manifest preimage 仍绑定真实 `tenant_id`）；**authority 接线前必须传入真实租户上下文**，两处调用点已留 `TODO(authority-wiring)` 留痕（publish 侧传 `record.tenant_id`；record_decision 侧接线时须扩展接缝输入携带提案租户） | `crates/projc-service/src/publish/pipeline.rs`（模块文档边界声明 + 两处 TODO） |
| F-4 | MINOR | **已实现恢复语义**：`publish()` 在幂等探测与序列 CAS 门之前探测-调和孤儿 manifest——工作树 `versions/v<n>.json` 无对应 publication commit（needle `PROJC-PUBLISH <project> v<n> `）即判孤儿并经 Workspace revision 校验删除（DV-4 纪律保持：文件层仍是 Project 文件唯一写者）；已提交版本保留（post-commit 崩溃经幂等探测走 `rebuild_receipt`）。补 e2e `orphan_manifest_from_crash_is_reconciled_on_retry` 覆盖 ⑨ 写盘后 commit 前崩溃窗口（含缺陷前置断言：孤儿使工作树 head 虚高至 2、needle 不存在；恢复后正常发布 v2 且字节为真实 manifest） | `crates/projc-service/src/publish/pipeline.rs`（`reconcile_orphan_manifests` + publish ④½ 步）；`crates/projc-service/tests/pipeline_e2e.rs` |
| F-5 | MINOR | **三件全收口**：(a) `jcs.rs` MANIFEST_PREFIX 注释 15→18 字节（与实现及 DV-5 记载一致）；(b) `lib.rs` registry 披露措辞改为与实现一致——parse time 强制 UTF-8，≤1 MiB 不在该读路径单独强制（V1 如实披露）；(c) `find_commit_by_message` 的 `git log --grep` 补 `--fixed-strings`（needle 含 Project 目录名合法字符集中的 `.` 等正则元字符，防单字符宽化） | `jcs.rs` / `lib.rs` / `gitops.rs` |

### DV-9 登记（F-2 表示偏差）

- **项**：manifest 成员表示为**单一组合 `members` 数组 + 每项 `member_kind` 判别字段**（`"object"` | `"relationship"`，五元组 kind/id/type/path/blob_oid），与设计 §5.5 候选文本「完整对象成员数组、完整关系成员数组」（两数组）存在表示层偏差；JCS preimage 字节形态因此不同（语义等价：条目集合与每条目字段一致）。
- **现状**：已在 `manifest.rs` `PublishedMember` 与模块文档双向声明；字段集仍为 §5.5 候选形态（本就待冻结）。
- **定案时点与决定者**：manifest 字段集冻结（Owner 验收裁定）时一并确认；若改判两数组形态，preimage 与 golden vectors（P-11/O-13 义务）同步改形。评审意见倾向可接受单一组合数组（语义等价、条目级自描述），最终以 Owner 裁定为准。

### 修复轮验证证据

- 平台：Windows 本地复跑（rustc 1.100.1），worktree 检出 `feat/projc-service-task-137` @ `71f60b8` 干净树。
- `cargo test --workspace`：**全绿，0 failed**。projc-service = **86 单元 + 8 e2e + 0 doc**（较 DEV-REVIEW-141 基线 +1 单元、+1 e2e）；cognition-fs 248（2 ignored）；pc-catalog 40；pc-service 92——四 crate 同跑全绿。
- `cargo fmt --all --check` 通过；`cargo clippy -p projc-service --all-targets` 零告警。Linux 容器未复跑（与 DEV-REVIEW-141 同口径：以 Windows 复跑为主证据，CI 于合并 push main 后补强）。
- 备注：136 线并行修复占用实现仓主工作树，本修复轮在独立 worktree 检出同一分支执行；未触碰 `feat/pc-service-task-136-fixes`、pc-service crate、PROJC-CUT 草案、main 及归档其余文件（本次仅追加本节）。
