# DEV-REVIEW-079 Owner 有界修订处置记录

- 日期：2026-12-23
- 评审基线：设计 blob `ee4b8ac20314f8d26736e9b8bf469879b9837a3e`
- 独立评审报告：`f24dd51f29a8f7374a89b8d233b43a8792ad0a4f`
- 当前处置：**作者侧修订已提交；待 Owner 确认**
- 性质：文档修订记录；不构成 P1 契约接受、API/DTO/schema 冻结或实现授权

## 1. 逐项处置

| Finding | 级别 | 处置决定 | 文档落点 | 状态 |
|---|---|---|---|---|
| F-01 跨 Subject 摘要不可用时的复合状态 | P2 | 接受发现。当前 Subject Inactive 保持已知，不得被误写为 Unknown；跨 Subject 单独标记 Unknown；不使用依赖完整摘要的其他 Subject Active / All Inactive 分类或布局权重 | 设计 §2.3、§4.1、§10.4 | 已修订 |
| F-02 canonical authority / identity 枚举不一致 | P2 | 接受发现并修订消费者边界：Explorer 固定 `PROJC` / `projc/...`；DEV-TASK-119 的通用 `delivery/...` 不属于 Explorer membership；View Model、Domain Context、P1-01 与 Explorer 设计已同步。跨 Project objectId 唯一性不作假设，留由 ProjC 提供方证明（P1-01 M-08） | P1-01 §3.3/§5/§9；View Model §3.1；Domain Context §2.1；Explorer §2.1/§10.4 | 消费者侧边界已修订；提供方唯一性证明仍未解决 |
| F-03 PR #13 head 过期 | P3 | 接受发现，按实时 PR 数据刷新引用 | 设计 §10.1；源契约核验报告 §1/§5 | 已修订为 `3f87415c4b9a4b509778507842c9191bde64750a` |
| F-04 multiplicity 语义基准不精确 | P3 | 接受发现，明确端点 X 的基数针对对端单个对象实例 | 设计 §3.2 | 已修订 |
| F-05 Pending 意图来源未定义 | P3 | 接受发现。V0.1 Explorer 不提供 Activate/Deactivate 入口；Pending 只反映 Goal-chat 其他授权入口发起并由服务回报的外部在途操作 | 设计 §6 | 已修订 |

## 2. 不在本轮解决的事项

1. P1-01 membership 契约仍为 DRAFT；canonical identity namespace 已对齐为 `PROJC` / `projc/...`，但 ProjC objectId 的唯一性作用域及跨 Project 去重仍待提供方证明（M-08）。
2. P1-02 ProjC 关系逻辑契约仍为 DRAFT，待 DEV-REVIEW-080 与 Owner 决策。
3. F-02 的消费者侧 authority 边界已修订并跨文档同步；跨 Project identity uniqueness 仍是未决提供方约束，不得宣称全部身份问题已关闭。
4. Owner 对本次设计修订的确认尚未发生。

## 3. 授权边界

- 仅修改 `Idevance/dev-ai-om` 治理文档。
- 未修改任何实现代码、测试、API、DTO、schema、数据库或 ProjC 权威数据。
- 未执行 CUT。
- 未修改 PR #13 状态；PR #13 保持 OPEN / Draft / unmerged。
- 未合并或创建任何 PR。
- DEV-REVIEW-080 继续作为两个 P1 候选的独立评审关口；本记录不替代该评审。

## 4. 提交证据

- 设计更新 commit：`5bb9a0dde8fbf2a9ea1534bca7e0bc506ff8c789`，新 blob：`159d9eaee1dfaedf0b86357d7a45fdfe4e2ecb0b`
- 源契约核验报告更新 commit：`5ab740e6a8520b1c8435dbab7cb8c69a916df33f`，新 blob：`48e5886ab9253912a9a323021a15a169fb069ed3`
- DEV-TASK-123 更新 commit：`b4b3117838a0138084eed212ad395236758322a0`

## 5. F-02 后续修订证据（2026-12-23）

- P1-01 新 blob：`31c3cb73978a5518adbafc36865b9288584ddc51`（DEV-REVIEW-080 已重新钉定目标）。
- View Model blob：`9524af68bf1d0c6a4639e40e43a3b929e00723c2`。
- Domain Context blob：`dd0e5d1323d6b763a167e659eb98c9eac949e598`。
- Explorer design blob：`e8829534eafcd2ca619ccae3419d949bc54b91bb`。
- 结论：Explorer 与通用 Domain Context 的引用命名空间已分离；ProJc 全局 ID 唯一性未假定，仍待 ProjC 提供方证明。DEV-REVIEW-080 非作者独立评审与 Owner 接受仍未完成。


## 6. DEV-REVIEW-080 后续独立评审与 IR-01 / IR-02 作者侧处置

- 非作者独立评审报告：`DEV-REVIEW-080-INDEPENDENT-REVIEW-REPORT-2026-12-23.md`，blob `e6803d48909ffab7ffe32c96033fff6f5736490f`；结论 **CHANGES REQUIRED**，独立性 **INDEPENDENT**。
- IR-01（P2）：原文将 Subject 切换时集合稳定作为无条件不变量，却把 Subject/CUT 驱动纳入列为候选。作者侧修订选择保留已接受的产品不变量：Subject 切换/activation 本身不得创建、移除或改变 membership；Subject/CUT 驱动纳入与当前不变量冲突，未来若改变必须同步修订契约与 Explorer 产品设计。
- IR-02（P2）：原文未定义「对调用主体可见但不属于 Goal-chat membership」的关系端点。作者侧修订明确：任一端点不属于当前 membership 时，Explorer 隐藏整条关系，不显示悬空边、占位、详情、计数、筛选或搜索结果；P1-02 授权/可见性规则仍独立适用。新增 M-09 要求 Owner 在契约接受前确认该组合规则；当前隐藏行为仅是保守候选，不冒充最终 Owner 决定。
- 修订后 P1-01 blob：`c8fbd4132c62d5e93a8d4f649398676a4634574f`；P1-02 保持 `aad3865cf686e16ce208663f872fccb8dbf9b1e5`。DEV-REVIEW-080 请求已刷新至新 P1-01 blob。
- 状态：**作者侧整改已提交；定向复核待执行；IR-01/IR-02 未关闭；Owner 尚未接受 P1-01/P1-02**。如原独立评审者复核，须标记 NOT INDEPENDENT；若需要新的独立结论，应由另一全新会话完成。
- 本次仅修改治理文档；未改变 API/DTO/schema/数据库/代码/ProjC 权威数据，未执行 CUT，未变更 PR #13 状态，未授权实现。
