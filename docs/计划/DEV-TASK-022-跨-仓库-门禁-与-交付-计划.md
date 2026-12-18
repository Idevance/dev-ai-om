# DEV-TASK-022 — 跨仓库门禁与交付计划

- 计划 ID： `PLAN-DEV-TASK-022-GATES-01`
- 关联任务： [DEV-TASK-022](../dev/tasks/DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md)
- 关联设计： [Runner Evidence → AI-PM Cognition Integration Design V1](RUNNER-EVIDENCE-AI-PM-COGNITION-INTEGRATION-DESIGN-V1.md)
- 状态： **规划基线——仅定义依赖顺序；不构成实施授权**
- 日期： 2026-12-07

## 1. 目的与当前结论

将第二轮独立评审发现转化为可执行、由各仓库负责的门禁序列。本计划明确每个仓库必须先建立哪些契约，后续仓库才能安全依赖。

当前结论仍为：

**仅有条件地接受继续设计；尚未冻结设计，也尚不具备实施条件。**

本计划是依赖关系与验收基线，不是启动源码变更的指令。每个实施批次、Runner 注册、凭据操作、主机执行、PR 创建、合并、部署或发布，都必须另行取得 Owner 的明确授权。

## 2. 依赖关系图

```text
SEM identity lifecycle + Data Channel contract
                |
                v
SEM R3 independent review and protocol 线协议冻结
                |
       +--------+--------+
       |                 |
       v                 v
Linux Runner client   Windows Runner client
       |                 |
       +--------+--------+
                |
                v
Cross-platform SEM ↔ Runner interoperability
                |
                v
AI-PM 真实 Run reconciliation and Delivery loop
                |
        +-------+--------+
        |                |
        v                v
Evidence transport   PC traceability extension
(extension only      (only if existing pins are
if required)          insufficient)
        |                |
        +-------+--------+
                |
                v
ProjC source-intake idempotency and validation
                |
                v
Quarantined/read-only cognition intake pilot
                |
                v
Independent security + end-to-end review
                |
                v
Separate Owner decision for any broader rollout
```

The graph is a logical dependency order. Parallel work is allowed only where the relevant contract is frozen and the work does not assume an unresolved upstream behavior.

## 3. 门禁登记表

