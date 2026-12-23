# IVP-RUNNER-DIST-001 — Runner 分发制品交接（构建期收纳进前端镜像）

- 状态：**草稿（Draft）**
- 版本：`0.1.0`
- 创建/更新日期：`2026-12-23`
- 提供方负责人：Idevance/smark-window-runner、Idevance/smark-linux-runner（制品构建方）；Owner 指定发布操作者
- 消费方负责人：Idevance/ai-pm-frontend（镜像收纳与 UI 链接）；终端用户（浏览器下载）
- 协议类型：File handoff
- 传输方式/绑定：构建上下文目录收纳 + nginx 静态文件（HTTP GET）
- 参与程序：smark-window-runner、smark-linux-runner、ai-pm-frontend（Docker 镜像）、浏览器
- 规范机器可读模式：`manifest.json` 模式见 §5（JSON Schema 化为 TBD-1）
- 相关决策/需求/任务：Owner 2026-12-23 指示（「docker 发布前端时 copy 到前端根目录 download/，前端下载 runner 指向该程序」）；本次会话实施记录见 ai-pm-frontend 分支交付
- 溯源基线：smark-window-runner 本地 main、smark-linux-runner 本地 main、ai-pm-frontend 分支 tip（以 manifest.json 内 commit 字段为准）

## 1. 目的与边界

- 解决的问题：SEM Runner（Windows/Linux）程序包需要对终端用户可下载。当前两个 runner 仓库均无发布管线，产物仅存在于构建机本地；本协议定义一条**最小可行的构建期制品交接通道**：把按本协议构建的 runner 分发物放入 ai-pm-frontend 仓库的 `download/` 目录，随前端镜像构建收纳、由 nginx 以静态文件对外提供。
- 范围内：分发物的命名、形态、完整性（SHA-256）、`download/manifest.json` 清单模式、放置时机、镜像收纳方式、前端下载入口的指向语义、无清单时的降级行为。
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

## 4. 传输方式与端点

- 服务发现/基础地址：前端 origin（生产 `http://<DEPLOY_HOST>:8092`；与 SPA 同源，无跨域）。
- 方法/路由：`GET /download/<固定文件名>`、`GET /download/manifest.json`。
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

### 5.3 仓库收纳规则

`download/` 目录：`README.md`（说明与本协议指针）与 `manifest.json` **入库**；分发物二进制**一律 gitignore 不入库**（self-contained exe 约 70–150MB）。镜像构建以构建上下文中的 `download/` 实际内容为准——镜像标签 `git-<前端提交>` 与 manifest 内容共同构成完整溯源。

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

## 6. 身份、权威性与权限

- 调用方身份：匿名（公开静态面）。
- 授权：无（分发物非机密）；`/download/` 不得反向代理任何动态/私有资源。
- 读取副作用：无；服务器无状态。
- 审计要求：无运行时审计；溯源经 manifest 入库历史 + 镜像 label。

## 7. 错误与拒绝行为

| 情形 | 行为 |
|---|---|
| 请求的分发物不存在（未放置/清理后） | nginx 404（不落 SPA 回退） |
| `manifest.json` 缺失 | UI 降级：仍渲染固定链接，隐藏版本/SHA 展示 |
| manifest JSON 解析失败 | 同上降级 |
| 文件名不在固定清单内 | 属收纳方实现细节，协议不约束（UI 不引用） |

## 8. 版本与兼容性

- 协议版本随本文件头部 `版本` 字段演进；`0.x` 期间允许破坏性调整，需同步 manifest 消费方。
- 固定文件名是 UI 兼容承诺：改名必须升协议版本并同步前端。
- 兼容性影响/发布回滚：镜像回退 = `.image.env` 回退标签（部署场景 §11）；manifest 与二进制在镜像内同生共死，不存在半新半旧组合。

## 9. 一致性测试

- 收纳校验：sync 脚本断言 `entries[].sha256`/`sizeBytes` 与落盘文件一致（生成即校验）。
- 消费校验：前端 vitest 覆盖 manifest 渲染与缺失降级；部署后人工判据 = `/download/` 直链 200 + 实际文件 SHA-256 与 manifest 一致。

## 10. TBD

- TBD-1：manifest.json 的 JSON Schema 文件化（字段稳定后提取）。
- TBD-2：是否启用 nginx 限速/range 限制。
- TBD-3：Linux 分发物是否加 `.tar.gz` 壳（含 README）；v1 交付裸静态二进制。
- TBD-4：前端是否在浏览器端自动计算文件 SHA-256 比对（v1 仅展示 manifest 值）。
- TBD-5：未来自动发布管线（runner 仓库 CI 产出 Release 制品 → 前端构建自动拉取）接管本协议的放置环节；触发条件 = runner 仓库建立发布流水线。
