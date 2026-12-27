# dev-ai-om

**Idevance 文档与项目治理中心**

本仓库是 Idevance 的唯一权威文档与项目治理中心，涵盖 AI-PM、SEM、Windows/Linux Runner、MCP 及其配套的认知服务与平台底座。产品与系统架构、跨仓库设计、负责人决策、需求、计划、任务契约、协议、安全/治理策略、审计、评审和长期证据均以本仓库为权威来源。它与实现仓库有意分离，以避免规范分散在各个功能分支中。

> Idevance 不是单一产品。先读 [文档体系总入口](docs/README.md) 了解平台由哪些组件构成、每个章节回答什么问题、要写的内容该放在哪里。

## 平台全貌

| 组件 | 职责 |
|---|---|
| AI-PM | 项目管理、协作协调与工作编排中枢（后端 `Idevance/ai-pm`；现行 Vue 前端 `Idevance/ai-pm-frontend`；新一代 React + TypeScript 前端 `Idevance/frontend`，并行设计/渐进迁移） |
| SEM | 执行管理与调度基础设施：Runner 身份、派发、执行生命周期（`Idevance/sem`） |
| Runner | 执行端，只负责启动并监督 Harness 进程（`Idevance/window-runner`、`Idevance/linux-runner`） |
| MCP | Harness 的任务获取与结果提交边界（现阶段为 ai-pm 内嵌 `/mcp`） |
| 认知服务 | KB / PC / ProjC 三域（`Idevance/congition`） |
| 平台底座与部署 | IAM、网关、文件、通知、制品；部署编排（`Idevance/infra`、`Idevance/deploy`） |

职责链与各边界的权威说明见[执行边界](docs/认知/执行-边界-SEM-运行器-执行框架-MCP.md)；组件与仓库登记见[受管理项目](docs/开发/项目/README.md)。

## 当前范围

- 项目级产品/系统架构、跨仓库设计、负责人决策、ADR、需求、计划、任务、协议、治理、审计、评审与长期证据：以本仓库为权威来源（布局见[文档体系](docs/README.md)）。
- 实现仓库仅对其能够直接证明的事实具有权威性：源代码、迁移与模式定义、测试、CI、运行时/宿主环境证据，以及不重新定义项目级行为的本地构建/测试/操作说明。
- 本仓库之外的旧项目级文档属于迁移来源，处置情况见[跨仓库文档迁移登记册](docs/治理/跨-仓库-文档-迁移-登记册.md)；存在重大歧义或冲突时应明确提出，不得悄悄将本地副本视为新决策。
- 规范描述的是预期行为，当前代码可能尚未完整实现；不得为了匹配代码现状而弱化目标规范。完整规则见 [AGENTS.md](AGENTS.md) 与[文档权威性与迁移策略](docs/治理/文档-权威-与-迁移-策略.md)。

## 从这里开始

- [文档体系总入口](docs/README.md) — 平台全貌、章节地图、文档类型选路。
- [架构基线](docs/架构/README.md) — 平台与各系统的架构基线、跨系统关系。
- [SEM 通信协议概览](docs/架构/SEM-通信-协议-概览.md) — SEM 相关协议的关系与完整执行通信链。
- [开发管理索引](docs/开发/README.md) · [运行模型](docs/开发/运行-模型.md) · [当前目标](docs/开发/目标/DEV-目标-001-AI-PM-自身-开发.md)
- [受管理项目](docs/开发/项目/README.md) · [React 前端项目说明](docs/开发/项目/frontend-react.md) · [任务索引](docs/开发/任务/README.md)
- [迁移记录](迁移-2026-12-07.md)

## 跨仓库通信协议

跨程序通信的线路契约权威在本仓库根的 `protocol/`，不在 `docs/` 内。

- [协议注册表](protocol/README.md) — 独立 Idevance 仓库和项目之间详细通信契约的规范目录。
- [协议目录](protocol/catalog/README.md) — 用于查找参与项目、通信边界和协议状态。
- [协议编写标准](protocol/PROTOCOL-AUTHORING-STANDARD.md) — 规定契约必须包含的内容、兼容性要求和一致性要求。
- 任何新增或修改跨程序通信前，必须先查阅或起草协议（AGENTS.md §1.3）。

## 产品认知与功能开发

