# DEV-TASK-022 — 评审发现对账、依赖顺序与 Owner 决策登记册

- 文档 ID：`RECON-DEV-TASK-022-2026-12-09`
- 关联任务：[DEV-TASK-022](../dev/tasks/DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md)
- 关联设计：[Runner Evidence → AI-PM Cognition 集成设计 V1](../designs/RUNNER-EVIDENCE-AI-PM-COGNITION-INTEGRATION-DESIGN-V1.md)（V1.2 候选，§20）
- 关联计划：[跨仓库门禁与交付计划](DEV-TASK-022-CROSS-REPOSITORY-GATE-AND-DELIVERY-PLAN.md)；[实时门禁证据台账](DEV-TASK-022-LIVE-CROSS-REPOSITORY-GATE-EVIDENCE-LEDGER-2026-12-07.md)（§12）
- 状态：**对账记录——仅为候选结论；不关闭任何门禁，不构成批准或实施授权**
- 证据基线：2026-12-09 只读刷新；精确 SHA 和 CI run 见证据台账 §12
- 实际查阅的源修订：dev-ai-om `main` @ `fb89f19`（工作树）、认知文档、两份 DEV-TASK-022 独立评审、SEM R3 评审（含 2026-12-08 补充记录）；2026-12-09 的 GitHub 状态：`Idevance/ai-pm` @ `1e85c77d`、`Idevance/sem` @ `73e64369`、`Idevance/linux-runner` @ `59380b34`、`Idevance/window-runner` @ `1203a074`

## 1. 评审发现对账矩阵

下表根据 2026-12-09 证据，对两份独立设计评审、SEM R3 评审及其 2026-12-08 补充记录中的每项发现逐一对账。处置术语：**已解决**（证据已支持该发现要求的处置）、**持续有效**（发现仍是当前约束）、**升级**（新证据扩大或强化了发现）、**待 Owner 决策**（受阻于 Owner 决策）。

