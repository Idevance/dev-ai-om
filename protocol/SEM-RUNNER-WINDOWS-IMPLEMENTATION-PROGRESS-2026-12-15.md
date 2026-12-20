# SEM ↔ Windows Runner HTTP V1 Implementation Progress — 2026-12-15

- Task ID: `SEM-RUNNER-WINDOWS-IMPLEMENT-001`
- Status: **In Progress — bounded non-production implementation authorized by owner on 2026-12-15**
- Consumer repository: [Idevance/window-runner](https://github.com/Idevance/window-runner)
- Feature branch: `feat/sem-http-v1-client`
- Draft PR: [#13](https://github.com/Idevance/window-runner/pull/13)
- Current recorded branch head: `29dab53108738e00a91628d1bfff7771d3cd046a` (latest commit updates root `AGENTS.md` with the owner-confirmed taskId-only Harness boundary; underlying implementation code head remains `83f3ce729fafe4f7549f12076d9cccf8fa8a79b6`).
- Complete Windows .NET 10 workflow [49538328129](https://github.com/Idevance/window-runner/actions/runs/49538328129) passed Release x64 and default-platform tests for the earlier implementation code head. The later implementation code head `83f3ce729fafe4f7549f12076d9cccf8fa8a79b6` had workflow [49539126588](https://github.com/Idevance/window-runner/actions/runs/49539126588) reported running in the prior snapshot; its final result has not been reverified in this update. Latest PR head `29dab53108738e00a91628d1bfff7771d3cd046a` adds documentation-only AGENTS.md changes after that code head; CI for the latest head must be checked before merge.
- Governing contracts: [Identity](IVP-SEM-RUNNER-IDENTITY-001.md), [Data](IVP-SEM-RUNNER-DATA-001.md), [Windows task charter](SEM-RUNNER-WINDOWS-IMPLEMENTATION-TASK-001.md).

## 1. Work package progress

| Package | Current state | Evidence |
|---|---|---|
| W0 — documentation/transport correction | Implemented on feature branch | README, implementation plan and SEM integration mapping state HTTP POST + JSON / SEM-held long-poll; WSS is superseded for V1. |
| W1 — identity client | Implemented foundation; protocol conformance remains open | Ed25519 + restricted JCS; DPAPI CurrentUser identity store; persisted SEM authority, key-id and service-key pin; enrollment with persisted request anchor; challenge/identity assertion verification; idempotent crash-safe key rotation; signed data-session issuance with persisted request anchor and authority binding. |
| W2 — data-channel client | Implemented foundation; protocol conformance remains open | Session-header heartbeat, resource report, poll, receipt and observation methods; strict DTOs; metric Field validation; 30-second poll bound; C3 single-delivery guard; bounded payload handling; idempotent receipt/observation retries. |
| W3 — Supervisor/process integration | Partial; explicit bridge implemented | DPAPI per-delivery inbox stores the complete opaque offer before receipt; delivery ID dedup/conflict protection; receipt replay; `SemRunnerAgentLaunchCoordinator` requires committed receipt and passes only the protected inbox path plus non-secret metadata into `AgentLaunchService`/Supervisor. Core launch plans require profile opt-in via `{SemDeliveryEnvelopePath}` and reserve `WR_SEM_*` metadata keys. Real Windows process test verifies protected-path propagation; reusable `DpapiDeliveryInboxStore.ReadProtectedRecordFile` decrypt/validation API is implemented and tested; interrupted-write preservation during receipt commit is covered by a regression test. Profile-specific adapter that consumes the decrypted prompt and passes it to the selected CLI remains open, as do automatic poll-to-launch, exact process identity mapping, observation journal/replay and release stop. |
| W4 — diagnostics/operator behavior | Partial | Secret-safe diagnostics; WPF manual operator controls; explicit out-of-band service-key fingerprint confirmation; non-production runbook. Production monitoring and full recovery operations remain open. |
| W5 — conformance/integration | Partial | Imported SEM identity and data-session crypto fixtures; tests cover provider identity/challenge/assertion/rotation vectors, data-session vector, key-rotation flow, DPAPI state, data client wire behavior and durable-receipt ordering. Full shared 32-scenario suite and real SEM D-1 disposable integration remain open. |

## 2. Safety boundaries

- Central protocol records remain Draft. This progress report does not promote either protocol to Approved/Active.
- HTTP client is restricted to controlled internal HTTP. The supplied handler disables redirects, cookies and proxy forwarding. No TLS/HTTPS implementation or production trust ingress is claimed.
- The SEM service public key is entered out-of-band, fingerprinted and explicitly confirmed by the operator; identity and data session are bound to the persisted authority pin.
- Existing DPAPI PromptBody inbox material is historical implementation state only; it is not authorized as the business Task execution input and must not be extended as a Prompt relay.
- Runner's future launch handoff is limited to taskId plus approved minimum non-secret bootstrap metadata. Harness must fetch Task/context through MCP.
- Poll/receipt UI still does not automatically launch a Harness; automatic launch must be designed against the revised taskId bootstrap contract.
- No SEM, AI-PM or Linux Runner source was changed; no production migration, channel enablement, enrollment or deployment was performed.

## 3. Blocking decisions/evidence before full W3/W5 completion

1. V1 does not define an Unattended/User-supervised or per-delivery supervision requirement mapping. Do not invent one or auto-admit work.
2. SEM delivery currently carries `prompt.content_type/body`; no approved mapping to taskId exists. Do not reinterpret the body or pass it to a Harness as the business Task. A coordinated protocol amendment must define the Task reference and minimum bootstrap metadata.
3. Exact Windows `process_identity` JSON field names and release_id/epoch to Supervisor stop-path mapping must be agreed before process observations/releases are connected.
4. Full identity/data conformance must pass against SEM-owned schemas and all shared scenarios; local fake-handler tests do not substitute for provider integration.
5. Disposable SEM integration must exercise D-1 allocator-created delivery through poll/claim/receipt/observation and restart/failure cases.
6. TLS ingress, trust provisioning, production channel configuration, migration and rollout require separate authorization.

## 4. Next implementation sequence

1. Audit the standalone Idevance/mcp gateway and the existing AI-PM legacy /mcp provider; establish actual Task lookup, execution lifecycle, identity and authorization capabilities.
2. Use the standalone Idevance/mcp gateway as the selected Harness provider path, consistent with the owner's explicit requirement. Do not substitute legacy AI-PM /mcp as the OpenCode endpoint; use it only as an upstream behavior/reference source while the gateway is implemented.
3. Keep Runner bootstrap taskId-only. Revise the standalone gateway T3 design to accept task_id only and call AI-PM GET /v1/pm/tasks/{task_id}; separately define Harness credential acquisition/authorization without routing credentials through Runner.
4. Define and review the SEM-to-Runner Task reference and Runner-to-Harness bootstrap contracts.
5. Design OpenCode CLI and desktop launch adapters only after the provider and auth path are approved.
6. Implement and test the approved integration; retain full conformance and disposable SEM D-1 integration as separate gates. Production rollout remains separately authorized.

The implementation task is **in progress**, not completed. All W3/W5 acceptance criteria and all production activation gates remain unchecked.

## 5. Owner architecture correction — TaskId-only Harness bootstrap (2026-12-15)

**This correction supersedes the previous plan to complete W3 by decrypting and injecting the SEM PromptBody into a selected CLI. That is not the target architecture.**

Confirmed execution flow:

1. SEM dispatches infrastructure work to Runner.
2. Runner performs local admission checks and starts the selected Harness. Its bootstrap is limited to `taskId` and minimum approved non-secret launch metadata.
3. The first Harness target is OpenCode, with both CLI and desktop forms in scope.
4. OpenCode itself connects to `idevance-mcp`, calls the Task retrieval capability using `taskId`, and obtains the Task plus authorized context.
5. OpenCode performs the work and uses MCP for relevant tools, progress and result submission. Runner does not participate in the business workflow after launch; it only supervises the process and reports infrastructure/process facts.

### Explicit consequences for current PR #13 implementation

- The DPAPI opaque PromptBody inbox and protected-envelope-to-Supervisor bridge are historical implementation work, not the target Task execution handoff. Do not extend them into a profile-specific PromptBody consumer.
- Do not pass Task/Prompt content through Runner argv, stdin, environment variables, temp files, DPAPI inboxes, local journals or logs.
- Do not silently reinterpret SEM `prompt.content_type/body` as a taskId. The current SEM delivery wire contract does not yet define the required Task reference/bootstrap mapping. A coordinated protocol amendment must define this before implementation depends on it.
- No code or protocol wire change is authorized by this architecture clarification alone. First produce the bounded protocol design and reconcile SEM provider ownership, MCP task lookup/authentication, and Runner bootstrap semantics.

### Revised next sequence

1. Pause the profile-specific PromptBody consumer work; preserve the current PR as Draft while reconciling its W3 scope.
2. Design the SEM-to-Runner task reference and Runner-to-Harness taskId bootstrap contracts; explicitly define authorization binding, replay/idempotency, compatibility and failure behavior.
3. Confirm the actual `idevance-mcp` Task retrieval capability and caller identity/authorization requirements against its provider contract and implementation.
4. Design the OpenCode CLI and desktop launch adapter without making Runner a Task proxy.
5. Only after the protocol design is reviewed and separately authorized, implement the adapter and update conformance tests.

Status remains **In Progress**. W3 must be re-baselined against this owner clarification; existing DPAPI handoff tests prove protected-path mechanics only and do not count as proof of the desired taskId-to-MCP execution flow.

## 6. MCP capability and authorization audit — 2026-12-15

Read-only audit report: [SEM ↔ Runner ↔ Harness ↔ MCP Capability and Authorization Audit](SEM-RUNNER-HARNESS-MCP-CAPABILITY-AUDIT-2026-12-15.md). The report was corrected on 2026-12-15 to include the separate `feat/phase-2-gateway-shell` implementation branch and its owner pause state.

Key findings:
- Idevance/mcp `main` is documentation-only, but `feat/phase-2-gateway-shell` contains a real Rust bootstrap implementation (protocol/contracts/app/server crates, rmcp 3.8.0 dependency, Axum health/readiness shell, bounded error envelope and CI). It is not a complete MCP service: Streamable HTTP initialize/tools/list, auth edge, Host validation, request/body gates, capability registry, AI-PM adapters and real-client acceptance remain incomplete. The branch is explicitly paused by the owner at Gateway Bootstrap; PR #10 remains open/Draft. Do not state that the repository has no implementation.
- Existing AI-PM legacy /mcp helper pm_get_task_context requires project_id + task_ref and returns a limited summary. Separately, AI-PM REST GET /v1/pm/tasks/{task_id} already supports taskId-only retrieval with server-side tenant/project visibility enforcement and a richer TaskDetail read model. The standalone gateway catalog's T3 project_id + task_ref shape should be revised to task_id-only against this REST face.
- Existing AI-PM legacy /mcp also has pm_claim_task, pm_get_run_context, pm_report_progress and pm_submit_result. These use project membership, a project dev_agent executor and Run lease semantics.
- The standalone gateway's G-1 (Run execution REST APIs), G-2 (identity participation), G-3 (assembled context) and G-6 (per-agent credentials) remain open in its upstream design.
- taskId is a selector, not authorization. TaskId-only read is supported by AI-PM REST via require_task_project + require_project_visible; claim and result submission still require separate dev_agent executor and Run lease gates.
- The standalone gateway's proposed credential pass-through does not yet define how a Runner-launched OpenCode process obtains and refreshes a user-authorized credential without Runner becoming a credential relay.
- The gateway T3 design was corrected in its capability catalog and central IVP-MCP-AGENT-001 proposal: accept task_id only and call AI-PM GET /v1/pm/tasks/{task_id}, which resolves project scope and checks visibility server-side. This remains Proposed, not implemented.

No source code, credentials, runtime endpoint or protocol wire fields were changed. No Task was claimed. Next work is a provider-path decision, taskId/project scope contract, Harness identity design, and only then OpenCode adapter design. W3 remains re-baselined and implementation in progress.


### Follow-up: independent review of the actual MCP implementation branch

Reviewed `Idevance/mcp/feat/phase-2-gateway-shell` directly. The branch contains the initial Rust workspace and health/readiness shell, but rmcp is only a dependency and no MCP endpoint, authentication, Host validation, body limits, capability registry, or AI-PM adapter is implemented. Current branch comparison is diverged (19 ahead / 5 behind); PR #10 remains open/Draft and the explicit owner pause is still binding. See [independent review](SMARK-MCP-PHASE-2-GATEWAY-SHELL-INDEPENDENT-REVIEW-2026-12-15.md). This does not authorize resuming Phase 2.

## 7. Owner decision affecting this record (2026-12-19)

Sections 4 (item 2) and 6 above treat the standalone Idevance/mcp gateway as the Harness provider path and state that the ai-pm embedded `/mcp` must not be substituted. On 2026-12-19 the Owner decided that 1.0 alpha uses the ai-pm embedded `/mcp` and does not implement the standalone gateway; the gateway stays paused. Those statements are no longer in force from that date. The original text is retained as a historical record. See the [Execution Boundary addendum of 2026-12-19](../docs/认知/执行-边界-SEM-运行器-执行框架-MCP.md) and [DEV-PLAN-011](../docs/开发/计划/DEV-计划-011-Idevance-1.0-alpha-发布目标与路线图.md) §6 (D2, D6).

## 8. 部署附录（2026-12-20，Owner 指示「sem runner 一起部署到 10.1.1.20」）

- **SEM 服务端已部署**：10.1.1.20 容器 `sem-server`（镜像 `idevance/sem-server:git-8fd62dc`，自 sem main `8fd62dc` 构建；`docker/sem-server.Dockerfile` + 干净 git archive），通道模式 `internal-http`，端口 18080，专用网络 `sem`（与 1.0 alpha 栈隔离）；`sem-pg`（postgres:16，卷 sem_pg_data，库 sem_app）迁移 0001–0010 全应用。信任锚 `key_id=sem-identity-31480c9c`（public key/指纹按 Runbook A3 独立复算核对）。服务密钥/平台通道密钥仅存主机 root-only 路径。
- **Linux Runner 已注册并认证通过**：`smark-identity-ctl` + `smark-exec-gate`（@`ae3d478`）安装于 `/opt/idevance-alpha/runner/`（身份库 root 0700/0600，符合协议 §6）；流程 unregistered → enroll（runner_id `d7ae56a8-…`, key_version 1）→ authenticate 断言验证通过，两次完整 auth，`last_authenticated_at` 更新；admin computer list 显示 active。审计事件链完整（computer.created / runner.enrolled / enrollment.redeemed(transport=internal-http) / runner.authenticated）。
- **Windows Runner 已重建重部署**：`C:\idevance\window-runner\smark-window-runner.exe` 覆盖为 main `0edb7bb`（rustc 1.100.0 release；冒烟 foundation initialized OK）。UI 注册（操作员面板 redeem + 带外 pin 确认）留给 Owner：注册码经 `docker exec sem-server sem-server admin computer create-enrollment` 现场签发（TTL 10 分钟，首码已过期弃用）。
- **通道连通性**：开发机 → `10.1.1.20:18080/internal/runner/v1/auth/challenges` 实测 200 签名 challenge（authority 校验通过）。
- 合并记录：sem main `8fd62dc`（PR #35/#40）、linux-runner main `ae3d478`（r2 客户端，172 测试全绿）、window-runner main `0edb7bb`（PR #13 MERGED，C# 255/255）。执行偏差：Windows 注册码 TTL 过期一次（异步操作 vs 10 分钟窗口）；internal-http 为声明式受控明文，传输安全延期至 SEM 2.0（仓库 AGENTS 规则）。
