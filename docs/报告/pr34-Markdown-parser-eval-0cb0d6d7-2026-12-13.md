# PR #34 Markdown 解析库替换评估报告（ai-pm · feat/pc-md-templates-v1）

- Status: **评估完成 — 推荐采用 pulldown-cmark（0.13，瘦配置）混合适配替换 `extract_headings()` 内部实现；实现授权与最终采用决策留待 Owner 裁决**
- 评估对象: [Idevance/ai-pm PR #34](https://github.com/Idevance/ai-pm/pull/34)（`feat/pc-md-templates-v1`，OPEN / MERGEABLE）
- 评估轮次: 指定模板章节校验替换方案的独立技术评估（Owner 指令驱动；本轮只评估，零仓库写入）
- 报告位置: 本文件（dev-ai-om `docs/reports/`，仅报告提交）
- 日期: 2026-12-13

---

## 1. 评估基线与执行边界

| 项 | 值 | 核验方式 |
|---|---|---|
| 指定评估 HEAD | `0cb0d6d79149c2a924639a97446dde17c2467358`（PR #34 head） | `gh pr view 34` + `git show` |
| Base | `master`（本地 `20262a91`） | `git log` |
| 校验代码 | `crates/pm-application/src/pc/templates.rs`（PR head 版本，570 行） | `git show 0cb0d6d7:...` 原样提取至仓外工作区 |
| 执行边界 | 不修改业务代码 / 不新增 Cargo 依赖（仓库内）/ 不修改 Cargo.lock / 不提交代码 / 不推送分支 / 不改 PR 状态 | 全程遵守；ai-pm 仓库仅 `fetch`+`show` 只读 |

- 实验工作区（仓外，未版本化）: `C:\projects\review-tmp\pr34-md-lib-eval\`（案例电池 + 契约保持验证 + hybrid 原型，`cargo run` 可复跑）；`C:\projects\review-tmp\pr34-templates-eval\templates.rs`（PR head 参照基线原样移植）。
- Cognition 上下文: 按 `docs/cognition/loading-policy.md` 加载 KB/PC/ProjC 索引；代码事实取自实读 commit，模板章节契约取自 PR 资产本体（`templates.rs` 四模板章节声明 + PR 描述）。

## 2. 任务背景：两个 P2 缺陷的确切位置

1. **P2-1 围栏处理**（`templates.rs:321-334`）：
   - 闭合围栏只判「≥3 个同字符」，不判「长度 ≥ 开启围栏长度」（````` ```` ````` 开启可被 ``` 错误关闭）；
   - 反引号围栏 info string 含反引号时按 CommonMark **不构成围栏**，当前代码误开；
   - 列表项内代码围栏完全不识别 → 伪标题泄漏；
   - HTML 块内 `##` 行被误判为标题。
2. **P2-2 无条件剥 `#`**（`templates.rs:350-352`）：`while title.ends_with('#')` 会把 `## 编写 C#` 截成 `编写 C`（CommonMark 只剥「前有空白」的合法收尾闭合序列）。

## 3. 交付物 1：现有 Markdown 依赖审计

| 审计项 | 结果 |
|---|---|
| workspace `Cargo.toml` | 无任何 Markdown 相关声明 |
| 各 crate `Cargo.toml`（crates/*、apps/*） | `grep -riE "pulldown\|comrak\|markdown"` 零命中 |
| `Cargo.lock`（PR head，4007 行） | 零 Markdown 解析库（pulldown-cmark / comrak / markdown-rs 等均无） |
| **结论** | **无可复用解析依赖，自研 `extract_headings()` 是仓内唯一 Markdown 处理逻辑**，引入库不存在重复引入 |
| 有利事实 | pulldown-cmark 传递依赖 `memchr` 2.8.3 / `bitflags` 2.13.2 / `unicase` 2.10.0 **已在 lock 图内** |
| 工具链 | 本机 rustc/cargo 1.100.0；CI `dtolnay/rust-toolchain@stable`；workspace 无 MSRV 声明（edition 2021）→ 两库均兼容 |

## 4. 交付物 2：pulldown-cmark vs comrak 对比表

| 维度 | pulldown-cmark 0.13.6 | comrak 1.4.0 |
|---|---|---|
| 许可证 | **MIT** | BSD-2-Clause |
| MSRV / edition | 1.71.1 / 2021 | **1.89 / 2024**（抬高事实构建基线） |
| 维护活跃度 | 2026-10-30 发布；242.8M 总下载 / 90.6M 近 90 天（rustdoc 同款引擎，crates.io API 实测） | 2026-12-09 发布；12.0M 总 / 4.2M 近 90 天（crates.io README 渲染同款） |
| CommonMark 一致性 | 24 案例电池上两库**行为完全一致**（同为参考级实现） | 同左 |
| 默认依赖闭包 | **7 crates**（getopts 仅其自带二进制用） | **91 crates**（默认 feature 含 `cli`=clap、`syntect-onig`=**Oniguruma 原生 C 编译**） |
| 瘦配置闭包 | `default-features = false` → **5 crates**（实测事件解析可用） | `default-features = false` → **26 crates**（实测可用，含 `setext` 标志） |
| 对 ai-pm 依赖图边际新增 | **≈1 crate**（三个传递依赖已在图内） | 瘦配置仍 **≈20+ 新 crate** |
| 编译成本 | 秒级（5 个小 crate） | 分钟级、含原生 C（注：本机 cargo 1.100 共享编译缓存干扰计时，以闭包规模结构性差异为准） |
| Setext 区分能力 | 事件流**无**标志；需 `into_offset_iter` 源码区间嗅探（**实测可行**） | AST `NodeHeading.setext` **原生标志**（实测可用） |
| 嵌套标题处理 | 容器标签栈计数过滤（实测可行） | 祖先遍历过滤（直观） |
| API 形态 | 拉取式事件流（流式、零堆 AST） | arena AST（typed-arena、树遍历） |
| 版本演进风格 | 0.x 慢速演进；lock 锁定可控 | 已入 1.x；历史迭代较快（lock 锁定可控） |

## 5. 交付物 3：关键边界案例解析结果（24 案例实测）

实验 crate 同时接入三个实现：**当前 `extract_headings()`（逐行原样移植）**、**pulldown-cmark 0.13.6 适配**、**comrak 1.4.0 适配**，逐案例对比标题序列（level + text）。

### 5.1 三方一致（11 例）

基本 ATX（1~6 `#`、层级、文本）；常规反引号/波浪号围栏内伪标题抑制；未闭合围栏延伸至文末；4 空格缩进 = 缩进代码块非标题；`#` 后无空白拒绝（`#标签`、`##无空格`）；7+ `#` 拒绝；`#` 后制表符接受；`## 标题 ##` 合法闭合剥除；`## C# #`（当前实现此形态碰巧正确）；普通围栏内同名伪标题不满足必需章节（**证实当前实现的假阳性通过风险不来自普通代码块**）；`C++` 结尾标题（P2-2 只咬 `#` 结尾）。

### 5.2 当前实现错误、两库 = CommonMark 正确（P2 缺陷实证）

| 案例 | 输入 | 当前实现 | 两库（CommonMark） |
|---|---|---|---|
| 05 围栏长度 | ````` ````markdown ````` 开启、内部 ``` 对 | 内部 `## 愿景陈述` **泄漏为标题** | 正确抑制 |
| 07 长开短闭 | `~~~~~` 开、内部 `~~~` | `伪标题B` 泄漏 | 正确抑制 |
| 20 C# 结尾 | `## 编写 C#` | **「编写 C」（P2-2 实锤）** | 「编写 C#」 |
| 14 列表项围栏 | `- ``` …  ## 伪标题 …` | 伪标题泄漏 | 正确抑制 |
| 08 info string | ```` ``` text ` ` ```` | 误开围栏**吞掉真标题**（假阴性 → 误报缺失章节） | 真标题正确识别 |
| 24 HTML 块 | `<div>` 内 `##` 行 | 伪标题泄漏 | 正确抑制 |

### 5.3 语义不同但非缺陷的行为（两库一致，当前实现不同）

| 类别 | 案例 | 内容 |
|---|---|---|
| Setext | 02/18/19 | 两库识别 Setext（`===`→H1、`-`→H2），当前实现不识别。**案例 19 证实假阳性通过方向**：裸标题行 `决策内容` + `-` → 被判 H2 满足必需章节；案例 18 证实噪音方向：正文行 + `---`（分隔线意图）→ `unrecognized` 噪音。comrak 有 `setext` 原生标志可过滤；pulldown-cmark 事件流无标志，需源码区间嗅探（实测可行） |
| 嵌套标题 | 13/21 | 引用块内 / 列表项内的 H2，两库计为标题（CommonMark 正确），当前实现不计 |
| 行内代码形态 | 09 | `## 使用 \`#\` 命令`：当前保留反引号原文，库解析为行内代码丢反引号；只影响 `unrecognized` 报告文本形态，不影响四模板正典标题匹配（正典标题不含反引号） |
| 空标题 | 23 | `##`（无内容）：当前实现丢弃；库适配需过滤空标题 |

## 6. 交付物 4：对现有 `extract_headings()` 的替换可行性

**结论：已实证可行（非纸面推断）。**

实验实现了两类目标替换实现并逐一对比：

1. **契约保持验证（7 向量全一致，KEEP-CONTRACT）**：PR #34 全部既有测试向量——四模板骨架、`heading_extraction_ignores_fences_h1_and_h3` 测试文档、`complete_document`（乱序 + 收尾 `##` + 多余空白）文档、`missing_required` 文档——「库 + 过滤」替换实现输出与当前实现**逐字节一致**。替换后 `pc::templates` 7 个单测 + `pc_doc_templates.rs` 7 个集成测试保持全绿。
2. **hybrid 原型（推荐方案，见 §7）变化面精确收敛**：对全部 24 案例逐一对比，相对当前实现的变化**恰好为 6 个既定修正**（05/07/08/14/20/24），Setext/嵌套/空标题/行内代码形态零变化。

契约稳定面确认（替换后全部不动）：

- `validate_markdown(template, markdown)` 签名与 `TemplateValidation`（key/version/ok/missing/unrecognized）结构；
- 唯一调用点 `object.rs:75-76`；审计 `template` 字段；兼容模式（报告不阻断写入）；
- 四模板章节声明（必需/可选、正典标题）与 `normalize_title` 比较逻辑；
- 集成测试对报告 `ok` / `missing` 内容 / template_key / 审计形状的断言全部基于 ATX 中文标题，实测兼容。

## 7. 交付物 5：推荐方案及理由

**推荐：`pulldown-cmark 0.13`（`default-features = false`）+ `into_offset_iter` 混合适配**（原型实测通过，约 45 行）：

- **结构判定交给 CommonMark 引擎**（什么行是标题、围栏开启/关闭、嵌套）→ 修复 P2-1 全家族（围栏长度 / 长开短闭 / info string / 列表项围栏 / HTML 块）；
- **标题文本用源码区间切片 + CommonMark 收尾闭合规则**（仅剥「前有空白」的收尾 `#` 序列）→ 修复 P2-2，且文本形态与现状完全一致（反引号保留，`unrecognized` 无形态漂移）；
- **Setext / 嵌套 / 空标题按现行 ATX-only 契约过滤**（源码不以 `#` 开头即 Setext；BlockQuote/List/Item 容器栈计数）→ 除两个 P2 外行为零变化。

理由（按首要原则「兼容现有模板校验契约」排序）：

1. 契约保持最大化：变化面实证收敛于两个 P2 缺陷家族；
2. 成本最小：边际新增依赖 ≈1 crate；MIT；MSRV 1.71.1 不抬基线；秒级编译；
3. 维护信号强：rustdoc 同款引擎，240M+ 下载，上游演进慢；
4. 符合「不继续扩展自研 Markdown 语法解析器」的方向：替代方案「只修两处 P2、保留其余 4 类已知偏差」需要在行级扫描器里继续长围栏状态机（info string / 列表项 / HTML 块），正是本 PR 明确要停止的方向；「暂不替换」则把已知偏差带入未来强制校验模式（假阴性/假阳性两个方向都已在实验中实证）。

**comrak 定位**：合格备选（行为与 pdc 全案例一致）；若 Owner 更看重显式 CommonMark 全语义（原生 `setext` 标志、AST 直观）且接受 +20 crates / edition 2024 / MSRV 1.89 / BSD-2，可选之；就本 PR 契约保持目标而言，其相对优势已被更低成本方案覆盖。

## 8. 交付物 6：预估修改文件范围（3 文件 + lock，零 migration）

| 文件 | 变更 |
|---|---|
| `Cargo.toml`（workspace.dependencies） | `+ pulldown-cmark = { version = "0.13", default-features = false }` |
| `crates/pm-application/Cargo.toml` | `+ pulldown-cmark.workspace = true` |
| `crates/pm-application/src/pc/templates.rs` | `extract_headings()` 内部替换为适配器（原型约 45 行）；`Heading` / `normalize_title` / `validate_markdown` / 模板资产不动；测试模块补两个 P2 回归案例 |
| `Cargo.lock` | cargo 重新生成（净增 1–2 包） |

**不触碰**：`object.rs`、字典/迁移 SQL、`TemplateValidation` 消费面、Proposal / Approval / Publish 治理边界、PR 功能范围。

## 9. 交付物 7：可能引入的兼容性风险

1. **残余行为差异（过滤后仍存在，须在启用强制校验前披露）**：列表项续行段落中的伪标题（后续行缩进 ≤3 的 `##` 行）CommonMark 不计、当前实现计——方向为「校验更保守」，兼容模式下仅报告形态差异。
2. **案例 08 修正方向是「多识别」**：曾误判围栏吞掉的合法标题现在被正确识别，`missing` 可能变小 / `unrecognized` 可能变多——报告内容变化是缺陷修复本身的语义，落地时应在 PR 描述明示。
3. **Setext 过滤是有意的「非 CommonMark 全集」**：与现行「CommonMark ATX 实用子集」文档声明一致；未来若放开，去掉一层过滤即可，但案例 19 的假阳性通过方向必须先评估。
4. **pdc 源码区间切片依赖 0.13 offset 语义**：上游若改 offset 行为，契约向量测试会先红——建议随替换一并入库为回归测试。
5. **0.x 版本策略**：workspace 版本约束 + lock 锁定控制升级窗口。
6. **集成测试夹具**：现有断言全部兼容；若测试正文日后引入「正文行紧贴 `---`」写法，Setext 过滤层已覆盖，不构成风险。

## 10. 交付物 8：明确结论

**推荐采用 `pulldown-cmark`（0.13，`default-features = false`），以「引擎判定结构 + 源码切片取文本 + Setext/嵌套/空标题过滤」的混合适配替换 `extract_headings()` 内部实现。** 实验证实：修复全部两个 P2 缺陷及其家族案例（围栏长度 / 长开短闭 / info string / 列表项围栏 / HTML 块 + `C#` 截断），同时在四模板骨架与全部既有测试向量上与现有实现输出逐字节一致；不触碰模板资产、校验契约、写入面、兼容模式、治理边界与数据库迁移；依赖边际成本约 1 crate。

comrak 为合格备选（全案例行为一致），但依赖/编译/MSRV 成本数倍于此需求所需；「暂时保留现有实现」不推荐——两个 P2 之外尚有 4 类已实证的围栏/嵌套偏差，继续修补自研解析器即为本 PR 明确要停止的方向。**最终采用决策属 PR #34 实现授权范围，待 Owner 裁决；本轮未做任何代码或依赖变更。**

## 11. 证据与复跑

| 证据 | 位置 / 值 |
|---|---|
| 参照基线提取 | `C:\projects\review-tmp\pr34-templates-eval\templates.rs`（`git show 0cb0d6d7:crates/pm-application/src/pc/templates.rs`，仓外未版本化） |
| 实验 crate | `C:\projects\review-tmp\pr34-md-lib-eval\`（`src/main.rs` 含 24 案例电池 + 契约保持验证 + hybrid 原型；`cargo run` 复跑；依赖 pulldown-cmark 0.13.6 + comrak 1.4.0，仓外独立 Cargo.lock，不污染任何仓库） |
| 版本元数据 | crates.io API：pulldown-cmark max 0.13.6 @2026-10-30；comrak max 1.4.0 @2026-12-09（下载量见 §4） |
| 主线状态 | 本报告提交时 dev-ai-om main = `e821b01`；ai-pm PR #34 评估期间 HEAD 未漂移（`0cb0d6d7`） |
