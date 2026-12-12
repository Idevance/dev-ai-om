# WS-0 统一 Owner 契约确认材料与 SEM 释放证明提案

- Date: 2026-12-12
- Parent: [DEV-PLAN-007](DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)
- Governing Owner decisions: [DEV-DECISION-PACKAGE-007](../decisions/DEV-DECISION-PACKAGE-007-ws0-owner-resolution.md)
- Evidence register: [WS-0 Contract Owner Ratification Evidence](../reports/DEV-PLAN-007-WS0-contract-owner-ratification-evidence-2026-12-12.md)
- Related baseline: [WS-0 Cross-Repository Contract and Evidence Baseline](DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md)
- Component evidence matrix: [WS-0 Component Evidence Matrix](DEV-PLAN-007-WS0-contract-owner-assignment-matrix.md)\n- Exact logical contract candidate: [WS-0 Unified Cross-Repository Logical Contract V0.1](DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.1.md)
- Status: **V1.3.1 text approved · WS-0 logical contract candidate V0.1 prepared · Unified Owner confirmation pending · Not protocol-frozen**
- Authorization: Documentation and contract analysis only. No source changes, API/DB changes, tests, host operations, filesystem mutation, protocol freeze, merge, release or deployment.

## 1. 目的

本材料将 OR-01…OR-09、DEV-REVIEW-023 和五个技术组件边界的证据汇总为一份供 Idevance Owner 统一确认的契约包。Idevance 是一人公司：**唯一人类 Owner 作最终跨仓库决策**。AI-PM、SEM、Windows Runner、Linux Runner、Repository/Git 是证据边界，不是五个独立的人类审批岗位。

协调助手负责收集精确源码/契约版本、测试和平台证据，指出冲突与缺口并形成建议。可选的其他 LLM 可提供独立对抗性审查，但其意见仅为咨询证据，不拥有正式批准权。

OR-01…OR-09 的 Owner-approved 技术语义保持不变。本材料不代表协议冻结、实现授权、API/DB 变更、测试执行、主机操作或物理清理授权。

## 2. 统一确认规则

1. 每项证据必须标注技术组件、精确仓库/commit/blob、对应 OR 条款或 V1.3.1 条款。
2. 明确区分设计正确性、当前代码实现、平台可行性和真实测试；不得用其中一项代替另一项。
3. 对每个技术边界记录 ACCEPT / ACCEPT WITH CHANGES / UNKNOWN 等证据状态，但这只是组件证据整理，不构成独立人类批准。
4. 所有跨组件语义冲突由协调助手汇总，交由唯一 Owner 统一裁定；不建立五份签署表。
5. 外部 LLM 的审查意见可附带 finding、证据和建议，但最终 disposition 只能由 Idevance Owner 作出。
6. HTTP 202、transport ACK、干净的 `git status`、PID 消失或单独的 process-empty 观察均不得升级为更强的完成证明。
7. 协议冻结、平台能力签署、独立安全评审和实现授权仍是独立门槛。

## 3. Proposed SEM release-completion evidence envelope

### 3.1 Semantic distinction

The following are different facts and must remain distinguishable:

| Fact | Meaning | Can satisfy release completion? |
|---|---|---|
| Release request accepted | SEM accepted and durably recorded a request | No |
| Transport ACK / HTTP 202 | A message or request reached the next protocol boundary | No |
| Release in progress | SEM is coordinating release | No |
| Release uncertain | SEM cannot establish the terminal result | No |
| Runner process/containment empty | Runner positively observed the exact execution containment scope empty | Necessary for bound success; not sufficient alone |
| SEM terminal release success | SEM authenticated, correlated and durably recorded the required release proof | Yes, subject to the exact bound/unbound predicate below |
| Filesystem cleanup complete | Runner completed a separately authorized filesystem operation | Not a release proof; separate lifecycle |

Legacy AI-PM `sem_released_at` retains its historical request-disposition meaning. It must not be reinterpreted as this new completion fact.

### 3.2 Bound release success predicate

A bound release may become terminal-success only when all of the following are true:

