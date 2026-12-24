# IVP-RUNNER-DIST-001 — Runner 分发制品交接（构建期收纳进前端镜像）

- 状态：**已批准（Approved）**（0.2.0 修订 Owner 2026-12-24 批准；修订提案 blob `eac1dd01` 经 DEV-REVIEW-132 评审 + 修复轮 + 定向复核通过 blob `dbbc611c`。已批准≠实现授权：Runner 消费侧实现须独立授权任务）
- 版本：`0.2.0`
- 创建/更新日期：`2026-12-23` / `2026-12-24`（0.2.0）
- 提供方负责人：Idevance/smark-window-runner、Idevance/smark-linux-runner（制品构建方）；Owner 指定发布操作者
- 消费方负责人：Idevance/ai-pm-frontend（镜像收纳与 UI 链接）；终端用户（浏览器下载）
- 协议类型：File handoff
- 传输方式/绑定：构建上下文目录收纳 + nginx 静态文件（HTTP GET）
- 参与程序：smark-window-runner、smark-linux-runner、ai-pm-frontend（Docker 镜像）、浏览器、Runner 自动更新消费方（0.2.0 起，同两 runner 仓库）
- 规范机器可读模式：`manifest.json` 模式见 §5.2，JSON Schema 见 §5.6（0.2.0 兼答 TBD-1；独立 schema 文件落点 = TBD-U3）
- 相关决策/需求/任务：Owner 2026-12-23 指示（「docker 发布前端时 copy 到前端根目录 download/，前端下载 runner 指向该程序」）；本次会话实施记录见 ai-pm-frontend 分支交付
- 溯源基线：smark-window-runner 本地 main、smark-linux-runner 本地 main、ai-pm-frontend 分支 tip（以 manifest.json 内 commit 字段为准）

## 1. 目的与边界

- 解决的问题：SEM Runner（Windows/Linux）程序包需要对终端用户可下载。当前两个 runner 仓库均无发布管线，产物仅存在于构建机本地；本协议定义一条**最小可行的构建期制品交接通道**：把按本协议构建的 runner 分发物放入 ai-pm-frontend 仓库的 `download/` 目录，随前端镜像构建收纳、由 nginx 以静态文件对外提供。
- 范围内：分发物的命名、形态、完整性（SHA-256）、`download/manifest.json` 清单模式、放置时机、镜像收纳方式、前端下载入口的指向语义、无清单时的降级行为；0.2.0 起：版本化制品路径与 Runner 自动更新消费（manifest 字段增量、防降级等可观察行为，见 §5.2/§5.5/§5.6）。
- 范围外：runner 的运行时行为（见 IVP-SEM-RUNNER-IDENTITY-001 / IVP-SEM-RUNNER-DATA-001）；enrollment 流程；自动发布管线（CI 制品/Release，未来演进）；ai-pm 自身 `ai-pm-runner` 的分发（`AI_PM_RUNNER_DIST_DIR` onboarding 通道，属 ai-pm 仓库内部机制，与本协议无关）；镜像仓库分发（TB-012）。
- 领域对象负责人：分发物语义（版本/命名/兼容性）由各 runner 仓库（提供方）拥有；`download/` 目录与 manifest 的结构由 ai-pm-frontend 拥有。
- 跨领域时的关系负责人：制品「哪个版本应被分发」由 Owner 裁定；本协议不引入自动选择。
- 权威事实来源：本协议 + `download/manifest.json`（镜像内实例的权威清单）；runner 仓库各自 HEAD 为版本语义权威。

## 2. 参与方与信任边界

| 参与方 | 角色 | 仓库 | 进程/部署 | 所有权 |
|---|---|---|---|---|
| smark-window-runner | 制品提供方（Windows） | Idevance/smark-window-runner | 本地 `dotnet publish`（构建机） | Windows 分发物语义 |
| smark-linux-runner | 制品提供方（Linux） | Idevance/smark-linux-runner | musl 静态 `cargo build`（构建机/容器） | Linux 分发物语义 |
| ai-pm-frontend | 收纳方 + 分发面 | Idevance/ai-pm-frontend | Docker 镜像（nginx） | `download/` 目录结构、manifest 模式、UI 链接 |
| 浏览器用户 | 终端消费者 | — | HTTP GET `<前端origin>/download/<file>` | — |

