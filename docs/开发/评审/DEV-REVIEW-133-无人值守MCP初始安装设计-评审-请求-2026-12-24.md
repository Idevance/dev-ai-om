# DEV-REVIEW-133 — 无人值守 MCP 初始安装与注册设计独立评审请求

- Review ID: `DEV-REVIEW-133`
- Type: **Independent design/protocol review（独立设计/协议评审）**
- Status: **独立评审已执行完毕（2026-12-24）：结论 APPROVE WITH CHANGES（0 BLOCKER / 1 MAJOR F-1 / 9 MINOR；§9 停止条件未触及）；本文档不是评审结论，结论见报告**
- Parent Task: [DEV-TASK-133 — 无人值守 MCP 初始安装与注册设计](../任务/DEV-TASK-133-无人值守MCP初始安装与注册设计.md)
- 评审目标（两份一体，精确 blob）：
  - 设计候选 [无人值守MCP初始安装-设计候选-2026-12-24](../../认知/无人值守MCP初始安装-设计候选-2026-12-24.md)，提交 `ea4ce40d`，blob `a15e7968e4c2520cea9818b80875bd309f0fb4c7`（Draft V0.1）
  - 协议草案 [IVP-SEM-RUNNER-INSTALL-001](../../../protocol/IVP-SEM-RUNNER-INSTALL-001.md)，提交 `4ab2b82f`，blob `b3ff30556c57609dde4cceff8ee08856f4754a05`（Draft 0.1.0）
  - 目录登记（辅助目标）：[protocol/catalog/README.md](../../../protocol/catalog/README.md) 提交 `4ab2b82f`，blob `b03387a93f11c04ba6b6f33ceb8ba6079b5f6df4`
- 起草基线：`Idevance/dev-ai-om` main 起草开工 HEAD `9367e92d0a746aeed5b68683c846b85ce239301f`（基线实读披露见设计候选 §1）
- 请求评审方：**真正独立的评审代理——不得为本设计/协议作者或其起草参与者；同会话自审不构成合格独立评审**

## 1. 评审目标

判定无人值守 MCP 初始安装设计（设计候选 + 协议草案）是否：八域逐项有定案或显式开放+责任方；执行边界修订提案显式且未静默扩张 Runner 职责；凭据面不破 TB-013；协议记录符合 PROTOCOL-AUTHORING-STANDARD §3 必需行为内容；与 DATA-001（Approved，冻结）/OPS-001（Approved）/DIST-001（Draft）的边界引用精确且无实质冲突；达到可提交 Owner 批准的质量。这是**纯设计/协议评审**。

评审者不得实现任何代码/端点/配置，不得修改两份评审目标与任何实现仓库（sem/window-runner/linux-runner/ai-pm*）；评审报告写入 `result/DEV-TASK-133/`（该写入授权随评审任务约定/Owner）。

## 2. 强制评审输入（须实读并钉住精确版本）

全部位于 `Idevance/dev-ai-om`（除非另注）：

1. [执行边界：SEM、Runner、Harness 与 MCP](../../认知/执行-边界-SEM-运行器-执行框架-MCP.md)（blob `ec9fcb9aab77ef529819024febc44e6eb9b3aec8`）——2026-12-15 重申与 2026-12-19 决定；核对 R-133-1…4 是否与其冲突或越权
2. [IVP-SEM-RUNNER-DATA-001](../../../protocol/IVP-SEM-RUNNER-DATA-001.md)（Approved 1.1.0，blob `69cc356a4fecc9ff612f59762f2a8f08066c4f37`）——冻结线路/枚举演进规则/凭据 redaction 先例（§11）/单槽先例（C3）
3. [IVP-RUNNER-DIST-001](../../../protocol/IVP-RUNNER-DIST-001.md)（Draft 0.1.0，blob `ad632f24b9aa4434549295b9a41b1568df159ebd`）——download/ 收纳模式与 TBD-1…5 关系显式性
4. [IVP-SEM-OPS-001](../../../protocol/IVP-SEM-OPS-001.md)（Approved v0.3.0，blob `23261f0c672896b447bba6c8e47f4385da1b9c30`）——ops 读/写面与 TB-010 errata 权限模式
5. [技术决策基线登记册](../../治理/技术-决策-基线-登记册.md) TB-013/TB-002/TB-004/TB-010（当前工作树文本）——cpk_ 边界逐字核对
6. [DEV-决策-包-007（WS-0 OR-01…OR-09）](../决策/DEV-决策-包-007-ws0-负责人-解析.md)——安装/更新/清理授权先例格式与「SEM 不扩大授权」同构性
7. [PROTOCOL-AUTHORING-STANDARD](../../../protocol/PROTOCOL-AUTHORING-STANDARD.md)——§3 必需行为内容清单逐节核对协议草案完整性
8. [DEV-TASK-132 任务契约](../任务/DEV-TASK-132-Runner-自动更新功能设计.md)——D8 共享面声明的对象（132 尚无设计；核对声明是否越权预设）
9. [DEV-TASK-113 任务契约](../任务/DEV-TASK-113-SEM-Runner-双端常驻循环实现.md)——enrollment/常驻循环现状
10. [DEV-TASK-133 任务契约](../任务/DEV-TASK-133-无人值守MCP初始安装与注册设计.md)——§2.2 八域/§7 验收/§9 边界
11. 外部实查参照（非约束）：OpenCode 安装文档（设计候选 §5.1 盘点表；评审者可复核其时效性，2026-12-24 检索）

