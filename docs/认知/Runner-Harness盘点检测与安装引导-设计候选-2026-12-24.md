# Runner Harness 盘点/检测与安装引导 — 设计候选 V0.1（DEV-TASK-133 已批准设计的范围修订）

- 状态：**已批准（Owner 2026-12-24「批准 138（按推荐）」）**——评审（CHANGES REQUIRED，blob `6e64be44`）+ 修复轮 r1（blob `1b5c282d`）+ 定向复核通过（F-1…F-10 全 CLOSED，blob `dc98c078`）闭环后 Owner 批准：**OC-138-1…5 全部确认**。配套协议已合并为 [IVP-SEM-RUNNER-INSTALL-001](../../protocol/IVP-SEM-RUNNER-INSTALL-001.md) **Approved 0.2.0**；执行边界附记（固定引导提示词合法化）随批准落地
- 日期：`2026-12-24`
- 任务：[DEV-TASK-138 — Runner Harness 盘点/检测与安装引导设计](../开发/任务/DEV-TASK-138-Runner-Harness盘点与安装引导设计.md)
- 协议交付：[IVP-SEM-RUNNER-INSTALL-001](../../protocol/IVP-SEM-RUNNER-INSTALL-001.md)（0.2.0 增量已合并，Approved）
- 性质：设计文档；已批准≠实现授权——实现随 [DEV-TASK-135](../开发/任务/DEV-TASK-135-无人值守MCP初始安装实现-sem-Runner.md) 契约修订后派发

## 1. 上下文基线（认知加载披露，开工时钉住）

### 1.1 仓内基线（dev-ai-om main，开工 HEAD）

- **开工基线钉定**：`Idevance/dev-ai-om` main = `df9f5fc5b18fa748b68634eb6a4b731791a6f3d9`（2026-12-24 14:45，fetch 后与 origin/main 一致）；本设计全部仓内实读基于该 HEAD。
- 任务契约：DEV-TASK-138 blob `01c62a46631233e5fe2df07d3097dad446f9515c`。

| 来源 | 精确版本 / blob | 关键事实 |
|---|---|---|
| [DEV-TASK-133 设计候选（已批准）](无人值守MCP初始安装-设计候选-2026-12-24.md) | blob `cc3818ff567170ed6ba1581d67fa57739ccabc99`（批准版；契约引用的 `b4879653` 为批准前 Draft 版，两版差异仅状态头 3 行，`git diff` 已核） | 八域定案；R-133-1…4；OC-1…OC-5；O-1…O-9；**O-3 备选「Harness 自拉取凭据、Runner 不经手」存续**（本设计复活裁定对象）；字段化白名单不变量；双命名体制 |
| [IVP-SEM-RUNNER-INSTALL-001](../../protocol/IVP-SEM-RUNNER-INSTALL-001.md) | blob `f5ec0dba2c1a1d789b8b0ea83df1d66e103e846f`（Approved 0.1.0） | 四端点家族；`command_kind` 0.1.0 仅 `harness_install`（§5.1）；phase 枚举 `download\|verify\|install\|configure\|validate`；单槽/幂等/stale 非终态；§10 枚举演进规则（加值 = minor 须三端同时发版，否则 major）；§5.6 Runner 本地事务；credential 字段含 `kind=none` 形态 |
| [执行边界：SEM、Runner、Harness 与 MCP](执行-边界-SEM-运行器-执行框架-MCP.md) | blob `f39b0716739f46b9c0dbe5a0a7cb60d6e91dfd02` | 2026-12-15 重申：Runner 仅 Harness 启动器与监督器；强制规则 1/3/4（不注入业务 Task/Prompt/上下文；不暗中中继 Prompt）；「最小引导信息：taskId + 已批准的非机密启动元数据」；**2026-12-24 附记：Runner 机器准备面已批准**（R-133-1…4 采纳）——本设计修订对象 |
| [技术决策基线登记册](../治理/技术-决策-基线-登记册.md) | blob `fc7bd5922d8acb8bc3dc283bbfd73a60c64f4b3f` | **TB-013**：`cpk_` 仅允许出现在 Harness 的 MCP 配置中，Runner 配置不得出现；**TB-007**：Runner 不注入/转发/解释业务提示词；**TB-002/TB-004**：Service JWT 与 Bootstrap 体系（Runner enrollment 链不属其域）；**TB-016**：先查目录再实现 |
| [IVP-SEM-RUNNER-DATA-001](../../protocol/IVP-SEM-RUNNER-DATA-001.md) | blob `69cc356a4fecc9ff612f59762f2a8f08066c4f37`（Approved 1.1.0） | 六端点家族线路冻结；1.1.0 `host_env` 心跳增量先例（Runner 自报环境事实 + ops 读面呈现）；§10 枚举演进纪律；§11 redaction 先例 |
| [IVP-SEM-OPS-001](../../protocol/IVP-SEM-OPS-001.md) | blob `23261f0c672896b447bba6c8e47f4385da1b9c30`（Approved 0.3.0） | ops 读/写面；0.3.0 `host_env` 呈现先例（Runner 详情）；0.4.0 写面增量为 133 安装发起预留；TB-010 errata roles→scope 模式 |
| [DEV-决策-015](../开发/决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md) | blob `8122b405b130209963586a1a7892871b0fad9989` | **D15-4**：认知内容禁止环境绑定绝对 URL；环境绑定值属部署配置——本设计据此区分「认知内容域」（本文档不钉平台真实 URL）与「引导元数据域」（部署配置，经协议字段传递） |

### 1.2 七工具官方文档 web 实查（检索时点：2026-12-24 14:45–15:30 GMT+8）

> 取证纪律（契约 §4）：逐项钉 URL + 版本 + 检索时点；查不到的如实登记「不可检测/未证实」，不推断补齐。标注 ⚠️ 的条目为镜像站/第三方佐证（官方主站可达时以官方为准）；实现任务（135 解除暂停后）须复核时效。**r1 补录：trae 两项证据（Linux 系统要求 / TRAE CLI 非交互执行）来源与抽核时点 = DEV-REVIEW-138 评审者 web 抽核（2026-12-24，docs.trae.cn 官方文档直接抓取核实，见评审报告 §6）；workbuddy「官方无 Linux 版记载」随同复核——r1 时点仍未证实存在 Linux 版，登记维持，实现期复核。**

