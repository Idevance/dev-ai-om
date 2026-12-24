# HCI-01 Goal-chat 1.0 Alpha — Figma Frame Node ID 回填清单

- 日期：2026-12-24
- 设计文件：Figma `ai-pm`
- 画布：`goal-chat`（Page node `293:3557`）
- File key：`hNlGqLEMQpOVCZ0o5u3DkT`
- 对应规格：`docs/设计/HCI-01-Goal-chat-1.0-Alpha-Figma-设计交付-V1.0.md` §5
- 状态：**Figma 补充 Frame 已落地；待 Owner 验收与独立设计评审。**
- 范围：在既有文件、既有画布内新增 13 个 Frame；未新建文件。除 D1/D3/D4 明确列出的标注/命名外，未修改其他既有画板内容。

## 1. §5 Frame Node ID

| 规格编号 | Frame 名称 | 实际 Figma node id | 画布坐标 | 尺寸 |
|---|---|---|---|---|
| 12 | Conversation · Goal draft | `456:3609` | (-700, -1412) | 1440×900 |
| 13 | Conversation · Goal confirmed | `456:3641` | (900, -1412) | 1440×900 |
| 14 | Subject proposal · Keep discussing | `456:3671` | (-605, 5904) | 1440×900 |
| 15 | Context switch · Fork visibility boundary | `456:3728` | (-605, 6904) | 1440×900 |
| 16 | Domain Context · Refresh loading | `456:3786` | (4200, 588) | 1440×900 |
| 17 | Domain Context · Refresh result | `456:3836` | (5800, 588) | 1440×900 |
| 18 | Domain Context · Refresh unavailable | `456:3894` | (7400, 588) | 1440×900 |
| 19 | Domain Context · Related objects list & empty | `456:3945` | (9000, 588) | 1440×900 |
| 20 | Outputs · Draft before retention | `456:4008` | (15400, 588) | 1440×900 |
| 21 | Outputs · Retained list | `456:4064` | (17000, 588) | 1440×900 |
| 22 | Output detail · Source & maturity | `456:4122` | (18600, 588) | 1440×900 |
| 23 | States · Loading & send failure | `456:4177` | (20200, 588) | 1440×900 |
| 24 | States · Unavailable & long content | `456:4228` | (21800, 588) | 1440×900 |

## 2. 存量裁定执行记录

| 裁定 | 处理结果 | Node ID |
|---|---|---|
| D1 | 原 Goal confirmation（02）改名为 `LEGACY · Goal confirmation (原 02；已废弃)`，增加黄色废弃裁定标注；保留原 Frame 和内容，不删除。 | `333:3609` |
| D1 | 原 Subject confirmation（03）改名为 `LEGACY · Subject confirmation (原 03；已废弃)`，增加黄色废弃裁定标注；保留原 Frame 和内容，不删除。 | `333:3610` |
| D2 | 13 个新 Frame 的主按钮使用紫色 `#6257CE`；未沿用旧表单板蓝色作为新板主色。 | §5 Node IDs |
| D3 | 原嵌套 Child D 板由 `07 - Child A creates nested Child D` 改名为 `07b - Child A creates nested Child D`，消除与现有 07 的编号冲突；原 03 表单板转为 LEGACY 名称。 | `365:10721`, `333:3610` |
| D4 | 10 板新增黄色演示数据警示条：「原型演示数据 · 非真实领域对象；对象标识与可用性均为结构占位」。 | `378:3557` |

## 3. 设计与标注纪律

- 新 Frame 沿用 Noto Sans SC + Inter、1440×900、864/576 双区域骨架、既有圆角/描边与组件实例。
- 新板复用了本文件已有 Wordmark、Button（`13:32659`）及 Tab（`13:36093` / `13:33473`）组件实例。
- 每个新增 Frame 均有交互注释与后端依赖注释。
- 16–19、20–22、24 等依赖尚未接通能力的画面均有黄色演示/尚未接入提示；数据列表和刷新结果只表达结构，不代表后端已实现或真实数据。
- D1 两块旧板只增加废弃说明，没有删除；未按 D3 以外的范围重排其他既有 Frame。

## 4. 工具回读验证

- 13/13 新 Frame 可按返回 node id 读取，类型均为 FRAME，尺寸均为 1440×900。
- 新 Frame 的 Wordmark 实例均存在；双区域板的 Tab 实例使用现有 Tab 主组件；主操作按钮使用现有 Button 主组件。
- 每个新 Frame 均含 `Interaction annotation` 与 `Backend dependency annotation`。
- D1 两个 Frame 名称与废弃标注已回读；D3 `07b` 名称已回读；10 板演示警示条已创建。
- 以上为结构回读，不替代 Owner 视觉验收、独立设计评审或后端功能验收。

## 5. 待评审事项

1. Owner 检查 12–24 的视觉密度、布局、文案与交互注释。
2. 独立设计评审重点检查 §5 规格一致性、D1–D4 处置、紫色主色一致性、组件实例复用、后端未接通标注纪律。
3. D5 原型连线仍需在 Figma 中另行核对；本次未声称已完成原型串联。
