# DEV-REVIEW-143 — PROJC-CUT 协议草案（IVP-AI-PM-PROJC-CUT-001 Draft 0.1.0）独立评审

- 评审对象：`protocol/IVP-AI-PM-PROJC-CUT-001.md` **Draft 0.1.0**，blob `8b6f1926`（dev-ai-om `origin/main` @ `397230ed`）
- 对照实态：congition `feat/projc-service-task-137` @ **`71f60b8`**（只读，未 checkout、未运行构建/测试）
- 评审类型：独立协议草案评审 + 实现只读绑定核对（文档评审，不含实现验证）
- 日期：2026-12-24
- 结论：**APPROVE WITH CHANGES**（0 BLOCKER / 0 MAJOR / 6 MINOR；无线路语义缺陷；MINOR 修复轮 + 定向复核后达 Owner 可批准质量）

## 0. 独立性自述（强制披露）

本评审由全新独立代理会话执行：本会话**不是** PROJC-CUT 草案的作者（DEV-TASK-137 实现会话），**不是** DEV-REVIEW-141 实现评审者或其定向复核的参与者，与其无任何会话连续性——未共享上下文、未读取其会话记录、未受其结论预设影响。全部评审输入由本会话以 `git show origin/main:<path>`（dev-ai-om）与 `git show 71f60b8:<path>`（congition）独立实读并落临时文件阅读（规避终端中文乱码与共享检出占用），逐项核验 blob SHA 与任务书钉定值一致后才采信。congition 主检出工作树零触碰（零 checkout、零写入、零构建）；dev-ai-om 仅写入本报告与 README 索引行。

## 1. 实读输入清单（全部实读并钉住；完整 blob SHA 经 `git rev-parse` 逐一核验）

### 1.1 评审请求与治理仓输入（dev-ai-om `origin/main` = `397230ed370c4fefbf0fccdd4dd913e462efda53`；本地 HEAD 与之一致）

| 输入 | blob（完整 SHA 实测） | 实读范围 |
|---|---|---|
| DEV-REVIEW-143 评审请求 | `f6b76d880b8187f2b03e471f9762d0c735e6e4bb` | 全文（§2/§3/§4/§5 为任务书，逐项执行） |
| **评审对象** PROJC-CUT Draft 0.1.0 | `8b6f192607e915632be7c355988a4786a082f0e9` | 全文 499 行 |
| **形状判例** PC-CUT Approved 0.1.1 | `d3c1ea4161c2b9da4c42f2a08ffba0e666151c3f` | 全文 485 行 + 与草案逐节比对 |
| CUT-PROTOCOL-BASELINE-V1（行为父协议） | `8ad09c7ef54455652bf5aab6e584f4e1d362e4e4` | 全文 316 行 |
| PROTOCOL-AUTHORING-STANDARD | `55601c527ca6c67c2b3589cbb0970a48089e4a43` | 全文 247 行（§3 全部 11 小节 + §4/§7） |
| PROTOCOL-TEMPLATE | `e078b9a377da4f5bf7353c2e97b4a3aefc3584b3` | 全文 157 行（15 节结构逐节对照） |
| ProjC V1 服务设计候选（已批准） | `4f38a0c00b016572cfc796cf0263e15f26f0f4f8` | 全文 505 行（§5/§8.1/§8.2/§8.3/§10/§12-O2/O5/§13 细读） |
| IV-COG-REWRITE-001（KB 架构基线） | `91fae07797c65833661c8855f7443bb820c199b7` | §16/§16.1/§16.2 |
| DEV-决策-015 | `8122b405b130209963586a1a7892871b0fad9989` | 全文（D15-1/D15-3/D15-4） |
| DEV-决策-017 | `6e77d367e77d6ef7ece8d8c46cffb04dc70b8f83` | 全文（D17-3/D17-10） |
| DEV-REVIEW-141 实现独立评审 | `2968dc613453515e1507555ba40fddc168c85b2c` | 全文 212 行（含草案基线级核对 §3 + DV-1…DV-8 表态 §5） |
| DEV-REVIEW-141 定向复核 | `e113eeb174b98916ffff443bbc80cc05c2067fe4` | 全文 54 行 |
| result/DEV-TASK-137/README.md | `211b71b08e11b8d351cf41b81a805a5d71b69608` | 全文（§5 DV-1…DV-9 / §6 五项差异 / §9 修复轮） |

### 1.2 实现实态输入（congition @ `71f60b8fa3198c21f6fe6a8c8d65b2bfe3b3ea03`；`origin/feat/projc-service-task-137` fetch 后逐字节一致）

