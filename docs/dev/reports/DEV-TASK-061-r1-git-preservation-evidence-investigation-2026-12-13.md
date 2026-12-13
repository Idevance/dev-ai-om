# DEV-TASK-061 — WS-5 R-1 Git 保留证据调查报告（有界准备 · 2026-12-13）

- Date: 2026-12-13
- Task: [DEV-TASK-061](../tasks/DEV-TASK-061-ws5-content-inventory-git-preservation.md)（WS-5）· Status 保持 **Proposed · Bounded preparation authorized**（本报告不改变状态、不构成实现授权）
- Authorization: Owner 2026-12-13 有界准备指示——仅 R-1 证据调查 + 任务契约准备（只读；不做变更文件系统的测试/探针）
- Governing texts: V1.3.1 §S（blob `f96b8b4f…`，Owner 批准）；已确认契约 V0.3 blob `e16dd376…`；DEV-REVIEW-023 R-1（blob `288fc2f04e60`）
- Reviewer qualification: 独立审查会话（DEV-REVIEW-024/026/027 同会话）；咨询证据，无批准权

## 1. 检查的仓库、分支、commit

| 仓库 | 分支 | 本次核查时 HEAD（2026-12-13 `git ls-remote`） | 与历史基线关系 |
|---|---|---|---|
| `Idevance/ai-pm` | `master` | `3414acda66cee07e8936aaa8734e7ac4ebc5ebf9` | 较 `515e2d1c` 仅多 1 个 ADR 文档提交（ADR-IDE-001 批准记录，`docs/architecture/smark-pm-architecture-decisions/` 2 文件）；**全部 WS-5 相关源码 blob 重核未变**：`apps/ai-pm-runner/src/workspace.rs` `c978a05a91da`（`git rev-parse` 复核） |

Method：只读源码取证（`git grep` 全部带对照词）+ 精确文件通读。未执行任何 git 命令于真实工作区、未修改任何文件。

## 2. AI-PM Runner Git adapter 当前源码证据

### 2.1 `apps/ai-pm-runner/src/workspace.rs@ c978a05a91da`（230 行，逐段）

- L2-3 模块注释：Runner 只准备目录（fetch + detach 于 base_commit），clone/push 凭据走用户会话 git 体系。
- L26 `load_git_map`：加载 repo→local_path/url 映射。
- L48-83 `prepare_repo`：映射命中 local_path → `run_git(fetch --all --prune)`（L77）→ `run_git(checkout --detach base_commit)`（L78）；未命中但有 url → `git clone`（L72）；都没有 → fail-fast 错误（L62）。
- L121+ `run_git(dir, args, timeout)`：`tokio::process::Command::new("git")`，失败返回 `WorkspaceError`。
- 单元测试（L176/L202/L216）：仅覆盖 git-map 解析、契约仓库子集提取、workspace_env 序列化——**无任何 Git 状态盘点测试**。
- 该文件只在**工作区准备路径**被调用（`runner_loop.rs` L616 注释："工作区准备（V-05-2）：契约仓库子集 → git map → fetch + detach"）；仓库内不存在任何清理/删除路径调用它。

### 2.2 runner app 其余文件

- `main.rs`（L68/172-176/273-284）与 `runner_loop.rs`（L8/45/616-631）的 "git" 命中全部是 **git-map 配置加载与准备调用**，与保留/盘点无关。
- 全 app（src+tests）Git 保留维度词扫描（对照词非零：fetch=12、clone=87、checkout=2）：
  `stash`=0、`reflog`=0、`fsck`=0、`worktree`=0、`dangling`=0、`rebase`=0、`merge`=0、`cherry`=0、`bisect`=0、`submodule`=0、`lfs`=0、`alternates`=0。
- 结论：**当前仓库不存在任何 R-1 保留盘点能力的代码或测试**；这与 V0.3 §9 OR-03 行之外的中期对账结论一致并经本次在新 HEAD 上复现。

## 3. R-1 Git 内部状态覆盖矩阵（V1.3.1 §S 七维度）

V1.3.1 §S（`f96b8b4f…` L819-833）要求 `run_worktree` 的最小保留能力必须覆盖下列维度，或显式声明不支持并因此 retain：

