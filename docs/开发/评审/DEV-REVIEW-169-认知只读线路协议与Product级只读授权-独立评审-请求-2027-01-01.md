# DEV-REVIEW-169 — 认知只读线路协议草稿（PC / ProjC / KB）独立评审请求

- Review ID: `DEV-REVIEW-169`
- Type: **Independent protocol-draft review（独立协议草稿评审；三份同批一次评审）**
- Status: **评审请求已登记（2027-01-01）；等待独立评审方执行；本文档不是评审结论**
- Parent Task：[DEV-TASK-185 — 认知只读线路协议独立评审与批准准备](../任务/DEV-TASK-185-认知只读线路协议独立评审与批准准备.md)
- 评审目标（精确钉定，`Idevance/dev-ai-om` main `a6a340e2`；随后登记本请求的提交未改动三个目标文件，blob 恒定）：
  1. [IVP-PC-SERVICE-001](../../../protocol/IVP-PC-SERVICE-001.md) **Draft 0.1.0** — blob **`2f508341`**（三份的共同基线形状）
  2. [IVP-PROJC-SERVICE-001](../../../protocol/IVP-PROJC-SERVICE-001.md) **Draft 0.1.0** — blob **`76b43988`**
  3. [IVP-KB-SERVICE-001](../../../protocol/IVP-KB-SERVICE-001.md) **Draft 0.1.0** — blob **`143ee74e`**
- 支撑依据（同批钉定，供一致性核对，本身不单独评审）：
  - [IV-ACCESS-001](../../治理/决策/IV-ACCESS-001-Product-成员访问关联-Project-2026-12-23.md)（含 §6 修订 1）blob **`61390872`**
  - [DEV-决策-037](../决策/DEV-决策-037-GoalChat-产品级认知只读访问裁决-2026-12-31.md) blob **`cd394206`**
  - [HCI-01 Goal-chat 上下文供给与受控只读设计候选 V0.1](../../设计/HCI-01-Goal-chat-上下文供给与受控只读-设计候选-V0.1.md) blob **`c1c7bea0`**（仅 OD-1/OD-2/OD-5 行与候选 §6/§10 相关，不评设计候选本身）
  - `protocol/README.md` blob `309e435e`、`protocol/catalog/README.md` blob `84fcb6d8`（索引与事实行）
- 评审动因：设计候选 OD-1/OD-5 已落盘（2026-12-31：`DEV-决策-037` + `IV-ACCESS-001` 修订 1 + 三份只读线路协议草稿）；**三份协议为「登记现有代码只读面」的草稿，未经独立评审，不得据其宣称已批准**。Owner 2027-01-01 选择「先独立评审、再由 Owner 批准」；本请求服务该路径。
- 请求评审方：**真正独立的评审方——不得为三份草稿的作者（控制会话）或其参与者；作者自检不替代独立评审**
- 相关基线（只读核对）：`Idevance/congition` main `f2172a7`（`crates/{pc,projc,kb}-service/src/{read,auth}.rs` 等）；`Idevance/dev-ai-om` main `a6a340e2`

## 1. 评审目标

判定三份只读线路协议草稿是否达到「可交 Owner 批准（Approved）」的质量，并明确批准前置条件：

1. **撰写标准与登记性质**：是否符合 `PROTOCOL-AUTHORING-STANDARD` 与 `PROTOCOL-TEMPLATE`；作为「登记现有只读面」是否越权（是否把未实现/未定案的内容写成既成事实，或悄悄冻结了本应留待设计的新行为）。
2. **实现取证准确性**：文中每一条「现状」陈述（路由、查询参数白名单、`limit` 默认/上限、响应字段、错误码/状态码、`retryable` 值、锚点规则、`project_id` 大小写规则、`document_id` 安全字符集、游标进程内密封、`scan_truncated`、`readonly`/GET-only 等）是否与 `congition@f2172a7` 源码逐条相符；有无臆测或过时。
3. **授权与安全边界**：与 `IV-ACCESS-001`（含修订 1 R1-1…R1-8）、`DEV-决策-037`、`DEV-决策-036` 是否一致；「授权在 AI-PM 侧、provider 只校验 Service JWT（R1-7）」的陈述是否准确且不夸大；provider 侧现状无用户级授权、KB 无 Product/Project 维度与 R1-1 之间的张力是否被诚实披露。
4. **能力缺口与消费方可行性**：无检索/过滤、无代码文件读取端点、ProjC 无关系图——这些缺口对设计候选「受控只读轮（≤1 轮 / ≤3 请求 / 7 类 kind）」首期能力的影响是否被完整登记（Q-2/Q-4 等），还是需要记为 MAJOR 缺口。
5. **可批准性**：三份各给出 `APPROVE` / `APPROVE WITH CHANGES` / `CHANGES REQUIRED`；并给出「Owner 批准为 0.1.0 还是先修订出 0.1.1」的建议；`Active` 状态的触发表述是否恰当（提供方部署/符合性验证/服务运行事实）。

