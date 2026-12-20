# DEV-TASK-088 — SEM OPS 设计定稿与机器可读模式扩展（T1）

- Task ID: `DEV-TASK-088`
- Plan: `DEV-计划-012`（已批准 2026-12-20）
- Type: DESIGN + DOCUMENTATION（设计定稿，无运行时代码）
- Status: **已激活（In Progress）——Owner 2026-12-20 会话激活；执行方=控制会话（DESIGN 型任务，职责面内）**
- Last Updated: `2026-12-20`
- Owner: Idevance Owner / Project Control Session
- Related design: D-13（读面）/ D-14（SDK）/ **D-15（写面，方向已批准）** @ `Idevance/sem` `8f2b6cd`；中央协议 `IVP-SEM-OPS-001` v0.1.0 @ dev-ai-om `b84e3f2f`
- Source baseline: `Idevance/sem` `origin/main` `8f2b6cd`；dev-ai-om `origin/main` `4982f58e`

## 1. Objective

把写面设计从"方向已批准"推进到"可独立实现"：补齐 D-15 留白的精确语义（冲突枚举、幂等行为），扩展提供方机器可读模式，回填中央协议 TBD，使 T2/T3 可以依据定稿并行实现而不需要再读设计会话上下文。

## 2. Scope

- D-15 定稿：
  - 409/冲突/幂等行为枚举表，与 `apps/sem-server/src/cli.rs` + `crates/sem-application/src/identity.rs` + `crates/sem-infrastructure/src/identity/` 既有实现**逐条对齐**（读实现与既有测试取证，禁止凭设计稿臆造）；
  - "为既有 computer 追加码"的状态机（never-enrolled / runner-revoked / active-runner 三态）补进正文。
- OpenAPI `docs/protocol/openapi/sem-ops-v1-draft.yaml` + JSON Schema `docs/protocol/json-schema/sem-ops-v1.schema.yaml`：扩展为全部 8 端点（5 读 + 3 写），含 RFC 9457 problem 示例与每个错误码样例。
- 中央协议 `protocol/IVP-SEM-OPS-001.md`（dev-ai-om）：回填 TBD ①③④（签发机制留待 T5 的部分保持显式 TBD 标注）；目录行状态同步。
- 修订记录：audience 统一、consumer 指向等 2026-12-20 修订写入各文档修订节。

## 3. Non-goals

- 不实现任何路由/校验代码（T2）；不改 SDK（T3）；不写前端（T4）；不部署（T5）；不引入业务字段；不解决 TLS（SEM 2.0 后）。

## 4. Acceptance criteria

- [ ] A1 — 冲突枚举表逐条引用实现证据（文件+测试名），零臆造条目。
- [ ] A2 — OpenAPI/JSON Schema 校验通过（yaml/json 合法、引用闭合），8 端点全覆盖；提供方与消费方可据其独立实现。
- [ ] A3 — 中央协议 TBD 表更新；②部署值保留 TBD 并标注"部署配置"。
- [ ] A4 — Owner 评审定稿后显式批准：D-15 → 定稿态、`IVP-SEM-OPS-001` → 已批准（状态行与目录行同步变更并提交）。

## 5. Dependencies and risks

- 依赖：无前置任务。
- Risks：既有 CLI 事务行为与设计稿如有不一致——以实现为准回写设计，不得反向改代码；发现语义冲突时停止并上报，不得擅自裁决。

## 6. Inputs / 上下文包（派发时随任务附给 executor）

- `Idevance/sem` @ `8f2b6cd`：`docs/architecture/sem-ops-write-api-design-draft.md`、`sem-ops-read-api-design-draft.md`、`docs/protocol/openapi/sem-ops-v1-draft.yaml`、`docs/protocol/json-schema/sem-ops-v1.schema.yaml`、`apps/sem-server/src/cli.rs`、`crates/sem-application/src/identity.rs`、`crates/sem-infrastructure/src/identity/`（store/runner_api）及对应 tests。
- dev-ai-om @ `4982f58e`：`protocol/IVP-SEM-OPS-001.md`、`protocol/catalog/README.md`、`docs/开发/计划/DEV-计划-012`。
- 身份语义权威：`Idevance/sem` `docs/architecture/runner-enrollment-and-cryptographic-identity-draft.md` §4.1/§7/§9。

## 7. Authorization boundary

- 仓库 `Idevance/sem` 直推 main 仅限上述文档/模式文件；`Idevance/dev-ai-om` 仅限协议与目录文件；禁止触碰任何 `.rs`、迁移、CI 配置。
- 协议状态升级（A4）须 Owner 显式确认后写入。

## 8. Evidence requirements

- 提交 SHA 列表；OpenAPI/Schema 校验输出；冲突枚举表与实现证据的对照行号；Owner 批准记录引用。

## 9. Status log

- 2026-12-20: Created as **Proposed**（计划批准后契约展开，T1）。
