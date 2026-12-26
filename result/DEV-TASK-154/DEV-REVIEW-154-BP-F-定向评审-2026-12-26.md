# DEV-REVIEW-154-BP-F — window-runner 断点 F 修复定向评审（2026-12-26）

## 判定

**PASS**（无阻断条件；1 项观察 O-1 登记，不要求修复轮）。

## 评审对象

- 实现仓 `Idevance/window-runner`，worktree `D:\projects\bp-f-mcp-bearer-fix`，分支 `fix/merge-mcp-entry-bearer-scheme` @ **`82b764e`**（单提交，父 `644c454`；评审中 `git fetch` 复核 `origin/main = 644c4546b5a1e1fa36cb655c2c1a2ac827067430` 且为 HEAD 祖先——父即 origin/main tip，与派发单声明一致，未 push）。
- diff = 4 文件 +158/−5（`git show --stat` 与 `--name-only` 亲读核对）：
  - `src-csharp/WindowRunner.Windows/SemRunner/SemInstallExecutor.cs`（源写点 + helper）
  - `src-csharp/WindowRunner.Windows/SemRunner/SemExecutionHarnessConfigWriter.cs`（同型写点）
  - `src-csharp/WindowRunner.Windows.Tests/SemInstallTests.cs`（+3 测试）
  - `src-csharp/WindowRunner.Windows.Tests/SemExecutionBootstrapTests.cs`（+1 测试 + 1 处既有断言修正）

## 契约与审计依据（实际加载，精确版本）

- 协议权威：`dev-ai-om` `protocol/IVP-SEM-PLATFORM-001.md`，**Approved 0.3.2**（2026-12-26 additive），§3.1.1 `mcp_registration` 值形态规则 + §修订史 0.3.1/0.3.2 行全文亲读。规范形态：`header_name = "Authorization"`（大小写不敏感）→ header 值必须为 `Bearer <credential>`（RFC 9110 scheme + **单空格** + 凭据）；其他 header 名不受约束（裸值）；"Runner 写出侧（MergeMcpEntry）按本规则执行"。
- 既往审计轨迹：`result/DEV-TASK-154/README.md` 索引全表（BP-B / WPB / WPC / WPA 四行）亲读；断点 F 事实源 = 任务档 `docs/开发/任务/DEV-TASK-154-派发桥实现三工包.md`（断点 F 段：裸值 → iam `401 IAM_AUTH_1005`，Bearer 形态实测全通，harness started→exited(1) 9.5min 相符；修复轮已派）。本评审不重开该定案，仅核实现与规范一致性。

## 逐项核证

### 1. diff 全文亲读 + helper 形态 — **成立**

- 两写点均改走 `McpHeaderValue`：
  - 安装链源点 `SemInstallExecutor.cs:472-476`（`ConfigureMcpRegistration` 内）：`[offer.McpRegistration.HeaderName] = McpHeaderValue(offer.McpRegistration.HeaderName, credentialValue)`；
  - 执行 bootstrap 同型点 `SemExecutionHarnessConfigWriter.cs:51-54`：`[headerName] = SemInstallExecutor.McpHeaderValue(headerName, credentialValue)`。
- helper 本体（`SemInstallExecutor.cs:571-574`）：
  ```csharp
  internal static string McpHeaderValue(string headerName, string credentialValue) =>
      string.Equals(headerName, "Authorization", StringComparison.OrdinalIgnoreCase)
          ? "Bearer " + credentialValue
          : credentialValue;
  ```
  与协议 §3.1.1 逐条对上：**OrdinalIgnoreCase**（大小写不敏感）✓；**`"Bearer "` 单空格** ✓；**其他 header 名裸值透传** ✓。
- null/空凭据边界：实际不可达——安装链 resume 且凭据不可用时在 configure 前即终态失败 `credential_unavailable`（`SemInstallExecutor.cs:209-215`），configure 仅在凭据非空时执行（:261，写后置 null :264）；writer 入口 `ArgumentNullException.ThrowIfNull`（`SemExecutionHarnessConfigWriter.cs:32`）。凭据已带 `Bearer ` 前缀的双重前缀场景属 SEM 侧 `credential.value` 语义（服务提供方权威），不在 runner 契约内，非缺陷。

### 2. 同型点反向排查 — **无第三写点遗漏；读取侧未误改**

评审者独立 grep（非依赖实现方声明）：

- `git grep -E "headers\s*=|headers\["`（非测试代码）：全仓**恰 2 处** headers 字典写点，即上列两处，均已收口。
- `git grep "HeaderName\]"` / `credentialValue`（非测试）：仅上列两写点及其参数传递。
- `MergeMcpEntry` 生产调用方恰 2 处（`SemInstallExecutor.cs:478`、`SemExecutionHarnessConfigWriter.cs:56`）——即两构造点本身；`MergeMcpEntry`（:504 起）对 replace/fresh-create 两分支均 `entry.WriteTo(writer)` 原样写入，值形态完全由 entry 构造决定，**不存在绕过 helper 的合并路径**。
- `SemExecutionBootstrapLauncher.cs:369-371` 为 writer 的调用方（传 `HeaderName` + `Credential.Value`），非第三写点。
- **SecretRedactor 读取侧**（`WindowRunner.Core/Ports.cs`）不在本次 diff（4 文件名单核对）——未被触碰；其 `SanitizeValue` 对含 `"Bearer "` 或 `cpk_` 的值整值打码（:76 附近），与新写形态兼容，防御纵深未削弱。
- 附带核对：header 名上游校验（`SemInstallWire.cs:151`、`SemSetupTicketRedeemClient.cs:141-142`，`[A-Za-z0-9-]{1,64}`）未变，与本次无交互。