- [认知系统索引](docs/认知/README.md) — KB、产品认知（PC）和项目认知（ProjC）。
- [AI-PM 能力基线](docs/能力/AI-PM-能力-基线.md) — 已实现、部分实现和设计中能力清单，并说明证据限制。
- [认知加载策略](docs/认知/加载-策略.md) — 新功能开发必须遵循的上下文加载要求。
- [功能开发工作流](docs/治理/功能-开发-工作流.md) — 从认知优先的发现到验收的完整流程。
- [技术决策基线登记册](docs/治理/技术-决策-基线-登记册.md) — 已决策强制项；开展设计、实施、评审前必须查阅（AGENTS.md §1.4）。

## 文档状态

文件存在并不意味着其内容已获批准。必须遵守每份文档明确标注的状态、负责人确认、决策门禁和授权边界。不得将提案或草稿内容视为已批准的产品或架构契约。

## 仓库工作流

本仓库采用仅主线工作流：所有变更均直接、依次提交到 `main`。不得在此仓库创建分支或拉取请求。此规则仅适用于 `dev-ai-om`；实现仓库应遵循各自已批准的工作流。直接提交到主线并不意味着可以绕过文档审批、任务激活或负责人授权门禁。

## 变更纪律

1. 在此处更新产品和开发规范，不要在任意实现分支中更新。
2. 在实现仓库中保留实现事实和测试证据，并链接到精确的提交、PR 和 CI 运行记录。
3. 保留标识符和来源信息。不得在未明确说明的情况下改写历史决策或报告。
4. 移动或重命名文档时，修复跨文档链接并更新索引。
5. 正式架构决策、权限或安全边界变更、破坏性或不可逆操作、发布及最终验收，仍必须经过人工批准。


## DEV-TASK-170 — Authentication design handoff (Round 4 V4 design remediation)

