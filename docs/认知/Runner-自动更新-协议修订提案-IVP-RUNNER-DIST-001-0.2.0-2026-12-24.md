# IVP-RUNNER-DIST-001 修订提案 0.2.0 — Runner 自动更新消费（提案，未合并）

- 状态：**修订提案（Proposal）——未合并入协议记录，协议记录仍为 Draft 0.1.0，状态未变更**
- 日期：2026-12-24
- 提出来源：[DEV-TASK-132 — Runner 自动更新功能设计](../开发/任务/DEV-TASK-132-Runner-自动更新功能设计.md) §域1/§域6；设计候选见 [Runner-自动更新-设计-候选-2026-12-24](Runner-自动更新-设计-候选-2026-12-24.md)
- 目标记录：[IVP-RUNNER-DIST-001](../../protocol/IVP-RUNNER-DIST-001.md)（Draft `0.1.0`）→ 修订为 `0.2.0`（Draft）
- 兼容策略：**additive**——不改动 0.1 既有字段语义与固定文件名；0.1 消费方（前端 UI、浏览器）零破坏；新字段对 0.1 消费方为未知字段（前端 manifest 渲染按 §5.2 既有展示逻辑，忽略未知字段）
- 提交路径：独立评审（DEV-REVIEW-132）→ Owner 批准 → 由持有协议记录变更权的任务执行合并（本提案自身不改协议状态）

## §1 修订动机

0.1.0 的 manifest 服务于「用户经浏览器手动下载」：单一 `entries[].version`（git 短提交，无全序）、固定文件名链接、无版本序、无发布说明、无强制语义。Runner 自动更新（DEV-TASK-132）要求：版本单调比较（防降级）、强制/可选语义、版本化制品路径（取历史版本/回滚）。本修订在不动 0.1 兼容承诺的前提下补齐。

## §2 manifest 字段集 0.2（对 §5.2 的增量）

既有字段（`generatedAt`/`entries[].id|file|version|commit|repo|sha256|sizeBytes`）语义不变。新增：

| 字段 | 线路类型 | 必填 | 可空 | 约束/语义 | 示例 |
|---|---|---:|---:|---|---|
| `entries[].buildNumber` | number（整数） | 是（0.2 起生成端必填） | 否 | **版本序唯一权威**；64 位内单调整数（建议 UTC epoch 秒）；Runner 防降级比较键；`version` 字段降级为展示语义，不参与比较 | `1798291200` |
| `entries[].releasedAt` | string | 是 | 否 | ISO-8601 UTC，该制品发布时间（≠ `generatedAt`） | `"2026-12-24T08:00:00Z"` |
| `entries[].releaseNotesUrl` | string | 否 | 是 | 人读发布说明 URL（可为相对路径） | |
| `entries[].required` | boolean | 否 | — | 缺省 `false`；`true` = 安全修复等强制版本：Runner 加速下载与排队，**不豁免执行中任务 drain**（语义见设计候选 §2.2） | `false` |
| `entries[].signature` | string | 否 | 是 | **预留**（Phase 2 启用）：发布方对 manifest 条目规范化内容的 Ed25519 签名（具体 canonicalization 与信任锚在启用前另定，TBD-U1） | |

生成端义务（sync 脚本扩展）：`buildNumber` 必须严格大于历史 manifest 中同 `id` 的上一值（生成即校验，违者拒绝生成）。

## §3 版本化制品路径（对 §4/§5.1 的增量）

- 新增路由：`GET /download/v/<buildNumber>/<固定文件名>`——按 `buildNumber` 提供历史版本制品；nginx 同样精确静态化、无认证。
- 固定文件名 `GET /download/<固定文件名>` **语义不变**（恒指最新），前端 UI 链接承诺不变。
- Runner 更新行为定案：**一律从版本化路径取制品**（含重装旧版本/运维回退场景），固定名路径仅供 UI 与人工下载。
- sync 脚本义务：每次发布同时写入固定名与 `v/<buildNumber>/` 两处；历史版本保留策略（保留最近 K 个或全量）为收纳方运维决策（TBD-U2）。

## §4 Runner 消费方行为（新增 §，wire 侧约定）

Runner 作为 manifest 新消费方，约定以下可观察行为（本地状态机细节归设计候选，不入协议）：

1. 更新前复验：下载制品后逐字节校验 `sha256` 与 `sizeBytes`；不一致 = 放弃本轮并清理暂存，不得安装。
2. 防降级：拒绝 `buildNumber <= lastAppliedBuildNumber`；拒绝 `buildNumber < lastSeenBuildNumber`（fail-closed）。
3. 失败安全：任何下载/校验/暂存失败保持当前版本继续服务，无半更新态。
4. manifest 与制品不一致（manifest 指向的版本化文件 404 或哈希不符）= 视为分发污染，Runner 告警且不回退本地防降级锁。

## §5 错误与拒绝行为（对 §7 的增量）

| 情形 | 行为 |
|---|---|
| 版本化路径请求的 `buildNumber` 不存在 | nginx 404 |
| manifest 缺 `buildNumber`（0.1 旧 manifest） | 0.2 Runner 消费方按「无可判定版本序」处理：不更新、不改变防降级状态（fail-closed） |
| sync 校验 `buildNumber` 非严格递增 | 拒绝生成新 manifest（构建期失败） |

## §6 manifest.json Schema 草案（兼答 TBD-1）

Draft-07 JSON Schema（摘要；完整文件随合并提交入 `download/` 或协议目录，落点 TBD-U3）：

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
          "buildNumber": {"type": "integer", "minimum": 0},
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

## §7 本次修订新设 TBD

| ID | 事项 | 归属 |
|---|---|---|
| TBD-U1 | `signature` 启用：canonicalization 字段集、签名覆盖范围、发布方密钥托管与 Runner 信任锚（可复用 SEM trust pin 先例） | Owner 裁决，Phase 2 |
| TBD-U2 | 版本化路径历史版本保留策略 | ai-pm-frontend 收纳方 |
| TBD-U3 | JSON Schema 文件落点（协议目录 vs 前端 `download/`） | 协议合并任务 |

既有 TBD-2（nginx 限速）、TBD-3（tar.gz 壳）、TBD-4（浏览器端哈希）、TBD-5（自动发布管线）不变；TBD-1 由本提案 §6 给出草案，其「文件化」随合并完成。

## §8 一致性测试增量（对 §9）

- 生成校验：sync 断言 `buildNumber` 严格递增 + 版本化路径与固定名文件哈希一致。
- 消费校验：Runner 侧测试（实现任务）覆盖防降级三规则、SHA 不符拒绝、旧 manifest（无 buildNumber）fail-closed。
