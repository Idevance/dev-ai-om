# DEV-REVIEW-143 — ProjC CUT 协议草案（IVP-AI-PM-PROJC-CUT-001 Draft 0.1.0）独立评审请求

- Review ID: `DEV-REVIEW-143`
- Type: **Independent protocol review（独立协议草案评审）**
- Status: **评审请求已登记（2026-12-24），评审代理已由控制会话派发；本文档不是评审结论**
- Parent Task: [DEV-TASK-137 — ProjC V1 服务实现（Idevance/congition）](../任务/DEV-TASK-137-ProjC-V1-服务实现-congition.md)（阶段 2 交付物；Owner 验收待裁项之一 = 本记录 Draft→Approved 批准）
- 评审目标（精确钉定）：
  - [IVP-AI-PM-PROJC-CUT-001](../../../protocol/IVP-AI-PM-PROJC-CUT-001.md) **Draft 0.1.0**，blob **`8b6f1926`**（dev-ai-om main）
  - 对照实态：congition `feat/projc-service-task-137` @ **`71f60b8`**（projc-service 实现——CUT 绑定对象的现状事实，只读）
- 评审动因：该草案此前仅在 DEV-REVIEW-141（实现评审，blob `2968dc61`）中作基线级核对，**尚无专门的协议评审**；Draft→Approved 属 Owner 协议状态提升，须有专门独立评审作批准依据。
- 请求评审方：**真正独立的评审代理——不得为草案作者（DEV-TASK-137 实现会话）、DEV-REVIEW-141 评审者或其参与者；同会话自审不构成合格独立评审**

## 1. 评审目标

判定 PROJC-CUT 草案是否：符合 `PROTOCOL-AUTHORING-STANDARD`（提供方 congition/projc-service 与消费方 ai-pm 可据此独立实现）；忠实复用 [IVP-AI-PM-PC-CUT-001](../../../protocol/IVP-AI-PM-PC-CUT-001.md) Approved 0.1.1 形状且字段级差异**完整、正确、无复制残留**；ProjC V1 已批准设计 §8.1 绑定条件七项逐项落位；与 congition `71f60b8` 实态一致（可绑定、可实现）；开放问题（Q-11/Q-3）与 DV-2/DV-6/DV-9 的处置给出可呈 Owner 的建议。这是**文档评审 + 实现只读核对**。

## 2. 强制评审输入（实读并钉住）

1. PROJC-CUT Draft 0.1.0 blob `8b6f1926` 全文
2. PC-CUT Approved 0.1.1 blob `d3c1ea41` 全文（形状判例）；[CUT-PROTOCOL-BASELINE-V1](../../../protocol/CUT-PROTOCOL-BASELINE-V1.md) blob `8ad09c7e`
3. [PROTOCOL-AUTHORING-STANDARD](../../../protocol/PROTOCOL-AUTHORING-STANDARD.md) blob `55601c52`；[PROTOCOL-TEMPLATE](../../../protocol/PROTOCOL-TEMPLATE.md) blob `e078b9a3`
4. [ProjC V1 服务设计候选（已批准）](../../认知/ProjC-V1-服务-设计-候选-2026-12-24.md) blob `4f38a0c0`——§5 锚点拓扑与发布协议/§8.1 绑定条件七项/§16 一仓多 Project；[IV-COG-REWRITE-001](../../认知/KB-PC-PROJC-独立-重构-架构-基线-V1.md) blob `91fae077` §16
5. [DEV-决策-015](../决策/DEV-决策-015-DomainObject-权威与-PC-ProjC-跨域引用裁决.md) blob `8122b405`（D15-1…D15-5）；[DEV-决策-017](../决策/DEV-决策-017-PC-V1-设计冻结裁决包-与锚点拓扑修订.md) blob `6e77d367`
6. 既往评审：[DEV-REVIEW-141 实现评审](../../../result/DEV-TASK-137/DEV-REVIEW-141-实现独立评审-2026-12-24.md) blob `2968dc61`（含草案基线级核对与 DV-1…DV-8 表态）+ [定向复核](../../../result/DEV-TASK-137/DEV-REVIEW-141-定向复核-2026-12-24.md) blob `e113eeb1`；[result/DEV-TASK-137/README.md](../../../result/DEV-TASK-137/README.md) §5/§6/§9（DV-1…DV-9、草案字段级差异五项、硬前置门）
7. congition `feat/projc-service-task-137` @ `71f60b8`：`crates/projc-service`（publish/manifest/CAS/DomainObject/registry——只读核对草案绑定条件与 `project_id`/`changed_paths`/`git_commit_sha`/manifest 表示的实态）