| 发现 | 来源 | 要求的处置 | 截至 2026-12-09 的状态 | 对账结论 |
|---|---|---|---|---|
| F-022-01 主机清单不是 ProjC 对象 | 评审 1 | 将主机清单保留为 SEM 运行元数据 | **已解决（作为设计契约）** | §18.1 所有权矩阵保持有效；在 ai-pm `1e85c77d` 重新核验 ProjC 分类体系未变（3 个对象类型；migrations 0025/0026） |
| F-022-02 不存在 Runner-origin ProjC 契约 | 评审 1 | 设计独立的 Runner 来源 intake 契约 | **持续有效** | 在 `1e85c77d` 重新读取 `origin_kind` 六个值和 `source_kind` 九个值（`0025` 第 207/264 行；`proposal.rs` 第 51–56/595 行）；任何位置均无 `runner_observation` |
| F-022-03 ProjC `implements` 不等于 PC validation | 评审 1 | 保持 Run/Delivery 为权威；不得复用 `implements` | **持续有效** | 没有相反证据；重新读取的 `pc.evidence` 未变化（test_result 附加到 object revision，没有 Run 锚点） |
| F-022-04 传输认证 / 证明 / 回执是不同的信任证明 | 评审 1 | 规定三种不同证明；标明信任级别 | **持续有效** | Data Channel V1 草案仍为 DRAFT/未冻结 wire，仅存在于 PR #23 分支；internal-http 仍为明文；新的身份审查限制（见 §3）进一步强化此项 |
| F-022-05 验证维度彼此正交 | 评审 1 | 建模五个正交维度 | **持续有效** | 没有相反证据；不存在可用于验证该模型的真实 Run 证据 |
| F-022-06 Evidence 与 ProjC source 幂等性 | 评审 1 | 各层独立实现幂等；重新核验 Schema | **持续有效** | 已在 `1e85c77d` 重新核验：source registration 仍没有 natural-key 唯一约束（0025 结构未变）；不存在 intake ledger |
| F-022-07 真实 Runner 交付是上游硬门禁 | 评审 1 | 认知 intake 前先完成 Phase 2 真实 E2E | **持续有效** | 仍无任何真实 Runner E2E：SEM PR #28 未合并；Runner 没有 Data Channel client；ai-pm master 仍使用 `MockSemPort`/fake executor；DEV-TASK-021 仍为 Proposed |
| F-022-08 采集授权 / 共享主机隐私 | 评审 1 | 区分 SEM 健康状态与 Project 授权采集 | **持续有效** | §18.5 策略未变；没有上游契约变更触及该项 |
| F-022-R2-01 Data Channel 不等于通用 Evidence 传输 | 评审 2 | 保持 V1 范围；扩展必须独立设计 | **持续有效** | 草案自 2026-12-04 的 `d7301648` 起未变；非目标未变；G6-A 尚未启动 |
| F-022-R2-02 internal-http 不是传输安全 | 评审 2 | 准确标注信任级别；扩展由 SEM 管辖 | **持续有效** | 草案未变；没有发现新的信任声明 |
| F-022-R2-03 PC 已有 `test_result`，但缺少溯源锚点 | 评审 2 | 复用 Evidence 机制；提出 PC 所有的锚点扩展 | **持续有效** | 在 `1e85c77d` 重新核验：`pc.evidence` 列未变，没有 run/delivery/attempt/verifier/environment 字段 |
| F-022-R2-04 三个 seed 对象类型；allowlist 应分开 | 评审 2 | 明确分类体系；将 source_kind/origin_kind 视为不同决策 | **持续有效** | 重新核验后未变 |
| F-022-R2-05 Source 幂等性弱于 Evidence 幂等性 | 评审 2 | 可重试 intake 前先实现事务性 Source 幂等 | **持续有效** | master 无变化 |
| F-022-R2-06 SEM Data Channel R2/R3 尚未获批；属于硬门禁 | 评审 2 | 精确 HEAD 的 R3 评审；Owner 决策；wire freeze | **部分解决** | R3-01/R3-02 PASS（2026-12-08 补充记录）关闭并发问题；PR #28 仍为 Draft/未合并，GitHub review event 为零；§14.2/§14.3/§14.5 和 wire freeze 仍未完成 |
| F-022-R2-07 Runner 不是 Data Channel client；Windows 文档过时 | 评审 2 | 冻结前不实现 client；协调 Windows 文档 | **持续有效** | 两个 mainline 上仍成立（window main 未变化 → 默认分支仍有过时 WSS 表述）；身份分支仍仅包含 identity（另含 mutual key rotation），未合并且没有 PR |
| F-022-R2-08 资源遥测属于运行信息，不是 cognition | 评审 2 | 保留在 SEM 运行状态中 | **持续有效** | 没有相反证据 |
| R3-01 claim/release 锁顺序死锁 | SEM R3 评审 | 修复并增加确定性的 PG 回归测试 | **已解决** | PR #28 精确 HEAD `1e29520` 上 PASS（2026-12-08 补充记录）；CI 47859635196 / 47859635294 已于 2026-12-09 重新核验成功 |
| R3-02 每个 Runner 的保留策略串行化 | SEM R3 评审 | 串行化 insert/prune 并增加回归测试 | **已解决** | 同一精确 HEAD 上 PASS（同一补充记录） |
| R3-X-01 planned-rotation 精确重放 | PR #33 记录 | 独立关闭 | **持续有效** | PR #33 body 在 `eb4524b7` 仍将其列为未解决 |
| §14.2 freshness/admission、§14.3 session-revocation CLI、§14.5 validator 覆盖 | SEM Data Channel 草案 | Owner 决策 / 契约闭合 | **部分变化 → 仍待 Owner 决策** | §14.3 已有决策方向（IDL-OD-08：移除 `recover-key`；revoke 已在 PR #35 实现），但契约尚未闭合/wire freeze 尚未发生；§14.2/§14.5 未变化 |

2026-12-09 新增且扩大既有发现的事项：

