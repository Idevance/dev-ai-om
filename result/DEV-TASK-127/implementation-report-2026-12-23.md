# DEV-TASK-127 实施报告 — PC 共享能力目录内容模型库（pc-catalog）

- 日期：2026-12-23
- 执行方：项目控制会话（Owner 指示「创建任务并且实施」）
- 任务契约：[docs/开发/任务/DEV-TASK-127-PC-共享能力目录-内容模型库.md](../../docs/开发/任务/DEV-TASK-127-PC-共享能力目录-内容模型库.md)
- 状态：**DELIVERED — 已合并 main，CI 绿，独立评审 PASS；待 Owner 最终验收**

## 1. 交付物与精确来源

| 项 | 值 |
|---|---|
| 仓库 | `Idevance/congition`（SSH remote） |
| 分支 | `feat/pc-catalog-task-127`（已合并，分支保留未删） |
| 提交 1（实现） | `3fc8454c1f282641007921fa1a65458fc84e9a36` — feat(pc-catalog): content model layer |
| 提交 2（评审修复轮） | `3cd5588fec5c784663d5938a514d923f8bef1ee4` — F-01…F-09 closed, F-10/F-11 addressed（**独立评审定向复核对象，最终 PASS**） |
| 提交 3（复核 NOTE 小修，main 后续） | `4cfb019dc68e16a24d22d857da4e26b599bd5d46` — N-1/N-2（错误文案、重复 id 诊断路径归属） |
| main 合并方式 | 快进合并（gh PAT 在 congition 无法建 PR：GraphQL 403 / REST 422 "not all refs are readable"，2026-12-23 实证；已按任务授权边界的兜底执行，偏离记录于任务文件） |
| 最终 main tip | `4cfb019dc68e16a24d22d857da4e26b599bd5d46` |
| CI | run `51296176622`（RoomKit Filesystem Unix CI，push main）**success**，1m46s |

## 2. 交付内容

新增 workspace 成员 `crates/pc-catalog`（26 文件，+2440 行）：

- 条目模型：封闭枚举 `Category`（6）/`Constraint`（3）/`Status`（3）+ `CatalogEntry`（候选 §4.2 字段表）
- 受限 front matter 解析器（零新增外部依赖）：`---` 围栏、单行标量、可选双引号转义、CRLF 归一、NUL/行中 CR 拒绝、未知/重复键拒绝、行号归属
- 结构校验：`mandatory ⇒ tb_ref(TB-<digits>)`、非 mandatory 禁带；`deprecated ⇒ replaced_by`（≠自身）、否则禁带；`available ⇒ evidence_commit`（7–64 小写 hex）；`verified_date` 真实日历日（符号/全角/空格拒绝）；id/name/summary/provider 边界；`http://` 非 TLS 引用 → 告警（D15-4 机械子集）
- INDEX 分区：`pc-catalog:shared-capabilities` 标记对内 Markdown 表（名称/类别/一句话/约束/状态/ID，`\`+`|` 注入式转义 round-trip），(类别序, name 字节序, id) 确定性排序；render/splice（后置条件恰一对标记）/parse
- 加载器：cognition-fs Workspace 面（validate→Directory 断言 fail-closed → read_permit → 分页 glob → read）；unreadable/scan_truncated 显式告警；逐文件错误收集 + 跨文档重复 id 报告（归属重复文档路径）；glob 级错误传播
- 种子夹具 `fixtures/seed/`：15 条 DRAFT 条目（候选 §7 全部 13 行 + TB-002/TB-006 method 示例；user-label=designated；vditor/PostgreSQL/Redis=optional 待 SC-05；每条带 evidence_commit + verified_date=2026-12-23 + 迁移声明）
- 测试：pc-catalog 40 个（29 lib 单测 + 8 加载器集成 + 3 种子夹具），覆盖解析正反例、全部校验规则、分页（201 文档）、嵌套排除、重复 id、文件路径作目录、转义回读、日期边界、标记病态形状

## 3. 验证证据

| 门禁 | Windows 宿主（rustc 1.100.1） | Linux 容器（`10.1.1.182:8000/builder/rust:1.100.1-slim-musl-v4`，uid 1000 非 root） |
|---|---|---|
| `cargo test --workspace` | 31 套件全绿（两轮均验） | 31 套件全绿（两轮均验，OK_COUNT=31，无 FAILED） |
| `cargo fmt --all -- --check` | 通过 | FMT_OK |
| `cargo clippy --workspace --all-targets -- -D warnings` | 干净 | 干净 |

- Cargo.lock 增量恰 +9 行（仅 pc-catalog 包条目）——零新增外部依赖节点（serde_yaml/toml/uuid/ulid 均未引入）
- `unsafe` 零使用（workspace `unsafe_code=deny` 继承）
- MSRV 1.94 / edition 2024 满足（本地 1.100.1、容器 1.100.1、CI pin 1.94.0）

## 4. 评审轨迹（详见评审结果文件与逐字存档）

1. [DEV-REVIEW-127 评审请求](../../docs/开发/评审/DEV-REVIEW-127-PC-共享能力目录-内容模型库-评审-请求-2026-12-23.md)（`b8ef64c7`）
2. 第一轮独立评审（`3fc8454`）：**PASS WITH CONDITIONS**（F-01 MAJOR + F-02…F-11）
3. 修复提交 `3cd5588`（F-01…F-09 closed，F-10/F-11 addressed）
4. 同评审者定向复核（`3cd5588`）：**PASS**，全部 CLOSED；新 NOTE N-1/N-2
5. N-1/N-2 main 小修 `4cfb019`（评审者给定处方）→ CI 绿
6. [评审结果（归档）](../../docs/开发/评审/DEV-REVIEW-127-PC-共享能力目录-内容模型库-独立-评审-结果-2026-12-23.md)；逐字存档见本目录

## 5. 残留与后续（显式未完项）

- `scan_truncated` 路径无夹具测试（难构造，已披露；逻辑为三行告警透传）
- 开放决策 SC-01…SC-09 全部未抢答：ID 编码、目录布局、跨域类型化引用编码、读取路径接线（SC-03：候选建议 A 为主 B 辅）、designated 命中处置（SC-04）、optional 升强制（SC-05）、跨 Product 引用（SC-07）、目录内容正式写入任务（SC-08）、协议目录 §3 过时表述修订（SC-09）
- 种子语料为 DRAFT：PC 内容 Git 仓库建立后须迁移，本仓库非权威内容存储
- Windows CI 缺位（仓库仅 Unix CI）：以本地双平台验证 + Linux CI 替代，已在任务文件披露
