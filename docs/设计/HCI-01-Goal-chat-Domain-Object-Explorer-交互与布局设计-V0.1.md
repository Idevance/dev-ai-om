

## 13. 2026-12-23 契约核验补遗

对 DEV-TASK-119 与当前认知仓库进行只读核验后，发现以下实现前阻断依赖：

1. DEV-TASK-119 Domain Context 契约 V0.1 的 Subject domain-object 列表端点只解析该 Subject 的 active refs；它不提供 Goal-chat 全局对象集合，也不能展示仅被其他 Subject 激活或当前全部未激活的对象。V0.1 所要求的统一对象集合必须由 Goal-chat-scoped 显式对象成员来源提供，并与 Subject activation snapshot 分离。
2. DEV-TASK-119 的 `relations` 在 alpha 未提供（§2.3 / §8 R-5）。当前 `Idevance/congition/main@3cb4b9b8e1b4e1256381e0c822c5cb244d1447f5` 是 clean rewrite skeleton，README 声明服务代码、schema、API 尚未建立；当前不能证明 ProjC 生产关系类型、方向或端点 multiplicity 已可读取。
3. 因缺少 Goal-chat-scoped 完整激活摘要，不能仅凭当前 Subject 快照区分「其他 Subject Active」和「所有 Subject 均未激活」。数据不完整时应显示 Unknown / 不展示跨 Subject 数量，不得推断。
4. `Idevance/ai-pm` PR #83 当前 OPEN / unmerged（head `2a9ea04336b320e1384ebc6ac2ea410faf246a04`）；`Idevance/ai-pm-frontend` PR #13 当前 OPEN / Draft / unmerged（head `8459cdb72183800d80e1f2663a09f3baef0a5ab1`）。本设计不改变两者状态。

详细证据见 [DEV-TASK-123 Source Contract Reconciliation Report](../开发/报告/DEV-TASK-123-Domain-Object-Explorer-源契约核验报告-2026-12-23.md)。本补遗不冻结新 API、不授权代码实现；上述数据能力必须由服务契约另行明确。