| 门禁 | 负责仓库/领域 | 所需工作 | 进入条件 | 退出证据 | 阻塞项 |
|---|---|---|---|---|---|
| G0 — 契约权威 | SEM | Resolve identity lifecycle and Data Channel contract decisions; publish one authoritative protocol version and fixtures | Current SEM PR/review state refreshed; Owner 决策s recorded | Approved protocol specification, versioned schemas, canonicalization/signature rules, error/retry semantics, compatibility policy and test vectors | All Runner clients |
| G1 — SEM R3 | SEM | 完成 Data Channel 加固 PR #28 的独立 R3 评审并关闭所有阻塞发现 | PR #28 exact head and CI captured; R2 findings enumerated | R3 disposition accepted; required changes merged under SEM owner authority; 精确 HEAD 的 CI green | Wire freeze and clients |
| G2-L — Linux client | smark-linux-runner | 基于已冻结契约实现 SEM 注册、会话和 Data Channel 客户端；保留 Linux 特有的监督行为 | G0/G1 已完成; Linux platform requirements and identity lifecycle approved | Exact-head CI; protocol fixture tests; enrollment/revocation tests; heartbeat, dispatch, receipt, process started/exited/uncertain tests; real Linux host evidence | Interop and AI-PM 真实 Run |
| G2-W — Windows client | smark-window-runner | 基于已冻结契约实现 SEM 注册、会话和 Data Channel 客户端；按获批传输方式修正文档中陈旧的 WSS 描述；保留 Windows Job Object 与服务/会话差异 | G0/G1 已完成; Windows transport and identity decisions approved | Exact-head CI; protocol fixture tests; enrollment/revocation tests; heartbeat, dispatch, receipt, process started/exited/uncertain tests; real Windows host evidence; docs match contract | Interop and AI-PM 真实 Run |
| G3 — Cross-platform interop | SEM + both Runner owners | 证明两个平台可基于同一冻结契约和测试夹具互操作 | G2-L and G2-W accepted at exact commits | Cross-platform matrix, replay/sequence/fencing tests, reconnect/offline recovery, duplicate receipt behavior, platform-specific qualification | AI-PM 真实 Run |
| G4 — AI-PM 真实 Run | ai-pm | 将经过认证的 SEM/Runner 事件与服务端持有的 Run/Task/revision 绑定进行对账；验证真实进程生命周期和故障恢复 | G3 已完成; AI-PM adapter contract and test environment authorized | Real-host E2E (not 模拟执行器); start/exit/uncertain; retries, late/duplicate events, fencing, cancellation/termination, reconciliation and audit evidence | Delivery/Acceptance validation |
| G5 — Delivery/Review/Acceptance | ai-pm | 证明执行完成、交付提交、评审和人工验收保持独立且关联正确 | G4 accepted | E2E records and tests showing separate state transitions, evidence links, human-only acceptance, no process-exit auto-acceptance | Cognition ingestion |
| G6-A — Evidence transport extension | SEM + Runner + ai-pm | 仅当产品确实需要传输当前进程观测/回执之外的 Runner 产出内容时，才增加受限的测试/制品证据传输 | G0 线协议冻结; explicit evidence classes, size limits, storage/fetch ownership and threat model approved | Versioned envelope, integrity/authenticity claims, digest verification, fetch/retention policy, cross-platform fixtures and adversarial tests | Test/artifact evidence intake only |
| G6-B — PC traceability | ai-pm PC | 若验证声明确有需要，则为现有 `test_result` 关联增加不可变的 Run/Delivery/attempt/verifier-definition/environment 引用 | G4/G5 evidence model stable; exact current PC schema/API re-audited | Migration/API contract, revision pin semantics, verifier identity/version, environment snapshot identity, negative tests and compatibility policy | PC validation association |
| G7 — ProjC intake safety | ai-pm ProjC | 为来源注册增加事务性自然键幂等机制，并明确设计 Runner 来源的 source/proposal 契约 | Runner source identity and evidence envelope frozen; G4 accepted; current ProjC schema re-audited | Unique/transactional source-intake identity; retry/concurrency tests; separate source_kind/origin_kind allowlist changes; audit/provenance; no direct publication | ProjC pilot |
| G8 — Quarantined pilot | ai-pm + SEM | 将符合条件的证据以受限、只读/隔离的流方式接入 ProjC 候选记录；不得自动发布或修改 PC 正式事实 | G4/G5/G7 已完成; G6 gates 已完成 when applicable; security review passed | End-to-end evidence lineage, deduplication, stale/revoked identity rejection, project-scope isolation, redaction, conflict handling, operator rollback/disable procedure | Broader rollout |
| G9 — Independent closure | Independent reviewers + Owner | 审查确切部署/发布版本、源码、CI、安全证据和运维控制 | G8 evidence package 已完成 | Findings resolved; explicit Owner decision on scope and rollout | Any broader rollout |

## 4. 当前已知阻塞项

以下阻塞项来自 2026-12-07 第二轮独立评审记录。任何工作批次启动前，都必须依据仓库实时 HEAD 重新核验。

1. **SEM PR #28 is still Draft and requires R3 independent review before merge.** SEM PR #24 Data Channel V1 is also Draft; R1 PR #25 and cross-repository G1 PR #26 remain review-gated.
2. **SEM identity lifecycle is not closed.** PR #33 (revoke/re-enrollment design) remains Draft and has a separate fresh-review/Owner-decision dependency.
3. **The Data Channel contract is not frozen.** Current V1 covers identity-bound sessions, heartbeat/resource reports, pull/long-poll dispatch, receipts, process observations and release instructions. It does not define arbitrary test/artifact transfer or a Runner-signed evidence envelope.
4. **Transport security must not be overstated.** SEM internal-http is plaintext and is not transport security. A signed SEM receipt is not proof that a host observation is true.
5. **Neither Runner mainline contains a SEM Data Channel client** at the audited snapshot.
6. **Windows transport documentation is inconsistent.** Its README describes WSS while the newer SEM V1 direction is HTTP/transport-replaceable. Do not choose or implement transport from stale documentation; reconcile against the frozen SEM contract.
7. **AI-PM 真实 Run loop is not proven.** The audited S05 E2E uses a 模拟执行器. Real process lifecycle, retries, late events and Delivery/Review/Acceptance still require real integration evidence.
8. **ProjC source intake is not retry-idempotent at the database boundary.** `projc.register_source` lacks a natural-key uniqueness constraint/transactional intake ledger; evidence identity uniqueness does not repair source-registration duplication.
9. **PC traceability is in已完成 for the intended claim.** `test_result` can attach to a PC object revision, but the audited model has no dedicated Run/Delivery/attempt/verifier/environment pins.
10. **ProjC and PC must remain separate.** Repository/module facts are ProjC candidates; product Feature/Scenario validation is a PC concern. A ProjC `implements` relationship is not test validation.