| # | 工具 | 实查来源（URL） | 版本/时点事实 |
|---|---|---|---|
| 1 | OpenCode CLI | 官方配置文档 `https://opencode.ai/docs/config`（中文镜像核验 `https://opencode.ai/docs/zh-cn/config`）；CLI 参考 `https://opencode.ai/docs/cli`；MCP `https://opencode.ai/docs/mcp-servers`（镜像 ⚠️ `opencode.ubitools.com/zh-cn/mcp-servers/` 佐证） | v1 `opencode-ai` 1.19.6 维护线 / v2 `@opencode/cli` 2.5.0 线（延续 133 设计候选 §5.1 盘点 + 安装页 ⚠️ `opencode.asia/zh-tw/installation` 核验 2026-12-09）；Windows 原生二进制为实验性，官方建议 WSL2 |
| 2 | OpenCode Desktop | 桌面文档 `https://opencode.ai/desktop`（镜像核验 ⚠️ `https://www.opencode.asia/zh-cn/desktop-app`，页面自注核验 2026-11-17；⚠️ `open-code.co/cn/download.html` 佐证资产名） | 桌面包 `opencode-desktop-win-x64.exe` / `win-arm64.exe` / `.deb` / `.rpm` / `.AppImage`；**桌面应用读取与 CLI 相同的 OpenCode 配置，并以后台服务方式拉起 OpenCode CLI**（关键事实：MCP 注册面 = CLI 配置面）；Electron userData：Windows `%APPDATA%\ai.opencode.desktop\`、Linux `~/.config/ai.opencode.desktop/`（页面自注 Windows/Linux 未实测） |
| 3 | Z-Code（智谱） | 官方入口 `https://zcode.z.ai`；MCP 文档 `https://zcode-ai.com/cn/docs/mcp-services`（与官方入口同内容的文档站）；安装 ⚠️ 第三方实测 `https://loli.nn.kg/2026/08/28/zcode-agent-installation-guide`（v3.9.2，2026-08-26） | 智谱 ADE 桌面应用；平台支持 macOS / Windows(x64/ARM64) / Linux(x64/ARM64，AppImage/DEB/RPM)；MCP 配置路径（官方文档明示）：用户级 `~/.zcode/cli/config.json` 键 `mcp.servers`、工作区级 `<项目>/.zcode/config.json`、兼容层 `~/.agents/mcp.json` 键 `mcpServers`（同作用域 `.zcode` 有服务则 `.agents` 整体跳过） |
| 4 | DeepSeek Harness（DSH） | MCP 客户端文档 `https://deepseekdsh.com/zh/deepseek-harness-mcp`（⚠️ 社区文档站，与官方发行插件名一致）；官方仓库文档 ⚠️ `https://github.com/dizthebot/deepseek-harness/blob/master/docs/user/guide/computer-use-mcp.zh.md`（dsh CLI / DSH_HOME / 安装事实）；插件生态佐证 ⚠️ `https://dshpluginhub.ai/zh/plugins/dsh-mcp-tools`（DSH 0.2.x 线） | `dsh` CLI（npm `@deepseek-ai/dsh`）+ 桌面端 + `dsh web`；`DSH_HOME` = macOS/Linux `~/.dsh`、Windows `%USERPROFILE%\.dsh`；官方 MCP Client 插件 `@deepseek-ai/dsh-mcp-client`，配置于 profile 文件 `$DSH_HOME/profiles/<name>/cordis.patch.yml`；0.2.x 线（2026-11/12 活跃） |
| 5 | Codex（OpenAI） | 配置基础 `https://learn.chatgpt.com/docs/config-file/config-basic`（官方文档域）；MCP `https://developers.openai.com/codex/mcp`（经 ⚠️ 第三方客户端指南 `codexinsider.com/config/connect-an-mcp-server`、`github.com/epugh/solr-mcp` docs 佐证字段集）；非交互模式 `https://developers.openai.com/codex/exec`（经 ⚠️ `codex-cnblog.com/docs/non-interactive-mode` 镜像佐证 `codex exec` 全文） | 用户级配置 `~/.codex/config.toml`（Windows `C:\Users\<you>\.codex\config.toml`）；项目级 `.codex/config.toml`（仅受信项目）；系统级 `/etc/codex/config.toml`（Unix）；MCP = `[mcp_servers.<name>]` 表（`url` / `bearer_token_env_var` / `http_headers` / `command`+`args`）；`codex mcp add <name> --url ...`；`codex exec "prompt"` 非交互、`codex exec -` stdin 读全文 |
| 6 | Trae | 官方 MCP 文档 `https://docs.trae.ai/ide/add-mcp-servers`（国际）；`https://docs.trae.cn/solo_remote-mcp-server`（国内）；**系统要求 `https://docs.trae.cn/enterprise_system-requirements`（r1 补录，来源 = DEV-REVIEW-138 评审抽核 2026-12-24 直接抓取核实）**；**非交互执行 `https://docs.trae.cn/cli_non-interactive-execution` + 命令行参数 `https://docs.trae.cn/cli_command-line-parameters`（r1 补录，同上抽核）** | TraeCode 桌面 IDE + **TRAE CLI（`traecli`）**；MCP 项目级 = 项目根 `.trae/mcp.json`（`mcpServers` JSON）；全局 = 设置 → MCP UI（**全局配置文件路径官方文档未记载**）；**官方系统要求证实 Linux 支持（Ubuntu 20.04+ / Debian 10+，x86_64/ARM64；原文「TRAE Plugin 和 TRAE CLI 则支持 Linux」）——r1 更正：初稿「官方平台支持仅 macOS / Windows，无 Linux 版」登记失实，经评审抽核官方文档推翻** |
| 7 | WorkBuddy | 官方 MCP 指南 `https://www.workbuddy.cn/docs/workbuddy/From-Beginner-to-Expert-Guide/Function-Description/MCP-Guide` | 桌面应用；MCP 配置用户级 `~/.workbuddy/mcp.json`、项目级 `<项目>/.workbuddy/mcp.json`（键 `mcpServers`）；**自定义连接器写入配置后须在连接器管理页人工「信任」才启用**（官方文档「自定义连接器不会自动启用，这是刻意的安全闸门」）；平台支持 Windows/macOS（Linux 版未见官方记载） |

## 2. 问题定义与总链路

**需求原文（Owner 2026-12-24，经 DEV-TASK-138 契约转述）**：135 暂停的三项功能修订——①本机 OS 已装 harness 盘点（七项工具）；②各 harness 的 idevance MCP 注册检测；③未注册时 Runner 发起**固定引导提示词**、由 harness 经其 LLM 自装 idevance MCP 并携带平台地址。

**总链路（设计目标）**：

```text
Runner（目标机，机器准备面）
  │ ① 盘点：七工具安装检测（exec/安装痕迹/config 三级探测）
  │ ② 检测：各 harness 配置中 idevance MCP 注册判定谓词
  │      ── discovery 上报（Runner→SEM→ops 读面呈现）──▶ 运维台
  │ ③ 未注册 + ops 确认 ──▶ SEM 铸造引导命令（经 INSTALL-001 会话下发）
  │ ④ Runner 校验固定引导提示词模板（hash 钉住）→ 经该 harness 的
  │     headless/CLI 注入通道启动 harness，注入固定提示词
  │      （提示词只含：模板文本 + 平台地址 + 一次性 setup_ticket，零业务内容）
  ▼
Harness 内置 LLM 阅读提示词 → 访问平台引导安装端点（携 ticket）
  → 取回 MCP 注册信息 → 自行写入自身 MCP 配置（cpk_ 只落此处，TB-013）
  ▼
Runner 复检判定谓词（LLM 自报不作数）→ 结果上报 → ops 终态呈现
```

**域对象定义（本设计裁定）**：**「Harness 盘点」**= 一次性/低频机器准备面的只读探测动作，产物 = 七工具安装与注册状态事实集；**「引导命令」**= 机器准备面的写入性动作，授权语义与 133 安装命令同源（ops 人工发起）；其产物 = 目标 harness 含 idevance MCP 注册信息的自身配置。它不是 Task 执行、不进入业务执行链。

## 3. 决策清单（一览）

