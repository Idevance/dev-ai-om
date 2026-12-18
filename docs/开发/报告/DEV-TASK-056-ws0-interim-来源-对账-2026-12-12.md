# DEV-TASK-056 — WS-0 Interim Source Reconciliation

- Date: 2026-12-12
- Status: **Interim evidence refresh · Ratification blocked**
- Authorization: Owner authorized DEV-TASK-056 read-only analysis/documentation by replying `ok` to the recommendation to start WS-0. No external contact, assignment, implementation, API/DB changes, tests, host operations, filesystem mutation, protocol freeze or physical cleanup.
- Design baseline: DEV-TASK-014 V1.3; DEV-DECISION-PACKAGE-006; DEV-DECISION-PACKAGE-007 (OR-01…OR-09).
- Prior evidence report: [WS-0 contract-owner ratification evidence](DEV-PLAN-007-WS0-contract-owner-ratification-evidence-2026-12-12.md)
- Response pack: [WS-0 contract-owner response pack](../plans/DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md)
- Assignment matrix: [WS-0 contract-owner assignment matrix](../plans/DEV-PLAN-007-WS0-contract-owner-assignment-matrix.md)

## 1. Scope and method

Read-only refresh of the source files previously identified as the strongest evidence for AI-PM cleanup ledger/release disposition, SEM release API, Windows process containment/workspace discard, and Linux cgroup/process lifecycle. Each SHA below is the exact file blob returned by GitHub during this review. No source files were modified.

## 2. Refreshed source evidence

| Component | File | Blob SHA | Interim finding |
|---|---|---|---|
| AI-PM | `crates/pm-application/src/workspace_reclamation.rs` | `f430ed9e2969baaa02c90baa5c968e6a286e2b52` | Ledger remains database-side candidate staging/bookkeeping; comments state physical deletion execution was removed. Existing legacy candidate kinds still require explicit exclusion from V1 destructive eligibility, especially repository mirrors/caches. |
| AI-PM | `crates/pm-application/src/run_dispatch/sem_dispatch.rs` | `3d3205134f559a5545d7ad15b859f57b39678132` | Existing dispatch/release lifecycle must not be interpreted as the new authoritative release-completion proof. Preserve legacy `sem_released_at` semantics. |
| AI-PM | `crates/pm-application/src/sem_execution.rs` | `fd2da676d62d84709b5a9b43bcd7f78456f85a25` | Current business port is execution submit/snapshot/release-request oriented; inspected interface does not establish a distinct authoritative release-completion evidence operation. |
| SEM | `crates/sem-infrastructure/src/execution_api.rs` | `070223570869e50bb58a95491a8831959c5f9caa` | Current release API documents binding-fenced release request and HTTP 202 acceptance. This is request acceptance, not terminal completion proof. |
| Windows Runner | `src-csharp/WindowRunner.Windows/WindowsProcessContainment.cs` | `ce255e243bbafcf81ffc91713e19e85abf95da79` | Job Object membership query is relevant positive process-containment evidence. It does not establish handle non-escape or filesystem cleanup safety. |
| Windows Runner | `src-csharp/WindowRunner.Windows/FileSystemWorkspacePreparer.cs` | `93d77ed100132d5bc2e3ca974bda84237f752845` | Existing discard path is not demonstrated as the V1.3 handle-relative, manifest-bound, hard-link-aware and journaled deletion protocol. |
| Linux Runner | `src/cgroup.rs` | `0799795beeb439f624deff882e17c9223d4d8bc4` | cgroup v2 containment primitives provide process-scope evidence; this is not filesystem cleanup proof. |
| Linux Runner | `src/execution.rs` | `b6c4185a9059f584566a68f4947e474c64efc6e1` | Launch-before-exec barrier and uncertain-on-unproven-empty behavior are present in the inspected implementation. This remains process containment, not descriptor non-escape. |
| Linux Runner | `src/supervisor.rs` | `de48b4ccd71ecf113e3cfeaca2304fa5e0eb8212` | Supervisor owns local process facts; PID/starttime identity and process-group signaling do not replace cgroup-wide process-empty evidence. |