信任边界：分发物是**未经鉴权的公开静态文件**（runner 程序本身不含机密；其配置凭据在安装/Enroll 时另行录入）。完整性由 manifest 的 SHA-256 保障，不依赖传输层。镜像构建机与前端发布操作者属受信主体。

## 3. 交互生命周期

1. 发布操作者按各 runner 仓库当前 HEAD 构建分发物（§4.2）。
2. 发布操作者运行 ai-pm-frontend 的 `scripts/sync-runner-downloads.mjs`：将分发物复制为 `download/` 下的**固定文件名**（§5.1），计算 SHA-256 与大小，写入 `download/manifest.json`（§5.2）。
3. 发布操作者提交 `manifest.json`（二进制不入库，见 §5.3），随后按前端仓库既有流程构建镜像并部署（镜像构建时 `COPY download/` 收纳）。
4. 前端 UI（SEM 运维台 Runners 面板）挂载时拉取 `/download/manifest.json` 渲染下载入口；终端用户点击链接经 nginx 直接 GET 静态文件。
5. 终态：无服务器端状态、无回执；下载完整性由用户侧/manifest 的 SHA-256 比对保障。
6. 0.2.0 起新增消费方 Runner：自动更新循环按 §5.5 可观察行为拉取 manifest 与版本化制品（与浏览器消费并存；仍无服务器端状态与回执）。

## 4. 传输方式与端点

- 服务发现/基础地址：前端 origin（生产 `http://<DEPLOY_HOST>:8092`；与 SPA 同源，无跨域）。
- 方法/路由：`GET /download/<固定文件名>`、`GET /download/manifest.json`；0.2.0 起新增 `GET /download/v/<buildNumber>/<固定文件名>`（历史版本制品，写入义务与保留策略见 §5.3/TBD-U2）。
- 内容类型/编码：分发物 `application/octet-stream`（nginx 默认，含未知扩展名与无扩展名文件）；`manifest.json` 为 `application/json`；UTF-8。
- 负载限制：window-runner self-contained 单文件预期 70–150MB；nginx 静态服务无应用层限制（TBD-2：是否设 `max_ranges`/限速）。
- 环境特定配置：nginx 以 `location /download/` 精确静态化（`try_files $uri =404`，不得落 SPA 回退）；`/download/` 不经网关、无认证。
- TLS/服务身份要求：与前端 origin 一致（当前 internal-http 明文，与 SEM 通道同等残留风险声明）。

### 4.2 分发物构建口径（提供方义务）

| 分发物 | 构建命令口径 | 形态约束 |
|---|---|---|
| Windows | `dotnet publish src-csharp/WindowRunner.Desktop -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true` | 单文件 `.exe`，含 .NET 10 运行时，目标机零依赖 |
| Linux | musl 静态构建（`cargo build --release --target x86_64-unknown-linux-musl -p smark-runner-daemon`，glibc 版本无关） | 单文件静态二进制（可选 gzip 压缩壳，见 TBD-3） |

版本语义 = 构建时各仓库 HEAD 短/全提交（写入 manifest）；不要求打 tag。

**0.2.0 生成端义务（规范）**：`buildNumber` 必须严格递增——校验基准为 **git 历史中该 manifest 文件出现过的最大 `buildNumber` + 1**（不以本地工作树 manifest 现值为基准，消除「两操作者并发各读基线 N、各生成 N+1」的穿透面），违者拒绝生成；合并/CI 侧对入库结果复验严格递增（第二道闸）；发布操作者并发约定（串行化/发布锁）= TBD-U4。建议值 = UTC epoch 秒；时钟回拨致生成值 < 基准时拒绝生成（fail-closed，阻断发布而非降级）。

## 5. 线路契约

### 5.1 固定文件名（UI 与链接的稳定锚点）

| 分发物 | 固定文件名 | 提供方 |
|---|---|---|
| Windows runner | `idevance-window-runner.exe` | smark-window-runner |
| Linux runner | `idevance-linux-runner` | smark-linux-runner |

固定文件名使前端链接与版本无关；版本/来源只经 manifest 表达。