1. The SEM release operation is identified by the exact `release_id`.
2. The release is tied to the exact `execution_id` and `binding_epoch` being released.
3. The Runner producer is authenticated under the enrolled Runner identity/key version applicable to that binding.
4. The Runner evidence identifies the exact `runner_id`, `computer_id`, `boot_id`, `supervisor_instance_id` and OS containment identity needed to disambiguate the observation.
5. The platform adapter reports a positive empty observation, not an inferred absence:
   - Windows: exact Job Object membership query completed successfully and reported zero active members; invalid handle, incomplete PID list or query failure is not empty.
   - Linux: exact cgroup v2 scope reports `populated=0` and `cgroup.procs` empty; missing/unreadable/inconsistent evidence is not empty.
6. The observation is correlated to the release operation and binding epoch, and is fresh under the platform contract's stated observation rules.
7. SEM durably commits the terminal result and evidence reference before acknowledging delivery to AI-PM.

Process-empty proves only that the exact supervised process/containment scope is empty at the observation point. It does not prove that no writable file descriptor/handle escaped, that no external process can mutate the resource, or that filesystem cleanup is safe.

### 3.3 Unbound release success predicate

An unbound release has no Runner process identity to query. Terminal success therefore requires an exact SEM-authenticated `unbound_release_applied` fact tied to the exact `execution_id` and `dispatch_fence_id`, proving that the dispatch/binding fence was applied and no launch can subsequently become valid under the fenced dispatch generation.

NotFound, absence of a current binding, a transport ACK, or a successful release-request response is not this proof.

### 3.4 Proposed event shape (semantic fields, not wire schema)

A terminal release-completion event should carry at least:

| Field | Issuer | Requirement |
|---|---|---|
| `event_id` | Event producer | Stable globally unique event identity for deduplication |
| `producer_id` / `producer_key_version` | Authenticated producer | Establishes producer identity and key version |
| `producer_sequence` | Event producer | Monotonic within the agreed producer scope |
| `event_type` | Event producer | Explicit terminal event type; do not overload request disposition |
| `event_schema_version` | Event producer | Versioned decoding contract |
| `event_digest` | Event producer/receiver contract | Digest over the canonical event representation for conflict detection |
| `execution_id` | AI-PM-originated identity, carried through SEM | Exact execution |
| `release_id` | SEM | Exact release operation |
| `binding_state` | SEM | Explicit bound or unbound discriminator |
| `binding_epoch` | SEM | Required for bound release; absent for unbound release |
| `dispatch_fence_id` | SEM | Required for unbound release |
| `terminal_status` | SEM | Success or explicit terminal failure; uncertainty is non-terminal |
| `runner_identity` | Runner/SEM | Required for bound proof |
| `containment_identity` | Runner | Exact OS containment scope for bound proof |
| `process_empty_observation` | Runner | Positive platform-specific evidence for bound success |
| `unbound_release_applied` | SEM | Positive dispatch-fence evidence for unbound success |
| `evidence_digest/reference` | Producer/SEM | Immutable evidence locator/digest |
| `observed_at` / `recorded_at` | Producer/SEM | Audit timestamps only; timestamps do not establish event order |

The exact encoding, field names, cryptographic construction, retention and transport remain subject to evidence reconciliation across SEM and Runner, then one unified Owner confirmation. No separate SEM/Runner human approval is required. This table is not an API schema.

### 3.5 State outcomes

| Outcome | Terminal? | Cleanup prerequisite satisfied? |
|---|---:|---:|
| `release_requested` | No | No |
| `release_in_progress` | No | No |
| `release_uncertain` | No | No |
| `stale_rejected` | Yes, failure | No |
| `cleanup_failed` | Yes, failure | No |
| `release_failed` | Yes, failure | No |
| `released` with valid bound proof | Yes, success | Release prerequisite only |
| `unbound_release_applied` with exact dispatch fence | Yes, success | Release prerequisite only |

A terminal failure must never be normalized to success by retry, NotFound, stale snapshot, timeout, or local inference. Reconciliation may later establish a new authoritative fact, but it must preserve the earlier outcome and identity.

### 3.6 Durable delivery and acknowledgement