| 文件 | blob @ `71f60b8` | 核对点 |
|---|---|---|
| `crates/projc-service/src/topo/layout.rs` | `78995a3f9dad9e557a5a498fe9432d7780b38207` | 冻结布局常量、`ProjectDirName` 字符集、`repo_rel_path` 前缀生成 |
| `crates/projc-service/src/topo/project.rs` | `60143f91a307c96f1a1bc3fb945528b5a9018dbf` | O-2 大小写纪律、碰撞预检、删除 typed 拒绝 |
| `crates/projc-service/src/publish/manifest.rs` | `da6a34d87d62bc00a61c28ce448cc19500c8a911` | DV-9 单一组合 `members` 数组、DV-9 登记文档、字段集候选声明 |
| `crates/projc-service/src/publish/pipeline.rs` | `f863794bcbbb1c7cb6cf3f313f47eb7c0eb343eb` | freeze/publish commit needle、`verify_diff_exact`（Git diff 权威）、孤儿 manifest 调和 |
| `crates/projc-service/src/gitops.rs` | `ddee6921dd400b59a20b34e31fd69229206378ac` | `commit_staged` 返回 `sha1:`/`sha256:` 打标 OID、`diff_paths`、`--fixed-strings`、`push_once` |
| `crates/projc-service/src/jcs.rs` | `dfdb1b2ad554ef5eb4e32fabd1c9744a5449106e` | `PROJC-MANIFEST\0v1\0`/`PROJC-PROPOSAL\0v1\0`（18 字节）、无 CUT payload 摘要面 |
| `crates/projc-service/src/object/d15_4.rs` | `c59131323515e6764c2f336f56b55777187074a7` | F-1 修复后 172.16/12 判定 + 边界测试（与定向复核 blob 一致） |

分支文件清单经 `git ls-tree -r --name-only 71f60b8 -- crates/projc-service` 核验（24 文件，与定向复核 §0 一致）。

## 2. 问题 A — 撰写标准合规（最高优先）

**结论：达标。** 对 AUTHORING-STANDARD `55601c52` §3 全部 11 小节 + TEMPLATE `e078b9a3` 15 节逐节核对：

| 标准节 | 草案落点 | 判定 |
|---|---|---|
| §2 元数据（ID/名称/状态/版本/日期/负责人/参与程序/传输/模式位置/兼容策略/变更历史/一致性测试） | 文件头 14 行元数据 + §15 变更历史 | 完整；`具体责任人 TBD` 与机器可读 schema `TBD` 显式（与 PC 0.1.1 已批准形态同构——见残差注 1） |
| §3.1 交互模型 | §3（发起方/命令语义/同步响应/持久提交语义/异步性/无取消） | 完整 |
| §3.2 传输与连接 | §4（占位基址/路由表/内容类型/分帧/1 MiB·1.25 MiB·64 KiB 限制/TLS TBD/网络故障行为） | 完整 |
| §3.3 数据模型 | §5.1–§5.5 字段表（类型/必填/可空/约束/默认/未知字段/枚举演进/RFC 3339 UTC/标识符作用域/数组上限/规范+无效示例） | 完整；一处缺口 → M-3（`project_id` 无长度上限） |
| §3.4 身份权威租户 | §2/§6（双向独立 JWT、UUID=选择器非授权、租户锚、TB-004 grant 不自声明、精确 aud） | 完整 |
| §3.5 关联可观测 | §5.5/§11（X-Correlation-Id、日志字段、指标、审计、脱敏、追踪流程；完整分布式追踪显式 TBD Q-6） | 完整 |
| §3.6 错误语义 | §7（封装 + 16 错误码 × HTTP/可重试/可能已生效/调用方操作；「临时失败不得映射终态 failed」规范块） | 完整 |
| §3.7 超时重试幂等 | §8（截止时间/处理预算/退避 60 s×2 封顶 30 min 无次数上限/幂等键格式·作用域·保留 ≥180 d·≥30 d/冲突行为/「至少一次+幂等接收⇒效果一次」声明） | 完整；未声称恰好一次（符合 §3.7 禁令） |
| §3.8 顺序生命周期 | §9（ProjC 工作项状态机 + 回调投递子状态 + AI-PM 跟踪状态机，状态归属方逐一标明；终态不可重开；长期非终态规范块） | 完整 |
| §3.9 版本兼容 | §10（版本位置/门控/向后兼容与破坏性变更枚举/未知字段处理/单版本运行/弃用 TBD Q-8） | 完整 |
| §3.10 安全资源 | §4 限额 + §6.4 凭证管理面与禁止事项 + §8.5 限额理由 | 完整 |
| §3.11 示例与一致性 | §5.7 成功路径 + 无效示例；§12 C-1…C-27 待执行清单 | 基本完整；示例内部一致性一处缺口 → M-1 |
| TEMPLATE §13 发布与迁移 | §13（提供方先行冻结次序/前置条件/回滚/迁移） | 完整 |
| TEMPLATE §14 未决问题 | §14 Q-1…Q-11（各带负责人与阻塞标记） | 完整 |

**TBD 纪律**：全部 11 项 TBD 显式挂 Q-1…Q-11，无以猜测填充线路语义之处（§4 TLS、§6.1 身份字面量、§10 弃用窗口、§5.5 分布式追踪等均显式 TBD 并标明解决载体）。

**双方独立可实现性判定（事实+推断）**：草案对信封字段集、状态枚举、错误码、幂等仲裁键、投递顺序、退避参数、限额数值均给出封闭定义；提供方（ProjC 侧预留/提交/outbox/回调投递）与消费方（AI-PM 侧 `/projc` 回调/Task 接收端点）各自可据文本独立实现并据 C-1…C-27 建立契约测试。残差注：