## 2. 强制评审输入（实读并钉住）

1. 三份目标（上列 blob）：`2f508341` / `76b43988` / `143ee74e`（提交 `a6a340e2`）。
2. 撰写标准与模板：`protocol/PROTOCOL-AUTHORING-STANDARD.md`、`protocol/PROTOCOL-TEMPLATE.md`；协议注册表强制规则：`protocol/README.md`（blob `309e435e`）；协议目录 §3：`protocol/catalog/README.md`（blob `84fcb6d8`）。
3. 授权与决策依据：`IV-ACCESS-001`（blob `61390872`，注意 §2 规则 3 已内联修订 1 资源、§6 R1-1…R1-8）；`DEV-决策-037`（blob `cd394206`）；`DEV-决策-036`；`DEV-决策-035`。
4. 同族已批准协议的形状判例：`IVP-AI-PM-PC-CUT-001`（写侧，0.1.1）、`IVP-AI-PM-PROJC-CUT-001`（0.1.0）、`IVP-AI-PM-KB-CUT-001`（0.1.1）——核对读侧与写侧是否边界清晰、无能力混入。
5. 逻辑读取边界：`docs/设计/Cognition-Explorer-V1-只读读取契约候选-V0.2.md`；`docs/设计/Cognition-Explorer-V1-读取聚合与身份传播候选-V0.1.md`（身份传播现状与候选）。
6. 只读源码基线（**必须实读，不得只信本文引述**）：`Idevance/congition` main `f2172a7`：
   - `crates/pc-service/src/read.rs`（527 行）、`crates/pc-service/src/auth.rs`、`crates/pc-service/src/anchor.rs`
   - `crates/projc-service/src/read.rs`（559 行）、`crates/projc-service/src/auth.rs`、`crates/projc-service/src/topo/*`、`crates/projc-service/src/identity.rs`
   - `crates/kb-service/src/read.rs`（588 行）、`crates/kb-service/src/auth.rs`、`crates/kb-service/src/frontmatter.rs`
   - 部署/配置默认（`config.rs`：`allowed_callers`、`allowed_tenants`、锚点注册表）
7. 任务契约：`docs/开发/任务/DEV-TASK-185-认知只读线路协议独立评审与批准准备.md`

## 3. 评审问题

### A. 撰写标准与「登记 vs 设计」性质（最高优先）
- 逐节对照 AUTHORING-STANDARD / TEMPLATE：身份与权威性、错误、超时/重试/幂等、顺序/状态机、版本兼容、示例、守卫与不变量、未决问题、变更记录是否达标；TBD/Q 是否显式，有无以猜测填语义。
- **登记性质**：三份文档自述「登记现有只读面、不冻结新增端点、不改变现有行为」是否属实；是否存在把代码行为升格为协议承诺而无意识（例如对排序稳定性、错误码分类、`retryable` 恒 `false` 的承诺是否超出代码事实）；写侧 CUT 与读侧是否彻底分离、读面是否零 CUT/写入能力。
- PC 作为「基线形状」、ProjC/KB「复用其通用条款」的引用方式是否足以让两个团队独立实现；被引用条款在各自边界是否有被误解的风险（如「platform 锚点」在 ProjC/KB 不存在时的替代语义）。