## 5. 实施前必须完成的契约决策

以下事项必须由负责仓库/Owner 决定，并在有版本管理的规范中明确，之后才能开展依赖它们的实施工作：

- Runner identity lifecycle: enrollment authority, key custody, key epoch, rotation, revocation, re-enrollment and stale-session invalidation.
- Protocol: canonical payload representation, schema/version negotiation, sequence and replay behavior, generation/fencing semantics, acknowledgement/receipt semantics, retry windows and compatibility guarantees.
- Trust claims: distinguish channel authentication, Runner-origin integrity/attestation (if added), and SEM receipt signing. State exactly what each proves and does not prove.
- Evidence payloads: define whether test/artifact content travels in the Data Channel or via a separate bounded artifact service; define digest, size, content-type, storage and retention controls.
- Scope authorization: server-owned mapping of Runner identity to project/repository/Run grants; no client-supplied IDs accepted without server-side binding.
- Shared-host privacy: project-authorized allowlists only; no broad process lists, environment dumps, home-directory scans or cross-project metadata.
- Cross-platform semantics: common wire contract and fixtures, platform-specific supervisor/process containment details.
- AI-PM Run binding: immutable Run/attempt/task/revision identity and late/duplicate event reconciliation.
- PC validation claim: exact Feature/Scenario and object revision plus Run/Delivery/attempt/verifier/environment references where needed.
- ProjC intake: distinct source_kind and proposal.origin_kind semantics, transactional source idempotency, provenance and human-only publication.

## 6. 跨平台验收矩阵

| Concern | Linux acceptance | Windows acceptance | Shared contract assertion |
|---|---|---|---|
| Identity | Enrollment, key rotation/revoke, stale key rejection | Same lifecycle, with Windows service identity/secret storage constraints documented | Same identity/key-epoch semantics |
| Session | Connect, reconnect, expiry and recovery | Same, including service restart/session boundary behavior | Same state machine and error taxonomy |
| Dispatch | Pull/long-poll, bounded grant, cancellation | Same, with Job Object lifecycle mapping | Same dispatch IDs, fencing and authorization |
| Process lifecycle | Started, exited, uncertain; cgroup/systemd-specific evidence | Started, exited, uncertain; Job Object-specific evidence | Same normalized event meaning, preserve native detail |
| Resource telemetry | SEM operational report | SEM operational report | Never promoted to ProjC merely because it is available |
| Evidence integrity | Digest and signature/attestation behavior per approved contract | Same contract and fixtures | Identical verification outcomes for identical canonical payloads |
| Retry/replay | Duplicate, out-of-order, replay, stale generation | Same | Deterministic idempotent/rejection semantics |
| Failure recovery | Runner restart/offline buffer/partial upload | Service restart/offline buffer/partial upload | No silent loss or cross-run reassignment |
| Privacy | Scoped repository roots and redaction | Scoped roots and redaction, Windows path/ACL handling | Deny-by-default; no shared-host cross-project leakage |

## 7. 明确的执行顺序规则