- The producer assigns stable `event_id` and producer-scoped monotonic sequence.
- The receiving component authenticates the producer and validates the event identity, exact release/binding tuple, schema version and digest.
- The receiver durably commits the event to its inbox/ledger before returning an application-level ACK.
- Duplicate `event_id` with the same digest is idempotent.
- Duplicate `event_id` with a different digest is a conflict and must fail closed.
- A sequence gap is buffered or triggers replay/reconciliation; it must not be silently skipped.
- A transport-level ACK is not an application-level durable-commit ACK.
- Timestamps are for audit and freshness policy only, never the ordering authority.

## 4. 五个技术边界的证据清单

### 4.1 AI-PM

- canonical `resource_id/resource_generation/owner_generation` 的签发和唯一性；
- reservation、opaque online authorization、atomic consume 和当前 `cleanup_fencing_token` 校验；
- durable Inbox commit-before-ACK、事件去重/冲突/sequence gap；
- OR-03 独立 release-completion evidence projection；
- 旧 `workspace_reclamation` ledger metadata-only，mirror/cache 在 V1 destructive path 全层排除；
- 数据库 backup/restore 不得回滚授权消费或复活旧授权。

### 4.2 SEM

- bound release：精确 `execution_id + release_id + binding_epoch` 和 Runner 正向 process/containment-empty evidence；
- unbound release：精确 `execution_id + release_id + dispatch_fence_id` 的 `unbound_release_applied`；
- 202/ACK/NotFound/request acceptance 不是 release completion；
- producer identity、event ID/digest/sequence、durable relay/replay 和应用层 ACK；
- SEM 只做 opaque relay，不签发或消费 AI-PM cleanup authority。

### 4.3 Windows Runner

- Job Object exact identity 与正向 zero-active-process 证据；
- per-resource DACL/provisioning boundary、write admission closure、handle inheritance/duplication/broker/IPC non-escape；
- handle-relative no-follow inventory/deletion、parent/object identity、hard-link 计数和 durable journal；
- NTFS/ReFS 差异，以及 8.3 short name、ADS、trailing dots/spaces、reserved names、case-folding、`\\?\` normalization；
- 不支持或无法证明时 fail closed；R-2 证据门槛完成前不进入 WS-3 破坏性实现。

### 4.4 Linux Runner

- exact cgroup v2 identity、`populated=0` 和 `cgroup.procs` empty；
- cgroup admission/migration boundary 和 FD inheritance/dup/SCM_RIGHTS/IPC descriptor non-escape；
- descriptor-relative no-follow inventory/deletion、mount boundary、inode/device/hard-link 证据和 durable journal；
- kernel floor、`openat2` resolution constraints、支持的本地文件系统清单；未证明的 NFS/network filesystem 排除；
- 不支持或无法证明时 fail closed；R-2 证据门槛完成前不进入 WS-4 破坏性实现。

### 4.5 Repository/Git

- immutable `worktree_id` 与 AI-PM resource tuple 的关联；
- standalone clone / linked Worktree 拓扑、common Git directory、object database、refs、reflogs、alternates 的实际位置；
- tracked/staged/unstaged/untracked/ignored、nested repositories、submodules、LFS、local/unpushed commits、remote divergence；
- stash / `refs/stash` reflog、reflog-only/dangling objects、进行中的 merge/rebase/cherry-pick/revert/bisect 和 Worktree admin metadata；
- 未明确覆盖的 Git 内部状态或拓扑一律 Unknown ⇒ retain。

## 5. 唯一 Owner 确认记录模板

```text
审阅对象：
- 统一契约版本 / 精确 commit / blob：V0.1 / commit `5ae291595191a0b611f3433312a0feb937ebe9e3` / blob `cf0948678c2f7ab4c18c0869123452e1d8beac5e`
- DEV-REVIEW-023 与 V1.3.1 修订范围：

Owner disposition：ACCEPT | ACCEPT WITH CHANGES | REJECT