## 3. Ratification and ownership status

The current Assignment register still has no concrete Assignment records. The Assignment README defines required fields but does not itself designate people. The assignment matrix maps the five component roles to repositories/components, but every role remains unassigned.

| Role | Component boundary | Designation | Ratification |
|---|---|---|---|
| AI-PM contract owner | `Idevance/ai-pm` | Pending | Pending |
| SEM contract owner | `Idevance/sem` | Pending | Pending |
| Windows Runner contract owner | `Idevance/window-runner` | Pending | Pending |
| Linux Runner contract owner | `Idevance/linux-runner` | Pending | Pending |
| Repository/Git capability owner | AI-PM Repository/Git integration + Runner local adapter boundary | Pending | Pending |

The Owner previously declined the proposed single-person designation model. Accordingly, this review does not assign the same person to all roles, infer authority from commit authorship or repository permissions, create GitHub issues, or send external requests.

## 4. WS-0 interim conclusion

**Read-only source refresh complete; WS-0 ratification is NOT complete.**

The current source evidence continues to support the existing gap assessment:
- AI-PM does not yet expose the proposed distinct release-completion authority in the inspected port.
- SEM release acceptance is not terminal release completion.
- Windows Job Object and Linux cgroup evidence can establish process containment facts only; neither by itself establishes filesystem cleanup safety.
- V1.3 filesystem safety requirements (stable resource identity, writer exclusion, handle/descriptor non-escape, complete manifest, hard-link accounting and durable per-entry journal/recovery) remain unproven in the inspected implementations.
- Legacy repository mirrors/caches must remain excluded from V1 destructive eligibility even if present in legacy metadata inventory.

This report is an interim source-evidence refresh, not component-owner acceptance, capability sign-off, independent security review, protocol freeze or implementation approval.

## 5. Next blockers

1. Owner must explicitly designate the five component contract owners individually (one person may not be presumed to hold all roles; each role needs an explicit designation).
2. Each designated owner must respond ACCEPT / ACCEPT WITH CHANGES / REJECT against exact numbered contract clauses and exact source/contract revisions.
3. Repository/Git capability owner must confirm the authoritative owner of immutable `worktree_id`, Git lineage and content-preservation capability; Runner remains responsible for local materialization and OS filesystem facts.
4. Conflicts and unsupported platform/filesystem cases must be reconciled into the WS-0 conformance baseline.
5. WS-0 exit decision remains separate from protocol freeze and any implementation/schema authorization.

## 6. Verification limits

- This was a targeted read-only refresh of the listed files, not a full repository audit or exhaustive test review.
- No code, tests, schemas, migrations, host state or filesystems were changed.
- No independent reviewer participated.


---

## 7. Governance correction and DEV-REVIEW-023 update — 2026-12-12

This addendum supersedes the organizational assumptions in §§3 and 5 above. The earlier five-role Pending table described a proposed assignment process that the Owner has since explicitly rejected as unnecessarily complex for a one-person company.

**Current governance model:**
- The Idevance Owner is the single final decision authority for the unified cross-repository contract.
- AI-PM, SEM, Windows Runner, Linux Runner and Repository/Git remain five technical evidence boundaries. They are not five separate human approval roles; no individual appointment records or five signatures are required.
- The coordinating assistant consolidates exact source revisions, implementation facts, tests, platform capability evidence and contradictions for one Owner decision.
- Optional independent LLM reviews are advisory technical evidence only and do not possess approval authority.

The component evidence table in §3 is therefore historical as a five-person designation/ratification register; its component boundaries remain useful and are now maintained in the [WS-0 component evidence matrix](../plans/DEV-PLAN-007-WS0-contract-owner-assignment-matrix.md). The [unified response aid](../plans/DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md) replaces the former five response sheets.

### DEV-REVIEW-023 disposition