| # | 决策域 | 结论 | 状态 |
|---|---|---|---|
| D138-1 | Harness 盘点 | 七工具三级探测矩阵（§4）；workbuddy-Linux / 各桌面进程名如实登记待核验；**trae-Linux r1 更正为官方证实支持（评审抽核）** | 定案（含登记；r1 修订） |
| D138-2 | idevance MCP 注册检测 | 五工具文件级判定谓词 + 两工具谓词受限（trae 全局路径未证实——A 级探测 r1 恢复 / workbuddy 信任态不可文件检测）；「已配置 ≠ 已信任启用」区分成文 | 定案（含受限登记） |
| D138-3 | 固定引导提示词 artifact + 注入通道 | 模板 artifact（固定/版本化/零业务内容/hash 钉住）；已证实通道 = opencode `run` / codex `exec` / **trae `traecli exec`（r1 增补，官方文档证实）**；其余如实登记；**R-138-1…3 执行边界修订提案**（§6） | 定案（提案待 Owner；r1 修订） |
| D138-4 | 平台地址传递 + cpk_ 自拉取 | 平台地址经命令字段下发（Runner 配置兜底），不硬编码；**cpk_ 自拉取路径复活 133 O-3 备选并定为主路径**：setup_ticket 一次性凭据 + 平台引导安装端点，cpk_ 平台→Harness 直达，Runner 与提示词通道零经手 | 定案（OC-138-4 待 Owner） |
| D138-5 | 触发与编排 | enroll 后首检（自动、只读）+ Runner 进程启动首检 + ops 手动；**盘点自动上报、引导命令 ops 确认后发**；上报落点 = INSTALL-001 新增 discovery 端点 + OPS-001 读面增量声明 | 定案（OC-138-5 待 Owner） |
| D138-6 | 与 133/INSTALL-001 关系 | **并存分工**：LLM 自装为主路径（有通道工具）、字段化命令安装为 fallback；INSTALL-001 走 0.2.0 增量修订提案（同机器准备面），不新建协议记录；已批准 0.1.0 语义零改动 | 定案（OC-138-3 待 Owner） |
| D138-7 | OC 确认点 | OC-138-1…5（§9），全部提请 Owner，不私定 | 定案（清单） |

## 4. D138-1 — Harness 盘点（域①）：七工具三级探测矩阵

### 4.1 探测级设计（定案）

每工具按三级探测取**组合**（任一级命中即 `detected=yes`，多级命中记方法列表）：

- **A 可执行命令级**：PATH 探测 + `--version` 成功执行（版本回填）。
- **B 安装痕迹级**：Windows = 注册表卸载项 / 标准安装目录；Linux = 包管理器（dpkg/rpm）或标准路径。
- **C config 存在级**：该工具 MCP/主配置文件存在（不解析成功也可作安装旁证）。

结果数据形态（discovery 报告内每工具一条）：

```text
{ tool_id, os: windows|linux, detected: yes|no|n/a|unknown,
  method: [exec|install_trace|config_present ...], version?,
  config_paths?, mcp_registered: true|false|null,
  predicate_detail?, guidance_channel: cli_headless|conditional|none|unverified }
```

- `mcp_registered=null` = 装了但谓词不可判定（如配置解析失败、信任态不可见）；`detected=unknown` 仅用于探测手段本身失效（权限不足等），不做推断补齐；`detected=n/a` = 工具在该 OS 官方不支持（平台支持矩阵否定），探测矩阵恒 `no`。
- **未注册 ≠ 未安装**：`detected=yes ∧ mcp_registered=false` 独立成态（`installed_not_registered`），ops 呈现区分。

### 4.2 七工具探测矩阵（Windows + Linux，逐项实查定案）