确认范围：
- OR-01…OR-09 是否保持原有技术语义：V0.1 声明保持不变；请确认 §11 列出的逻辑细化。
- AI-PM / SEM / Windows Runner / Linux Runner / Repository-Git 证据是否足以支持统一契约：
- 未解决的冲突与未知项：
- V1.3.1 精确文本批准状态：已于 2026-12-12 获 Owner 批准（blob `f9b794eee70b30f8a0b8626cf28002c702072ea7`）；本次仅确认统一跨仓库契约：
- V0.1 候选中新增的逻辑细化（资源注册/Provisioning、generation、overlap fencing、ID scope、envelope/stream sequence、atomic consume、read-only reconciliation）是否接受：\n- 尚未满足的平台能力/独立安全评审门槛：

明确不包含：
- 协议冻结（需单独决定）
- 代码/API/DB 实现授权
- 破坏性测试、主机操作或物理清理授权
- merge/release/deployment 授权

Owner 补充说明：
```

## 6. 统一确认与关闭条件

WS-0 统一 Owner 确认的精确审阅对象为 [V0.1 logical contract candidate](DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.1.md)，commit `5ae291595191a0b611f3433312a0feb937ebe9e3`，blob `cf0948678c2f7ab4c18c0869123452e1d8beac5e`。\n\nWS-0 可提交 Owner 作最终确认，须满足：

1. 五个技术边界均有精确版本和证据记录；不要求五名人员或五份签署。
2. OR-01…OR-09、DEV-TASK-013 生命周期决定、DEV-TASK-014 V1.3.1 和 DEV-REVIEW-023 的交叉语义已核对。
3. R-1、R-3…R-7 文本修订及 R-8…R-16 相关约束均有明确条款/后续证据映射。
4. OR-03 release-completion predicate、R-2 Windows/Linux capability evidence、manifest canonical encoding 和 independent security review 的未完成状态如实列明。
5. 唯一 Owner 对同一精确版本作出统一 disposition。

WS-0 统一确认不等于 protocol freeze。即使 Owner 接受该设计文本，也不自动授权实现、schema migration、破坏性测试、host operations、physical cleanup、PR merge、release 或 deployment。

## 7. 后续顺序

1. V1.3.1 精确文本已获 Owner 批准；R-1…R-16 / scenario 56–67 已纳入追踪。\n2. V0.1 已把 OR-01/02/05/06/07 的逻辑语义、身份/消息/排序/消费/恢复关系收敛为一个精确候选；新增逻辑细化仍需 Owner 明确确认。
2. 只读收集 AI-PM、SEM、Windows/Linux Runner 与 Repository/Git 的精确证据。
3. 分别准备 Windows 与 Linux 非破坏性 capability specification/probe 方案；不触碰真实工作区删除。
4. 完成后提交唯一 Owner 统一确认。
5. 后续独立安全审查、协议冻结及每个实现工作流均须按各自授权门槛推进。



## 8. Owner disposition of exact V1.3.1 text — 2026-12-12

Owner approved exact blob `f9b794eee70b30f8a0b8626cf28002c702072ea7` by explicit `go`. The bounded amendments R-1…R-16 and scenarios 56–67 are accepted as the updated design text. This is not yet the unified WS-0 cross-repository contract confirmation: exact AI-PM, SEM, Windows Runner, Linux Runner and Repository/Git evidence still needs consolidation. OR-01…OR-09 remain unchanged. Platform capability sign-off, independent security review, protocol freeze and implementation authorization remain separate.


## 9. V0.1 unified logical contract candidate — 2026-12-13

The exact review target is [DEV-PLAN-007-WS0 unified cross-repository logical contract candidate V0.1](DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.1.md), commit `5ae291595191a0b611f3433312a0feb937ebe9e3`, blob `cf0948678c2f7ab4c18c0869123452e1d8beac5e`.

The candidate consolidates OR-01/02/05/06/07 without changing their approved authority split. It adds explicit logical details for resource registration/provisioning, generation transitions, overlapping-scope exclusion, ID uniqueness/lifecycle, message envelope/producer stream, durable Inbox, atomic consume and read-only reconciliation. These refinements are presented for the Owner's unified confirmation; they are not yet approved and do not freeze wire serialization.

**Owner disposition requested:** ACCEPT / ACCEPT WITH CHANGES / REJECT for the exact V0.1 revision above. Confirmation does not authorize protocol freeze, implementation, schema/API changes, tests, host operations, physical cleanup, merge, release or deployment.