### B. 实现取证准确性（逐条可核）
- 逐条核对：路由表（`/v1/pc/anchors`、`/v1/pc/anchors/{id}/objects`、`/v1/pc/anchors/{id}/objects/{oid}`、`/v1/projc/projects`、`/v1/projc/projects/{id}/objects`、`/v1/projc/projects/{id}/objects/{oid}`、`/v1/kb/documents`、`/v1/kb/documents/{id}`）；查询参数白名单与未知参数 400；`limit` 默认 50 / 上限 200；`tenant_id` 语义与校验顺序。
- 响应字段：PC 锚点 `{anchor_id,kind}`；PC 对象摘要 `id,kind,title,summary,created_at,updated_at,revision`；PC 对象详情含 `product_id,evidence_commit,path,revision,body_markdown`；ProjC 摘要 `id,type,title,summary,created_at,updated_at,revision`、详情含 `spec`；KB 摘要 `id,title,summary,tags,keywords,path,revision`、详情含 `body_markdown`、列表含 `scan_truncated`；`unreadable`「现状恒为空」是否属实（是否有路径填充它）。
- 错误表：`AUTHENTICATION_FAILED` 401 / `AUTHORIZATION_FAILED` 403 / `VALIDATION_FAILED` 400 / `NOT_FOUND` 404 / `OBJECT_NOT_FOUND` 404 / `DOCUMENT_NOT_FOUND` 404 / `PROJECT_NOT_FOUND` 404 / `PAYLOAD_TOO_LARGE` 413 / `METHOD_NOT_ALLOWED` 405 / `INTERNAL_ERROR` 500，以及 `retryable:false` 常量——是否与三个 `read.rs` 逐字一致；是否遗漏错误码（如 KB 重复 id → 500 的表述、PC `unreadable` 非 `.md` 条目 → 500、非法游标 400 等）。
- 标识符与身份规则：PC `object_id` 安全字符集 `[A-Za-z0-9_-]` 与长度 ≤128；ProjC `object_id` 须为合法 ULID（`identity::normalize_object_id`）；ProjC `project_id` 大写/不安全 → 400、不存在 → 404 且读取不创建目录；KB `document_id` 安全字符集与长度 ≤128（**请特别核对本文所写「`[A-Za-z0-9_-]` 类」是否精确**，以及重复 id → 500）；platform 锚点必须携带匹配 `tenant_id` 这一断言。
- 游标语义：「进程内密封、跨进程/重启/多副本不可复用」是否由 `cognition-fs` Workspace 密钥机制支持；`unreadable` 恒空断言与 500 行为是否矛盾（若有矛盾应记 MINOR/MAJOR）。
- 事实陈述的粒度：三处 `wc -l` 行数、`congition` crate 数量（6）、`kb-service` 是否存在——是否与 `f2172a7` 一致。

### C. 授权与安全边界
- 与 `IV-ACCESS-001` §2 规则 3（内联修订 1）、§6 R1-1…R1-8 逐条对齐：R1-1（认知只读 + KB 并集）、R1-2（工作项）、R1-3（只读代码）、R1-4（只读边界）、R1-5（不扩大边界）、R1-6（每次读取重新授权 + 403/404 实务口径）、R1-7（执行位置与身份传播现状）、R1-8（适用范围）。
- **R1-3 只读代码**：三份协议均无代码文件读取端点（Q-4）；协议是否把「代码读取」错误地表述为已具备能力；是否存在把「由 AI-PM 读仓库」写成 provider 读面的越界描述。
- **R1-1 KB 并集**：KB 单仓单 Workspace、无 Product/Project 维度——协议是否诚实披露「服务端无法按 R1-1 裁剪，须由 AI-PM 裁剪」（Q-1）；该披露是否足以避免评审误以为 KB 侧已执行授权。
- **R1-7**：provider 侧只校验 Service JWT（`sub` 允许名单 + 精确 `aud` + 有效期）+ 可选 `tenant_id`，不识别终端用户——是否准确；「不得声称 provider 已完成用户级授权」是否被遵守（三份协议正文有无反例）。
- 安全不变量：GET-only、先认证后 tenant 后路由、路径参数不拼接文件路径、`project_id` 显式拒绝大写、KB 不按路径解析 id、读取永不创建目录/不写库。
- 与 `DEV-决策-036` 的关系：协议是否被误加「严格 403/404 非泄露」硬要求（不应加），或不合理地放弃基本允许/拒绝验证（不应放弃）。

### D. 缺口与消费方可行性
- 「无检索/过滤」（三份 Q-2）是否足以支撑设计候选受控只读轮首期：7 类 kind 中有 `kb_doc`/`pc_object`/`projc_object` 三类读取，若只能 list + detail，是否需要明确「首期仅列举 + 详情、不支持全文检索」的声明（否则消费方可能误用）。
- 代码读取（Q-4）、ProjC 关系图（Q-7）、KB 无时间字段（Q-4）、`revision`↔commit（Q-3）等缺口是否应记 MAJOR（是否阻塞「owner 批准为 0.1.0」）。
- 消费方承诺：三份协议的「范围外」是否与设计候选 §6（受控只读轮 ≤1 轮 / ≤3 请求 / 7 类 kind / 预算）一致，是否有冲突或需反向修订候选之处。