The independent review of exact V1.3 blob `0457035547eb1eb467f00037e578c51ccef5aefc` returned **CHANGES_REQUIRED before protocol freeze; design-baseline direction accepted**:
- P0: none.
- P1 R-1: Git evidence omitted stash, reflog-only/dangling objects, in-progress Git operation state and actual Git topology/shared object-database locations. A clean `git status` is not sufficient.
- P1 R-2: Windows/Linux mutation-exclusion and writable handle/descriptor non-escape platform capabilities remain unproven. This blocks WS-3/WS-4 destructive enforcement, not non-destructive preparation.
- P2 R-3…R-7: overlapping physical scope exclusion, explicit child Worktree qualification, read-only reconciliation, message-family convergence with OR-01/OR-05 and current fencing-token validation.
- P3 R-8…R-16: receipt wording, canonical manifest digest, strict filesystem wording, journal durability/performance, Runner compromise boundary, DB restore monotonicity, evidence-snapshot loss limitation, provisioning interlock and platform path/filesystem specifics.
- Acceptance scenarios 56–67 are added to the proposed V1.3.1 revision.
- DEV-REVIEW-023 confirmed F-1…F-11 closed with no reopened finding.

### Updated implementation and authorization facts

- [V1.3.1 bounded amendment](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md) records R-1…R-16 and scenarios 56–67. This earlier interim statement that exact-blob review was pending is superseded by §8.3: the Owner subsequently approved exact blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`; the protocol remains not frozen.
- OR-01…OR-09 remain Owner-approved without semantic change.
- Legacy `sem_released_at` remains Platform release-request disposition only. OR-03 requires a distinct authoritative SEM release-completion evidence projection before release completion can satisfy cleanup eligibility.
- Non-destructive contract/model preparation and read-only platform capability work may proceed within their separately authorized documentation scope.
- No destructive filesystem operation, WS-3/WS-4 enforcement implementation, real-workspace test, host operation, physical cleanup or protocol freeze is authorized by this report.


---

## 8. Current default-branch source refresh — 2026-12-12

This section supersedes the earlier source snapshot in §2 where a repository has since advanced. The inspected branch heads are the exact current default-branch commits observed during this refresh:

| Repository | Default branch | Exact HEAD |
|---|---|---|
| `Idevance/ai-pm` | `master` | `515e2d1c30dd61e7642d45058529b6fb6e503d34` |
| `Idevance/sem` | `main` | `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` |
| `Idevance/window-runner` | `main` | `1203a07472177485f56e3d086225e2fc8f06b460` |
| `Idevance/linux-runner` | `main` | `59380b34a1fdeb2d187099718250fb8d8927a37e` |

The following exact file blobs were read from those heads:

| Boundary | File / blob | Direct source observation |
|---|---|---|
| AI-PM | `crates/pm-application/src/workspace_reclamation.rs` — `f430ed9e2969baaa02c90baa5c968e6a286e2b52` | The existing `workspace_reclamation` row has its own `id`, resource kind, Run/repository IDs and relative path; it does not establish canonical `resource_id` / `resource_generation`. The module explicitly says physical deletion execution was removed. Candidate staging still includes both `run_worktree` and `repository_mirror`; `DEFAULT_RETENTION_DAYS = 30` is a legacy candidate-staging default, not an approved cleanup TTL. |
| AI-PM | `crates/pm-application/src/sem_execution.rs` — `fd2da676d62d84709b5a9b43bcd7f78456f85a25` | The port exposes `request_release` and a `SemReleaseAcceptance` containing `release_id`, `release_disposition` and `accepted_at`; no distinct release-completion evidence operation is present in this inspected port. |
| AI-PM | `crates/pm-application/src/run_executor.rs` — `850b28ec055dd212868609b91d3f9b7d7d07f992` | `Ok(_)` **or** SEM `NotFound` causes `sem_released_at = now()`. This is request-disposition bookkeeping, not terminal release completion. |
| AI-PM | `crates/pm-application/src/run_dispatch/sem_dispatch.rs` — `3d3205134f559a5545d7ad15b859f57b39678132` | `release_terminal_round` marks the field for already-released/NotFound outcomes and after accepted release requests. This confirms the legacy field's compensation/request semantics. |
| AI-PM | `migrations/0060_sem_dispatch.sql` — `f9aa9d58da14be26739357d47b5d57e367b83714` | The column comment explicitly describes Platform confirming release to SEM and a pending compensation sweep; it does not describe Runner process-empty evidence or SEM terminal completion. |
| SEM | `crates/sem-infrastructure/src/execution_api.rs` — `070223570869e50bb58a95491a8831959c5f9caa` | Release endpoint validates bound/unbound request fencing, writes `release_log`, sets `infrastructure_state = 'release_requested'` and returns HTTP 202 with an acceptance envelope. The snapshot API exposes `release_requested`; this endpoint does not prove process-empty, emit an authoritative `unbound_release_applied` completion fact, or provide the OR-03 completion projection. |
| Windows Runner | `src-csharp/WindowRunner.Windows/WindowsProcessContainment.cs` — `ce255e243bbafcf81ffc91713e19e85abf95da79` | Job Object membership querying can provide positive process membership/empty-list observations and fails closed on incomplete/failed queries. It is process-containment evidence only; the inspected code does not prove writer admission exclusion or writable-handle non-escape. |
| Windows Runner | `src-csharp/WindowRunner.Windows/FileSystemWorkspacePreparer.cs` — `93d77ed100132d5bc2e3ca974bda84237f752845` | The current discard helper uses lexical full-path/root-relative checks followed by `Directory.Delete(..., recursive: true)`, with exceptions swallowed. It is an admission rollback helper, not the V1.3.1 manifest-bound, per-resource fenced cleanup protocol; it is not evidence of reparse/alias-safe deletion or handle non-escape. |
| Linux Runner | `src/cgroup.rs` — `0799795beeb439f624deff882e17c9223d4d8bc4` | cgroup v2 `cgroup.events populated` and `cgroup.procs` are both checked for process-empty; removal rechecks emptiness. This proves a process-containment primitive, not workspace descriptor non-escape or safe filesystem deletion. |
| Linux Runner | `src/execution.rs` — `b6c4185a9059f584566a68f4947e474c64efc6e1` | The exec-gate reserves/places its own helper descriptors with close-on-exec discipline and has containment lifecycle tests. This is narrowly scoped launch-protocol descriptor hygiene; it does not establish that arbitrary workspace writers cannot retain writable descriptors. |
| Repository/Git | `apps/ai-pm-runner/src/workspace.rs` — `c978a05a91da79cdd7cda93817d709b4de35bdb5` | The inspected repository preparation path performs clone/fetch --all --prune/checkout --detach at a base commit. It does not inventory stash/reflog-only objects, in-progress operations or linked-worktree/common-object-database topology, and does not attest an immutable `worktree_id`. |

### 8.1 Current cross-repository conclusions

1. **OR-03 remains unimplemented.** AI-PM still records release request disposition in `sem_released_at`; SEM still returns a 202 acceptance with `release_requested`. The distinct bound/unbound terminal release-completion projection and its Runner process/containment evidence are not present in the inspected interfaces.
2. **OR-09 legacy ledger remains metadata inventory only in physical-execution terms, but candidate staging still includes `repository_mirror`.** Any future V1 path must enforce the Run Worktree / Runner execution-directory allowlist at candidate selection, authorization and Runner validation; the legacy row ID must not become canonical resource identity. No code was changed.
3. **R-1 is now accepted design text, not demonstrated Git capability.** The inspected Git preparation path does not produce the required stash/reflog/in-progress-operation/topology inventory. A clean status or detached base checkout is insufficient.
4. **R-2 remains NOT DEMONSTRATED on both platforms.** Windows Job Object and Linux cgroup facts are useful process-empty evidence, but neither proves mutation exclusion or handle/descriptor non-escape. No per-resource capability evidence, platform test result or supported filesystem/kernel profile was observed in this read-only pass.
5. The Windows recursive discard helper and Linux execution containment implementation are not interchangeable with the new cleanup protocol. Neither is being represented as a V1.3.1 cleanup implementation.

### 8.2 Non-destructive platform capability evidence plan (prepared, not executed)

**Windows / DEV-TASK-059 / R-2**
- Record the supported Windows build, service identity, privilege model and whether the target volume is NTFS or ReFS; do not infer one filesystem's guarantees from the other.
- Specify and later prove per-resource writer admission exclusion across all processes that can reach the resource, including service/interactive-user boundary, inherited/duplicated handles and already-open writable handles.
- Specify a handle-relative, reparse-aware identity walk and explicit refusal behavior for 8.3 aliases, ADS, trailing dots/spaces, reserved device names, case-fold collisions and `\\?\` normalization.
- Keep Job Object process-empty evidence separate from filesystem-writer exclusion and handle non-escape.
- Future probes, if separately authorized, must use disposable isolated fixtures and must not target real Run Worktrees or execution directories.

**Linux / DEV-TASK-060 / R-2**
- Record the supported kernel floor, cgroup v2 delegation/mount properties and exact filesystem/mount allowlist; NFS and unsupported network/distributed filesystems are excluded by default.
- Specify descriptor-relative traversal and the selected `openat2` resolution policy, including `RESOLVE_NO_XDEV`, `RESOLVE_NO_SYMLINKS` and `RESOLVE_NO_MAGICLINKS` where required; define fail-closed behavior if the syscall/flags are unavailable.
- Separately prove writer admission exclusion and that pre-existing, inherited or duplicated writable descriptors cannot mutate the resource after fencing.
- Keep cgroup `populated=0` + empty `cgroup.procs` as process-empty evidence only; it does not establish descriptor non-escape.
- Future probes, if separately authorized, must use disposable isolated fixtures and must not target real Run Worktrees or execution directories.

完整平台证据矩阵已整理为 [DEV-PLAN-007-R2 Windows/Linux Platform Capability Evidence Plan](../plans/DEV-PLAN-007-R2-windows-linux-platform-capability-evidence-plan.md)。该计划仅定义未来证据和隔离探针要求，未执行任何探针或测试。

**Shared evidence acceptance**
- Each platform report must bind claims to exact OS/kernel/filesystem version, source commit, probe/test fixture revision, test output and failure/refusal cases.
- Design specification, static source inspection, isolated probe results and real-host certification are separate evidence classes.
- No host probe, test execution, source change, filesystem mutation or destructive action was performed or authorized by this plan.

### 8.3 Updated design and Owner status

The Owner approved exact V1.3.1 text blob `f9b794eee70b30f8a0b8626cf28002c702072ea7` by explicit `go` on 2026-12-12. The current file additionally records that disposition (current blob `f96b8b4fb41ffeeda0f286bdb6f951b26736de12`, commit `29a7f6f4de65ce458a0ddb75e73114f33a8bc55a`). V1.3.1 is Owner-approved as a bounded design amendment; it is not protocol-frozen.

The unified WS-0 cross-repository contract confirmation remains pending because component evidence and implementation gaps above are not closed. Platform capability sign-off and independent security review remain separate gates. DEV-TASK-056 remains In Progress under its existing bounded documentation/read-only authorization.


### 8.4 Existing test-source and CI evidence (scope-qualified)

The following test artifacts were inspected, but no tests were run by this DEV-TASK-056 refresh:

| Platform | Exact test/report blob | What it demonstrates | What it does not demonstrate |
|---|---|---|---|
| Windows | `WindowRunner.Windows.Tests/WindowsJobObjectMembershipTests.cs` — `2904d3c5280913a3f52d951b515f24f59047294b` | Real Job Object empty-membership observation; injected query failures and incomplete member lists fail closed. | Workspace writer exclusion, writable file-handle non-escape, reparse/alias-safe deletion or a V1 cleanup protocol. |
| Windows | `WindowRunner.Windows.Tests/ContainmentHandleP1RegressionTests.cs` — `759d430889f57e09733c78bc22a747b41d6a6a11` | A descendant surviving its root process remains visible to Job Object containment; failed membership observations do not become empty proof. | Filesystem handle/descriptor escape; the word “Handle” here refers to the process-containment handle, not arbitrary open file handles. |
| Linux | `tests/exec_gate_behavior.rs` — `7fcff7e8e285973f8c2198cd74f1e0f55f238b2a` | The exec-gate tests verify that unrelated inherited descriptors are closed before the provider execs, including non-adjacent and high-numbered descriptor cases. | All-process writer exclusion, arbitrary already-open Workspace descriptors, descriptor transfer after launch, or filesystem cleanup safety. |
| Linux | `docs/architecture/LNX-07-REAL-CGROUP-ACCEPTANCE-REPORT.md` — `46e4b87c5e326daf6d268afa2582964d8bf13b8b` | Historical real-kernel cgroup v2 acceptance: dedicated delegated subtree, kernel-reported `populated` + `cgroup.procs`, descendant containment and two-phase journal recovery. | Cleanup authorization, Workspace writable-descriptor non-escape or production systemd-host certification. The recorded run was WSL2/container-based; systemd was not present. |
| Linux | `tests/execution_orchestration.rs` — `359e40cf7829c17a495c985909a1ea396cedc860` | Broad orchestration/fault-injection tests against a fake containment boundary; the file itself documents the model's limits and separate ignored real-cgroup test. | Independent filesystem mutation/descriptor non-escape evidence. |

Exact-head workflow observations:
- Linux Runner push workflow [run 47988729595](https://github.com/Idevance/linux-runner/actions/runs/47988729595) — `Linux process core`: SUCCESS on `59380b34`.
- SEM push workflow [run 48076291716](https://github.com/Idevance/sem/actions/runs/48076291716) — CI: FAILURE; `concurrent_redeem_single_winner` failed because concurrent test setup collided on a temporary `sem-service-key.json.tmp-...` file (`AlreadyExists`). This is not evidence about the release-completion endpoint, but it is a current mainline CI failure and must not be hidden.
- SEM push workflow [run 48056640848](https://github.com/Idevance/sem/actions/runs/48056640848) — CI: SUCCESS; [SDKs run 48056640776](https://github.com/Idevance/sem/actions/runs/48056640776) — SUCCESS. These do not erase the separate failing CI run.
- AI-PM push workflow [run 48968992416](https://github.com/Idevance/ai-pm/actions/runs/48968992416) — PA-08 Registry Portability: SUCCESS; this is not a full AI-PM test-suite result.
- No push workflow run was returned for the inspected Windows Runner main HEAD; no CI pass is claimed for that exact commit.

These results refine, but do not change, the R-2 conclusion: process-containment primitives and tests exist; filesystem writer exclusion and non-escape remain unproven.


### 8.5 Additional ledger and SEM protocol-draft reconciliation

A further targeted pass inspected the older process-cleanup ledger and the SEM protocol-design artifacts to avoid confusing design drafts with executable behavior:

| Boundary | Exact artifact | Observation |
|---|---|---|
| AI-PM process cleanup | `crates/pm-application/src/run_cleanup.rs` — `b3b7815bbb7907f20312fdcfa6c59b14831f543c` | `delivery.task_run_cleanup` is a separate Run/process-cleanup ledger keyed by `run_id`; the module comment says the local execution half was removed and the module now retains ledger/query behavior, not new process-termination actions. Its `claim_token` is not the OR-02 resource-generation `cleanup_fencing_token`. |
| AI-PM process-cleanup fencing migration | `migrations/0054_task_run_cleanup_claim_fencing.sql` — `513b809d7624b4cc9ed13ac60db11de428a21238` | Adds a claim token and lease for the legacy process-cleanup worker ledger. It does not create canonical cleanup resource identity/generation or the V1 cleanup reservation/authorization model. |
| SEM protocol draft | `docs/protocol/PLATFORM-SEM-EXECUTION-MESSAGE-PROTOCOL-DRAFT.md` — `f7b96d5dd4ace3b6a11b4a5b840aa91f751f219c` | Draft 0.2 describes `execution.release_status`, `execution.unbound_release_applied`, `harness.process_exited` and durable event semantics. Its own status is architecture review only, not normative and not implementation-authorizing. This is design evidence, not proof that current SEM emits/consumes these events. |
| SEM draft event schema | `docs/protocol/json-schema/platform-sem-v1.schema.yaml` — `83664b081ba16dd2b43341c9e7dd650aa3b0c016` | The draft schema enumerates seven infrastructure-event variants, including release status and unbound-release-applied. The current `sem-protocol/src/lib.rs` exports generic Runner message/event envelopes and Runner identity primitives; the inspected execution API/tests do not implement this Platform callback event family. |
| SEM release/exit proof design | `docs/architecture/server-execution-management/d05-linux-launch-release-exit-proof-addendum.md` — `2fcbce882d4f0fa3266c6aa0246f241deefa5c9e` | D-05 is explicitly DRAFT / CHALLENGE / NOT RATIFIED and Linux + systemd >=250 only. It specifies a future sequencer, positive exit proof and durable acknowledgement; it does not certify the current cross-platform runtime. |
| SEM execution API tests | `crates/sem-infrastructure/tests/execution_api.rs` — `0c6c01ec6eb73c09eab9b1f24e03275e225d2301` | Tests cover submit idempotency, GET snapshot/ETag, unbound release fencing/idempotency, 202 acceptance and snapshot state `release_requested`; they do not exercise Runner callbacks, terminal release completion or process-empty evidence. |

The current SEM source tree at `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` contains no execution callback/outbox sender path in the inspected tree inventory. The Platform protocol callback and D-05 exit-proof material are valuable design inputs, but remain draft-only and must be reconciled with OR-03/OR-05/OR-07 before implementation or protocol freeze.

**Updated OR-03 conclusion:** the release-completion event family has a draft schema/design shape, but no implemented source path was observed that produces, durably stores, authenticates and delivers the required terminal evidence to AI-PM. AI-PM's current execution port also has no corresponding callback/event consumer. Therefore OR-03 remains unimplemented; the 202 `release_requested` acceptance cannot satisfy the cleanup gate.


## 9. OR-01…OR-09 current implementation-evidence disposition

This is a targeted implementation-evidence mapping from the files listed above, not a claim of exhaustive repository audit. “Not observed” means not present in the inspected source paths; uninspected modules remain UNKNOWN.

| Owner resolution | Current source evidence | Disposition |
|---|---|---|
| **OR-01 — canonical resource identity/generation** | Legacy `workspace_reclamation` rows expose a ledger `id`, kind, Run/repository IDs and relative path; AI-PM Runner Git preparation uses repository mapping/path and base commit. No canonical `resource_id` + `resource_generation` allocation/attestation was observed in the inspected paths. | **Not implemented in inspected source.** Do not reinterpret ledger IDs, Run IDs or paths as canonical resource identity. |
| **OR-02 — distinct epochs/fencing** | SEM execution schema/API carries `binding_epoch`. AI-PM legacy process/workspace ledgers use `claim_token` for their own row claims. Windows persists local execution journal/state; Linux `ContainmentRecord` records execution/cgroup identity and state. | **Partial, with distinct-contract gap.** Existing binding and legacy claim tokens are not `owner_generation`, resource-generation `cleanup_fencing_token` or a proven Runner `journal_sequence`. Do not substitute them. |
| **OR-03 — authoritative SEM release completion** | Current SEM API/test commits release request to `release_requested` and returns HTTP 202 acceptance; AI-PM writes `sem_released_at` for accepted request/NotFound. SEM protocol draft describes release-status/unbound-release events, but is explicitly non-normative; D-05 is draft/not ratified. | **Not implemented.** The draft is a design input only; no implemented authenticated terminal event production, durable callback delivery and AI-PM evidence consumer was observed. |
| **OR-04 — positive process/containment-empty** | Windows Job Object member-list query and fail-closed tests exist. Linux cgroup v2 checks both `cgroup.events populated` and `cgroup.procs`; historical real-kernel cgroup acceptance exists. | **Partially implemented for process containment.** This does not prove writer exclusion or writable handle/descriptor non-escape, and is not a cleanup receipt. |
| **OR-05 — cleanup message/event family** | SEM draft protocol/schema defines infrastructure event names, including `execution.release_status` and `execution.unbound_release_applied`; the current inspected execution API/test surface implements submit, snapshot and release-request HTTP paths only. No V1 cleanup event family was observed. | **Not implemented.** Existing draft event names do not implement cleanup candidate/authorization/claim/prepare/consume/receipt/reconciliation messaging. |
| **OR-06 — identifier ownership** | Existing `run_id`, `execution_id`, `release_id`, request/message IDs and legacy row claim tokens exist for their original domains. | **Not implemented for V1 cleanup identifiers.** No evidence of the full reservation/authorization/cleanup-attempt/claim/journal/receipt ID family and uniqueness scopes was observed. |
| **OR-07 — event ordering/deduplication/ACK** | AI-PM Outbox writes events transactionally with business state and documents at-least-once/idempotency-key behavior (`outbox.rs` blob `e00ef3ca`; worker `7578ec70`). SEM's current inbound `inbox` uses `request_id` as a primary idempotency key (`0001_sem_inbox.sql` blob `c753ceda`). The SEM draft schema defines `execution_event_sequence`, but current execution callback delivery/consumer path was not observed. Linux journal records state snapshots; Windows journal appends local JSON-line events. | **Partial, not OR-07 complete.** Existing request idempotency and generic outbox are not producer-scoped monotonic event sequences, cleanup-event durable Inbox commit-before-ACK, or gap/replay/reconciliation semantics. Runner sequence proof remains UNKNOWN. |
| **OR-08 — V1 resource scope** | Legacy AI-PM `workspace_reclamation::stage_candidates` stages both `run_worktree` and `repository_mirror`; current module comments state physical deletion execution was removed. | **Not enforced as V1 allowlist in legacy candidate staging.** New V1 must exclude caches/mirrors at candidate selection, authorization and Runner validation; no destructive executor was observed. |
| **OR-09 — legacy ledger disposition** | `workspace_reclamation` remains metadata candidate staging/bookkeeping; `task_run_cleanup` remains a separate process-cleanup ledger with row-claim fencing and operator query behavior. | **Legacy structures remain; new V1 resource/reservation/evidence/Inbox model not observed.** Do not migrate or reinterpret old IDs/claim tokens without a separately approved design and migration. |

Additional exact evidence:
- AI-PM Outbox append contract: `crates/pm-application/src/outbox.rs` blob `e00ef3caebfccb54dc6f8d00ebbd0e5413270a2e`; worker `crates/pm-infrastructure/src/outbox_worker.rs` blob `7578ec703144cbb16040f72ebf98ed85ff45ee94`.
- SEM inbound Inbox schema: `migrations/0001_sem_inbox.sql` blob `c753cedafbb015fa9003cb8398cdb4ff08080c97`.
- Windows local process journal: `FileExecutionJournal.cs` blob `2dd8d9bb366c3150cdd28d68036835d0126e9c51`; Windows state store blob `b8cf326f4dd7c3c033bf80ea08bcecb63a82877a`. These are local process-state persistence, not cleanup authorization/event receipts.
- Linux containment record/store: `src/cgroup.rs` blob `0799795beeb439f624deff882e17c9223d4d8bc4`; `ContainmentRecord` contains execution/cgroup identity, state, process identity and quarantine, but no resource-generation cleanup contract.

**WS-0 implication:** the Owner-approved V1.3.1 design is coherent as a target contract, but the current source evidence does not justify unified implementation-readiness or protocol freeze. The next design/evidence work should prioritize OR-03's implemented release-completion projection and OR-01/02/05/06/07 identity/event foundations, while keeping R-2 platform destructive enforcement blocked.
