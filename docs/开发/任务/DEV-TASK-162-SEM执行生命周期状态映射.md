# DEV-TASK-162 — 断点 E 修复：SEM execution 生命周期状态映射（sync 死锁根因）

- Status: **Authorized · Activated（Owner 2026-12-26「按照你的推荐执行」授权链；来源 = 首链演练 2026-12-26 三度实证，[DEV-TASK-154](DEV-TASK-154-派发桥实现三工包.md) 断点 E 登记）**
- Type: **IMPLEMENTATION**（`Idevance/smark-sem` 单仓为主：execution 状态机补交付/执行生命周期映射；ai-pm 消费面零改动为首选——消费谓词已就绪）
- Execution Links: 控制会话派发（2026-12-26）；依据 = 首链演练断点 E 定案（154 任务文件「断链复走实态」节 + 「首链演练终局」节）
- 相关：[PLATFORM-001 0.3.2](../../protocol/IVP-SEM-PLATFORM-001.md) §3.3/§8（execution 状态语义与快照投影）；[DATA-001 v1.2.0](../../protocol/IVP-SEM-RUNNER-DATA-001.md) §8（交付状态机）；[IVP-SEM-RUNNER-HTTP-001]（observation 上报面）

## 1. Objective（断点 E 定案复述）

SEM `execution.infrastructure_state` 停在 `accepted`（受理层）不随交付/执行生命周期推进 → ai-pm `sync_round` `classify_sem_state(accepted)=NoOp` → run 永 `queued` → 不达终态 → release 扫描永不触发 → delivery 占坑（`uq_delivery_active_per_computer`）+ run 无自愈。首链演练 attempt 3/4/5 三度手工腾坑实证。

## 2. Scope

1. **状态机映射（sem 侧核心）**：`execution.infrastructure_state` 在交付/执行生命周期节点同事务推进——交付绑定/投递 → `bound`（或既有等价态，以 sem 源码既有词表为准）；回执受理 → `starting`（harness 将启动）；observation `started` → `running`；observation `exited` → `exited`（终态，携带 exit 事实已另账）；release 受理 → `released`（DATA-001 已有语义衔接）。**同事务纪律**：状态写与触发它的交付/observation/release 账面同事务落库；幂等（重放/迟到事件不回退已推进状态——单调推进守卫）。
2. **ai-pm 消费面验证（零改动为原则）**：`classify_sem_state` 已映射 `bound/delivering/deliveryreceived/starting→MarkClaimed`、`running→MarkRunning`、`deliveryfailed/startfailed→MarkFailed`、`released/releasedunbound→MarkFailed(sem_released_externally)`。新增 `exited` 态在 ai-pm 侧无映射（NoOp）——**评估并登记**：`exited` 不映射为 ai-pm 失败（成功失败由 ai-pm 账面 own——submit_result 才是完成事实），release 扫描仍按 ai-pm 终态驱动；若实现中发现 ai-pm 侧必须微调（如 `exited` 语义依赖），单列发现回报，不静默改 ai-pm。
3. **release 链路回归**：状态推进后既有 release 流（ai-pm 终态 → `request_release` → `bound_release_accepted` → delivery `retracted`）零破坏（DATA-001 语义不变）；`released` 态写入与 delivery 终态化同事务。
4. 测试：状态推进单测（各生命周期节点 + 幂等/单调守卫 + 迟到事件不回退）+ 与 ai-pm sync 谓词的联合语义测试（mock 或契约断言）。
5. **协议随交付**：[PLATFORM-001] §3.3/§8 additive（infrastructure_state 词表扩列 + 触发节点表）；若 DATA-001 需注记同步登记。协议修订随交付或在控制会话整合（实现侧不直接改 dev-ai-om）。

## 3. Non-goals

断点 G（卡死 run 人工重臂运维面）另案；ai-pm 权限/claim 链零改动；不做 execution 重投/复活；不改 delivery 状态机本身（只加 execution 投影）。

## 4. Gates

sem 仓门禁（cargo test 全量 + fmt + clippy，musl-v4 容器配方）→ 独立评审 → Owner 验收 → 合并 → 部署 sem（迁移若有）→ 演练验证（下一次 attempt 全链无手工腾坑自愈）。