### E. 跨文档一致性
- 三份协议间的同名概念（`revision`、`tenant_id`、`unreadable`、`next_cursor`、错误封装）是否字面一致；PC 基线 vs ProjC/KB 复用条款处有无「引用了不存在的条款编号」。
- `protocol/README.md` / `protocol/catalog/README.md` 的登记行与三份协议 §14 状态行、§11 关系表是否一致；catalog `congition` 事实（6 crate、main `f2172a7`）是否准确。
- `docs/设计/HCI-01-...设计候选-V0.1.md` OD-1/OD-2/OD-5 回填与 `DEV-决策-037` §2、`IV-ACCESS-001` R1-7 是否一致（是否把「已落盘/已核验」写成「已批准」）。
- 协议中引用的相对路径链接是否有效（本文已自检 0 断裂；请复核）。

### F. 可批准性判定
- 对三份协议**分别**给出：`APPROVE` / `APPROVE WITH CHANGES` / `CHANGES REQUIRED`，并列出批准前置条件（若有）。
- 建议：Owner 直接批准 0.1.0，还是先修订（0.1.1）再批准；`Status` 行应写「Approved」还是「Approved（Active 待 …）」；建议的 `Active` 触发条件（服务部署/双边符合性验证）。
- 明确「批准 ≠ 实现授权 ≠ 合并/部署授权」在文档中是否已写清。

### G. 未决问题逐项建议（Q-1…Q-8，三份共用编号但内容有差异——请按各自文档分别给出）
- 对每份协议每个 Q：采纳文档建议 / 修改 / 另裁，并给一句理由；尤其：
  - Q-1 用户级委托 token（是否作为批准前置，还是批准后另立协议修订）
  - Q-2 检索能力缺口（是否首期以 list + detail 组合）
  - Q-3 `revision`↔Git commit 映射（是否需要 provider 在批准前补充说明）
  - Q-4 代码读取端点归属（是否与 `DEV-决策-037` OD-3 同题，避免重复立题）
  - Q-5 游标进程内密封（是否要求调用方只用单次调用分页）

## 4. 输出要求

- 报告写入 `result/DEV-TASK-185/DEV-REVIEW-169-独立评审报告-2027-01-01.md`（中文）：
  1. 头部：**独立性自述**（评审方不是三份草稿作者、未参与撰写；只做了哪些只读操作；写入范围仅限报告与本请求索引）+ 评审目标 blob 钉定核验表（三目标 + 支撑依据）+ 源码基线核验（`congition@f2172a7`、`dev-ai-om@a6a340e2`）。
  2. 逐问题结论 A–G（每项结论先行，引用条款/行号）。
  3. 发现表：**BLOCKER / MAJOR / MINOR**，每条含 文档+章节/行、事实、影响、建议处置。
  4. **Q 待裁建议单列**：三份文档 Q-1…Q-8 逐项（采纳推荐 / 修改 / 另裁 + 理由）。
  5. **可批准性判定**：三份协议各自 `APPROVE` / `APPROVE WITH CHANGES` / `CHANGES REQUIRED` + 批准前置条件 + 建议是批准 0.1.0 还是先修订。
  6. 总体结论一句话 + 是否建议 Owner 批准。
- 在 `result/DEV-TASK-185/README.md` 材料索引追加本报告一行（若报告由评审方写入，则同次提交）。
- 评审报告 ≠ Owner 批准；Review 通过不自动构成 Owner 验收、协议批准或实现授权。

## 5. 范围与授权边界

- 纯文档评审 + 源码只读核对；**不授权**修改三份协议、`IV-ACCESS-001`、`DEV-决策-037`、设计候选或任何实现仓文件；不授权建分支/PR、合并、部署、运行测试。
- 评审方写入仅限：评审报告 + `result/DEV-TASK-185/README.md` 索引行（以及若适用的 `docs/开发/评审/README.md` 一行）；不提交、不推送（由控制会话归档提交）。
- 发现与 `IV-ACCESS-001` 或已批准 CUT 协议冲突，按 BLOCKER/MAJOR 记录并给处方，不得由评审方直接改文档。

## 6. 状态日志

- 2027-01-01: 评审请求由控制会话登记（`docs/开发/评审/DEV-REVIEW-169-认知只读线路协议与Product级只读授权-独立评审-请求-2027-01-01.md`），目标 blob 钉定于 main `a6a340e2`：PC `2f508341`、ProjC `76b43988`、KB `143ee74e`；等待独立评审方执行。Actor：控制会话。