1. **残差（同 PC 判例，不新增发现）**：机器可读 JSON Schema 制品为 TBD（随实现任务建立）；`具体责任人 TBD`。此为 PC 0.1.1 获批时的同构形态；Owner 批准时宜顺带确认提供方/消费方负责人落点（记录于 §9 批准建议）。
2. **标准 §4 Webhook 行的签名/时间戳重放窗口**：草案回调以双向 Service JWT 承载认证而非独立 HMAC 签名——与 PC 0.1.1 判例一致（详见 §6 问题 E），判例形状复用内的既有 posture，非本草案新缺口。

## 3. 问题 B — 相对 PC-CUT 0.1.1 的形状保真

**结论：归档五项差异全部真实、完整、正确落位；无 PC 线路字段/语义复制残留；另发现两处未列入归档的 wire 级差异与三处翻译级差异（详下表）；一处 PC 保护句在翻译中丢失（M-2）。**

对 `d3c1ea41`（PC）与 `8b6f1926`（PROJC）做了全文逐节比对。差异全表（每处均判定）：

### 3.1 归档五项差异（result/DEV-TASK-137/README.md §6 所列）——逐项核验为真

| # | 差异 | 草案落点 | 判定 |
|---|---|---|---|
| ① | 回调无 `anchor_kind`/`anchor_id`，以 `project_id` 替代 | §5.3 字段表（anchor 对字段不存在）+ 无 anchor 维度注（§5.3 第 3 条）+ C-27（PC 侧字段出现即 400）+ §16 第 4 行 | **有意且正确**；与设计候选 §8.1 第 4 项、§13-D5 逐字一致 |
| ② | `related_refs.ref_kind` 枚举 = `cut`/`proposal`/`projc_object`/`projc_relationship`（`pc_object` 不在枚举） | §5.4 `related_refs` 行 | **有意且正确**；依 PC §5.4 明文「KB/ProjC 绑定可扩展」的授权扩展；`pc_object` 排除为显式声明非笔误 |
| ③ | `service` 恒 `"projc"` | §5.1/§5.3 响应与回调字段行 | **有意且正确** |
| ④ | 路由 `/v1/cut/callbacks/projc`、`/v1/cut/task-requests/projc` | §4 路由表 + 互不复用注 | **有意且正确**；PC §4 明文预留的执行方式 |
| ⑤ | `changed_paths` 含 `projects/<project_id>/` 前缀 | §5.3 `changed_paths` 行 + §5.7 示例 + Q-11 | **有意且正确**；单仓多 Project 拓扑下路径须自定位到 Project（设计 §5.3 布局实态支持，见 §4） |

### 3.2 未列入归档五项的其余差异（本评审新增登记）

| # | 差异 | 草案落点 | 判定 |
|---|---|---|---|
| ⑥ | Task 请求 `product_id` → `project_id`（可选、可空；增「一仓多 Project 目录形态；不透明 string」注） | §5.4 | **有意且正确**（wire 级差异，REVIEW-141 曾归约入其比对类 ④，但归档 §6 五项未单列）→ **M-5（登记完整性）** |
| ⑦ | §5.6 域内前缀字面量：`PC-PROPOSAL`/`PC-MANIFEST` → `PROJC-PROPOSAL`/`PROJC-MANIFEST`（仅引述，非本记录字段） | §5.6 二选一理由 | **有意且正确**；实态 `jcs.rs` 18 字节 NUL 分隔前缀逐字节核验一致 |
| ⑧ | §5.3 accepted 前提明确化：publication commit（提案/决策 commit 不构成 accepted 定位）+ push 非前提 | §5.3 第 1 条 | **有意且正确**；与设计 §5.4 发布协议终态逐字对应；「ProjC 定时 push」较基线 §16「每分钟」弱化——域内细节、无线缆影响（备注级） |
| ⑨ | §9.1 discarded 场景扩展（内容不属 Project 技术认知、对象类型/kind 关闭、spec_version 不支持）+ 新增「一个 CUT 最多一个 Publication / 发布幂等探测 / CUT ID 进 commit message 为域内义务」段 | §9.1 | **有意且正确**；与设计 §8.2 第 4/8 步 + §16.1.6 原文一致 |
| ⑩ | §13 前置条件重写：单仓建仓（不适用每锚点一仓）+ AMP-1 冻结时点 Owner 排序（Q-3/§12-O5） | §13 | **有意且正确**；但 PC §13 的显式守卫句「无锚仓库时不得对任何 CUT 报告 accepted」未随迁 → **M-2** |
| ⑪ | §5.6 golden vectors 增「ProjC 侧可复用现有 `jcs.rs` 判例向量、须在本边界独立验证」 | §5.6 | **有意且正确**；`jcs.rs` 实态存在且 golden 向量测试在库 |
| ⑫ | §16 绑定条件对照表（七项 → 落点）、Q-11、C-26/C-27 为纯新增 | §16/§14/§12 | **有意且正确** |
| ⑬ | §6.3 增「Project 目录定位属路由/校验字段，不是授权字段」；§8.4 增 `source="projc"`/`"pc"` 唯一约束天然分键 | §6.3/§8.4 | **有意且正确**；与设计 §6 授权边界及绑定条件第 7 项一致 |
| ⑭ | §5.4 调和注：「评审时可推翻」措辞与配套设计说明引用被「与 PC 记录 §5.4 同款调和」替代 | §5.4 第 2 条 | **有意且正确**；PC 判例的调和已经其评审闭环，ProjC 记录自身正在评审，无需保留 hedge |