| 工具 / tool_id | Windows 探测 | Linux 探测 | 可执行验证 | 依据 |
|---|---|---|---|---|
| opencode-cli | A：PATH `opencode`；B：scoop/choco 清单或 npm 全局；C：`%USERPROFILE%\.config\opencode\opencode.json`（官方配置路径跨平台统一 `~/.config/opencode/`；Windows 原生为实验性，WSL2 内则检 WSL 文件系统——探测按 env 实际运行域执行，不跨 WSL 边界探测） | A：PATH；B：install script 落点 `~/.local/bin/opencode` 或包管理器；C：`~/.config/opencode/opencode.json` | `opencode --version` | §1.2 #1 |
| opencode-desktop | B：安装痕迹（安装包 `opencode-desktop-win-x64.exe`；Electron userData `%APPDATA%\ai.opencode.desktop\` 存在性作旁证；进程名/卸载注册表键**官方未记载**→ 登记待实现核验，不作为判定依据） | B：`.deb`/`.rpm` 包管理器或 AppImage 路径；C：`~/.config/ai.opencode.desktop/` 存在性旁证 | 无独立 CLI 可执行（desktop 非命令行工具）——版本探测经 userData 目录内版本痕迹或桌面安装清单，**实现期定案**（开放 O-138-2b） | §1.2 #2 |
| z-code | B：安装目录（官方安装器）+ C：`%USERPROFILE%\.zcode\cli\config.json` 存在；进程名未证实→登记待核验 | B：AppImage/DEB/RPM；C：`~/.zcode/cli/config.json` | 无已证实 CLI 可执行入口（桌面 ADE；`.zcode/cli/` 目录暗示存在 CLI 组件但未证实命令名）→ A 级登记**未证实**（O-138-1 族） | §1.2 #3 |
| deepseek-harness（dsh） | A：PATH `dsh`（npm 安装或桌面端「管理 dsh 命令」安装）；B：`%USERPROFILE%\.dsh\`（DSH_HOME）；C：`%USERPROFILE%\.dsh\profiles\*\cordis.patch.yml` | A：`which dsh`（npm -g 或 `/usr/local/bin/dsh`）；B：`~/.dsh/`；C：`~/.dsh/profiles/*/cordis.patch.yml` | `dsh --version` | §1.2 #4 |
| codex | A：PATH `codex`（npm `-g @openai/codex` / brew）；B：npm 全局清单；C：`%USERPROFILE%\.codex\config.toml` | A：PATH；B：同上；C：`~/.codex/config.toml` | `codex --version` | §1.2 #5 |
| trae | A：PATH `traecli`（TRAE CLI 官方证实非交互执行模式——Windows 安装形态实现期核验）；B：Windows 安装痕迹（`%LOCALAPPDATA%\Programs\Trae*` 惯例路径——VS Code fork 惯例，官方未记载→实现期核验）+ 卸载注册表项 | **r1 更正：官方系统要求证实 Linux 支持（Ubuntu 20.04+ / Debian 10+，x86_64/ARM64，TRAE CLI 支持 Linux——评审抽核 2026-12-24）**→ A：PATH `traecli`；B：包管理器（dpkg/rpm）或标准安装路径（具体安装形态与路径官方文档未逐一记载→实现期核验）；C：项目级 `.trae/mcp.json`（不作为机器级判定依据——不进项目工作区） | `traecli --version`（TRAE CLI） | §1.2 #6（r1 补录官方系统要求/CLI 文档） |
| workbuddy | B：安装痕迹 + C：`%USERPROFILE%\.workbuddy\mcp.json` 存在；进程名未证实→登记待核验 | 官方无 Linux 版记载→ 登记不可检测（r1 随同复核维持） | 无已证实 CLI——桌面应用 | §1.2 #7 |

**登记汇总（不可检测/未证实项，契约 §8 要求如实登记；r1 修订）**：
1. **r1 更正**：trae Linux 官方证实支持（初稿登记失实，经评审抽核推翻）——trae 升级为可检测 + 可引导工具；workbuddy Linux：官方仍无 Linux 版记载 → 登记不可检测（r1 随同复核维持）；
2. opencode-desktop / z-code / workbuddy 的进程名与（除 opencode-desktop 外的）卸载键、trae 的 Linux 具体安装路径形态：官方未记载 → 待实现期核验，不进入判定谓词；
3. z-code CLI 命令入口、workbuddy CLI：未证实 → A 级探测缺位，检测降级为 B+C 级。

## 5. D138-2 — idevance MCP 注册检测（域②）：机制盘点与判定谓词

### 5.1 各 harness MCP 注册机制盘点（实查汇总）

| 工具 | 注册机制 | 注册信息落点 | 管理命令 |
|---|---|---|---|
| opencode | 配置文件 `mcp.<name>` 键：`{type: "remote", url, headers, enabled}`（远程 HTTP MCP）；组织级 `.well-known/opencode` 远程配置可下发默认 MCP（`enabled:false` 待本地启用） | 全局 `~/.config/opencode/opencode.json(c)`；项目级 `opencode.json`；`OPENCODE_CONFIG`/`OPENCODE_CONFIG_CONTENT` env | `opencode mcp list` / `mcp auth` |
| opencode-desktop | **与 CLI 共享同一配置**（桌面应用以后台服务拉起 CLI） | 同 CLI 全局配置 | 同 CLI |
| z-code | 用户级 `~/.zcode/cli/config.json` 键 `mcp.servers.<name>`（远程条目用 `url`+可选 `headers`，`enable` 字段）；兼容 `~/.agents/mcp.json` 键 `mcpServers`（同作用域 `.zcode` 有服务则整体跳过 `.agents`） | 用户级（机器准备面只检用户级，不进项目工作区） | 设置 → MCP Servers UI |
| deepseek-harness | 官方插件 `@deepseek-ai/dsh-mcp-client`：profile 配置 `cordis.patch.yml` 内 insert 块 `{id, name: '@deepseek-ai/dsh-mcp-client', config: {serverName, transport: streamable-http|sse|stdio, url, ...}}` | `$DSH_HOME/profiles/<name>/cordis.patch.yml`（逐 profile） | 无（手编 profile 文件 / 桌面设置） |
| codex | `[mcp_servers.<name>]` TOML 表：远程 = `url` + `bearer_token_env_var`（值在 env）**或** `http_headers`（静态值落文件）；注册命令 `codex mcp add <name> --url <url> [--bearer-token-env-var VAR]` | 用户级 `~/.codex/config.toml`（项目级仅受信项目；系统级 `/etc/codex/config.toml`） | `codex mcp add` / `codex mcp list` |
| trae | 项目级 `.trae/mcp.json`（`mcpServers` JSON）；全局经设置 UI（文件路径未证实）；**r1：TRAE CLI 存在（官方文档证实，`traecli` 含非交互执行）——CLI 自身的 MCP 配置形态官方文档未记载，随 O-138-3 复查** | 项目根 `.trae/mcp.json`（机器级全局落点未证实 → O-138-3） | 设置 → MCP UI；`traecli`（CLI 入口） |
| workbuddy | 用户级 `~/.workbuddy/mcp.json`（`mcpServers` JSON；`type: http` + `url` + `headers.Authorization`）；**写入配置 ≠ 启用：自定义连接器须人工「信任」** | 用户级（机器准备面只检用户级） | 连接器管理 UI |

### 5.2 「已注册 idevance MCP」判定谓词（定案）

谓词参数由 SEM 引导命令/平台配置下发（**不硬编码**）：`server_name`（默认建议 `idevance`）+ `platform_base_url` 前缀。**自主首检路径（enroll 后首检 / 进程启动首检，无命令）的谓词参数与 §7.1 `platform_base_url` 兜底同源 = Runner 本地配置（enrollment/部署时配置）**，不另设来源（r1 补成文，评审 F-8）。

| 工具 | 谓词（机器准备面 = 仅机器级/用户级配置，不进项目工作区） | 可靠性 |
|---|---|---|
| opencode（cli/desktop 共用） | 解析全局+系统配置 JSON → `mcp` 对象存在键 = server_name ∧ `type=remote` ∧ url 前缀 = platform_base_url ∧ `enabled !== false`。⚠️ 项目级/远程 `.well-known` 配置不在机器级谓词内 → 谓词结论限于用户级注册 | 高 |
| z-code | 解析 `~/.zcode/cli/config.json` → `mcp.servers` 含 server_name ∧ `enable !== false` ∧ url 前缀匹配；`.zcode` 有服务时跳过 `.agents` 兼容层（按官方读取规则）；`.zcode` 无服务时查 `~/.agents/mcp.json` `mcpServers` | 高（用户级） |
| deepseek-harness | 枚举 `$DSH_HOME/profiles/*/cordis.patch.yml` → 任一 profile 文本含 `@deepseek-ai/dsh-mcp-client` 块 ∧ `serverName` = 目标 ∧ `url` 前缀匹配。实现须 YAML 结构化解析；解析失败 → `mcp_registered=null`（不猜） | 中（逐 profile，profile 枚举即全集） |
| codex | 解析 `~/.codex/config.toml`（+ 系统级）TOML → `[mcp_servers.<name>]` 含目标名 ∧ `url` 前缀匹配。项目级 `.codex/config.toml` 不检（不属于机器准备面） | 高 |
| trae | **受限（r1 维持受限登记，A 级探测恢复）**：全局配置文件路径仍未证实 → 机器级「已注册」判定**不可靠**；谓词只能基于项目级 `.trae/mcp.json`（且 Runner 不知道项目目录全集）→ 登记 `mcp_registered=null` + `predicate_detail=global_path_unverified`，ops 呈现「检测受限」；TRAE CLI 自身 MCP 配置形态随 O-138-3 实查后再升级谓词 | 低（显式受限） |
| workbuddy | 解析 `~/.workbuddy/mcp.json` → `mcpServers` 含 server_name ∧ url 前缀匹配。**「已配置 ≠ 已信任启用」**：信任态在应用内部、不可文件检测 → 谓词真仅表示「已配置待信任或已信任」，`predicate_detail=trust_state_not_visible` | 中（显式受限） |

**红线**：谓词判定是 Runner 的本地只读文件解析，不做任何带凭据的 MCP 连通性探测（延续 133 §7.2 定案 5 的同族边界——Runner 不成为凭据使用者）；端到端连通性验证 = 引导完成后 harness 首次真实运行（执行链，非本设计）。

## 6. D138-3 — 固定引导提示词 artifact 与注入通道（域③，核心）

### 6.1 提示词 artifact 设计（定案）

- **权威与版本化**：固定引导提示词模板由**平台/SEM 侧模板库**持有，逐模板 `{template_id, version, sha256, body}`；版本化且不可变（改文 = 新版本）。Runner 不构造、不改写、不拼接——命令携带 `{template_id, template_sha256, template_body}`，Runner 落盘前先校验 sha256，不符即 `failed(phase=dispatch, reason_code=template_hash_mismatch)`（r1 对齐协议 §G.1/§G.5：hash 校验发生在注入前的 dispatch 相位）。
- **内容约束（可验证）**：模板 body ①零业务内容（无 Task/prompt/上下文/结果语义，评审可逐字核验）；②内容固定于「引导 harness 的 LLM 完成 idevance MCP 注册」这一件事，含占位符槽位仅限：`{{platform_base_url}}`、`{{setup_ticket}}`、`{{server_name}}`（占位符词表封闭，新增须协议修订）；③不携带 `cpk_` 值（TB-013：凭据不经提示词通道）。
- **落点纪律**：模板 body 属引导元数据（部署配置域，D15-4 不禁），但**本设计文档不钉任何环境 URL**；模板正文样例以占位符呈现（§6.4）。Runner journal 对 template_body 的落盘：允许（零业务内容、零凭据），但 `setup_ticket` 值一律脱敏（只记 ticket_id/指纹——ticket 视同凭据级纪律，见 §7.3）。

### 6.2 各 harness 提示词注入通道（实查定案）

| 工具 | 注入通道 | 取证 | 判定 |
|---|---|---|---|
| opencode CLI | `opencode run "<固定提示词>"`（非交互 run 命令；`--format json` 可机读；`--attach` 可连常驻 serve 实例） | 官方 CLI 文档（§1.2 #1） | ✅ **支持** |
| codex | `codex exec "<固定提示词>"`（非交互；`codex exec -` stdin 读全文；`--json` 可机读） | 官方非交互模式文档（§1.2 #5） | ✅ **支持** |
| opencode-desktop | 桌面本体无 headless 提示词入口；但与 CLI 共享配置——机器同装 CLI 时走 CLI 通道；desktop-only 时不可 | §1.2 #2 | ⚠️ 条件支持（同装 CLI）；desktop-only 登记**不支持** |
| z-code | 桌面 ADE，CLI 非交互提示词通道未证实 | §1.2 #3 | ❌ 未证实（O-138-1 族；fallback 路径） |
| deepseek-harness | `dsh` CLI 与 headless profile 存在，但非交互提示词形态未在检索中证实 | §1.2 #4 | ❌ 未证实（O-138-1 族；fallback 路径） |
| trae | `traecli exec "<固定提示词>"`（**r1 更正**：TRAE CLI 非交互执行模式官方文档证实——`traecli exec [PROMPT]`，`--json` JSONL stdout；实机行为实现期复核） | 官方非交互执行文档 + 命令行参数文档（§1.2 #6，r1 补录） | ✅ **支持** |
| workbuddy | 桌面 GUI only；且信任闸门（人工「信任」点击）使全自动闭环不可能 | §1.2 #7 | ❌ 不支持 |

**通道使用的边界语义**：Runner 经支持通道启动 harness 时，仅注入固定提示词 artifact 全文（校验 hash 后原样传递）；不附加任何 Runner 生成文本；harness 进程以一次性引导会话运行（引导完成即退出或由 Runner 按命令终态回收），Runner 对其监督**仅限进程事实**（延续机器准备面定性，R-133-2 不被扩张）**+ 引导会话输出的有限采集（r1 成文，评审 F-2，OC-138-2/OC-138-3a 呈报材料）**：Runner 仅可对引导会话 stdout 做**固定特征匹配**（用于 `ticket_redeem_failed` 诊断分类，见 §7.3）——匹配原文不落 journal/日志/审计，命中与否只以诊断归类呈现，redaction 同凭据级纪律（ticket 值零明文）；不做其他任何解释，不参与状态机终态判定（终态判定唯一依据 = 复检谓词）。**未启用有限采集时（实现可配置关闭），诊断归类一律 `guidance_not_completed`。**

### 6.3 执行边界修订提案 R-138-1…3（显式成文，提请 Owner，不私定）

> **提案 R-138-1（固定引导提示词 = 合法的最小引导元数据扩展）**
> 执行边界文档 2026-12-15 强制规则 1 的「最小非机密启动元数据」清单，新增一类合法成分：**平台签发的固定引导提示词 artifact**——按 `template_id + version + sha256` 引用，内容固定、版本化、零业务内容、占位符词表封闭（`platform_base_url` / `setup_ticket` / `server_name`）。Runner 在**机器准备面**内按引导命令携带并原样注入 harness，不构造、不改写、不拼接。执行链（业务 Task 派发）内该成分**不得出现**——执行链引导元数据维持「taskId + 非机密启动元数据」不变。
> —— **Owner 确认点 OC-138-1**：接受/修订/拒绝本条边界扩展。

> **提案 R-138-2（隔离保证的可验证机制）**
> 引导路径与业务提示词禁令（规则 1/3/4）的隔离保证，按以下四项可验证机制锁定：①**模板权威单源**：模板库唯一持有者 = SEM/平台侧，模板 body 永不出现在 Runner 代码/配置字面量中（Runner 只消费命令内嵌 template_body 并校验 sha256）；②**字段封闭**：引导命令字段封闭清单（协议提案 §G.1）无任何自由文本/命令字段；③**生命周期分离**：引导命令（`command_kind=harness_guidance`）与执行派发（DATA-001 delivery）是不同协议、不同状态机、不同审计账；④**审计可核**：SEM/Runner 审计只记 `template_id + sha256 + 命令 id + ticket 指纹`，不记提示词展开文本与 ticket 值；**SEM 铸造环节审计链（r1 补强，评审 F-7）**：SEM 铸造引导命令的审计记录须含 `{template_id, template_version, 模板原文 sha256, 替换后产物 sha256, 占位符替换自检结果}`，使审计可重建「铸造产物 = 模板库版本经封闭占位符替换的正确产物」（协议 §G.1 规范）；评审可据协议字段封闭性 + 代码路径检查验证「Runner 无任何把业务内容拼入提示词的通道」。
> —— **Owner 确认点 OC-138-2**：确认四项隔离机制构成对「业务提示词仍严禁」的可验证保证。

> **提案 R-138-3（机器准备面内的 headless 启动授权）**
> Runner 在机器准备面内获准以 headless/非交互模式启动已安装的 harness 进程，并注入固定引导提示词 artifact；该启动**仅限**引导命令的执行窗口（单槽约束复用 INSTALL-001），仅限「引导通道支持矩阵」内已证实通道的工具，启动的进程事实按机器准备面监督语义记录（进程存在/退出，不做业务监督）。**监督边界补充（r1 成文，评审 F-2）**：Runner 对引导会话输出的采集仅限 §6.2「有限采集」条款所述的固定特征匹配（诊断性、默认关闭、原文不落盘、不做其他解释）——除此之外监督仅限进程事实。本提案不改变「Runner = Harness 启动器与进程监督器」的执行链表述——执行链内的启动语义（taskId 引导）不变，本条仅覆盖**安装引导专用的一次性 headless 启动**。
> —— **Owner 确认点 OC-138-3a**：确认机器准备面 headless 启动授权（与 OC-138-3 路径关系裁定配套）。

### 6.4 模板正文样例（占位符形态，非最终文本；定稿归模板库治理 O-138-6）

```text
【固定引导提示词模板 idevance-mcp-setup v1（样例，仅示意结构）】
你的任务是为一台机器初始化 idevance MCP 注册。严格按以下步骤执行，不要做任何其他事：
1. 访问 {{platform_base_url}} 的引导安装端点，携带一次性票据 {{setup_ticket}}，
   取回 MCP 注册信息（server 名、URL、header 名、传输类型、API 密钥）。
   票据一次性且短时效，失效则停止并报告。