- Do not start either Runner's protocol client against an unfrozen SEM draft. Local scaffolding may only be separately authorized and must not be represented as interoperable.
- Linux and Windows may implement in parallel after G0/G1, but both must consume the same published schema and fixture version.
- Do not begin AI-PM cognition ingestion as a shortcut around the 真实 Run and Delivery loop.
- Do not use SEM receipts as Runner truth attestation.
- Do not treat host capacity/resource reports as ProjC facts or PC validation evidence.
- Do not enable retrying source intake before transactional idempotency exists.
- Do not create a PC validation relation by overloading ProjC relationships.
- Do not enable a cognition pilot until cross-project isolation, revocation, replay, digest substitution and redaction tests pass.
- A passed gate is recorded against exact repository commit(s), CI run(s), environment and evidence artifact references. A later HEAD does not inherit a prior gate automatically.

## 8. 仓库职责与变更清单

| Repository | Likely change area (proposal only) | Owner's proof obligation |
|---|---|---|
| `smark-sem` | Identity lifecycle, Data Channel schema/state machine, fixtures, security claims, optional evidence transport | Protocol authority, R3 closure, versioning and server-side verification |
| `smark-linux-runner` | Enrollment/session client, event mapping, local buffering/retry, Linux-specific supervisor integration | Real Linux-host evidence and fixture conformance |
| `smark-window-runner` | Enrollment/session client, transport-doc reconciliation, event mapping, local buffering/retry, Job Object integration | Real Windows-host evidence and fixture conformance |
| `ai-pm` | Run reconciliation, Delivery evidence, optional PC traceability, ProjC intake/idempotency | Project-scope enforcement, transactional correctness, governance and audit |
| `dev-ai-om` | Cognition contract, gate plan, task tracking, review records and product decisions | Accurate authority map; never substitute docs for source proof |

## 9. 门禁证据记录模板

每个门禁关闭时都必须记录：

- 门禁 ID and disposition.
- Repository and exact commit SHA(s).
- Protocol/schema/fixture version.
- CI workflow run IDs and conclusion at those exact heads.
- Test environment and whether it was real-host, simulated or mocked.
- Test cases, results and evidence artifact digests/locations.
- Independent reviewer and review date.
- Open findings, accepted limitations and expiry/revalidation triggers.
- Explicit Owner authorization reference for implementation/runtime operations where applicable.

## 10. 状态与下一步行动

- DEV-TASK-022 remains **In progress**.
- Design remains conditional for continued design only.
- This plan does not close any upstream gate and does not claim current implementation progress.
- Next valid work item is an explicitly scoped, read-only refresh of live SEM/Runner/AI-PM PRs, default-branch heads and CI evidence, followed by a gate-by-gate evidence ledger. Any source implementation must wait for separate authorization.



## 实时证据快照 — 2026-12-07

The live refresh is recorded in [DEV-TASK-022 Live Cross-Repository 门禁 Evidence Ledger](DEV-TASK-022-LIVE-CROSS-REPOSITORY-GATE-EVIDENCE-LEDGER-2026-12-07.md).

与历史审计相比的重要变化：
- Linux `feat/linux-sem-identity-v1` and Windows `feat/windows-sem-identity-v1` now contain SEM Runner Identity clients with successful 精确 HEAD 的 CI. These are identity-only feature branches, not Data Channel clients, and neither is merged or has an open PR at snapshot time.
- Windows feature-branch SEM integration documentation now explicitly supersedes WSS with the HTTP Data Channel direction. This does not resolve the default-branch documentation until that branch is integrated.
- SEM PR #28 R2 has successful 精确 HEAD 的 CI but remains Draft pending R3 independent review.
- SEM PR #33 R6 has successful exact-head contract validation but remains Draft pending 新一轮独立评审 and IDL-OD-08.
- All four relevant default-branch heads remain unchanged from the prior audit anchors.
- AI-PM current master has no exact-head green CI evidence in this snapshot; PR #48 has a failing PA-08 run on its own head and is unrelated to the Runner integration gate.

此快照未将任何实施门禁标记为通过。


## SEM Data Channel R3 评审快照 — 2026-12-07

The exact-head read-only review is recorded in [SEM Data Channel V1 R3 Independent Source Review](../reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md).

