# DEV-TASK-120 — Owner 设计接受记录

- 日期：2026-12-22
- 决策主体：Project Owner
- 决策：**ACCEPT — Cognition Explorer V1 逻辑只读读取边界设计**
- 接受对象：[Cognition Explorer V1 — 只读读取契约候选 V0.2](../../设计/Cognition-Explorer-V1-只读读取契约候选-V0.2.md)
- 精确候选 Blob：`3ed4e5713b4060f16e76492e1b73c813d90eddd1`
- 对应候选更新提交：`c15b76d6f668785a392b996bd195bac7ef15239a`

## 决策范围

Owner 接受 V0.2 所定义的 Cognition Explorer V1 逻辑读取边界与治理约束，具体包括：

1. KB、PC、ProjC 保持独立权威、独立服务读取语义和独立领域决策；跨域引用不转移权威。
2. Cognition Explorer 是 AI-PM 内统一入口下的只读消费体验；不得直接访问各领域 Git 仓库，不提供领域内容编辑入口。
3. PC、ProjC、KB 的权威内容修改必须经 AI-PM 的 CUT 流程；Explorer 不创建、确认、派发或消费 CUT。
4. CUT 被确认后，各领域独立判断和处理；一个领域接受不代表其他领域接受。CUT 确认不替代 PC/ProjC 受保护的人类决策或发布门禁。
5. Overview 最近更新必须呈现来源领域、来源对象身份和来源服务提供的精确修订标识；不得伪造聚合版本或混淆更新时间语义。
6. 不建立共享领域对象模型、统一生命周期、全局冲突解决器或跨领域事务。
7. 不在本设计接受中预先冻结 HTTP 路由、DTO、字段、token、分页/传输协议、部署拓扑或服务级授权实现。

## 保留条件与后续决策

- DEV-REVIEW-078 P3-04（机器身份及任何 Team-level credential/授权放宽）继续 **DEFERRED**。未来服务契约必须明确提出并记录 Owner 决策；当前没有任何凭据或授权放宽。
- 各服务读取契约、身份传播、错误语义、freshness、分页、缓存、部分可用等线路级细节，仍由各服务后续设计并评审。
- 本次 ACCEPT 是逻辑设计接受，不代表 API/协议冻结、实现验收、部署批准或对任何服务开放直接写权限。

## 授权边界

本记录只确认上述设计接受。**不自动创建或授权实现 Task**，不授权源代码、测试、schema、migration、API、服务、Figma 或 CUT 实施变更。实现阶段须另行提出范围明确的 DEV-TASK，并取得 Owner 单独授权。

## 依据

- 原 DEV-REVIEW-078：PASS WITH CONDITIONS（P1 0 / P2 1 / P3 4），针对原候选 blob `373ed3f1db492121e23bee9c10b85e7acf420eba`。
- P2-01：已通过直接文档修正和历史请求勘误关闭；R1 同评审者复核标记 NOT INDEPENDENT，不将其表述为独立复核 PASS。
- P3-01 至 P3-03：已在 V0.2 完成文档处置；P3-04 按上述条件保留。