### 5.2 manifest.json 模式

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 | 示例 |
|---|---|---:|---:|---|---|
| `generatedAt` | string | 是 | 否 | ISO-8601 UTC，清单生成时间 | `"2026-12-23T08:00:00Z"` |
| `entries` | array | 是 | 否 | 每个分发物一项；允许部分条目（某平台暂无新制品） | |
| `entries[].id` | string | 是 | 否 | `"window-runner"` / `"linux-runner"` | |
| `entries[].file` | string | 是 | 否 | §5.1 固定文件名 | `"idevance-window-runner.exe"` |
| `entries[].version` | string | 是 | 否 | 提供方版本语义（无 tag 时 = git 短提交） | `"0f807ea"` |
| `entries[].commit` | string | 是 | 否 | 提供方仓库 40 位提交（溯源权威） | |
| `entries[].repo` | string | 是 | 否 | 提供方仓库 `owner/name` | `"Idevance/smark-window-runner"` |
| `entries[].sha256` | string | 是 | 否 | 分发物十六进制 SHA-256（小写 64 位） | |
| `entries[].sizeBytes` | number | 是 | 否 | 分发物字节数 | |
| `entries[].buildNumber` | number（整数） | 是（0.2 起生成端必填） | 否 | **版本序唯一权威（0.2.0）**；64 位内单调整数（建议 UTC epoch 秒）；Runner 防降级比较键；`version` 字段降级为展示语义、不参与比较（角色变更显式声明，见下注） | `1798291200` |
| `entries[].releasedAt` | string | 是 | 否 | ISO-8601 UTC，该制品发布时间（≠ `generatedAt`） | `"2026-12-24T08:00:00Z"` |
| `entries[].releaseNotesUrl` | string | 否 | 是 | 人读发布说明 URL（可为相对路径） | |
| `entries[].required` | boolean | 否 | — | 缺省 `false`；`true` = 安全修复等强制版本：Runner 加速下载与排队，**不豁免执行中任务 drain**（语义见 Runner 侧设计） | `false` |
| `entries[].signature` | string | 否 | 是 | **预留**（Phase 2 启用）：发布方对 manifest 条目规范化内容的 Ed25519 签名（canonicalization 与信任锚 = TBD-U1；启用前 Runner 忽略、不校验，见 §5.5） | |

**`version` 角色变更声明（0.2.0，非静默变更）**：0.1 中 `version` 承载版本语义（§4.2「版本语义 = HEAD 提交」）；0.2 起其**比较角色**转移给 `buildNumber`，`version` 降级为仅展示语义——**取值语义不变**（仍 = git 短提交）。0.1 消费方（前端 UI/浏览器）按既有展示逻辑忽略未知字段，零破坏。

### 5.3 仓库收纳规则

`download/` 目录：`README.md`（说明与本协议指针）与 `manifest.json` **入库**；分发物二进制**一律 gitignore 不入库**（self-contained exe 约 70–150MB）。镜像构建以构建上下文中的 `download/` 实际内容为准——镜像标签 `git-<前端提交>` 与 manifest 内容共同构成完整溯源。

**0.2.0 版本化路径义务**：sync 脚本每次发布同时写入固定名（§5.1，恒指最新）与 `v/<buildNumber>/<固定文件名>`（历史版本）两处，二者哈希一致（§9 一致性校验）；Runner 更新一律从版本化路径取制品（含重装/回退场景），固定名路径仅供 UI 与人工下载。历史版本保留策略（保留最近 K 个或全量）= TBD-U2（收纳方运维决策）。

### 5.4 完整示例

```json
{
  "generatedAt": "2026-12-23T08:00:00Z",
  "entries": [
    { "id": "window-runner", "file": "idevance-window-runner.exe", "version": "ee1bd23",
      "commit": "<40位>", "repo": "Idevance/smark-window-runner",
      "sha256": "<64位小写>", "sizeBytes": 94371840 },
    { "id": "linux-runner", "file": "idevance-linux-runner", "version": "08e5fb6",
      "commit": "<40位>", "repo": "Idevance/smark-linux-runner",
      "sha256": "<64位小写>", "sizeBytes": 18874368 }
  ]
}
```

无效示例与拒绝行为：`sha256` 与实际文件不符 = 分发被污染，消费方（UI）必须展示校验提示而非静默通过（TBD-4：前端是否自动拉取文件计算哈希，v1 仅展示 manifest 值）。

### 5.5 Runner 消费方行为（0.2.0，wire 侧可观察行为约定）

Runner 作为 manifest 新消费方，约定以下**可观察行为**（本地状态机细节归 Runner 侧设计，不入协议）：