### 3.3 复制残留排查（机械扫描）

`grep` 全文扫描 `PC_SERVICE_BASE_URL|anchor_kind|anchor_id|product_id|"pc"|/callbacks/pc|task-requests/pc|PC-PROPOSAL|PC-MANIFEST|pc_object|PC 候选|<PC_BOOTSTRAP_TOKEN>`：全部命中均为**有意的否定性定义、命名空间对照或判例引用**（§4 互不复用注、§5.3 无 anchor 注、§5.4 pc_object 排除声明、§8.4 隔离对照、C-27、§13 PC 模式对照）。**无 PC 线路字段、字面量或示例残留于 ProjC 有效载荷位置。**

### 3.4 共享章节语义零改动核验

共享章节（§2 信任边界、§3 生命周期、§5.1 预留、§5.2 提交、§5.5 标识符、§6 鉴权/授权/租户、§7 全部 16 错误码、§8 幂等与退避数值、§9.2/§9.3、§10 版本门、§11 观测、§12 C-1…C-25、§14 Q-1/Q-2/Q-4…Q-10）经逐节比对：语义零改动；数值参数（15 分钟预留、[1 min, 24 h] 区间、180 d/30 d 保留、60 s±20%×2 封顶 30 min 退避、24 h/20 次告警阈值、60 次/分钟与 200 条并发限额、1 MiB/1.25 MiB/64 KiB 负载）逐项相同。**一处例外：PC §5.4 的「评审时可推翻」hedge（⑭，已判有意）。**

### 3.5 PC 语义不可翻译处

发现一处：PC §13 前置条件的**规范性守卫句**「PC 在无锚仓库时不得对任何 CUT 报告 accepted」在 §13 翻译为 ProjC 拓扑时丢失（草案仅保留「ProjC 锚仓库已建（Owner GitHub 动作……）」的事实性前置）→ **M-2**。该禁止虽可从 §5.3 accepted 前提（publication commit 必须存在于权威 Git 历史）推导，但显式规范句的保护力（对实现者的直接禁令）不应在形状复用中静默降级。

## 4. 问题 C — 绑定条件七项对照已批准设计 + `71f60b8` 实态

**结论：七项全部正确落位且对照实态可绑定。**

| # | 绑定条件（设计 `4f38a0c0` §8.1 原文） | 草案落点 | `71f60b8` 实态可绑定核证 |
|---|---|---|---|
| 1 | 单一摘要复用（三服务同一 `payload_digest`，ProjC 侧不得引入服务族前缀） | §5.6 规范块 + 二选一理由三链条（与 PC §5.6 同构；显式声明 `PROJC-PROPOSAL`/`PROJC-MANIFEST` 仅域内、从不与 `payload_digest` 比较互换） | **可绑定（事实）**：`jcs.rs` 域内前缀仅用于 manifest/proposal preimage（`domain_digest` 两个调用点），crate 内无 CUT payload 摘要面（硬前置门保持）；`sha256:`+64 小写十六进制形态与 `is_valid_digest_form` 一致 |
| 2 | 长期非终态（`submitted` 无时限、回调随时可接受、不自动转 `failed`） | §9.3 规范块 + §9.1 状态机「禁止超时转 failed」行 + C-14 | **可绑定（事实+推断）**：域内无任何自动终态路径（临时失败保持 `submitted` 语义在 §9.1 状态机行落地）；受保护决策 pending 语义与设计 §8.2 第 6 步一致 |
| 3 | 路由 `/v1/cut/{reservations,submissions}` + `/projc` 回调/Task 路由 + `service:"projc"` | §4 路由表 + §5.1/§5.3 字段行 | **可实现（事实）**：分支内零 HTTP 面（门禁核验见 REVIEW-141 §4 并经本评审文件清单复核——24 文件无任何传输层模块）；路由为批准后的接线工作，草案未与任何已存在代码冲突 |
| 4 | 回调定位字段 `git_commit_sha`（算法标记 OID）+ `project_id` + `changed_paths`（含 `paths_truncated`），无 anchor 维度 | §5.3 字段表 + C-26/C-27 | **可绑定（事实）**：`git_commit_sha` ← `commit_staged` 返回 `sha1:`/`sha256:` 打标完整 OID（publication commit，needle `PROJC-PUBLISH <project> v<n> <proposal_id> <hash>`）；`project_id` ← `ProjectDirName`（小写 `[a-z0-9._-]`、≤128 字节、拒绝设备名/尾点/遍历片段——见 M-3 的形态精度差）；`changed_paths` 生成点 = `verify_diff_exact`/`diff_paths`（`git status --porcelain -uall`，仓库根相对路径）+ `repo_rel_path`（`projects/<id>/...` 前缀）——路径纪律（相对、`/` 分隔、无 `.`/`..`/反斜杠/NUL）与 `validate_project_rel_path` 逐项一致 |
| 5 | Task 请求 `ref_kind` 枚举扩展 | §5.4 `related_refs` 行 | **可实现（事实+推断）**：`projc_object`/`projc_relationship` 的 `ref_value` 可承载 objects/relationships 稳定 ID（ULID）；`proposal` → `proposals/<id>` 记录 ID；`cut` 依赖 AMP-1 的 `cut_id`（草案已声明「未冻结前置空或域内已知值」——诚实的显式降级） |
| 6 | payload 内容模型挂接 AMP-1、冻结时点 Owner 排序（§12-O5） | §13 前置条件 + §14 Q-3 + §5.6 解析级/建模级 enforcement 切分 | **落位正确（事实）**：与设计 §12-O5 同口径；解析级约束本版本可执行、建模级显式延后至 AMP-1 挂接并升版——与 PC F-2 同款切分，无臆造 |
| 7 | `source_request_id`/`reservation_key` 与 PC 独立命名空间（`source="projc"`） | §5.4 `source` 行 + §8.4 并发兜底段 | **可实现（事实）**：`(source, source_request_id)` 复合唯一约束天然分键；线缆字面量 `"projc"` 与基线 §11.1 来源服务身份一致 |