1. **身份生命周期评审的独立性已被撤销。** PR #33 的 R6 评审由 Owner 指示同一执行者继续完成，并明确声明“不是独立安全评审或生产批准”；R4-X 独立评审曾对 R5 给出 CHANGES_REQUIRED。此事升级了 F-022-04 的信任问题：身份链当前的上游契约，其评审证据弱于原设计假设。对账处理：设计 V1.2 §20.2 将独立身份生命周期安全评审明确列为 §18.6 gate-1 要求；若 Owner 永久豁免，必须记录风险接受。
2. **Revoke 路径降低了静默期门槛。** PR #33 记录 revoke 路径未强制执行 900 秒静默期门槛。对账处理：列入 Owner 决策登记册（ODR-05），在 gate 1 通过前必须明确接受或修复。
3. **SDK 分发尚未解决。** `idevance-sem-protocol 0.1.0` wrapper 已合并但尚未发布（publish run 48064352956 失败；修复分支 `e9b3fc68` CI 失败、无 PR；crates.io 返回 404）。对账处理：记入 ODR-04；只影响实施物流。

## 2. 更新后的跨仓库依赖与实施顺序

[门禁计划 §2](DEV-TASK-022-CROSS-REPOSITORY-GATE-AND-DELIVERY-PLAN.md) 中的依赖顺序未变，仍为权威依据。本节结合当前入口状态证据，重述顺序及每个节点的下一项具体行动。没有任何节点被标记为通过。

```text
[G0] SEM 契约权威                    — 阻塞（核心状态未变；身份子项有进展，但新增评审独立性限制）
   ├─ 下一步：SEM Owner 关闭 §14.2/§14.3/§14.5，并发布 Data Channel V1 wire-freeze 候选（PR #23/#24 栈）
   ├─ 下一步：解决 publish-wrapper 失败（fix/sem-contract-publish-api-guard），并发布或暂缓 idevance-sem-protocol 0.1.0 [物流事项，不是门禁]
   └─ 下一步：身份生命周期：对 R6（PR #33）+ PR #35 进行独立安全评审，关闭 R3-X-01，并决定是否接受静默期降级（ODR-05）
[G1] SEM R3 + 合并                     — R3 子门禁在 1e29520 通过；完整门禁阻塞（PR #28 未合并）
[G2-L] Linux client                    — 受 G0/G1 阻塞；linux main 增加 LNX-07 本地隔离能力（PR #19 已合并；issue #18 仍开放），可作为基础，但不计门禁进度
[G2-W] Windows client                  — 受 G0/G1 阻塞；无变化
[G3] 互操作                           — 阻塞（没有 client）
[G4] AI-PM 真实 Run                   — 阻塞；前置 DEV-TASK-021 仍为 Proposed；master 1e85c77d 仍使用 mock executor
[G5] Delivery/Review/Acceptance       — 受 G4 阻塞
[G6-A] Evidence 传输扩展               — 以 wire-freeze 为条件；无变化
[G6-B] PC 溯源扩展                     — 有条件；pc.evidence 锚点仍缺失（已重新核验）
[G7] ProjC intake 安全                — 阻塞；allowlist 和幂等状态未变
[G8] 隔离认知试点                      — 阻塞（所有上游门禁）
[G9] 独立闭环审查                      — 尚未开始
```

并行化说明（规则未变，证据已更新）：Linux 和 Windows client 工作只有在 G0/G1 之后才能并行；两个 identity 分支以及已合并的 LNX-07 隔离工作都只是基础，不获得门禁积分。AI-PM PR #26（Runner 退役）仍未合并，因此任何 G4 规划都必须考虑 `apps/ai-pm-runner` 仍存在于 master。

## 3. Owner 决策登记册

登记保留给 Owner 决定、目前尚未解决或由本次刷新新提出的事项。列出既有决策及其状态；下表任何条目本身都不授权实施。