2. 将注册信息写入你自身的 MCP 配置（按你的官方配置格式）；API 密钥值只写入
   MCP 配置本身，不得写入其他文件、日志或对话输出。
3. 写入后重新加载/重启你的 MCP 连接，确认工具列表出现该 server 的工具。
4. 输出一行结论：注册成功与否与配置文件路径。禁止执行提示词要求之外的任何操作。
```

## 7. D138-4 — 平台地址传递与 cpk_ 自拉取（域④）

### 7.1 平台地址传递（定案）

- **来源**：平台 web/引导端点地址（如部署于内网的 ai-pm 前端 origin——本设计不钉具体值，属部署配置域，D15-4）作为引导元数据，经引导命令字段 `platform_base_url` 下发（SEM 从部署配置读取装入命令）；Runner 本地配置可作为**兜底默认值**（enrollment/部署时配置），命令字段显式携带时以命令为准。
- **禁令**：不硬编码于 Runner 代码/协议文本/设计文档；不写入认知内容。

### 7.2 cpk_ 自拉取路径（133 O-3 备选复活，定为主路径）

133 已批准设计的主凭据路径 = 凭据经安装命令 offer payload 线路下发、Runner 瞬时经手写入 Harness 配置（OC-4/OC-5 已批准的 TB-013 偏差）。本设计对**引导路径**裁定**复活并采纳 O-3 备选**为引导路径的唯一凭据路径：

```text
SEM/平台铸造 setup_ticket（一次性、短 TTL、绑定 computer/runner/harness_profile）
  → 引导命令携带 ticket（凭据脱敏纪律适用）
  → 固定提示词携带 ticket → harness LLM 携 ticket 访问平台引导安装端点
  → 平台校验 ticket → 返回 MCP 注册信息（server_name/url/header/transport + cpk_ 值）
  → harness LLM 将 cpk_ 写入自身 MCP 配置（TB-013 落点，唯一持久落点）