- Current candidate: [Authentication & Session Security Design V0.6](result/DEV-TASK-170/REACT-AUTHENTICATION-SESSION-SECURITY-DESIGN-V0.6.md) — frozen **Round 4 V4 candidate** on branch `docs/dev-task-170-auth-session-r4-v4` (parent `fddf2e716a8dea303a78e1332696d46ea1b7b3e1`, the SHA-256 verification record; chain: V3 candidate `d08b4479…` ← V3 attestation `d746925a…` ← V2 chain tip `c447f770…`); the exact candidate commit SHA is recorded post-freeze in the candidate snapshot-verification results (identified in the Issue #60 handoff) and in the post-handoff attestation `result/DEV-TASK-170/POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V4.md`, never inside the frozen snapshot.
- V4 design remediation (findings F-01…F-04): F-01 WP-12/B-07 ordering (Plan WP-12 + Register B-07 + Design §10); F-02 G-01 transaction-scope wording (Design §4.5 + Matrix §8); F-03 logout combined-failure scenario with orphan-credential risk R-36 and WP-06 tests (Design §5.3 + Register + Plan); F-04 Cookie logout four-fact result contract (Design §6.2).
- Candidate evidence: [Round 4 V4 manifest](result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V4.md) (per-file Blob SHA-1 + SHA-256, no pending values) · [Round 4 V4 report](result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V4.md) · [R4-02 terminology matrix](result/DEV-TASK-170/R4-02-TERMINOLOGY-VERIFICATION-MATRIX.md) · [R4-03 version-history + evidence-ordering verification](result/DEV-TASK-170/R4-03-VERSION-HISTORY-VERIFICATION.md) · [link/consistency report](result/DEV-TASK-170/CROSS-DOCUMENT-LINK-AND-CONSISTENCY-REPORT.md).
- Supporting documents: [Security Risks & Decisions Register](result/DEV-TASK-170/SECURITY-RISKS-AND-DECISIONS-REGISTER.md), [Implementation Plan](result/DEV-TASK-170/REACT-AUTHENTICATION-IMPLEMENTATION-PLAN.md), [Remediation Mapping V0.8](result/DEV-TASK-170/REMEDIATION-MAPPING-V0.8.md), [Independent Review Brief V3.3](result/DEV-TASK-170/INDEPENDENT-TARGETED-REVIEW-BRIEF.md), [IAM API Contract Evidence Matrix](result/DEV-TASK-170/IAM-API-CONTRACT-EVIDENCE-MATRIX.md).
- Status: **POST_FREEZE_HANDOFF_VERIFICATION_PENDING** — the Issue #60 handoff comment for this candidate does not exist at freeze time and is not claimed as published or verified anywhere in this snapshot; the final review-readiness declaration (if all checks pass) is recorded only in the post-handoff attestation commit created after the handoff exists and is verified. B-01…B-08 OPEN; OD-AUTH-01…05 PENDING; Connected Authentication BLOCKED. This is a pending-independent-review handoff, not design acceptance.
- Withdrawn Round 4 V1 candidate `a6f63c56648c867dfab0094a0d792157c32f6d9f` is NOT a review target (frozen snapshot contained placeholder snapshot values; READY declaration withdrawn). Its [report](result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4.md) and [manifest](result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4.md) are retained with withdrawn/superseded banners.
- Superseded Round 4 V2 candidate `d8014644c44c4cf2cb947378c5bf987941a426dc` (attestation child `c447f770…`, handoff comment `8109122546`) is NOT a review target: superseded after the evidence-ordering defect (frozen V2 R4-03 report claimed the handoff "PASS (verified after delivery)" although the handoff was published after both the freeze and the attestation). Its [report](result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V2.md), [manifest](result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V2.md) and [attestation](result/DEV-TASK-170/POST-FREEZE-VALIDATION-ATTESTATION-ROUND-4-V2.md) are retained with superseded banners; all V2 commits stay immutable.
- Superseded Round 4 V3 candidate `d08b4479cb9e7ff66afe29e217bf502977ec81fb` (attestation `d746925a…`, handoff comment `8109508581`, independently SHA-256-verified 27/27 at `fddf2e71…`) is NOT a review target: superseded as review target by the V4 design remediation of findings F-01…F-04. Its [report](result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-4-V3.md), [manifest](result/DEV-TASK-170/REMEDIATION-MANIFEST-ROUND-4-V3.md) and [attestation](result/DEV-TASK-170/POST-HANDOFF-VALIDATION-ATTESTATION-ROUND-4-V3.md) are retained with superseded banners; all V3 commits stay immutable.
- R3-03: HTTP 204 confirms only that the Logout handler returned; the refresh-row revocation operation completed, but a concurrent Refresh may create a successor. Global refresh credential state and Access JWT invalidation remain unconfirmed; other devices' Access JWTs may remain valid until natural expiry.
- R4 B-03 boundary: local development/testing, controlled internal evaluation and Production Pilot are distinct. G-04/G-05/G-07 are mandatory Production Pilot prerequisites regardless of tab mode; client coordination does not replace server-side fencing. G-01/G-02/G-03 remain OPEN and block persistent/multi-tab modes.

- Round 3 report (historical): [REMEDIATION-REPORT-ROUND-3.md](result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3.md). Round 3 provenance correction: [report](result/DEV-TASK-170/REMEDIATION-REPORT-ROUND-3-CORRECTION.md). Historical V0.5 content candidate: `387637bd7a3523fc6aabfd1d707fa16d53efc559` (predecessor `45f0ff509c692da945561233a5968e575fc99393` is NOT the V0.5 candidate).


### DEV-TASK-170 B-03 environment boundary

- **Local development/testing:** mocks or isolated non-production IAM; synthetic accounts/data only; client state-machine implementation and testing; no claim of production safety.
- **Controlled internal evaluation:** isolated non-production infrastructure; synthetic/non-sensitive accounts; explicit written risk acceptance; named operators, manual monitoring and a documented stop procedure; no production tenant/data and no external users. This is **NOT a production Pilot**.
- **Production Pilot:** prohibited until G-04 server-side fencing, G-05 refresh-authenticated or equivalent expired-access-safe Logout, and G-07 distinct refresh error codes are implemented and independently verified; B-02 and all other applicable security gates are satisfied; and explicit Owner authorization is recorded.

G-04/G-05/G-07 are mandatory Production Pilot prerequisites regardless of one-tab or multi-tab frontend mode. G-01/G-02/G-03 remain OPEN and block persistent or multi-tab session modes. Client mutexes, request ordering, auth epochs, aborts and BroadcastChannel do not replace server-side fencing.