1. 更新前复验：下载制品后逐字节校验 `sha256` 与 `sizeBytes`；不一致 = 放弃本轮并清理暂存，不得安装。
2. 防降级（可观察行为表述；本地状态变量定义归 Runner 侧设计）：拒绝应用 `buildNumber <= 已确认健康版本`（= 已成功应用并达 Running 确认健康的版本；含相等——已确认健康版本的重复投放视为重装）；拒绝应用 `buildNumber < 已发现过的最大版本`（manifest 被回滚/劫持时 fail-closed）。「已确认健康版本」的写入时机（应用后达 Running 确认健康才更新，回滚不写入）归 Runner 侧设计定案；本协议只约束可观察行为，回滚后重试同一版本不被上述两条阻断。
3. 失败安全：任何下载/校验/暂存失败保持当前版本继续服务，无半更新态。
4. manifest 与制品不一致（manifest 指向的版本化文件 404 或哈希不符）= 视为分发污染，Runner 告警且不回退本地防降级锁。
5. 旧 manifest（无 `buildNumber`）= 「无可判定版本序」：不更新、不改变防降级状态（fail-closed）。
6. `signature` 字段在签名未启用期（TBD-U1）**忽略、不校验**；启用后的处理由 TBD-U1 修订定义。

### 5.6 manifest.json JSON Schema（0.2.0，兼答 TBD-1）

