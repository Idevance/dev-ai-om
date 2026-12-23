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
| F-02 canonical authority / identity 枚举不一致 | P2 | 接受发现并登记。明确区分领域权威归属与 canonical ref authority 前缀；不在本轮擅自选定 `projc/` 或 `delivery/`。由 P1-01 统一 authority 分解、大小写、tenant/scope 与 canonical 去重，并同步 VM 契约、DEV-TASK-119 | 设计 §2.1、§10、§10.4 | 已登记，契约层未解决 |
| F-03 PR #13 head 过期 | P3 | 接受发现，按实时 PR 数据刷新引用 | 设计 §10.1；源契约核验报告 §1/§5 | 已修订为 `3f87415c4b9a4b509778507842c9191bde64750a` |
| F-04 multiplicity 语义基准不精确 | P3 | 接受发现，明确端点 X 的基数针对对端单个对象实例 | 设计 §3.2 | 已修订 |
| F-05 Pending 意图来源未定义 | P3 | 接受发现。V0.1 Explorer 不提供 Activate/Deactivate 入口；Pending 只反映 Goal-chat 其他授权入口发起并由服务回报的外部在途操作 | 设计 §6 | 已修订 |

## 2. 不在本轮解决的事项

1. P1-01 membership 契约仍为 DRAFT；canonical ref 规范、authority 枚举、tenant/scope 与跨 Project 去重必须在该契约中完成统一，并同步相关上位文档。
2. P1-02 ProjC 关系逻辑契约仍为 DRAFT，待 DEV-REVIEW-080 与 Owner 决策。
3. F-02 的设计层风险登记已完成，但不得把它标记为契约层关闭。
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