**补充实态核对（绑定条件的支撑面）**：① Project 版本序列与在途提案——`head_version`/`check_sequence` 实现 per-Project CAS，跨 Project 中间发布不影响在途提案（与草案 §9.1「其他 Project 中间发布不改变本线路终态语义」的含义一致）；② 发布幂等探测先于 CAS 门 + 孤儿 manifest 调和（`71f60b8` 新增 ④½ 步）——草案 §9.1「commit 失败/中断的恢复由域内协议处理（发布幂等探测）」与实态精确对应；③ commit needle `--fixed-strings` 字面匹配修复在 `71f60b8` 在位（定向复核 F-5c 闭环证实）。

## 5. 问题 D — 开放问题与偏差的呈 Owner 建议

逐项分析见 §9 Owner 待裁建议单（含理由）；此处记录技术事实基础：

- **Q-11/DV-2（`project_id` 形态）**：设计 §5.2 明文「目录名 = 平台 Project 权威原文（`projects/<project-id>/`）；ProjC 不发明目录名映射层」，映射规则显式开放（§12-O2）；实态已实现冻结为「小写 `[a-z0-9._-]`、拒绝不映射、≤128 字节、组件安全」。ULID 形态需引入平台 ID→ULID 映射层，与 §5.2 直接冲突。**目录名形态成立**；草案的形态描述比实态少「≤128 字节 + 组件安全规则」两个约束（M-3），修复轮补齐后即为完整冻结文本。
- **Q-3（AMP-1 排序）**：草案与 PC 记录同口径（线路面不阻塞、域内处理阻塞）；AMP-1 修订提案正文尚不存在（本评审未读、不存在可读对象——如实披露）。三边界共用一份 payload 内容模型，一次冻结三侧受益。
- **DV-6（`contract_version` 共用 `"1.0"`）**：两记录版本门控同构（`"2.0"` → 400 `VERSION_UNSUPPORTED`）；CUT 基线要求三服务同摘要同行为；线缆上版本号按端点分侧解析，未来单侧升版不产生跨边界冲突。耦合风险为「误读为三边界同步版本」——属文档澄清级（M-6）。
- **DV-9（manifest `members` 表示对 CUT 的影响）**：**无冻结次序耦合（本评审独立推导，事实）**。① CUT 摘要仅绑定 **CUT payload 的 JCS 字节**（§5.6），manifest 字节不在任何 CUT 线路字段的摘要输入中；② `git_commit_sha` 是 commit OID——manifest 内部成员表示（单一组合数组 vs 两数组）改变 manifest 字节从而改变 publication commit 内容，但线缆只携带 OID 字符串，OID 换值不影响线缆契约语义；③ `changed_paths` 绑定**布局级路径字符串**（`projects/<id>/{objects,relationships,proposals,decisions,versions}/`——布局已在 `71f60b8` 实现冻结），不绑定 manifest 成员数组的内部形态。因此 **PROJC-CUT 可先于 manifest 字段集/DV-9 定案批准，互不锁死**；DV-9 改判（若 Owner 选两数组）只需域内 preimage/golden vectors 改形，CUT 线路零改动。草案对「绑定对象字节形态演进」的正确处置是**根本不把 manifest 表示纳入线缆契约**——该边界划得正确。
- **草案是否已规定「绑定对象字节形态演进」**：§10 已把「摘要算法、规范化 profile、状态枚举、路由变更」列为破坏性变更须升主版本；`contract_version` 隐式绑定规范化 profile（§5.6）。CUT 线路绑定对象（payload JCS 字节、OID、路径字符串）的演进规则齐备。

## 6. 问题 E — 安全、权威与不变量