- Target: SEM PR #28, head `a62e728b2a810165597a652b5e84898d04159b14`, base PR #24 head `22a363a923d971adcde70854ae37a0d2041ed050`.
- Exact-head CI: `47538727335` and contract validation `47538727340` both 成功.
- R3 disposition: **CHANGES_REQUIRED**. R3-01 identifies a claim/release execution↔delivery row-lock order inversion that can deadlock. R3-02 identifies a concurrent resource-report insert/prune race that can exceed keep-last-N.
- PR #28 remains 开放/草稿/unmerged. This review is 不构成 GitHub Review 事件或批准.
- §14.2/§14.3 Owner decisions and §14.5 validator extension remain open; Data Channel V1 remains DRAFT / NOT 冻结为线协议.

G0/G1 remain blocked. Do not begin Runner Data Channel implementation, mark protocol frozen, or treat CI success as acceptance until both findings are fixed, exact-head regression tests and CI pass, a fresh review accepts the new head, and the outstanding Owner/contract gates are resolved.


## SEM R3 整改任务登记 — 2026-12-07

Registered [DEV-TASK-023 — SEM Data Channel R3 Concurrency Remediation](../dev/tasks/DEV-TASK-023-sem-data-channel-r3-concurrency-remediation.md) from the two findings in the exact-head R3 review.

- R3-01: align claim/release execution↔delivery row lock ordering and add a deterministic real-PostgreSQL concurrency regression test.
- R3-02: serialize per-Runner resource report insert/prune and add a concurrent keep-last-N PostgreSQL regression test.
- Required proof: exact new PR head, targeted PostgreSQL tests, full CI and contract validation, followed by a 新一轮独立评审.

DEV-TASK-023 is 已提议 and awaits explicit SEM Owner authorization/implementation assignment. G0/G1 remain blocked; this task registration does not change SEM source or authorize Runner Data Channel integration, protocol freeze, PR merge or deployment.


## SEM R3 新一轮独立评审结果 — 2026-12-08

The prior R3 review snapshot above is historical and is superseded for the R3 concurrency findings by the fresh exact-head review addendum in [SEM Data Channel V1 R3 Independent Source Review](../reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md).

- SEM PR #28 exact head: `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`; PR remains 开放 / 草稿 / 未合并.
- Exact-head CI run `47859635196`: 成功.
- Exact-head SEM Protocol Contract Validation run `47859635294`: 成功.
- R3-01 claim/release lock-order finding: **独立评审通过**.
- R3-02 per-Runner resource retention finding: **独立评审通过**.
- DEV-TASK-023 R3 remediation and independent-review work: **已完成**.

### 门禁 interpretation

- The **R3 technical-review sub-gate is satisfied** at the exact SEM PR #28 head above.
- **G1 is not declared fully passed**: PR #28 remains unmerged, and the gate's owner-controlled integration/merge and 已完成 exact-gate evidence criteria remain outstanding.
- **G0 remains blocked**: Data Channel V1 is still not 冻结为线协议. The separate §14.2 freshness/admission policy, §14.3 session-revocation CLI decision and §14.5 contract-validator coverage remain open; §14.4 uncertain/unreachable reconciliation remains outside V1 as specified.
- G2-L/G2-W Data Channel client implementation must remain gated on G0/G1 closure. Identity-only Runner feature branches are not Data Channel clients.
- This refresh did not re-audit current Linux Runner, Windows Runner or AI-PM heads/PRs. The 2026-12-07 ledger entries for those repositories remain historical snapshots and must be refreshed before their gates are reconsidered.

No PR merge, protocol freeze, Runner/AI-PM source change, enrollment, host operation, deployment or release was performed or authorized by this documentation update.


## 跨仓库前置条件刷新 — 2026-12-08

This is a live GitHub metadata/check-run refresh, not a source audit or runtime test. It updates the 2026-12-07 ledger only for the explicitly listed refs.