Draft-07 JSON Schema（摘要级规范；独立 schema 文件落点 = TBD-U3）：

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "title": "runner-distribution-manifest",
  "type": "object",
  "required": ["generatedAt", "entries"],
  "properties": {
    "generatedAt": {"type": "string", "format": "date-time"},
    "entries": {
      "type": "array",
      "items": {
        "type": "object",
        "required": ["id", "file", "version", "commit", "repo",
                     "sha256", "sizeBytes", "buildNumber", "releasedAt"],
        "properties": {
          "id": {"type": "string", "enum": ["window-runner", "linux-runner"]},
          "file": {"type": "string"},
          "version": {"type": "string"},
          "commit": {"type": "string", "pattern": "^[0-9a-f]{40}$"},
          "repo": {"type": "string"},
          "sha256": {"type": "string", "pattern": "^[0-9a-f]{64}$"},
          "sizeBytes": {"type": "integer", "minimum": 0},
          "buildNumber": {"type": "integer", "minimum": 0, "maximum": 9223372036854775807},
          "releasedAt": {"type": "string", "format": "date-time"},
          "releaseNotesUrl": {"type": ["string", "null"]},
          "required": {"type": "boolean", "default": false},
          "signature": {"type": ["string", "null"]}
        },
        "additionalProperties": false
      }
    }
  },
  "additionalProperties": false
}
```

注：①`buildNumber` 上界 = 2^63−1（64 位有符号整数最大值）；epoch 秒数值远低于 2^53，前端 JS Number 展示无精度风险。②条目级属性 `required` 与 JSON Schema 关键字 `required` 同名——合法但易误读：schema 的 `required` 数组是关键字，属性 `required`（boolean，缺省 false）是 manifest 业务字段；字段名属协议契约，0.2 不改名。

## 6. 身份、权威性与权限

- 调用方身份：匿名（公开静态面）。
- 授权：无（分发物非机密）；`/download/` 不得反向代理任何动态/私有资源。
- 读取副作用：无；服务器无状态。
- 审计要求：无运行时审计；溯源经 manifest 入库历史 + 镜像 label。

## 7. 错误与拒绝行为

| 情形 | 行为 |
|---|---|
| 请求的分发物不存在（未放置/清理后） | nginx 404（不落 SPA 回退） |
| 版本化路径请求的 `buildNumber` 不存在/超出保留期 | nginx 404（保留策略 TBD-U2） |
| manifest 缺 `buildNumber`（0.1 旧 manifest） | 0.2 Runner 消费方按「无可判定版本序」fail-closed：不更新、不改变防降级状态（§5.5.5） |
| sync 校验 `buildNumber` 非严格递增 | 拒绝生成新 manifest（构建期失败，§4.2） |
| manifest 出现 `signature` 字段（签名未启用期） | 0.2 v1 Runner 忽略、不校验（§5.5.6；启用后由 TBD-U1 修订定义） |
| `manifest.json` 缺失 | UI 降级：仍渲染固定链接，隐藏版本/SHA 展示 |
| manifest JSON 解析失败 | 同上降级 |
| 文件名不在固定清单内 | 属收纳方实现细节，协议不约束（UI 不引用） |

## 8. 版本与兼容性

- 协议版本随本文件头部 `版本` 字段演进；`0.x` 期间允许破坏性调整，需同步 manifest 消费方。
- 固定文件名是 UI 兼容承诺：改名必须升协议版本并同步前端。
- **0.2.0 兼容声明**：additive 增量——不改动 0.1 既有字段**取值**语义与固定文件名承诺；`version` 字段比较角色变更已显式声明（§5.2 注，非静默变更）；0.1 消费方（前端 UI/浏览器）忽略未知字段零破坏；新消费方（Runner）为纯增量。回滚 = 镜像回退至 0.1 manifest 时代标签；Runner 对无 `buildNumber` manifest fail-closed（§5.5.5），回滚安全。
- 兼容性影响/发布回滚：镜像回退 = `.image.env` 回退标签（部署场景见仓库部署记录）；manifest 与二进制在镜像内同生共死，不存在半新半旧组合。

## 9. 一致性测试

- 收纳校验：sync 脚本断言 `entries[].sha256`/`sizeBytes` 与落盘文件一致（生成即校验）；0.2.0 增量：sync 断言 `buildNumber` 严格递增（git 历史基准）+ 版本化路径与固定名文件哈希一致。
- 消费校验：前端 vitest 覆盖 manifest 渲染与缺失降级；部署后人工判据 = `/download/` 直链 200 + 实际文件 SHA-256 与 manifest 一致；0.2.0 增量：Runner 侧测试（实现任务）覆盖防降级规则（断言锚 = §5.5.2 可观察行为表述）、SHA 不符拒绝、旧 manifest（无 buildNumber）fail-closed。

## 10. TBD

- ~~TBD-1~~：✅ 0.2.0 兼答——JSON Schema 见 §5.6；独立 schema 文件落点 = TBD-U3。
- TBD-2：是否启用 nginx 限速/range 限制。
- TBD-3：Linux 分发物是否加 `.tar.gz` 壳（含 README）；v1 交付裸静态二进制。
- TBD-4：前端是否在浏览器端自动计算文件 SHA-256 比对（v1 仅展示 manifest 值）。
- TBD-5：未来自动发布管线（runner 仓库 CI 产出 Release 制品 → 前端构建自动拉取）接管本协议的放置环节；触发条件 = runner 仓库建立发布流水线。
- TBD-U1（0.2.0）：`signature` 启用——canonicalization 字段集、签名覆盖范围、发布方密钥托管与 Runner 信任锚（可复用 SEM trust pin 先例）；Owner 裁决，Phase 2。
- TBD-U2（0.2.0）：版本化路径历史版本保留策略；ai-pm-frontend 收纳方。
- TBD-U3（0.2.0）：JSON Schema 独立文件落点（协议目录 vs 前端 `download/`）；随实现任务定。
- TBD-U4（0.2.0）：manifest 发布操作者并发约定（串行化/发布锁），配合生成端 git 历史基准 + CI 复验双闸；发布侧 runbook。

## 11. 修订记录

| 版本 | 日期 | 变更 | 兼容性 | 审批/证据 |
|---|---|---|---|---|
| 0.1.0 | 2026-12-23 | 初稿：构建期制品收纳 + 固定文件名 + manifest 0.1 字段集 | Draft，不构成实施授权 | Owner 2026-12-23 指示；DEV 会话实施记录 |
| 0.2.0 | 2026-12-24 | **Owner 批准合并**修订提案（blob `eac1dd01`，经 DEV-REVIEW-132 评审 CHANGES_REQUIRED + 修复轮 + 定向复核通过 blob `dbbc611c`）：manifest 0.2 字段集（`buildNumber` 版本序权威/`releasedAt`/`releaseNotesUrl`/`required`/`signature` 预留）+ `version` 比较角色变更显式声明 + 生成端严格递增双闸 + 版本化制品路径 `/download/v/<buildNumber>/` + Runner 消费方可观察行为（§5.5，防降级/失败安全/旧 manifest fail-closed）+ JSON Schema §5.6（兼答 TBD-1）+ TBD-U1…U4；Runner 自动更新本地状态机归设计候选（[Runner-自动更新-设计-候选-2026-12-24](../docs/认知/Runner-自动更新-设计-候选-2026-12-24.md) 已批准） | Additive（0.1 消费方零破坏） | Owner 2026-12-24「go」批准；记录：控制会话 |
