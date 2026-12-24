# DEV-REVIEW-132 — Runner 自动更新设计候选独立评审请求

- Review ID: `DEV-REVIEW-132`
- Type: **Independent design review（独立设计评审，纯设计/文档）**
- Status: **评审请求已发出；待独立代理执行；本文档不是评审结论**
- Parent Task: [DEV-TASK-132 — Runner 自动更新功能设计](../任务/DEV-TASK-132-Runner-自动更新功能设计.md)
- 评审目标（两份一体，精确 blob）：
  - 设计候选 [Runner-自动更新-设计-候选-2026-12-24](../../认知/Runner-自动更新-设计-候选-2026-12-24.md)，`Idevance/dev-ai-om/main` 提交 `13a8ea1a`，blob `a2c6e9783b9c5b5cc1d2472460a97de061308f41`
  - 协议修订提案 [Runner-自动更新-协议修订提案-IVP-RUNNER-DIST-001-0.2.0-2026-12-24](../../认知/Runner-自动更新-协议修订提案-IVP-RUNNER-DIST-001-0.2.0-2026-12-24.md)，提交 `13a8ea1a`，blob `275bc265fe158d29eb8a151e2973ef16e9cde685`
- 起草基线：`Idevance/dev-ai-om` main 起草开工 HEAD `9367e92d`（任务文件当时未入库，随交付首批提交 `13a8ea1a` 入库，任务文件 blob `229b3e2666a02c65020be61699fb841d79a54c6f`）；仓库实查基线：`Idevance/smark-window-runner@e18a8bc6`、`Idevance/smark-linux-runner@6bfcb6b4`（均工作树干净，2026-12-23）
- 请求评审方：**真正独立的评审代理——不得为 DEV-TASK-132 作者或其设计参与者；同会话自审不构成合格独立评审**

## 1. 评审目标

判定 Runner 自动更新设计候选（Windows/Linux）+ DIST-001 0.2.0 修订提案是否：内部自洽；忠实于 IVP-RUNNER-DIST-001 Draft 0.1.0 的兼容承诺且 additive 增量无静默破坏；与执行边界（Runner ≠ Harness 监督扩张）一致；八域均有定案或显式开放+责任方；执行中任务保护硬门无漏；达到可提交 Owner 批准的质量。这是**纯设计/文档评审**。

评审者不得实现任何代码，不得修改两份评审目标与任何实现仓库（window-runner / linux-runner / sem / ai-pm-frontend）；评审报告按惯例写入 `result/DEV-TASK-132/`（写入授权随评审任务约定）。

## 2. 强制评审输入（须实读并钉住精确版本）

全部位于 `Idevance/dev-ai-om`（blob 为 `13a8ea1a` 时点；另有注明除外）：

1. [IVP-RUNNER-DIST-001](../../../protocol/IVP-RUNNER-DIST-001.md)（Draft 0.1.0，blob `ad632f24b9aa4434549295b9a41b1568df159ebd`）——additive 兼容承诺的对照基线；§5.2 字段、§5.1 固定文件名、TBD-1…5
2. [执行边界：SEM、Runner、Harness 与 MCP](../../认知/执行-边界-SEM-运行器-执行框架-MCP.md)（blob `ec9fcb9aab77ef529819024febc44e6eb9b3aec8`）——§3 边界重申忠实性；2026-12-15 强制规则 1/3/4 对更新路径适用性
3. [DEV-决策-包-007](../决策/DEV-决策-包-007-ws0-负责人-解析.md)（blob `d41e50f00c1c83f6a91ea0be1007b8c1fb12a00c`）——生命周期/清理授权先例（OR-01…OR-09；实施须独立授权）
4. [IVP-SEM-RUNNER-DATA-001](../../../protocol/IVP-SEM-RUNNER-DATA-001.md)（Approved v1.0.0 + 1.1.0 additive host_env）——域6.3 版本/状态上报增量的先例与约束（注意：该协议 Approved，additive 须走其修订流程，设计不得直接改其记录）
5. [IVP-SEM-OPS-001](../../../protocol/IVP-SEM-OPS-001.md)（已批准 0.3.0）——域8 ops 读面 Runner 对象增量落点
6. [DEV-TASK-113](../任务/DEV-TASK-113-SEM-Runner-双端常驻循环实现.md)——resident loop 运行形态（心跳 15s / 长轮询 / 单槽 C3）与执行中保护判定的事实依据
7. [DEV-TASK-132 任务契约](../任务/DEV-TASK-132-Runner-自动更新功能设计.md)（§2.2 八域 / §7 验收 / §9 边界）
8. 仓库实查（只读）：`Idevance/smark-window-runner@e18a8bc6`（SingleInstanceGuard Mutex、HKCU Run 自启、DPAPI 身份存 `%LOCALAPPDATA%`）、`Idevance/smark-linux-runner@6bfcb6b4`（身份目录 0700 fail-closed、systemd/LNX-07 边界、musl 静态构建）