| Repository | Default branch head | Current relevant branch/PR evidence | 门禁 consequence |
|---|---|---|---|
| `smark-sem` | `main` `4c4bce7038d1d67b49fdea13e74bf94ce85810a9` | PR #28 head `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`, 开放/草稿; R3 review PASS and 精确 HEAD 的 CI/contract validation success. PRs #23/#24/#25/#26 remain 开放/草稿. PR #33 R6 head `2bb425f42b3666a771bcd865e03bed9a40f77854`, 开放/草稿; exact-head `validate-contracts` check success, but 新一轮独立评审 and IDL-OD-08 Owner 决策 remain open. |
| `smark-linux-runner` | `main` `0e135683adf4744a845b8d80a33857c07287e264` | No open PR. Identity feature branch `feat/linux-sem-identity-v1` at `f78dca33853ce7876f62606735aacaf55ad51083`; exact-head Linux check success. |
| `smark-window-runner` | `main` `1203a07472177485f56e3d086225e2fc8f06b460` | No open PR. Identity feature branch `feat/windows-sem-identity-v1` at `c287991336beafe836723aff20bd82463b844080`; exact-head Windows build/test check success. |
| `ai-pm` | `master` `c966f7ca421691e0676ccd965f38b81b46a35fa5` | PR #26 runner-retirement remains 开放/草稿 at `86c0d3b7e70eced314ebe71afd84711f5b5badcb`; PR #48 is also 开放/草稿 but is unrelated MCP permission work. Current master has no check runs on this exact SHA in the queried Checks API. |

### 更新后的门禁评估

- **G0 — 受阻.** R3 is no longer the blocker, but the SEM Data Channel contract stack remains Draft. SEM identity lifecycle PR #33 R6 still needs 新一轮独立评审; IDL-OD-08 is unresolved; the PR #33 exact-head contract check does not replace source/security review or Owner 决策.
- **G1 — R3 review sub-gate passed; full gate remains blocked.** PR #28 is still Draft/unmerged, and the upstream protocol/implementation review stack (#23/#24/#25/#26) remains Draft.
- **G2-L/G2-W — 受阻.** Identity-only feature branches have 精确 HEAD 的 CI success but are not Data Channel clients, are not merged and have no open PRs. Do not begin Data Channel client implementation until G0/G1 closure.
- **G3+ — 受阻/尚未证实.** No new cross-platform Data Channel interop, real AI-PM Run reconciliation, Delivery/Review/Human Acceptance or cognition-ingestion evidence was found in this metadata refresh.

The default-branch heads above are unchanged from the prior audit anchors. This refresh does not claim that the source trees or runtime environments were re-tested. The next upstream review item is SEM PR #33 R6 identity-lifecycle design review plus resolution of IDL-OD-08; afterward, refresh the SEM protocol stack before considering Runner Data Channel implementation.


## 实时刷新 — 2026-12-09

2026-12-09 的完整刷新记录见 [Ledger §12](DEV-TASK-022-LIVE-CROSS-REPOSITORY-GATE-EVIDENCE-LEDGER-2026-12-07.md) and reconciled per finding in [DEV-TASK-022 Review Reconciliation and Owner Decisions](DEV-TASK-022-REVIEW-RECONCILIATION-AND-OWNER-DECISIONS-2026-12-09.md). 门禁-level deltas:

- All four default branches refreshed (ai-pm `1e85c77d`, sem `73e64369`, linux-runner `59380b34`, window-runner unchanged); repositories renamed under the Idevance org.
- **G0** — still 受阻. Identity sub-area progressed (IDL-OD-08 decided; PR #34 mutual key rotation merged; revoke design PR #33 R6 and implementation PR #35 Draft with verified green CI), but the R6 review is owner-directed same-executor and explicitly not independent; R3-X-01 and the revoke-path quiescence downgrade remain open. The §18.6/§20.2 gate-1 requirement now explicitly demands independent identity-lifecycle security review.
- **G1** — unchanged: R3 review sub-gate passed at PR #28 `1e29520`; full gate blocked (unmerged).
- **G2-L** — still 受阻 as a Data-Channel gate; non-gate progress: LNX-07 real cgroup acceptance merged to main (PR #19), issue #18 open.
- **G2-W** — unchanged 受阻 (main and identity branch untouched).
- **G3–G9** — unchanged 受阻/尚未证实; ai-pm 真实 Run still unproven (mock executor on master `1e85c77d`; DEV-TASK-021 已提议).
- New logistics item (not a gate): `idevance-sem-protocol 0.1.0` publish wrapper merged but unpublished; publish attempt failed; fix branch `fix/sem-contract-publish-api-guard` @ `e9b3fc68` CI failing, no PR.

本次计划更新不代表任何门禁已通过。 Owner decisions are registered as ODR-01…ODR-07 in the reconciliation document.