| # | 维度（§S 条目） | 契约要求（可观察证明） | 当前 adapter 覆盖 | 差距 |
|---|---|---|---|---|
| S1 | tracked/staged/unstaged/untracked/ignored 内容 | 完整内容清单 + 各类处置 | **无**（准备路径只 fetch+detach，不做 status 类盘点） | 全缺 |
| S2 | 嵌套仓库、submodule、LFS 指针/对象、外部 artifact 引用 | 逐项识别并纳入 manifest | 0 命中 | 全缺 |
| S3 | 未证明已导出/推送的本地提交、远端分歧、base commit 与 HEAD 谱系 | branch ancestry 核查 + push 状态证明 | 只有 base_commit detach；无 unpushed 检查 | 全缺 |
| S4 | stash 条目（`refs/stash` + stash reflog） | stash 清单 | 0 命中（stash 在任何分支可达性之外，status 不可见） | 全缺——R-1 的原始 P1 场景 |
| S5 | reflog-only / dangling 提交对象 | `git fsck` 级盘点或声明不支持 ⇒ Unknown ⇒ retain | 0 命中 | 全缺 |
| S6 | 进行中 merge/rebase/cherry-pick/revert/bisect 状态及管理元数据 | 操作状态识别 | 0 命中 | 全缺 |
| S7 | linked-worktree 管理元数据与真实拓扑（standalone vs linked；common Git dir；对象库；refs/reflog 位置；与删除边界内/外关系） | 拓扑声明 + 在真实 common dir 评估 | 0 命中（`worktree` 一词全 app 0 次） | 全缺 |

结论：**七个维度全部为零覆盖**。当前唯一的"Git 安全"事实是准备路径的 fail-fast（克隆/取回/checkout 失败即工作区准备失败），它保护的是**任务启动**，不是**清理前的保留证明**。

## 4. 逐项差距说明（交付物 3）

1. **stash（S4）**：stash 提交不在任何分支 ref 谱系上，S3 的"未推送提交"检查天然找不到它；必须显式读 `refs/stash` 及其 reflog。当前代码无此读取。
2. **reflog-only / dangling（S5）**：`reset --hard`/amend/分支重建后，被弃提交仅存于 reflog（reflog 过期后被 gc 为 dangling）。§S 要求 fsck 级盘点，或能力声明不支持并按 Unknown ⇒ retain 处理。当前两者皆无。
3. **进行中操作状态（S6）**：`MERGE_HEAD`/`REBASE-i`/`CHERRY_PICK_HEAD`/`BISECT_LOG` 等管理文件决定工作区语义；clean `git status` 可与之并存。当前无识别。
4. **linked-worktree 拓扑（S7）**：linked worktree 的对象库/refs/`refs/stash`/reflog 位于主仓库 common dir——该位置在删除边界之内还是之外，决定 S3-S6 的检查必须在哪个目录执行、以及删除后哪些 Git 数据存活。当前代码对拓扑零感知（所有 git 调用以 mapped local_path 为 cwd）。
5. **与 V0.3 的衔接**：V0.3 §3.4 的供给证明/`resource.registered` 家族与 §9 OR-03 无 Git 维度；Git 保留证据走 V1.3.1 §4.1 gate 6 + §S 的能力声明模型——本报告确认该模型当前**无任何承载实现**。

## 5. 不可访问、未知、变化中内容的 fail-closed 映射（交付物 4）

契约层义务（已确认文本，不可削弱）：

- V1.3.1 §S 保守规则（L833）："任何未被能力声明显式覆盖的 Git 内部状态/对象库/ref-reflog 命名空间/管理元数据/拓扑边 ⇒ Unknown ⇒ retain / NotEligible"；"干净 `git status` MUST NOT 被当作无用户工作残留的证明"。
- V1.3.1 §4.1 gate 6（L67）+ V0.3 §1.2 超集条款：沉默不是放宽。
- V0.3 §4.5 / §8：部分删除、不确定 journal、缺失 receipt ⇒ NeedsReconciliation/NeedsHuman，不得靠租约过期或新消息 ID 变为可重试。

当前实现的 fail-closed 现状（如实区分）：

- **准备路径**存在局部 fail-closed：git 操作失败 → `WorkspaceError` → 工作区准备失败（fail-fast），但这是启动保护。
- **清理路径不存在**：当前仓库没有 V1 清理执行器，因此"不可访问/未知/变化中内容在删除前被拒绝"目前是**纯契约义务，无代码承载**。任何未来实现中，下列失败形态必须各自映射到 retain/Held 并留审计：git 命令非零退出/超时（Unknown ⇒ retain）、清单重扫与 Prepared digest 不一致（变化中 ⇒ 拒绝并对账）、对象库/common dir 在边界外且未证明导出（S7 ⇒ retain）、能力声明未覆盖的维度出现非空观测（Unknown ⇒ retain）。
- 该映射表是 WS-5 契约草案的验收基础（§6 AC-2/AC-3）。

## 6. 可派发的后续 Task Contract 草案（交付物 5）

> 状态：**草案**，待 Owner 审查批准后并入 [DEV-TASK-061](../../docs/dev/tasks/DEV-TASK-061-ws5-content-inventory-git-preservation.md)（或由 Owner 指示另立 Task）。按《Harness Task Dispatch Contract》§2 节结构编写；本文本不构成派发，不扩大 2026-12-13 有界准备授权。

**2.1 Task Information**
- Task ID：DEV-TASK-061（WS-5 Content Inventory and Git Preservation Capability）；Type：DESIGN + DOCUMENTATION（本阶段）；Goal `DEV-GOAL-001`；关联 DEV-REQ-002 / DEV-WI-002 / DEV-PLAN-007。
- 目标仓库：`Idevance/dev-ai-om`（文档）+ `Idevance/ai-pm`（只读源码取证，基线以派发时最新 master 为准并记录精确 commit）。
- Status / 授权来源：Owner 2026-12-13 有界准备指示；本契约需 Owner 批准后才可派发执行。