### 3. 既有断言修正正当性 — **成立（固化缺陷实锤，非弱化）**

- `SemExecutionBootstrapTests.cs:28`：`private const string HeaderName = "authorization";`（**小写**）。
- 原断言（父版本）：`Assert.Equal(CredentialValue, configEntry.GetProperty("headers").GetProperty(HeaderName).GetString())` —— 对 Authorization 头断言**裸凭据值**，即断言了被修缺陷本身；代码改后该断言必红。修正为 `"Bearer " + CredentialValue`，是**修正错误预言**而非放松断言；且小写 `authorization` 名仍获 Bearer 前缀，顺带覆盖 helper 的大小写不敏感匹配。
- 数量对账：Windows.Tests +4（3 处 SemInstallTests 新测试 + 1 处 bootstrap 新测试，308→312），Core.Tests 零变化（93），与"新增 4 测试 + 修正 1 断言、无删除"一致。

### 4. 门禁亲跑（Release，评审者本机实跑）— **全部对上**

| 门禁 | 实跑结果 | 实现方声明 | 一致 |
|---|---|---|---|
| `dotnet build WindowRunner.Spike.sln -c Release` | 成功，**0 警告 / 0 错误** | 0w/0e | ✓ |
| `WindowRunner.Core.Tests`（Release） | **93/93**，0 失败 0 跳过 | 93/93 | ✓ |
| `WindowRunner.Windows.Tests`（Release） | **312/312**，0 失败 0 跳过 | 312/312 | ✓ |
| 4 新测试点名 | `Harness_config_writer…` 1/1；`McpHeaderValue_bearer…` + `Configure_writes_bearer…` + `Configure_keeps_bare…` 3/3 | — | 全绿 |

新测试判别力（代码级推证，未物理跑父基线）：父代码 writer/executor 写裸值，新断言 `Equal("Bearer " + CredentialValue, …)` 在父代码上必红——测试确实捕获被修缺陷。

### 5. TB-013 类比 — **保持**

- 测试夹具均为显式假值：`cpk_exec_credential_value_never_log_0123456789`、`it-secret-value-0f31a9-not-a-real-secret`；提交信息无任何真实凭据形态值。
- `Configure_writes_bearer_scheme_on_authorization_header` 额外断言裸凭据不以 JSON 字符串值出现在最终配置中（`Assert.DoesNotContain`），凭据仅落在 Bearer 形态一处——与既有 TB-013 注释（凭据仅落 config、不进 argv/env/journal/logs）一致并强化。
- helper XML doc（`SemInstallExecutor.cs:562-570`）如实引用断点 F 事实与 RFC 9110 scheme + 单空格形态，与协议 0.3.2 §3.1.1 条款一致（措辞偏差见 O-1）。

### 6. 范围纪律 — **零越界**

- 提交仅触碰上列 4 个 `src-csharp/` 文件；评审时 worktree `git status` 干净（无未提交改动）。
- dev-ai-om、协议文档、SEM 侧、`opencode.json`（模板/样例）零触碰。

## 发现

- **O-1（观察，不阻断）**：helper XML doc 称裸 `cpk_` 值被"the iam gateway **and ai-pm device-credential parsing** both reject"（`SemInstallExecutor.cs:566-567`）。协议 0.3.2 记录的实测定案仅归因 iam 网关 `401 IAM_AUTH_1005`；"ai-pm 侧解析亦拒绝裸值"是实现方附加的机制断言，协议与控制会话证据只证明 Bearer 形态对 ai-pm `0c4157df` 全通，未证明 ai-pm 解析层对裸值的独立拒绝行为。行为规则本身与协议逐字一致，不受影响；随下次触碰该文件的变更顺带收紧措辞即可，不要求单独修复轮。

## 评审者声明

- 实际查阅：PLATFORM-001（0.3.2 状态行 + §3.1.1 + 修订史 0.3.1/0.3.2 行）；DEV-TASK-154 结果索引全表；任务档断点 F 段；window-runner `82b764e` 全量 diff 及上列源/测试文件相关区段（均为本 worktree 实读，非链接转述）。
- 实现仓全程只读（门禁为构建/测试产物写入，不触碰源与工作区状态）；本报告为本次唯一写入物（dev-ai-om `result/DEV-TASK-154/` 下本文件）；未提交、未推送。
- 局限：未物理重跑父基线红验证（以代码级推证替代，见 §4）；iam/ai-pm 网关侧行为为控制会话既断事实，本轮未复测（按派发单"勿重开"口径）。