## 3. 评审问题

### A. 撰写标准合规（最高优先）
- 逐节对照 AUTHORING-STANDARD 与 TEMPLATE：身份/权威性、错误、超时、重试、幂等、顺序/状态转换、版本兼容、示例、一致性测试是否齐备且达到「双方可独立实现」细度；TBD 是否显式标注（不得以猜测填充线路语义）。

### B. 相对 PC-CUT 0.1.1 的形状保真
- 归档 §6 所列字段级差异五项（回调无 `anchor_kind`/`anchor_id` 以 `project_id` 替代；`related_refs.ref_kind` 枚举；`service` 恒 `"projc"`；`/projc` 路由；`changed_paths` 含 `projects/<project_id>/` 前缀）是否**完整**——有无未列差异、有无复制残留（PC 专属字段/语义/示例残留在 ProjC 文本）、有无 PC 语义在 ProjC 不可翻译之处。

### C. 绑定条件七项对照已批准设计
- 单一摘要复用 / 长期非终态 / `/projc` + `service` / 回调定位三元组无 anchor 维度 / `ref_kind` 扩展 / AMP-1 挂接与 Owner 排序 / `source="projc"` 命名空间隔离——逐项对照设计候选 §8.1 核对，并对照 `71f60b8` 实态确认可绑定（如 publication commit 作为 `git_commit_sha`、Project 版本序列与在途提案、`changed_paths` 生成点）。

### D. 开放问题与偏差（给出呈 Owner 的建议 + 理由）
- **Q-11 `project_id` 形态**（DV-2）：Project 目录名（小写 `[a-z0-9._-]`）vs ULID——对稳定性（目录重命名=生命周期操作）、ai-pm 侧身份引用、`changed_paths` 前缀匹配的影响；建议哪个。
- **Q-3 AMP-1 冻结时点排序**：与 PC 记录 Q-3 的关系与 Owner 排序建议。
- **DV-6 `contract_version` 与 PC 共用 `"1.0"`**：两边界契约版本号耦合的风险与建议。
- **DV-9 manifest `members` 单一组合数组 + `member_kind`**：是否影响 CUT 载荷/摘要（manifest 字段集尚未冻结——CUT 摘要若绑定 manifest JCS 字节，冻结次序是否产生兼容性耦合；草案是否已对「绑定对象字节形态演进」作出规定）。

### E. 安全、权威与不变量
- JCS 摘要域分隔（与 PC 是否共前缀/共密钥）、`reservation_key` 幂等、回调认证与重放、错误表完备性；D15-1（DomainObject 唯一权威 = ProjC）/D15-3（三层权威）/D15-4（禁环境绑定 URL）在草案中的落位；凭据/敏感面零泄漏。

### F. 与既往评审的衔接
- DEV-REVIEW-141 对草案的基线级结论与未解决事项是否被本评审覆盖；如有分歧须显式指出。

## 4. 输出要求

- 报告写入 `result/DEV-TASK-137/DEV-REVIEW-143-PROJC-CUT协议草案独立评审-2026-12-24.md`（中文）：头部独立性自述 + 输入 blob 清单 + 逐问题结论（A–F）+ 发现表（BLOCKER/MAJOR/MINOR，附章节引用与处置）+ **Owner 待裁项建议单列**（Q-11/Q-3/DV-2/DV-6/DV-9 + 批准建议）+ 总体结论（**APPROVE / APPROVE WITH CHANGES / CHANGES REQUIRED**）+ 是否达「Owner 可批准为 Approved」质量声明。
- 在 `result/DEV-TASK-137/README.md` 追加本报告一行索引。

## 5. 范围与授权边界

- 纯评审 + 实现只读核对；**不授权**修改草案/协议记录/任何实现仓文件；不授权修复/合并/推送实现仓；PASS 不构成 Owner 批准（Draft→Approved 归 Owner）；dev-ai-om 写入仅限报告与索引行。

## 6. 状态日志

- 2026-12-24: 评审请求由控制会话登记并派发独立评审代理（Owner 验收 137 待裁项「PROJC-CUT Draft 0.1.0 批准」的批准依据）。Actor：控制会话。