## 3. 评审问题

### A. 八域完整性与硬门忠实性（最高优先）

- 任务 §2.2 八域是否逐项有定案或「显式开放 + 责任方」？有无静默缺口（尤其域6 协议增量对 Approved 协议的处理是否越权）？
- **执行中任务保护硬门**：drain 语义（停止领取→当前执行终态回执→替换）是否有漏窗口——终态回执后到替换完成之间新 claim 是否可能再入？`required=true` 是否在任何路径上绕过 drain？执行异常悬挂时更新会否被无限阻塞而无告警路径？
- 身份保持（域7）与重注册分离是否严格：更新失败/回滚路径上是否存在任何可能触碰身份存储或触发 enrollment 的分支？

### B. 平台方案技术正确性

- **Windows rename-swap**：崩溃窗口枚举（步骤 2–5 之间任意点崩溃）是否完整、每窗口终态是否安全可达？一次性计划任务看门狗的失效模式（AV/组策略、`.prev` 损坏）是否被如实披露为薄弱点而非隐含可靠？Mutex 等待重试与单实例守卫的交互是否有死锁/竞态？
- **Linux 退出码 42 + systemd**：`Restart=always` 与专用退出码的交互（42 是否会被误判为 failure/clean 而影响 Restart 策略）、StartLimit 与自愈回滚的时序竞争、daemon 持旧 inode 运行期间的新文件替换是否存在窗口？
- 回滚语义「回滚不回写 lastApplied」的后果（同版本反复重试 vs 防降级锁不变）是否自洽？

### C. 协议修订提案

- 0.2 增量对 0.1 消费方（前端 UI、浏览器、sync 脚本）是否真正 additive？`version` 降级为展示语义是否与 0.1 §5.2「版本语义 = commit」的表述冲突而未被声明？
- `buildNumber` 生成端严格递增校验在多发布操作者/并发场景下是否充分？
- JSON Schema 草案（§6）与 §2 字段表是否一致？`required`/`signature` 缺省语义是否明确？
- Runner 消费方行为（§4）中 fail-closed 规则与防降级三规则是否可机械验证（实现任务可直接测试）？

### D. 安全与运维

- v1 无签名的中间人暴露面扩大（设计 §7.3）的披露是否充分、Phase 2 门槛是否明确？
- `C:\idevance\window-runner` ACL 开放项（O-2）对实现立项是否构成阻塞（应在立项前还是实现中解决）？
- ops 呈现（域8）与 IVP-SEM-OPS-001/DATA-001 增量路径的责任划分是否清晰（设计只提需求不改记录）？

## 4. 评审产出要求

- 严重度分级 BLOCKER / MAJOR / MINOR / NOTE，逐条附精确引用（文件 §节 + 引文）；
- 结论取值：ACCEPT / ACCEPT WITH CHANGES / CHANGES_REQUIRED / REJECT；
- 对「三处最薄弱点」（设计候选 §7）逐条表态：是否同意、是否有更严重遗漏；
- 明确声明是否达到「Owner 批准后实现任务可立项」的质量。