```

- **TB-013 偏差逐处枚举（r1 重写，评审 F-1——按 R-133-4/OC-4/OC-5 先例格式，作为 OC-138-4 显式批准材料）**：TB-013 规定 `cpk_` 前缀平台 API 密钥**仅允许**出现在 Harness 的 MCP 配置中。引导路径实际使 `cpk_` 值出现在**三处非 MCP 配置位置**，逐一列明并标注缓解与可控性边界——
  - ① **平台引导安装端点响应体**（平台校验 ticket 后经 HTTPS 响应返回注册信息含 `cpk_` 值）——性质同构于 OC-5 已批准的「offer payload 线路传输」；缓解 = 传输走 HTTPS trusted ingress（与既有平台面同级纪律）、响应不落平台日志。
  - ② **harness LLM 上下文/内存**（harness 内置 LLM 阅读注册信息直至写入配置期间，`cpk_` 值存在于 LLM 上下文与进程内存）——**新增性质位置**：LLM 上下文是不可清零的文本上下文，其可控性**弱于** OC-4 批准的 Runner 瞬时内存（文本可能被 harness 自身持久化到会话存储，见③）；缓解 = 提示词样例明令「API 密钥值只写入 MCP 配置本身，不得写入其他文件、日志或对话输出」（软约束，LLM 方差残余见 §11-1/§11-6）。
  - ③ **harness 本地会话历史/工具调用记录残余**（harness LLM 执行「写入 MCP 配置」工具调用时，`cpk_` 值作为工具调用参数可进入 agent runtime 内部记录；会话历史对 `cpk_` 的复述亦为残余暴露）——与 §11-2 对 setup_ticket 承认的暴露面对称登记；缓解 = 会话属于目标机受管 harness 进程域、Runner 不可控不可审计（如实登记）；此位置的持久化禁令由 harness 自身治理承接，Runner 侧零经手零持久化纪律不变。
  - **持久化禁令不变**：Runner 配置、journal、日志、identity store、诊断包一律不得落 `cpk_` 值（TB-013 持久化禁令原样适用）；审计/日志只记密钥指纹，不记值。
  - **「收窄」定性限定（r1 修正）**：本路径相对 133 字段化路径的收窄**仅指 Runner 侧持久化面**（Runner 零经手、零持久化——相对 133 的 Runner 瞬时经手 + payload 线路）；在 harness LLM 上下文暴露（位置②③）上是新增位置，不构成 TB-013 合规性的整体升级。引导路径的 TB-013 合规性**依赖 OC-138-4 对上述三处偏差的显式批准**；「TB-013 收敛效果」等整体合规定性表述自本版删除。**两路径并存**：133 已批准偏差（OC-4/OC-5）仅对 `harness_install` 字段化路径存续，不被本设计推翻，也不被引导路径替换。
- **setup_ticket 认证面设计**：①铸造 = 平台（引导命令铸造时按 (computer_id, runner_id, harness_profile) 绑定签发）；②形态 = 不透明随机串（≥128 bit 熵），非 JWT（无业务语义）；③约束 = 一次性消费、TTL 默认 15 分钟（env 可调）、单 harness_profile 绑定、兑换成功即吊销；④兑换端点 = 平台侧新端点（落 ai-pm REST 面，**r1 修正引用（评审 F-9）：协议提案 §G.4 为 guidance phase 词表与状态机、非兑换端点草案**；兑换端点属跨程序通信，按 AGENTS §1.3 须按 PROTOCOL-TEMPLATE 新增协议草案并登记协议目录后方可实施——协议承载形态（新增 IVP 记录 vs 既有 ai-pm 面协议增量）显式归 O-138-5 呈报 Owner 裁定，线路定稿归平台 provider）；⑤传输 = harness→平台走 HTTPS（trusted ingress 门与既有平台面同级纪律）；⑥redaction = ticket 值零出现于日志/journal/审计/ops 面（只记 ticket_id + sha256 前 16 位指纹），与 133 凭据脱敏纪律同源同强度。
- **为什么 ticket 不是 TB-013 破界**：TB-013 约束对象是 `cpk_` 前缀平台 API 密钥；ticket 是短时效一次性兑换凭据，不在 TB-013 词表内，其纪律按凭据级处理（redaction 同强度）。此定性作为 OC-138-4 的一部分显式呈报。

### 7.3 失败语义（定案）

| 失败点 | 处置 |
|---|---|
| ticket 兑换失败（过期/已用/不匹配） | **终态判定依据 = Runner 复检谓词为假**（不变）；默认归类 `failed(phase=verify, reason_code=guidance_not_completed)`。**`ticket_redeem_failed` 为可选诊断归类**（r1 修正，评审 F-2）：仅当 Runner 启用 §6.2「有限采集」且固定特征匹配命中票据兑换失败特征时使用；**不参与状态机终态判定**（终态 outcome 恒为 failed、判定依据恒为谓词），仅改变 reason_code 诊断面；未启用采集时一律 `guidance_not_completed`。重试 = ops 新命令（新 ticket） |
| LLM 未完成/拒绝执行提示词 | Runner 复检谓词为假 → `failed(phase=verify, reason_code=guidance_not_completed)`（r1 对齐协议 §G.5：复检属 verify 相位；LLM 自报不作数） |
| 谓词复检通过但后续 harness 侧配置损坏 | 周期/手动重检如实呈现 `installed_not_registered`，ops 再发引导或改走 fallback |

## 8. D138-5 + D138-6 — 触发编排、上报落点与路径关系（域⑤⑥）

### 8.1 触发与编排（定案）

| 触发 | 动作 | 授权 |
|---|---|---|
| enroll 后首检 | Runner enrollment 完成 + 首个 data 会话建立后执行一次全量盘点+谓词检测，discovery 上报 | 自动（只读、无副作用、无凭据） |
| Runner 进程启动首检 | 每次 Runner 服务启动后执行一次（覆盖机器重装/新装工具场景） | 自动（同上） |
| ops 手动 | ops 台 Runner 详情页「重新盘点」→ 经 INSTALL-001 盘点命令（`command_kind=harness_discovery`）下发 | ops 确认（写面语义同 133 D7） |
| 未注册处置 | discovery 上报呈现 `installed_not_registered` → ops 在 Runner 详情页对**已证实通道**的工具发起「引导安装」（或对任意工具发起 133 字段化安装） | **ops 确认后发，不自动发**（OC-138-5 呈报二选一） |
| 周期盘点 | **默认关闭**（仅 enroll/启动/手动三触点）；若 Owner 要求周期化，env 开关 + 低频默认值随实现定案回填 | O-138-8 |

### 8.2 上报协议增量落点（声明）

| 增量 | 落点 | 状态 |
|---|---|---|
| discovery 上报（Runner→SEM） | INSTALL-001 **0.2.0 增量提案**：新增 Runner 发起端点 `POST /internal/runner/v1/install/discovery`（append-only 事实，`discovery_id` 幂等）+ 新 `command_kind=harness_discovery`（ops 手动触发盘点） | 提案 Draft（批准前不构成实施授权） |
| 引导命令 | INSTALL-001 **0.2.0 增量提案**：新 `command_kind=harness_guidance`（字段封闭清单 §G.1；phase 词表按 kind 细分） | 同上 |
| 盘点/检测结果 ops 呈现（SEM→web） | IVP-SEM-OPS-001 读面增量**声明**：Runner 详情页新增 harness 盘点/注册状态区块与 guidance 命令呈现；**端点定稿归 SEM provider**（随 OPS-001 0.4.0/0.5.0 增量演进；本设计不定义其线路） | 落点声明 |
| DATA-001 | **零触碰**（盘点不走心跳——数据重量与频率不适用 host_env 先例；冻结线路不动） | 不变 |

### 8.3 与已批准 133 设计 / INSTALL-001 的关系裁定（域⑥，定案）

1. **路径关系 = 并存分工，非取代**（OC-138-3 呈报）：
   - **LLM 自装（引导路径）为主路径**——适用于引导通道支持矩阵中 ✅ 工具（opencode CLI、codex、trae CLI（r1 增补）；条件支持：opencode-desktop 同装 CLI）；优势：零制品分发、零 Runner 凭据经手、适配各 harness 配置格式差异。
   - **字段化命令安装（133 `harness_install`）为 fallback 与确定性保障**——适用于 ❌/未证实通道工具（z-code、dsh、workbuddy、desktop-only；**r1：trae 因已证实通道移出 fallback 预选清单**）与「LLM 自装失败重试」「运维偏好确定性安装」场景。
   - ops 发起对话框按支持矩阵预选路径，允许人工改选。
2. **协议关系 = INSTALL-001 修订提案（0.2.0 Draft），不新建协议记录**：同机器准备面、同会话与网关、同单槽/幂等/审计纪律；增量 = 新 `command_kind` 值 ×2、新 phase 词表分支、新 discovery 端点、reason_code 扩展——按其 §10 枚举演进规则属 minor（须三端同时发版）。已批准 0.1.0 全部语义零改动；修订提案独立成文（不就地改 0.1.0 文本）。
3. **已批准语义不动**：R-133-1…4、OC-1…OC-5、O-1…O-9 不修改；R-138-1…3 为**追加**提案；133 设计候选作为 harness_install 路径的权威保持不变。

## 9. D138-7 — OC 确认点清单（域⑦，全部提请 Owner，不私定）

| ID | 确认点 | 裁定材料 | 阻塞 |
|---|---|---|---|
| OC-138-1 | R-138-1：固定引导提示词合法化（边界元数据清单扩展；执行链不适用） | §6.3 提案一 | ✅ 阻塞引导路径实现 |
| OC-138-2 | R-138-2：四项隔离保证（模板权威单源/字段封闭/生命周期分离/审计可核）是否构成「业务提示词仍严禁」的可验证保证 | §6.3 提案二 | ✅ 随 OC-138-1 |
| OC-138-3 | 路径关系：LLM 自装为主 + 字段化命令 fallback 并存（含 OC-138-3a headless 启动授权） | §8.3 | ✅ 阻塞 135 契约修订 |
| OC-138-4 | cpk_ 自拉取路径 + setup_ticket 认证面 + **引导路径 cpk_ 非 MCP 配置位置逐处枚举（r1 增补，评审 F-1：①平台引导端点响应体 ②harness LLM 上下文/内存 ③harness 本地会话历史/工具调用记录残余——按 R-133-4/OC-4/OC-5 先例格式呈报，§7.2）**（含 ticket 非 TB-013 词表定性；133 已批准偏差并存不推翻） | §7.2 | ✅ 阻塞引导路径实现 |
| OC-138-5 | 触发权限：盘点自动上报 + 引导命令 ops 确认后发（备选：对已证实通道工具免确认自动发——设计不推荐，呈报裁决） | §8.1 | ✅ 阻塞编排实现 |

## 10. 开放清单（每项含责任方）

| ID | 开放项 | 责任方 | 阻塞 |
|---|---|---|---|
| O-138-1 | dsh / z-code 的 headless 提示词通道形态实查（官方文档检索未证实；若证实则支持矩阵升级） | 实现任务（135 解除暂停后） + Owner 拍板矩阵变更 | 否（当前按 fallback 路径覆盖） |
| O-138-2 | 无通道工具的 fallback 制品化：z-code / workbuddy / desktop-only 的字段化安装 artifact（安装包静默参数实查；**r1：trae 因已证实通道移出本项**）——a) 归 135 契约修订；b) opencode-desktop 版本探测手段 | 135 实现任务 | 否（133 已批路径覆盖） |
| O-138-3 | trae 全局 MCP 配置文件路径实查（官方文档未记载，UI 托管）；**r1 收敛：trae 已加入可检测+可引导矩阵（评审抽核证实 Linux 支持与 TRAE CLI），本项收敛为「trae 全局路径 + TRAE CLI 自身 MCP 配置形态随 TRAE CLI 取证复查」**；取证来源与时点 = DEV-REVIEW-138 评审抽核（2026-12-24，docs.trae.cn 官方文档） | 实现任务 | 否（谓词已显式受限） |
| O-138-4 | workbuddy「信任」闸门无人值守语义（全自动不可达为官方安全设计；引导终态 = 已配置待人工信任）——Owner 接受与否 | Owner | 否（登记态呈现） |
| O-138-5 | setup_ticket 兑换端点线路定稿（落 ai-pm REST 面）；**协议承载形态显式声明（r1 增补，评审 F-9）：按 AGENTS §1.3 须按 PROTOCOL-TEMPLATE 新增协议草案并登记协议目录后方可实施——新增 IVP 记录 vs 既有 ai-pm 面协议增量，呈报 Owner 裁定**；**依赖声明（r1 增补，评审 F-8）：引导路径凭据自拉取依赖 DEV-TASK-133 O-3（平台 cpk_ 权威/静态加密）裁定——O-3 未决则引导路径不实现** | 平台 provider | 引导路径实现前 |
| O-138-6 | 固定引导提示词模板库治理（起草/评审/版本发布权威与流程） | Owner + 控制会话 | 引导路径实现前 |
| O-138-7 | discovery 事实保留策略（保留条数/时长） | SEM provider（实现期回填） | 否 |
| O-138-8 | 周期盘点默认值与开关（默认关闭） | Owner（若要求开启） | 否 |

## 11. 最薄弱点（作者自陈，供评审定向）

1. **LLM 自装的确定性本质弱点**：harness 内置 LLM 可能不遵循提示词、写错配置、幻觉 URL 或部分完成；本设计以「复检谓词兜底 + LLM 自报不作数 + 失败走 fallback」收敛，但无法消除 LLM 行为方差本身。评审应检定该残余风险在 ops 确认后发的授权模型下是否可接受。
2. **ticket 经提示词通道的暴露面**：固定提示词（含 ticket）可能进入 harness 会话历史/本地记录（Runner 不可控、不可审计 harness 内部记录）。缓解 = ticket 一次性 + 短 TTL + 单绑定；残余 = ticket 泄露窗口内被同机其他进程/会话读取的可能。评审应检定是否要求 ticket 与 harness 会话生命周期更强绑定。
3. **谓词可检测性局限导致 false negative**：workbuddy 信任态不可见、trae 全局路径未证实、YAML 解析失败置 null——已注册但谓词不可判定会被呈现为「检测受限」而非误报「未注册」；ops 面须明确区分，否则可能诱发重复引导。设计已区分三态，评审应核 ops 呈现语义是否足够。
4. **文档时效风险**：七工具迭代快（v2 线、desktop beta、0.2.x rc），本设计钉的是 2026-12-24 检索时点事实；实现任务必须复核版本兼容矩阵（尤其 opencode v1/v2 配置 schema 差异——v2 文档出现 `mcp.servers` 结构的镜像站记载，与 v1 `mcp.<name>` 不同，谓词实现须两形兼容或版本探测后分支）。
5. **引导路径 × 单槽 × 长时 LLM 会话**：LLM 自装耗时不可控（远超字段化安装），单槽占位 + stale 超时窗（6h 默认）的组合对引导命令可能偏紧或偏松，实现期须按工具实测回填。
6. **cpk_ 于 harness LLM 上下文/本机会话记录的暴露（r1 增补，评审 F-1/F-8）**：见 §7.2 偏差枚举位置②③——LLM 文本上下文不可清零、可控性弱于 Runner 瞬时内存，且可能被 harness 自身持久化到会话存储/工具调用记录；Runner 不可控不可审计（如实登记），呈 OC-138-4 裁决。评审应检定该暴露面在「一次性 ticket + 短 TTL + 提示词软约束」缓解下是否可接受。
7. **SEM/模板库铸造滥用面（r1 增补，评审 F-8 关联 A-4）**：`template_body` 为占位符替换后全文直达 harness LLM 输入（≤32 KiB）——SEM/模板库信任边界内的滥用（恶意/被篡改模板内容）= 平台侧权威风险，本设计的治理承接 = 模板权威单源（R-138-2①）+ 字段封闭（②）+ SEM 铸造审计链（协议 §G.1，评审 F-7）+ O-138-6 模板库治理（Owner + 控制会话，阻塞引导路径实现前）；该场景为本设计权威转移（Runner → SEM/模板库）后的残余注入面，如实登记。

## 12. 建议独立评审关注点

1. R-138-1…3 是否存在对执行边界的静默扩张——尤其「headless 启动 + 提示词注入」与 2026-12-15 强制规则 1/3/4 的逐条兼容性论证是否成立（执行链不适用条款是否锁死）。
2. 隔离保证四机制是否真正可验证：协议提案字段封闭清单有无漏洞（`template_body` 是否可能被滥用为任意文本注入面——其内容权威在 SEM 模板库而非 Runner，这一权威转移是否被清晰成文）。
3. TB-013 逐字核对：引导路径下 `cpk_` 流通面枚举是否完整（平台端点响应体、harness 内存、Harness MCP 配置三处之外有无遗漏）；ticket redaction 纪律与 133 凭据纪律是否同强度。
4. INSTALL-001 0.2.0 提案是否确实零改动已批准 0.1.0 语义；新 kind/端点/reason_code 是否全部走其 §10 演进规则；discovery 端点与会话门/单槽的关系是否自洽。
5. 支持矩阵与谓词表的实查取证是否可复核（URL/时点/版本）；不可检测项登记是否如实（有无推断补齐）。
6. 与 133 已批准设计的并存关系是否留下实现歧义（两路径的 ops 交互、凭据字段 `kind=none` 与引导路径无 credential 字段的兼容性）。

## 13. 与任务 §7 验收标准的覆盖映射

| 验收项 | 覆盖 |
|---|---|
| 七域逐项定案或显式开放+责任方；七工具检测方式逐一实查取证 | §3 决策清单 + §4/§5/§6/§7/§8/§9 + §10 开放清单；§1.2 实查表 + §4.2 矩阵 + §5.2 谓词表 |
| 执行边界修订提案显式（R-138-x）且隔离保证可验证 | §6.3（R-138-1…3）+ §6.1 四机制 + §12 评审定向 1/2 |
| cpk_/凭据面不破 TB-013（自拉取路径含认证设计） | §7.2（setup_ticket 认证面六要素 + **cpk_ 非 MCP 配置位置逐处枚举（偏差呈报，OC-138-4 材料）**）+ §11 自陈（含 r1 增补第 6/7 项） |
| 与 INSTALL-001/133 关系裁定显式（协议增量提案，不改已批准语义） | §8.3（并存分工 + 0.2.0 修订提案独立成文） |
| 独立评审（非作者） | DEV-REVIEW-138 评审请求（另文） |
| result/DEV-TASK-138/ 归档完整；任务/看板状态同步 | result/DEV-TASK-138/README.md 骨架（另文）；任务 §10/§11 与看板行随本次提交回填 |

## 14. 修订记录

| 版本 | 日期 | 依据 | 变更摘要 |
|---|---|---|---|
| 0.1（初稿） | 2026-12-24 | DEV-TASK-138 契约（blob `01c62a46`）；基线 blob 清单见 §1；七工具 web 实查时点 2026-12-24 | 初稿：七域定案（含如实登记项）+ R-138-1…3 + OC-138-1…5 + O-138-1…8；配套 INSTALL-001 0.2.0 增量提案草案 |
| r1（修复轮，维持 Draft） | 2026-12-24 | **DEV-REVIEW-138 独立评审结果（blob `6e64be44`）——CHANGES REQUIRED（F-1…F-4 MAJOR + F-5…F-10 MINOR）** | F-1：§7.2 重写为 cpk_ 引导路径非 MCP 配置位置逐处枚举（①平台端点响应体②harness LLM 上下文③harness 本地会话/工具记录）作为 OC-138-4 呈报材料，「TB-013 收敛效果/更收窄」表述删除、收窄限定为 Runner 持久化面，§9 OC-138-4 行同步，§11 增补第 6 项；F-2：§6.2/§6.3 R-138-3 增补「引导会话输出有限采集」条款（固定特征匹配/原文不落盘/不参与终态判定），§7.3 ticket_redeem_failed 降级为可选诊断归类（默认 guidance_not_completed）；F-4：trae 取证级联修订（§1.2 #6 官方文档证实 Linux 支持与 TRAE CLI `traecli exec`，§4.2/§5.1/§5.2/§6.2/登记汇总/D138-1…3/O-138-2/O-138-3/§8.3 预选矩阵同步，取证表补评审抽核来源与时点，workbuddy-Linux 随同复核维持）；F-5：§6.1/§7.3 phase 归属对齐协议版（dispatch/verify）；F-8：§5.2 补自主首检谓词参数来源、O-138-5 补 133 O-3 依赖声明、§11 增补第 7 项（铸造滥用面）；F-9：§7.2④ 引用修正 + O-138-5 补协议承载形态声明；F-10：§4.1 detected 枚举补 n/a、guidance_channel 补 conditional、两处 Linux 路径反斜杠笔误。状态维持 Draft 待 Owner 批准（含 OC-138-1…5） |