## 3. 评审问题

### A. 执行边界忠实性（最高优先）

- R-133-1…4 是否存在对执行边界（Runner 仅启动器/监督器；启动后退出业务工作流）的静默扩张？「机器准备面」定性是否成立？
- 「字段化白名单、无 shell 语义」是否在协议草案中被**可验证地**锁死（§5.1 字段封闭清单有无漏洞——如 `validate.version_command_args`、`target.install_dir`、`artifact.download_url` 能否被滥用构成命令面/任意文件写面）？
- OC-1…OC-4 是否把所有需要 Owner 裁定的点都显式标出？有无应当上报却私定的跨边界点（TB-013 解读、SEM 存凭据、安装授权语义）？

### B. 凭据面与安全

- TB-013 逐字核对：`cpk_` 值在协议草案定义的全部持久化/呈现位置（SEM 存储、offer payload、Runner journal/日志、progress/result `detail`、审计、ops 读面、错误消息、示例）是否零出现；redaction 纪律是否处处一致（含 `download_url` query、`detail` 回显、`mcp_registration` 组合）。
- TB-013 瞬时持有澄清（OC-4）是否是必要且最小化的边界接触；备选（Harness 自拉取凭据）是否被充分权衡后被合理搁置（设计候选 O-3）。
- 威胁模型自陈（设计候选 §13 三薄弱点）是否准确、是否有未披露的更薄弱点。

### C. 协议完整性与状态机

- 按编写标准 §3.1–§3.11 逐节核对：交互模型/传输/线路字段（必填可空约束）/身份权威/关联可观测/错误表/超时重试幂等/顺序与生命周期/版本兼容/示例与一致性——TBD 是否显式（TBD-S1/TBD-C1）而非缺口。
- 状态机闭合性：queued→offered→receipt_accepted→running 等价物→succeeded/failed，加 retracted/stale——有无不可达/双活状态；`stale` 非终态设计是否与「uncertain 不自动转事实」纪律一致；单槽 + 重试链 + Runner 重启恢复的组合语义是否自洽。
- 与 DATA-001 的关系：是否确实未改其冻结语义；`/install/poll` 与 `executions/poll` 并行长轮询的客户端行为是否明确；`accepting_work`/执行互斥（§8 建议态）是否留下实现歧义。

### D. 分发与平台现实性

- §5.1 形态盘点与「排除 curl|bash/npm」的判定是否成立；DIST-001 增量（新 manifest id 类目 + 命令内嵌校验值）是否破坏其固定文件名承诺或 0.x 兼容规则。
- D7 ops 交互（新 scope `sem-ops-install`、确认流、TB-015 详情路由）与 OPS-001 已批准语义/TB-010 errata 模式是否一致；端点定稿归 OPS-001 增量的切割是否干净。
- D8 共享面声明是否为 132 留足了裁定空间（SHOULD 措辞、OD-6）而未预设更新语义。

## 4. 输出要求