- **JCS 摘要域分隔**：`payload_digest` 无前缀（单一摘要，CUT 基线 §6.2「一个摘要、三服务相同」的强制推论；二选一理由三链条与 PC 同构且成立）；域分隔由类型化字段承担，ProjC 域内 proposal/manifest 哈希带 18 字节 `PROJC-<NAME>\0v1\0` 前缀（实态逐字节核验），从不与 `payload_digest` 比较或互换——无共前缀/共密钥混淆面。无密钥材料入协议（事实）。
- **`reservation_key` 幂等**：键格式（UUIDv4 小写连字符）、持久化时点（首次尝试前）、重放语义（同 key 同 UUID 同 `expires_at`，绝不铸造第二个 UUID）、冲突路径（同 key 异上下文 → 409 `RESERVATION_KEY_CONFLICT`）、过期恢复（新 key 新 UUID，旧 UUID 作废）、清理边界（仅未使用且过期；已消费记录永不清理）——闭环完整。
- **回调认证与重放**：双向独立 Service JWT（精确 aud + sub 校验，TB-002/TB-004 grant 平台权威）；`request_uuid` 为选择器非授权；回调授权 = 调用方身份 + UUID 命中 AI-PM 跟踪记录且目标服务 = `projc`。重放吸收：同 UUID 同终态 → 幂等 `200 recorded`；异终态 → `CALLBACK_CONFLICT` 停发转诊断；未知 UUID → `CALLBACK_UNKNOWN_REQUEST` 停发转诊断。无独立 HMAC 签名/时间戳重放窗口——**与 PC 0.1.1 已批准 posture 一致**（JWT 窃取属部署面威胁，非本协议新增面），判例形状内既有残差，非遗留缺陷，不作新发现（Owner 如要求 webhook 签名属三边界统一演进，应走跨边界修订提案）。
- **错误表完备性**：16 错误码覆盖标准 §3.6 全类别（验证/认证/授权/冲突/未找到/限流/超载/内部）；每码带 HTTP 映射、可重试分类、可能已生效判定、调用方操作；「传输层临时失败不得映射终态 `failed`」规范块 + `SERVICE_UNAVAILABLE` 必须「不持久化前提下返回」——先持久化后 ACK 的不变量双侧闭环。
- **D15-1 落位**：§1.2 领域对象负责人把 DomainObject/关系/提案/决策/发布 manifest 事实划归 ProjC；§5.4 `ref_kind` 的 `projc_object`/`projc_relationship` 承载 ProjC 内部标识且不重定义语义——唯一权威归属正确。
- **D15-3 落位**：§1.2 权威事实来源三分（行为=基线/域内不变量=已批准设计/线路=本记录）；`ref_value` 不透明承载、不重定义 wire 语义（协议权威留 `/protocol/`）——三层权威未被草案触碰或改写。
- **D15-4 落位**：§2/§4/§6.4 三处占位符纪律（基址/受众/Bootstrap Token 一律占位符；凭证/Remote URL/环境绝对地址禁止入 Markdown、payload 与示例）；全文示例无真实 URL/凭据/IP（机械扫描证实）——**敏感面零泄漏（事实）**。
- **其余不变量**：先持久化后 ACK/回调、至少一次+幂等接收、终态不可重开、无进度查询端点（防诱导 AI-PM 管理内部进度）、audit 追加式——逐条与 CUT 基线 §6/§9/§7 一致。

## 7. 问题 F — 与 DEV-REVIEW-141 的衔接

- **覆盖核验**：REVIEW-141 §3 对草案的基线级结论（编写标准 §3 十一节全覆盖、七项绑定条件正确落点、对 PC 0.1.1 零改动、TBD 显式、无 MAJOR）经本评审独立实读**全部复现成立**；其 §3.3 的七类差异归约被本评审 §3 差异表细化（新增 ⑧⑨⑩⑪⑬⑭ 等翻译级差异与其 M 级精化）。
- **DV 衔接**：DV-2（Q-11 目录名形态）、DV-6（维持 `"1.0"`）、DV-9（manifest 表示）三项的 REVIEW-141/定向复核表态被本评审独立重推，**结论一致且补充了独立理由**（DV-9 的「无冻结次序耦合」推导为本评审新增，定向复核未从 CUT 视角论证过）。
- **分歧声明**：无实质分歧。两处精化级差异：① REVIEW-141 §3.3 称「全文对照（差异 302 行）全部差异归约为七类」——本评审将归档五项之外的 wire 级差异（⑥ product_id→project_id）与翻译级差异（⑧⑨⑩ 等）显式分列，其中 ⑩ 含 M-2（丢失保护句），REVIEW-141 未单列该损失；② 本评审新增 M-1（示例缺 `paths_truncated`），REVIEW-141 §3.1 判示例「完整」——按 AUTHORING-STANDARD §3.11「示例必须与字段约束内部一致」的严格口径，该缺口成立（PC 0.1.1 示例同缺，属判例带入而非 141 误判其评审对象）。二者均为 MINOR 级精化，不推翻 141 任何结论。
- **未解决事项承接**：REVIEW-141 §8 待裁项 2（PROJC-CUT 批准走独立评审线）即本评审；待裁项 3（DV-2/DV-6 随批准定案）在本评审 §9 给出建议；待裁项 5（pc-service 源头 F-1 修复协调）属 136 线，不在本评审范围（`c5913132` 修复在位已核）。