**2.2 Objective**
产出 WS-5 的**保留能力规格与能力声明模板**（Git/内容维度），使每个 `run_worktree`/`runner_execution_directory` 的保留判定可审计、可测试、fail-closed。完成证据：Owner 可审阅的规格文档 + 覆盖矩阵（对 V1.3.1 §S 七维度逐项给出"覆盖/声明不支持"）+ 验收场景映射（56-59、61、64-66 相关项）。

**2.3 Inputs and Context**
V1.3.1 §S/§4.1 gate 6（blob `f96b8b4f…`）；V0.3 blob `e16dd376…`；DEV-REVIEW-023 R-1；本调查报告（ai-pm `master@3414acda` 证据）；DEV-TASK-013 生命周期设计；D13-3（脏工作人工解决优先）/ D13-5（跨主机重建）。

**2.4 Scope / Non-goals / Risk**
- 允许：在 dev-ai-om 内撰写规格/矩阵/场景映射文档；对 ai-pm 做只读源码取证并记录精确 commit/blob。
- 禁止：修改任何实现仓库代码/Schema/API；执行任何会在真实工作区运行 git 或文件系统写操作的测试；host 操作；协议冻结；把本阶段产出当作实现完成。
- 风险：仅文档风险（可回滚）；无生产影响。
- 非目标：不实现 Git 盘点代码（属后续实现授权）；不设计 manifest wire 格式（R-9 冻结门）；不触碰 repository_mirror。

**2.5 Authorization and Safety Boundaries**
- Allowed：文档产出 + 只读取证（dev-ai-om 写权限按仓库主线规则；ai-pm 只读）。
- Prohibited：实现、迁移、测试执行、探针、host 操作、物理清理、merge/release/deployment、R-2 探针（Owner 2026-12-13 明示不授权）。
- Stop and escalate：需要新的 Owner 决策（如能力分级取舍）、证据与 OR 语义冲突、或将范围扩大到实现时——停下报告，等待指示。

**2.6 Execution Plan（建议步骤）**
1) 以 §3 矩阵为基线，为每个维度起草能力等级（covered / declared-unsupported ⇒ retain）与最小证据；2) 起草能力声明模板（含 Git 拓扑声明项：standalone/linked、common dir 位置、与删除边界关系）；3) 把 V1.3.1 场景 56-59/61 映射为可测验收场景；4) 与 WS-1 契约对齐 manifest/资格门的输入接口；5) 交独立复核。

**2.7 Acceptance Criteria（草案）**
- [ ] AC-1 V1.3.1 §S 七维度逐项有"覆盖或声明不支持"的处置，无静默缺口；
- [ ] AC-2 不可访问/未知/变化中内容的 fail-closed 映射表完备（对齐本报告 §5）；
- [ ] AC-3 每个验收场景有可观察证据定义；
- [ ] AC-4 全部引用带精确 commit/blob；
- [ ] AC-5 独立复核 PASS；
- [ ] AC-6 Owner 批准该规格为 WS-5 实现的设计基线（单独决定）。

**2.8 Evidence Requirements**
规格文档 + 矩阵 + 场景映射 + 独立复核记录；全部存 dev-ai-om 并登记于 Task 文件与 `result/DEV-TASK-061/`（产生时）。

## 7. 缺口汇总与后续建议（交付物 6/最终报告项）

| 缺口 | 影响 | 建议 |
|---|---|---|
| 七维度保留盘点零实现 | R-1 P1 数据丢失路径未被任何代码防御 | 按本报告 §6 契约推进 WS-5 规格（有界准备内）；实现需新授权 |
| 无能力声明机制承载 | fail-closed 只停留在契约文本 | 规格中定义声明模板（§6 步骤 2） |
| linked-worktree 拓扑零感知 | S3-S6 检查位置不确定 | 拓扑声明为模板必填项 |
| adapter 仅服务准备路径 | 清理路径未来从零起步 | WS-1/WS-5 契约对齐输入接口 |
| 测试无 Git 状态场景 | 无法证明任何保留行为 | 实现授权时把场景 56-59 纳入验收 |

后续任务与授权需求：① 批准 §6 契约 → WS-5 规格产出（有界准备延续）；② WS-5 实现授权（独立）；③ WS-1 契约批准（另一有界准备，进行中）；④ R-2 探针（Owner 2026-12-13 明示暂不授权，未列入）。

## 8. 证据局限

定向核查非全仓审计（未逐行读 runner app 全部测试文件正文；以词扫描+关键文件通读为限）；零命中以字面匹配为限；本报告不将准备路径的 fail-fast 冒充为清理保留能力；未执行任何测试/探针/主机操作。