- 评审报告写入 `result/DEV-TASK-133/`（建议名 `DEV-REVIEW-133-独立评审结果-<日期>.md`），含：逐问题结论（PASS/CONCERN/CHANGES_REQUIRED/BLOCKER）、精确引用（文件+节/行）、blob 钉住披露、严重度分级（BLOCKER/MAJOR/MINOR）、对 §14 建议关注点（设计候选）的逐项回应。
- 结论词汇：**APPROVE / APPROVE WITH CHANGES / CHANGES_REQUIRED**；BLOCKER 必须给出修复方向。
- 评审者身份与独立性自述（与本设计作者无会话连续性）写入报告头部。

## 5. 范围与授权边界

- 本评审为纯文档评审；不授权实现、协议状态变更（Draft→Approved 需 Owner 批准）、任何仓库源码修改、真实凭据操作或对目标机的任何操作。
- 评审发现若触及 §9 停止条件（Runner-as-installer 与执行边界实质冲突且 Owner 未裁定；凭据传递不可安全落地），在报告中显式上报，不自行裁定。

## 6. 评审执行记录

- 2026-12-24：独立评审代理（全新会话，与设计/协议作者无会话连续性，报告头部自述独立性）执行完毕。
- 结论：**APPROVE WITH CHANGES**（0 BLOCKER / 1 MAJOR / 9 MINOR）。逐问题：A 执行边界忠实性 CONCERN、B 凭据面与安全 CHANGES_REQUIRED（F-1）、C 协议完整性与状态机 CONCERN、D 分发与平台现实性 CONCERN。**§9 停止条件未触及**（边界冲突已显式路由 Owner 门；凭据传递带条件可落地）。
- F-1（MAJOR）：协议草案 §5.6.1「journal 落全部 payload」与 §5.6.5「journal 不得含 credential.value」规范互斥，且重启恢复需凭据而凭据不可持久化、receipt 后 poll 不重投——修复方向：journal 改落凭据脱敏视图 + 定义重启后凭据不可得语义（免凭据相位续做 / `failed(credential_unavailable)` + 运维重试，或将 OS 保护存续作为 OC-4 备选呈报 Owner）。
- MINOR：F-2 TB-013 offer payload 线路传输无显式 Owner 确认点；F-3 download_url query 无脱敏约束；F-4 install_dir/config_path 无根护栏；F-5 version_command_args 可执行文件绑定未定义；F-6 §4.3 WS-0 引用编号错误（实为决策包-007）；F-7 双命名体制自相矛盾须成文；F-8 状态机文本歧义（stale 阻断性两处矛盾/progress 终态/poll 重投措辞）；F-9 catalog 相邻行版本陈旧（DATA-001 实为 1.1.0、OPS-001 实为 v0.3.0——已由控制会话修正登记）；F-10 任务契约 §2.2 七域 vs §7 八域表述差（设计以 D8 补足，无需回改）；F-11 卫生项合集。
- 外部实查：OpenCode §5.1 盘点表时效性成立（npm v1.19.6、@opencode/cli v2 线、standalone 二进制、curl 脚本均在），四项排除判定维持。
- 报告：[DEV-REVIEW-133-独立评审结果-2026-12-24.md](../../../result/DEV-TASK-133/DEV-REVIEW-133-独立评审结果-2026-12-24.md)（blob `8ef71bd5`；归档提交 `25de9e54`）。评审目标与 10 份输入 blob 零漂移（起草提交 `ea4ce40d`/`4ab2b82f` 经 rebase 重写为 `f918daf1`/`3b928cbf`，blob 内容寻址证明零漂移）。
- 后续：修复轮（F-1 修复方向须定案；OC-4 备选呈报 Owner）→ 定向复核 → Owner 批准（含 OC-1…OC-4 与执行边界修订提案）。
- 2026-12-24 定向复核（原评审代理同会话）：**通过**——F-1 及 F-2…F-8/F-11 九项 CLOSED 逐项核证；TB-013 零回归；Draft/0.1.0 未私改；3 条非阻塞残留观察登记于 [定向复核报告](../../../result/DEV-TASK-133/DEV-REVIEW-133-定向复核-2026-12-24.md)（blob `706495bb`，归档提交 `be81101f`）。下一步 = Owner 批准（含 OC-1…OC-5 确认点——修复轮新增 OC-5 管 payload 线路传输与 SEM 密文存储的 TB-013 偏差批准——与 F-1 修复方向确认）。