## 8. 发现表

严重度定义（沿 139/140/141 先例）：BLOCKER = 不得保持交付态；MAJOR = Owner 批准前须闭环并定向复核；MINOR = 须登记并择机收口（本评审建议全部并入批准前修复轮，因 Draft 态修订零版本成本）。

| 编号 | 严重度 | 发现 | 位置（草案 §） | 处置要求 |
|---|---|---|---|---|
| M-1 | MINOR | 回调示例缺 `paths_truncated` 字段：字段表标记 `accepted` 必填（§5.3），但 §5.7 accepted 回调示例未携带该字段——违反编写标准 §3.11「示例必须与模式和字段约束保持内部一致」（PC 0.1.1 示例同缺，判例带入） | §5.7（示例块）；字段表 §5.3 | 修复轮在示例补 `"paths_truncated": false`；定向复核仅核该行 |
| M-2 | MINOR | PC §13 显式规范守卫句「在权威仓库建立前不得对任何 CUT 报告 accepted」未随形状复用迁入——§13 仅存事实性前置（「ProjC 锚仓库已建（Owner GitHub 动作……）」）；禁止语义虽可从 §5.3 accepted 前提推导，但显式禁令的保护力不应在翻译中静默降级 | §13 前置条件 | 修复轮补一句显式规范（如「ProjC 权威仓库建立前，不得对任何 CUT 报告 `accepted`」），与 PC 0.1.1 §13 同款保护对齐 |
| M-3 | MINOR | `project_id` 线路字段无长度上限与组件安全规则（标准 §3.3 要求最大长度）；实现实态为 ≤128 字节 + cognition-fs 组件规则（拒绝 Windows 设备名/尾点/遍历片段，`layout.rs` `ProjectDirName::parse`）——线缆约束应写全，否则 AI-PM 侧校验将弱于提供方实态 | §5.3 `project_id` 行、§5.4 `project_id` 行、Q-11 | 修复轮补「≤128 字节、单路径组件安全（小写 `[a-z0-9._-]`，无设备名/尾点/遍历片段）」；与 §9 Q-11 裁定一并定案（含 O-2 映射纪律 = 拒绝不映射的实现现状） |
| M-4 | MINOR | §4 1 MiB 限额理由句「CUT 是 ProjC 生成 Markdown 的唯一内容来源」系 PC 文本平移，对 ProjC 不精确：registry 修订（设计 §4.1 共同演进规则）与非 CUT 来源的治理提案（§5.4 提案路径）亦产生 Markdown 内容；限额本身独立成立（cognition-fs 单文件上限 §16.1.5） | §4 负载限制 | 措辞收窄（如「CUT 派生的 Markdown 内容受同一 1 MiB 上限约束，超限 payload 无法落入语料约束」）；非阻塞 |
| M-5 | MINOR | 归档差异清单不完整（result/DEV-TASK-137/README.md §6）：Task 请求 `product_id`→`project_id` 替换（wire 级差异）未列入五项；`PROJC-*` 域内前缀字面量替换（§5.6 引述级）亦未单列——不影响草案文本正确性，影响差异台账完整性 | 归档 §6（非草案） | 批准提交时在归档/变更历史补记（追加式登记），或在 PROJC-CUT 批准行的变更历史中列明全量差异；不改五项既有条目 |
| M-6 | MINOR | `contract_version` 三边界共用 `"1.0"` 字面量（DV-6）缺「版本空间独立」防误读声明——现文本未说明本记录版本号与 PC/KB 记录无联动义务，未来单侧升版时可能被误读为三边界同步门控 | §10 | 修复轮补一句「各边界契约版本空间独立；本记录的 `contract_version` 门控仅约束 ProjC 边界」（与 DV-6 Owner 裁定同批落地） |

**无 BLOCKER、无 MAJOR。** 上述六项均为文字/示例/登记级，不触任何线路语义（字段集、状态机、错误码、幂等、路由、摘要、限额全部无需改动语义）。

## 9. Owner 待裁项建议（单列）