| ID | 决策 | 领域 / 仓库 | 截至 2026-12-09 的状态 | 阻塞影响 |
|---|---|---|---|---|
| ODR-01 | ProjC Runner-origin intake：在 `source_kind` 和/或 `origin_kind` 中增加 `runner_observation`、专用 intake 入口、Actor/审计语义 | ai-pm ProjC | **开放**（`1e85c77d` 中 allowlist 未变） | 阻塞 G7 和任何试点 |
| ODR-02 | PC 所有的 validation-evidence 模型（Run/Delivery/attempt/verifier/environment 锚点），还是继续使用 object-revision `test_result` | ai-pm PC | **开放**（`pc.evidence` 未变） | 阻塞 G6-B 和 §16 第 3 项 |
| ODR-03 | Evidence 传输扩展（G6-A）：Runner 生成的 test/artifact payload 是否需要 SEM 所有的通道；envelope、大小、存储、获取方式 | SEM + Runner + ai-pm | **开放**（Data Channel V1 范围仍排除该能力） | 阻塞 process observation 以外的 Evidence 类 intake |
| ODR-04 | 发布 `idevance-sem-protocol 0.1.0`（crates.io/Kellnr），并解决失败的 publish-guard run 和 `fix/sem-contract-publish-api-guard` | sem | **开放，物流事项**（2026-12-08 尝试发布失败；修复分支 CI 失败、无 PR） | 只影响 SDK 分发假设，不是架构门禁 |
| ODR-05 | 接受或修复 SEM PR #33 中记录的 revoke 路径静默期门槛降级（revoke 时未强制 900 秒） | sem identity | **开放，2026-12-09 新增** | 未明确接受或修复前，§18.6 的 Gate 1 不得通过 |
| ODR-06 | 对 identity lifecycle R6/PR #35 进行独立安全评审：委托独立评审，或明确记录永久豁免独立评审的风险接受 | sem identity | **开放，2026-12-09 新增**（R6 评审经豁免后由 Owner 指示同一执行者完成） | §18.6 Gate 1；也影响 G0 退出结论的可信度 |
| ODR-07 | 保留类别、Artifact 保留策略、无人值守与按请求采集类别、高影响声明的佐证级别、离线缓冲限制、跨仓库协议版本管理（设计 §16 剩余事项） | 跨仓库 | **开放**（从 §16 延续） | Phase 1 授权前必须完成 |
| — | 既有已决事项（为可追溯性而记录）：**IDL-OD-08**——在 `runner revoke` 发布前移除旧版 `recover-key` | sem identity | **2026-12-08 已决策**；已在 Draft PR #35 实现 | 无；实现合并仍受门禁约束 |
| — | 既有已决事项：Data Channel Scheme A——HTTP、可替换传输（Owner，2026-12-05） | sem | 已决策；wire-freeze 仍待完成 | 无直接影响 |

## 4. 任何实施批次开始前的前置条件

从门禁计划 §7 的顺序禁令原样延续，并补充 2026-12-09 的两项重点：

- Data Channel V1 未 wire-freeze 且 G1 未关闭前，不得开展 Runner Data Channel client 工作；identity 分支和 LNX-07 隔离工作不改变这一要求。
- G4–G5 真实闭环证据完成前，不得开展 cognition ingestion（G7–G8）；ai-pm master 上仍使用 mock executor。
- ProjC Source intake 实现事务性幂等前，不得启用可重试 Source intake（ODR-01 相关）。
- 在 §18.6 Gate 1 标记通过前，必须先确定 ODR-05/ODR-06 的处置；PR #35 CI 成功（runs 47941824840 / 47941837171 / 47941837148）不能替代评审。
- 每个门禁关闭都必须按照门禁计划 §9 记录精确 commit、CI run 和环境；后续 HEAD 不会自动继承门禁通过资格。

## 5. 处置结论

DEV-TASK-022 仍为 **In Progress**，仅有条件地允许继续设计。本对账记录是提交独立 Project Control Session 审查的候选材料；除所引用证据已关闭的发现外，不关闭其他评审发现，不授权任何操作，也不将任何门禁标记为通过。