| # | 待裁项 | 建议 | 理由（事实基础） |
|---|---|---|---|
| 1 | **Q-11 / DV-2：`project_id` 形态** | **采纳「Project 目录名」形态**：小写 `[a-z0-9._-]`、≤128 字节、单路径组件安全；**同时裁设计 §12-O2**：平台 ID 含大写/非法字符时**拒绝不映射**（实现现状） | 设计 §5.2 明文「目录名 = 平台权威原文、不发明映射层」，ULID 需新增映射层与之冲突；实态已机械强制同形态（`layout.rs`）；`changed_paths` 含 `projects/<id>/` 前缀使路径自定位，目录名是唯一无映射成本的形态。随 M-3 修复把形态细则写全后即为完整冻结 |
| 2 | **Q-3：AMP-1 冻结排序** | **PROJC-CUT 批准不阻塞于 AMP-1**（草案解析级/建模级切分已把依赖显式化）；但 **AMP-1 冻结须先于 ProjC（与 PC）CUT 消费实现启动**；建议 Owner 尽快启动 AMP-1 修订提案流程 | 三边界共用一份 payload 内容模型（CUT 基线 §6.2 同摘要同内容），一次冻结三侧受益；草案 §5.4 `source_cut_id` 已诚实声明 AMP-1 未冻结前的降级承载；与 PC 记录 Q-3 同口径，双记录排序应一致 |
| 3 | **DV-6：`contract_version` 共用 `"1.0"`** | **维持现状**（三边界同字面量），随 M-6 补「版本空间独立」说明 | CUT 基线要求三服务同摘要同行为，版本号同字面量使 AI-PM 分发/门控逻辑不分支；线缆按端点分侧解析版本，未来单侧升版无跨边界冲突（与 REVIEW-141/定向复核意见一致） |
| 4 | **DV-9：manifest 单一组合 `members` 数组** | **对 PROJC-CUT 批准无冻结次序耦合——可先批 CUT、后裁 DV-9**；DV-9 本身倾向确认单一组合数组形态（语义等价、条目级自描述） | 本评审独立推导（§5-D）：CUT 摘要只绑 CUT payload JCS 字节；`git_commit_sha` 是 OID（对 manifest 内部表示不敏感）；`changed_paths` 绑定布局路径字符串（布局已实现冻结），不绑 manifest 成员表示。DV-9 改判只影响域内 preimage/golden vectors，CUT 线路零改动 |
| 5 | **批准建议** | **建议批准，但按两步走**：① 草案作者按本报告 M-1…M-6 修复（纯文字/示例/登记级，零语义变更）→ 定向复核（仅核六处）→ ② Owner 批准为 **Approved**（批准时同步落定 Q-11/DV-2/DV-6 裁定 + Q-7 保留数值定案 + 提供方/消费方负责人确认）；Active 仍待 §13 ②–④ | 0 BLOCKER/0 MAJOR；六项 MINOR 在 Draft 态修复零版本成本，批准后修订须升版本；批准质量声明见 §10 |

## 10. 总体结论

**APPROVE WITH CHANGES。**

- **撰写标准合规（A）**：达标——标准 §3 十一节 + TEMPLATE 15 节全覆盖，TBD 全显式，双方可独立实现（残差同 PC 判例形态）。
- **形状保真（B）**：归档五项差异全部真实正确；无 PC 复制残留；全量差异 14 类分列判定；一处 PC 保护句丢失（M-2）与一处示例不一致（M-1）为仅有的实质翻译缺口。
- **绑定条件（C）**：七项逐项落位且经 `71f60b8` 实态核证可绑定（publication commit OID / ProjectDirName / diff 生成点 / 域内前缀 / CAS 序列逐一对上）。
- **开放问题（D）**：Q-11/Q-3/DV-2/DV-6/DV-9 均有事实基础齐备的呈 Owner 建议；DV-9 对 CUT 无冻结次序耦合（独立推导）。
- **安全权威不变量（E）**：摘要域分隔、幂等三元组、回调认证与重放仲裁、错误表、D15-1/D15-3/D15-4 落位全部核验通过；敏感面零泄漏。
- **既往评审衔接（F）**：REVIEW-141 基线结论全部覆盖复现；分歧仅两处 MINOR 级精化（M-1/M-5 相关），已显式声明。

**是否达「Owner 可批准为 Approved」质量：本 Draft 0.1.0 原文尚不直接达；按 §9 建议 ① 完成六项 MINOR 修复（零语义变更）并经定向复核后即达。** 修复不得引入任何线路语义变化；若修复引入语义变化则须回到本评审重新核对。

## 11. 边界声明与未覆盖点

**边界声明**：本评审未修改 congition 仓库任何文件（零 checkout、零构建、零测试执行；全部读取经 `git show 71f60b8:<path>` 对象库直读）；未修改 dev-ai-om 任何既有文件；未修改草案与任何协议记录；未执行修复/合并/PR/部署；未操作任何真实凭据。dev-ai-om 写入仅限本报告与本目录 README §8 索引行（授权路径内）。

**未确认/未覆盖点（如实披露）**：

1. C-1…C-27 契约测试均未执行——草案自身明示 Draft 状态无已通过证据，本评审亦未运行任何测试（任务边界：文档评审 + 只读核对）。
2. ai-pm 侧消费端不存在——「消费方可独立实现」判定基于协议文本 + PC 判例推导（推断），未经 ai-pm 代码核对。
3. AMP-1 修订提案正文尚不存在，本评审仅核对草案对其的挂接声明，未核 payload 内容模型本身。
4. congition 其余文件（writer/document/governance/error 等域内模块）未逐文件实读——本评审聚焦 CUT 绑定面（publish/layout/gitops/jcs/project/d15_4）；域内实现质量归 DEV-REVIEW-141 线，其结论未被本评审重验。
5. 部署身份字面量（Q-1）、TLS（Q-2）、运行存储选型（Q-4）、保留期限终值（Q-7）等 TBD 保持开放，本评审未代裁。
6. 「提交租户不一致 → VALIDATION_FAILED」等信封负路径的ProjC 侧接收实现尚不存在（硬前置门内），可绑定判定基于 §5.2/§5.3 文本与域内租户绑定实态（提案/manifest preimage 已绑定 `tenant_id`）的推断。
