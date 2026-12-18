# DEV-REVIEW-068-V0.5 — R1/R2 独立复审报告（简化单 Writer 锁 + move 双路径恢复）

- Review ID: DEV-REVIEW-068-V0.5-R1/R2-IND-RE
- 日期: 2026-12-18
- Parent Task: DEV-TASK-068（状态保持 **In Review**）
- 仓库/分支: `Idevance/dev-ai-om`，`main`
- 原始评审基线 HEAD: `c0bab94f476ea059d59183973d5abbe8d68caf6b`
- 评审目标: Candidate V0.5 @ blob `9540faf26009915649afd211cd3061dc45baf76d`（评审时路径 `docs/cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md`；2026-12-18 翻译波次将 `docs/cognition/` 重命名为 `docs/认知/`，现路径 `docs/认知/RoomKit-认知-服务-集成-契约-候选-V0.5.md`，blob 不变——两侧均已独立校验）
- 修复后 blob: `f99cdfe6b3a3ed2c8f187ee98682c38de2f06d18`
- Review Request: `docs/开发/评审/DEV-REVIEW-068-v0.5-RoomKit-认知-集成-契约-review-request-2026-12-18.md`（重命名前为 `docs/dev/reviews/DEV-REVIEW-068-v0.5-roomkit-cognition-integration-contract-review-request-2026-12-18.md`）
- **初判: PASS WITH CONDITIONS（blob `9540faf2`，3×MINOR）→ 最小修复 → 同一 Reviewer 定向复核 → 最终结论 PASS（blob `f99cdfe6`，条件全部解除）**

---

## 1. 编排与派发记录（执行会话）

- 派发依据：Owner 指令《DEV-TASK-068 V0.5 简化方案独立复审与修复》（2026-12-18）。授权范围：R1/R2 独立设计复审、findings 最小文档修复、复审报告归档、推送上述文档变更。不授权：源码/测试实现、数据库/API/MCP/部署变更、CUT wire freeze、实现 PR、Owner acceptance、合并、关闭 DEV-TASK-068。
- 派发前置（编排会话完成）：本地 main 快进至 `origin/main@c0bab94`；`git rev-parse` 双侧校验 Candidate blob = `9540faf26009915649afd211cd3061dc45baf76d`；加载 AGENTS.md、cognition README、loading policy、KB/PC/ProjC 三域索引、IV-COG-REWRITE-001 §16（含 §16.1.2–§16.1.3）、DEV-TASK-068（§14–§19）、V0.5 评审请求、Owner 范围修订、既往 V0.5/V0.3 独立评审结果与三份 fixer-side 验证记录（其中 quiescence-proof 验证已标记 Superseded，不作为现行要求）。
- Reviewer 派发：全新实例化的独立评审 agent（与本对话及既往作者/修复/评审会话无共享上下文），携带上下文包与确切引用（含强制阅读清单、blob 校验步骤、R1/R2 逐项核查项、严重级别定义、判定与报告结构要求），并明确禁止修改任何文件。
- 目标 blob 变更即停条款：已具备，未触发——评审全程目标 blob 未变。

## 2. Reviewer 身份与独立性

Reviewer 为全新实例化的 AI 评审 agent：

- 与 V0.5 候选作者会话、既往修复/修订会话、既往独立评审会话**均无共享对话上下文**；本复审仅依据仓库内容（确切 blob、治理/架构/任务/评审语料、git 对象级证据）。
- 候选作者自审与全部 fixer-side 验证记录仅作为"待核对的声明/历史"读取，不作为独立证据。
- Reviewer 自行披露的局限性（保留原文，见 Part B §2）：与既往会话同属一个 agent 平台族（无共享记忆/上下文，但工具链同源）；目标校验针对本地 HEAD 执行（未另行交叉校验 GitHub REST API）；未重新检查 congition 源码（R1/R2 范围内无新源码级声明；唯一的源码事实声明已由上一轮 V0.5 独立评审在相同 pinned baseline 独立核实，且 blob diff 证明该句自受审 blob `02c2e0b1` 以来未变）。
- Reviewer 全程未写入/修改任何文件（两次复审均验证）。

## 3. Part B — 独立复审报告（Reviewer 返回原文，逐字归档）

> 以下为 Reviewer 于 2026-12-18 返回的完整复审报告，除传输层 HTML 实体转义还原（`&lt;`/`&gt;`）外逐字保留。

# DEV-REVIEW-068-V0.5-R1/R2-IND-RE — Independent Design Re-Review Report

## 1. Header

| Item | Value |
|---|---|
| Repository | `Idevance/dev-ai-om` (local: `D:\projects\dev-ai-om`) |
| Branch | `main` |
| HEAD commit reviewed | `c0bab94f476ea059d59183973d5abbe8d68caf6b` |
| Review target | `docs/cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md` |
| Target blob | **`9540faf26009915649afd211cd3061dc45baf76d`** |
| Target verification | `git rev-parse HEAD` → `c0bab94f…`; `MSYS_NO_PATHCONV=1 git rev-parse HEAD:docs/cognition/ROOMKIT-…-V0.5.md` → `9540faf26009915649afd211cd3061dc45baf76d` (exact match, mandatory); `git status --porcelain` on the file → clean; additionally `git hash-object <working-tree file>` → `9540faf26009915649afd211cd3061dc45baf76d` (byte-identical) |
| Review ID | DEV-REVIEW-068-V0.5-R1/R2-IND-RE |
| Date | 2026-12-18 |
| Review scope | Owner-directed R1 simplification (single-Writer mechanism), retained R2 move two-path recovery constraints, and their compatibility with IV-COG-REWRITE-001 and the rest of the candidate. Prior full V0.5 question sets A–F are not re-litigated. |

## 2. Reviewer identity and independence statement

I am a newly instantiated AI review agent. I have no shared conversational context with the V0.5 candidate author, the prior fixer/revision sessions, or the prior independent review sessions. This review is based solely on repository content: the exact candidate blob `9540faf2…`, the governance/architecture/task/review corpus at HEAD `c0bab94f…`, and git object-level evidence. No file in the repository was modified by this review. The author self-review and all fixer-side verification records were read as claims/history to be checked, never as independent evidence.

Limitations I consider material to disclose:
- I run on the same agent platform family as prior review/fix sessions (no shared memory or context, but a common tooling lineage).
- Target verification was performed against the local repository at HEAD; I did not independently cross-check `origin/main` or the GitHub REST API (the dispatch's step zero requires the local HEAD/blob check, which passed exactly).
- I verified the pinned source baseline commit `Idevance/congition@ade66d5584856921bcddedcc451f46615bea211a` is reachable locally (`git cat-file -t` → commit; "Merge pull request #4 from Idevance/fix/roomkit-fs-v1-task-05-review-remediation"). I did not re-inspect congition source files, because the R1/R2 scope makes no new source-level claims. The only source-fact claim in the amended sections (§4: "cognition-fs permits unsynchronized sibling Workspace instances over the same root by design") was independently source-verified by the prior V0.5 independent review (facts S1–S3 at the same pinned baseline), and the blob diff proves that sentence is unchanged since the reviewed blob `02c2e0b1…`.
- The local congition working tree is at a later commit; it was not cited as evidence.

## 3. Materials actually read

Full reads (blob SHA-1 prefixes at HEAD `c0bab94f…`):

| Blob (16 hex) | File |
|---|---|
| `9540faf26009915649` | **Review target: V0.5 Candidate** (full, 305 lines; also diffed blob-to-blob against `02c2e0b1…` and against simplification commit `215445d`'s parent `e664c4e`) |
| `86c5bf3d76489a44` | `AGENTS.md` (repository rules; also provided in dispatch context) |
| `046618c61ee0a947` | `docs/cognition/README.md` |
| `c8b611cc7172a457` | `docs/cognition/loading-policy.md` |
| `c76324058b58e1ad` | `docs/cognition/kb.md` |
| `9fd965619e9c0a8f` | `docs/cognition/product-cognition.md` |
| `7443e00ccb4acfce` | `docs/cognition/project-cognition.md` |
| `a03f5b36bf2a14eb` | `KB-PC-PROJC-INDEPENDENT-REWRITE-ARCHITECTURE-BASELINE-V1.md` (IV-COG-REWRITE-001, full, incl. §16, §16.1.1–§16.1.7, §16.2, §17) |
| `acf056e7bb9580e0` | `docs/dev/tasks/DEV-TASK-068-…-contract-design.md` (full, incl. §14–§19 history) |
| `de61430daec7f8a1` | `docs/dev/tasks/DEV-TASK-068-V0.5-owner-scope-amendment-2026-12-18.md` |
| `22fd6ffaf15992f6` | `docs/dev/reviews/DEV-REVIEW-068-v0.5-…-review-request-2026-12-18.md` (updated for simplified R1; §4.G questions used) |
| `7dd6092571df8e71` | `docs/dev/reviews/DEV-REVIEW-068-v0.5-…-author-self-review-2026-12-18.md` (claims only, not evidence) |
| `e7d6c41259869ac2` | `result/DEV-TASK-068/DEV-REVIEW-068-V0.3-independent-review-result-2026-12-18.md` (historical; C1–C4, V3-01…06) |
| `e2586caaa601ebe3` | `result/DEV-TASK-068/DEV-REVIEW-068-V0.5-independent-review-result-2026-12-18.md` (prior IND review at blob `02c2e0b1…`; findings V5-01…V5-08, conditions C1–C8) |
| `437f3d0224e19aa8` | `result/DEV-TASK-068/DEV-REVIEW-068-V0.5-amendment-verification-2026-12-18.md` (fixer-side) |
| `782d16145d7893ef` | `result/DEV-TASK-068/DEV-REVIEW-068-V0.5-r1-r2-revision-verification-2026-12-18.md` (fixer-side) |
| `35fe5a3d9153d663` | `result/DEV-TASK-068/DEV-REVIEW-068-V0.5-r1-r2-followup-revision-verification-2026-12-18.md` (fixer-side) |
| `04238f621e7f3a40` | `result/DEV-TASK-068/DEV-REVIEW-068-V0.5-r1-r2-quiescence-proof-verification-2026-12-18.md` (**SUPERSEDED historical evidence**; header explicitly marks its WriterQuiesced/guard/generation/watermark content as removed by Owner direction — not treated as a current requirement) |
| `549fbbae9fd12fd9` | `result/DEV-TASK-068/README.md` (index) |

Targeted / object-level reads:
- `protocol/CUT-PROTOCOL-BASELINE-V1.md` @ `8ad09c7ef5445565` — targeted sections (immutable CUT lifecycle §3, submission/idempotency §6, duplicate-callback handling §9) to confirm the candidate does not alter CUT semantics; the blob diff `02c2e0b1→9540faf2` additionally proves no CUT-facing sentence of the candidate changed since the prior reviewed blob.
- Historical candidates: `ROOMKIT-…-V0.3.md` @ `75d81f40fab70ae0` and `ROOMKIT-…-V0.4.md` @ `71e4994d4850461a` (blob-level verification + disposition via the two prior independent reviews; not re-read in full — not needed for R1/R2 scope).
- Superseded candidate blob `6a3848e66b44ac17` (quiescence-proof amendment state) — section-structure check confirming it also had no §18 (see Finding F-2).
- Git object evidence: candidate revision history (`215445d` "simplify V0.5 writer ownership to OS lock" and its predecessors), full blob-to-blob diff `02c2e0b1…→9540faf2…` (+49/−8), and the exact per-commit diff of the simplification commit.
- `Idevance/congition@ade66d5584856921bcddedcc451f46615bea211a` — commit type/reachability verified only.

Not read (disclosed): RoomKit Task 00–05 taskbooks under `docs/cognition/implementation/` (optional per dispatch; no new source-level claims arise in R1/R2 scope), V0.1/V0.2 candidates and their reviews, KB-V1-DESIGN-BASELINE / PC-V1 candidate / ProjC governance baseline (their governing conclusions were consumed through the prior V0.5 independent review and are not affected by the R1/R2 scope), protocol registry/catalog pages. None of these omissions affects any conclusion below.

## 4. R1 item-by-item results — Writer exclusivity and lifecycle

Relevant text: §2.1 operating-assumption bullets (lines 47–53), §6 first paragraph (line 119), §12(19) (line 276), §13 simplification note (line 293).

| # | Required property | Verdict | Evidence in candidate |
|---|---|---|---|
| R1-1 | Exactly one OS-managed exclusive lock per product directory as the sole mutual-exclusion mechanism | **PASS** | §2.1: exclusion "physically enforced through a genuine operating-system-managed exclusive resource — for example, an exclusive OS-level file lock held open by the Writer process — not through the mere existence or absence of a lock file or any other on-disk marker"; "Writer ownership is the held OS resource itself". §6: "The OS exclusive lock defined in §2.1 prevents a second process from writing the same product directory." One directory per product (§2.1/§3), so one lock per product directory. |
| R1-2 | Writer holds the OS lock handle for its entire process lifetime | **PASS** | §2.1 bullet: "The OS exclusive lock handle is held for the Writer's entire lifetime. The handle is kept by the Writer runtime and is not exposed to mutation code or closed by unrelated code paths." Acquisition precedes any journal write or write-capable Workspace open. §6/§12(19) repeat it. (Bullets 1–2 of §2.1 duplicate the lifetime sentence; harmless.) |
| R1-3 | Second Writer that cannot acquire the lock must refuse to write; no bypass | **PASS** | §12(19): "A duplicate launch of the product runtime fails to acquire the OS exclusive lock and refuses to write." §2.1: lock-file existence, PID checks and timeouts are explicitly disqualified as substitutes; "Every write operation runs only while the Writer holds that lock"; Workspace open occurs only after lock acquisition (§2.1), closing the side-door of writing through a second Workspace. §9 retains "product Writer already active" as an error class. No alternate write path exists in the design. |
| R1-4 | Orderly shutdown: stop accepting → wait current operation → journal completion evidence durable → only then release lock | **PASS** (one wording gap → Finding F-3) | §2.1: "Orderly shutdown stops accepting new requests, waits for the current operation to finish, ensures its required journal completion record is durable, and then releases the OS lock"; "The Writer does not begin a new operation after shutdown starts"; "The design does not add a separate shutdown journal record or a second shutdown-only capability." §6 and §12(19) repeat the identical ordering. Release is strictly last; no normative window exists for the journaled-operation path. Residual wording gap: "current operation" (§6 terminology = mutation operation) does not explicitly cover an in-flight Git staging/commit sequence (§7), which is CUT-level, not an operation — see Finding F-3; consequences are bounded by existing fail-closed recovery (§7 step 5, §8, §9), so this is a wording issue, not a safety hole. |
| R1-5 | After crash the OS releases the lock; replacement must acquire first, then run journal recovery | **PASS** | §2.1: "If the Writer process crashes, the operating system releases its lock. A replacement Writer must first acquire the same OS exclusive lock, then run the existing journal recovery rules before accepting new requests." §6 same. Ordering (acquire-before-recover, recover-before-admit) is correct and consistent with §6's recovery rules and §12(19). |
| R1-6 | No added WriterQuiesced record, shutdown-finalization guard, Writer generation, final sequence binding, or completion watermark | **PASS** | §6: "No separate quiescence record, finalization guard, Writer generation or completion watermark is required." §12(19): "No separate shutdown record, finalization guard, Writer generation or completion watermark is required." §13 names all five removed mechanisms as "not V1 requirements". A grep of the full blob confirms the normative sections (§1–§12) contain no positive use of any removed mechanism; positive descriptions survive only in §13/§14 provenance (see Finding F-1). |

### Specific scrutiny points (per dispatch §5)

**(a) Are the stated OS-lock semantics actually achievable, or merely asserted?** Adequately characterized for the design stage. The candidate does not leave the primitive undefined-and-asserted: it (i) names the class of primitive (genuine OS-managed exclusive resource, e.g., an exclusive OS-level file lock held open by the process), (ii) states the observable lifecycle properties the primitive must supply (crash ⇒ OS releases; second Writer fails to acquire while held ⇒ single non-stealable holder; ownership is testable ⇒ "If the Writer detects that it no longer holds the lock…"), and (iii) imposes a normative selection constraint: "The implementation must choose an OS lock primitive whose ownership and release behavior supports this process-lifetime rule" (§2.1), backed by §12(19) fault-injection evidence (duplicate launch, lifetime hold, drain-then-release, crash release, loss handling). These properties are satisfiable with standard host-local primitives (e.g., `flock`/`LockFileEx`-family exclusive locks, which release on process exit, admit a single holder, cannot be stolen while held, and support holder-side re-verification). This is a proper design-level characterization with the concrete primitive correctly left to implementation design.

**(b) Any window during orderly shutdown where the lock is released before writes/journal persistence complete?** None in the normative ordering: release is the final step, strictly after the current operation's journal completion evidence is durable, and no new operation may begin after shutdown starts (§2.1, §6, §12(19) all aligned). The one uncovered case is an in-flight Git staging/commit sequence (not a §6 "operation"); releasing mid-Git-sequence would leave a stale isolated index / possibly half-created commit, but §7 step 5 (pre-existing staged content rejected), §8 (interrupted non-accepted CUT reconciled from journal), and §9 (commit recovery by exact identity, no-match ⇒ verified retry) contain it fail-closed. Recorded as Finding F-3 (MINOR wording).

**(c) Crash → release → replacement-recovery ordering sound?** Yes. A free lock after a crash can only mean the previous process died (under a primitive satisfying the §2.1 selection constraint); acquisition-before-recovery serializes recovery against any live holder; recovery reconciles the oldest unfinished operation with exact pre/postcondition predicates and fails closed on ambiguity before admitting requests (§6). The orderly-release path is equally safe because release only happens after drain. §12(19) requires this as fault-injected evidence.

**(d) "Unexpected lock loss while the prior process is still alive" — implementable without the removed machinery?** Yes, with one precision gap. Under a primitive satisfying §2.1, a free lock with a live prior Writer is reachable only through an anomaly (holder-side handle loss, primitive/platform quirk, or bug) — precisely the case this paragraph exists for, and the candidate correctly treats it as defensive. The stated rule — the loss-affected process stops starting operations and fail-closes, must exit, and recovery waits until it has exited (§2.1, §6, §12(19)) — is implementable without WriterQuiesced/generation/watermark machinery: the replacement, holding the lock, runs recovery only after positive host-local evidence that the prior process has exited (ordinary process-supervision / OS termination observation), and remains blocked (adjudication) if exit cannot be established; concurrently, even a premature recovery attempt cannot silently corrupt content because the live prior Writer's effects surface as ambiguous/unexpected state under §6's exact predicates and §7's base-relative diff checks → recovery_blocked / commit refused. The residual theoretical hazard — a prior Writer that loses the lock, never notices, and keeps writing while a replacement operates — cannot be excluded by any non-fencing design and is explicitly out of Owner V1 scope (§2.2 defers fencing). What the candidate has *not* stated is the means of observing prior-process exit; as written, the "recovery waits" rule is a policy without a stated verification mechanism, and an implementer could satisfy it with a bare timeout that §2.1 itself disqualifies as a lock substitute. Per the dispatch instruction this is classified as a bounded implementation constraint recorded as a MINOR finding (F-3), not a new protocol.

**(e) Residual problems solvable without a new protocol?** Yes — all three findings are documentation-precision fixes; none requires a new mechanism.

## 5. R2 item-by-item results — move two-path recovery constraints

Relevant text: §8 move paragraph and closing pre-image verification paragraph (lines 197, 199), §6 move idempotency predicate (line 143), §12(21) (line 278), §7 step 4 (line 161).

| # | Required property | Verdict | Evidence in candidate |
|---|---|---|---|
| R2-1 | Destination already existing before the CUT (present in recorded synchronization base) ⇒ move invalid/rejected, never overwritten | **PASS** | §8: "A destination already present at the synchronization base also makes the move invalid." §12(21): "A base-existing destination or a destination created earlier in the same CUT rejects the move." §8 further requires destination path-absence at the move boundary as the destination pre-image. |
| R2-2 | Destination created by an earlier operation in the same CUT handled by an explicit rejection rule, not confused with the original missing-path case | **PASS** | §8: "if a prior operation in the same CUT created it, the journal proves it exists and the move must be rejected rather than overwrite it." §12(21) repeats the rejection. The base-absence case and the same-CUT-created case are stated as distinct branches with distinct dispositions (recorded base-absence is a legitimate pre-image for the *source* analysis; a same-CUT-created destination rejects the move). |
| R2-3 | Only the exact before-state or exact after-state accepted during recovery | **PASS** | §8: "Before recovery, classify only the exact recorded before-pair (source present with expected digest, destination absent) or exact after-pair (source absent, destination present with expected digest)". §6 move predicate: "the source/destination pair must match one of the exact recorded before/after states". §12(21) matches. |
| R2-4 | Any other state fail-closed / recovery_blocked (both-present, both-absent, unexpected object type, conflicting destination content) | **PASS** | §8 enumerates exactly these: "any other pair, including both-present, both-absent, unexpected object type or conflicting destination content, is ambiguous and enters recovery_blocked." §12(21): "Any other source/destination pair enters recovery_blocked." §6 lists both-present/both-absent/conflicting-destination (§8 is a strict superset; no contradiction). |
| R2-5 | Consistency with IV-COG-REWRITE-001 §16.1.2 and §16.1.3 | **PASS** | §16.1.2 move policy: "Available only where document reorganization requires it; source revision required and destination must not already exist" — the candidate's destination-must-be-absent-at-boundary plus base-existing/same-CUT-created rejection is a faithful, stricter refinement; source revision/precondition evidence flows through §5 envelopes (expected precondition including content digest) and the §8 digest-verified pre-image rules. §16.1.3: "move does not overwrite an existing destination. A move is represented as a source removal and destination creation in Git diff" — matched by §8's post-image (source-absent + destination-present with expected digest) and §7 step 4's staged verification ("for move, the source path is absent and the destination blob digest equals the journal completion digest"). |
| R2-6 | No fuzzy partial matching, no speculative recovery, no guessing | **PASS** | §8 closing paragraph: exact-match-or-blocked before any recovery action; "Recovery must never guess, silently overwrite, automatically substitute another version as the pre-image, or rewrite Git history. Do not use an unqualified checkout/reset or infer a pre-image from the current working tree." §12(21) repeats the prohibitions. Same-CUT source provenance is bounded to the earlier operation's digest-verified journal post-image — not speculative. |

R2 was unchanged by the simplification (verified in the blob diff: §8/§12(21) move content is identical before and after commit `215445d`), and it correctly matches the retained task-history requirements (DEV-TASK-068 §17 R2, §19 "R2 move two-path before/after-state requirements remain unchanged").

## 6. Compatibility check with IV-COG-REWRITE-001 and the rest of the candidate

- **§16 V1 operating-model note:** the simplified R1 (one process-lifetime OS exclusive lock, sequential FIFO, no distributed residue) is exactly the operating model the note names for V1. §2.1's host-local sentence ("does not introduce cross-host locks, distributed locks, fencing, Writer election or automatic takeover") and the unchanged §2.2 exclusion list confirm no distributed machinery returned. Grep of the whole blob found no distributed requirement in normative sections.
- **§16.1.2 / §16.1.3:** verified above (R2-5). The C8 V1 note is present in the baseline (§16, before §16.1).
- **§4 (cognition-fs boundary and per-process single Workspace):** the C2 rule ("exactly one write-capable Workspace instance … second write-capable open must be rejected by the service layer") is present and consistent with the lock ordering (Workspace open only after lock acquisition). The §4 source-fact claim is unchanged from the independently verified blob.
- **§5–§9:** envelope, journal write-ahead sequence, per-kind predicates (C3), duplicate-operation integrity rule (C7), recovery allowlist (C6), recorded synchronization base (C5), per-kind staged verification and commit identity binding (C4) — all present and internally consistent with the R1 lock lifecycle (lock acquisition precedes journal/Workspace use; recovery uses the journal allowlist) and with R2's pre-image sourcing.
- **§8 CUT lifecycle vs CUT Protocol V1:** immutable accepted CUT, correction via new CUT, same-ID/same-payload idempotency and same-ID/different-payload conflict, terminal-accepted-after-commit-evidence ordering, duplicate-callback idempotency — all consistent with CUT-PROTOCOL-BASELINE-V1 §3/§6/§8/§9; the R1/R2 scope introduced no CUT wire or semantic change (verified textually and via the blob diff).
- **§10/§11:** alternatives and open decisions unchanged in substance; no distributed backend or protocol freeze selected. §11 does not list the OS lock primitive choice as an open decision (see Observation O-1); §2.1's selection-constraint sentence is the operative requirement.
- **§12:** items (19)–(22) match the simplified R1, the C2 rule, retained R2, and commit-identity recovery respectively; no leftover quiescence/guard fault-injection requirements remain in §12 (verified by full-text grep and the simplification diff).
- **Header/status lines:** consistent with the simplification (§Header and §14 final status line both state the current R1 rule and pending re-review/acceptance).
- **Prior-review conditions (traceability, not re-review):** C1 is present in simplified form (§2.1/§6/§12(19)), C2 in §4, C3 in §6/§7, C4 in §7(6), C5 in §7, C6 in §6/§8, C7 in §6, §12(19)–(22) added — verified in the `02c2e0b1→9540faf2` diff. The prior findings V5-01…V5-07 remain discharged in the current blob; the simplification does not reopen any of them.

**Material inconsistencies caused by the simplification itself** (the dispatch-directed check): found exactly two, both in the historical provenance sections — Finding F-1 (unmarked superseded R1 machinery descriptions in §14) and Finding F-2 (dangling "§18" reference in §13). The normative sections themselves (§2.1/§6/§12(19)/§8/§12(21)) are mutually consistent and clean of removed machinery.

## 7. Findings

No BLOCKER and no MAJOR findings.

| ID | Severity | Location (candidate blob `9540faf2…`) | Problem | Impact | Minimal fix |
|---|---|---|---|---|---|
| F-1 | MINOR | §14 provenance paragraphs — "post-review amendment (conditions C1–C7)" (line 299) and "R1/R2 targeted revision" (line 301) | These two paragraphs describe R1 in now-superseded, normative-sounding terms — "operation-scoped guards atomically acquired through an encapsulated ownership controller", "orderly shutdown closes the guard gate", "a replacement Writer must establish orderly quiescence or independently proven prior-process termination", "No check/use gap or premature release is permitted", "restart termination gate and stale-process rejection" — but, unlike the following quiescence-proof paragraph (line 303), they carry **no supersession marker**. The §13 removal list names WriterQuiesced/shutdown-finalization guard/generation/sequence-binding/watermark but does not name the operation-scoped guard / ownership-controller / guard-gate machinery. Vocabulary also diverges from current §2.1/§6 ("ownership token" vs "OS exclusive lock"). | A reader of §14 could treat the guard/quiescence machinery as current requirements, directly contradicting §6's "No separate quiescence record, finalization guard…" and the Owner's simplification decision — the exact misread this simplification was meant to eliminate. Core safety properties of the current design are unaffected. | In the §14 R1/R2 paragraph and the §14 C1–C7 paragraph, qualify the R1 descriptions as historical, e.g., append "(R1 description superseded by the Owner-directed R1 simplification — see §13; only the R2 content remains current)" — mirroring the marker already applied to line 303. No normative-text change. |
| F-2 | MINOR | §13 simplification note (line 293): "This supersedes the §18 quiescence-proof amendment…" | Unqualified "§18" reference. The candidate itself has sections 1–14 only (verified in the current blob and in the superseded blob `6a3848e6…`); the referenced amendment is DEV-TASK-068 task-document §18, and the candidate's own record of it is in §14 (line 303). | Dangling cross-reference; a reader looking for §18 inside the candidate finds nothing. Documentation precision only. | Change to "This supersedes the DEV-TASK-068 §18 quiescence-proof amendment (recorded in §14 below) and its corresponding R1 review questions." |
| F-3 | MINOR | §2.1 loss bullet (line 52), §2.1/§6 orderly-shutdown bullets (lines 50, 119), §12(19) (line 276) | Two precision gaps in the R1 lifecycle wording: (i) the rule "the prior process must exit before recovery is allowed / recovery waits until it has exited" states no means by which the replacement establishes prior-process exit; an implementer could satisfy it with a bare timeout, although §2.1 disqualifies timeouts as lock substitutes; (ii) "waits for the current operation to finish" does not explicitly cover an in-flight Git staging/commit sequence (§7), which is CUT-level rather than a §6 "operation" — releasing the lock mid-Git-sequence is not normatively excluded. Both cases remain bounded by existing fail-closed recovery (§6 exact predicates → recovery_blocked; §7 step 5 stale-staging rejection; §8 interrupted-CUT reconciliation; §9 identity-based commit recovery), so no core safety property is broken. | The unexpected-loss recovery-gate rule is not yet verifiable as written, and the shutdown drain boundary is ambiguous for the Git phase; worst realistic outcome is fail-closed blocking/adjudication, not silent corruption — but the ambiguity invites divergent implementations. | (i) Add one clause to the §2.1 loss bullet: recovery proceeds only on positive host-local evidence of prior-process exit (e.g., process-supervision/OS termination observation) and otherwise remains blocked for adjudication. (ii) Add one clause to §2.1/§12(19): an in-flight Git staging/commit step of the current CUT is part of the orderly-shutdown drain (mid-commit interruption remains handled by §9). No new mechanism, record or protocol. |

Observations (no change required):

| ID | Severity | Location | Note |
|---|---|---|---|
| O-1 | OBSERVATION | §11 open decisions | The OS lock primitive selection (and its per-platform ownership-loss detection behavior) is bound normatively by §2.1's selection-constraint sentence and testable via §12(19), but §11 does not list it among open decisions; a one-line §11 entry would make the register complete. Not blocking. |
| O-2 | OBSERVATION | §2.1 bullets 1–2 | The lifetime-holding sentence is stated twice in adjacent bullets; harmless duplication, may be collapsed opportunistically. |

## 8. Final verdict

**PASS WITH CONDITIONS.**

Reasoning:
1. **The Owner-directed R1 simplification is faithfully and completely executed.** The simplified mechanism is exactly what DEV-TASK-068 §19 and the review request §4.G.1 specify: one OS-managed exclusive lock per product directory, held for the Writer's process lifetime; duplicate launch fails acquisition and refuses to write; orderly shutdown drains with release strictly last; crash → OS release → replacement acquires before recovery; unexpected loss → stop, exit, recovery waits for exit; and all five removed mechanisms are explicitly named as non-requirements in the normative sections. No distributed residue and no removed-machinery requirement survives in §1–§12.
2. **The R1 lifecycle rules are achievable with real OS primitives.** The candidate characterizes the required primitive properties (release-on-process-exit, single non-stealable holder, holder-testable ownership) and normatively requires an implementation choice that supports them, with §12(19) fault-injection to prove it. The lock cannot be released before journal completion evidence is durable in the orderly path, and the crash→acquire→recover ordering is sound.
3. **The unexpected-lock-loss rule is implementable without the removed machinery** — via ordinary host-local process-supervision/OS termination evidence plus fail-closed blocked recovery — but the observation mechanism is not yet stated (F-3), which I record as a bounded implementation constraint, per the dispatch, rather than demanding a new protocol.
4. **R2 is correctly and completely retained** with exact before/after pair classification, explicit rejection of base-existing and same-CUT-created destinations, and fail-closed treatment of every other pair, consistent with §16.1.2–§16.1.3.
5. **The conditions are three MINOR documentation-precision fixes** (F-1 supersession markers in §14, F-2 dangling §18 reference, F-3 drain/exit-evidence wording). They are candidate-text clarifications only: no mechanism, scope, protocol, or Owner-decision change, and they do not reopen any settled scope decision or any prior-review condition.

## 9. Unresolved open questions (bounded, for the implementation-design Task — none blocks this verdict)

1. Concrete OS lock primitive and per-platform ownership-loss detection semantics (e.g., holder-side re-verification behavior differs between `flock`-style and `fcntl`-style locks; Windows handle-based locking) — must satisfy §2.1's selection constraint and §12(19) fault-injection. (O-1 suggests listing it in §11.)
2. The concrete host-local mechanism for establishing prior-process exit before recovery proceeds (process supervision / OS termination evidence), fail-closed if not establishable — per F-3(i).
3. The exact drain boundary for the Git staging/commit phase during orderly shutdown — per F-3(ii).
4. Owner decisions already correctly open in §11 (journal backend, digest algorithm, adjudicator, backup/restore, etc.) remain open and were not re-litigated.

## 10. Closing statement

This review is an independent design review of candidate documentation only. It does **not** authorize implementation in `Idevance/congition` or any repository, does **not** constitute Owner acceptance of Candidate V0.5, does **not** authorize merge or any mainline change, does **not** freeze or promote CUT Protocol V1, does **not** select a database or deployment, and does **not** close DEV-TASK-068, which remains **In Review** with Candidate V0.5 at blob `9540faf26009915649afd211cd3061dc45baf76d` in **DRAFT / pending Owner acceptance** status. No file was written or modified by this review.

*— End of Part B（独立复审报告原文）—*

## 4. Part C — 修复记录（执行会话，非独立评审）

按派发指令 §7：独立 Reviewer 先提交评审结果（Part B）；修复由执行会话以最小范围实施；再由**同一**独立 Reviewer 定向复核（Part D）。执行会话不是候选原作者，亦不将自身验证呈现为独立评审结论。

| Finding | 位置（blob `9540faf2`） | 最小修复内容 | 落点 |
|---|---|---|---|
| F-1 | §14 "post-review amendment (C1–C7)" 段与 "R1/R2 targeted revision" 段 | 各追加一条 supersession 限定语，声明该段中 R1 机制措辞（C1 token 措辞 / operation-scoped guard 措辞）为历史记录、已被 §13 的 Owner R1 简化取代，同时明确仍现行有效的部分（C2–C7 内容 / R2 move 双路径内容） | 两个 §14 段落各 +1 句 |
| F-2 | §13 简化说明 | "This supersedes the §18 quiescence-proof amendment…" → "This supersedes the **DEV-TASK-068 §18** quiescence-proof amendment **(recorded in §14 below)** and its corresponding R1 review questions; it does not authorize implementation." | §13 一句 |
| F-3(i) | §2.1 意外锁丢失 bullet；§6 对应句；§12(19) | 恢复前提须以 **positive host-local process-supervision or OS termination evidence** 确立 prior-process exit（**never a timeout**）；无法确立时 recovery 保持 blocked 交由 adjudication | §2.1 +1 句、§6 改写半句、§12(19) 对齐 |
| F-3(ii) | §2.1 orderly-shutdown bullet；§6 shutdown 句；§12(19) | 明确 **an in-flight Git staging/commit step of the current CUT is part of this drain**（staging/commit 序列在途期间不释放锁；中断的 commit 仍由 §9 commit-recovery 规则处理） | 三处各 +1 短语/短句 |
| O-1 / O-2 | §11 / §2.1 | OBSERVATION，不要求修改——**未应用**（遵从 OBSERVATION 语义，不借修复扩大范围） | 无 |

- 修复范围核验：仅文档精度；无机制、范围、协议或 Owner 决策变化；R2 内容零改动。
- 修复提交：`17fa45157e12f31d828054ad2a3880318fa331a3`（预重命名路径，候选 blob `9540faf2` → `f99cdfe6b3a3ed2c8f187ee98682c38de2f06d18`）。
- **路径重定位说明**：修复提交落盘后、推送前，2026-12-18 翻译波次在 `origin/main` 上将 `docs/cognition/` 等路径重命名为中文（Candidate 内容 blob 不变，仍为 `9540faf2`）。为保持主线唯一权威，修复内容以字节级相同内容（blob 仍为 `f99cdfe6`）在现路径 `docs/认知/RoomKit-认知-服务-集成-契约-候选-V0.5.md` 重新落盘为提交 `b3651f19`。`17fa451` 保留在本地 main 历史中作为修复出处的 provenance。
- 本地 main 当前因翻译会话的未推送提交（`cf3b439`）与重命名波次处于分叉状态；该分叉的调和属翻译工作流，不影响本次评审在 `origin/main` 上的落盘。

## 5. Part D — 定向复审（同一 Reviewer 返回原文，逐字归档）

> 以下为 Reviewer 于 2026-12-18 返回的针对性复审记录，除传输层 HTML 实体转义还原（`&lt;`/`&gt;`）外逐字保留。

# DEV-REVIEW-068-V0.5-R1/R2-IND-RE — Part D: 修复针对性复审 (DEV-TASK-068)

## D.1 头部信息 — 已验证内容及使用的命令

| 项目 | 值 |
|---|---|
| 仓库 / 分支 | `Idevance/dev-ai-om`, `main` |
| 本次复审时的 HEAD | `17fa45157e12f31d828054ad2a3880318fa331a3` (修复提交；父级 `cf3b439` 如宣称一致；`cf3b439` 的父级 `c0bab94f…` 是原始复审时的 HEAD) |
| 已复审的原始 blob | `9540faf26009915649afd211cd3061dc45baf76d` (HEAD `c0bab94f…`) |
| **修复后的候选 blob** | **`f99cdfe6b3a3ed2c8f187ee98682c38de2f06d18`** |
| Blob 验证 | `MSYS_NO_PATHCONV=1 git -C D:/projects/dev-ai-om rev-parse 17fa451:docs/cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md` → `f99cdfe6b3a3ed2c8f187ee98682c38de2f06d18` — **与宣称完全一致**。同时已验证：中间提交 `cf3b439` (根文档中文翻译) 仍持有 blob `9540faf2` (即，修复是一个单提交变更 `9540faf2 → f99cdfe6`)；工作树 `git hash-object` = `f99cdfe6…`, `git status --porcelain` 干净。 |
| Diff 检查 | 完整 blob 到 blob diff `9540faf2 → f99cdfe6` (通过 `git diff <blob> <blob>`；修复提交 `git show 17fa451` 等效)。变更清单：头部状态行；§2.1 有序关闭要点和丢失要点；§6 第一段；§12(19)；§13 简化说明 (一个句子)；§14 C1–C7 段落和 §14 R1/R2 段落 (各追加了一个限定词)；新增 §14 复审来源段落；§14 最终状态行。**无其他变更** — §1–§5, §7–§11, §12(20)–(22), §8 (R2) 未动 (抽样检查确认："A destination already present at the synchronization base also makes the move invalid"在两个 blob 中均出现且仅出现一次；不存在 §8/§12(21) 的差异块)。 |
| 只读合规性 | 本次复审未写入或修改任何文件。 |

## D.2 各项发现的处置情况

**F-1 (§14 未标记为已废弃的 R1 机制措辞) — 已解决。**
追加了两条限定词，内容完全符合建议的最小修复方案：
- §14 C1–C7 段落："The R1 (C1) mechanism wording in this paragraph is historical: the Owner-directed R1 simplification (§13) replaced it with the current process-lifetime OS exclusive lock rule; the C2–C7 content described here remains current."
- §14 R1/R2 段落："The R1 operation-scoped-guard wording in this paragraph is historical: the Owner-directed R1 simplification (§13) replaced it with the current process-lifetime OS exclusive lock rule; the R2 move two-path content remains current."
这两条限定词均准确无误（已对照 blob 验证：C2–C7 内容和 R2 内容是当前的；§13 是当前的规则）。之前表述为有效规范的 guard/quiescence 措辞现在已被明确标记为历史记录。我之前指出的误读风险已消除。非阻塞性瑕疵：该限定词将措辞归因于简化说明，而完整的替代链是 C1 → R1/R2 修订 → quiescence 修订 → 简化；周围的按时间顺序排列的段落已经记录了这些步骤，因此并不误导。

**F-2 (§13 悬空的 "§18" 引用) — 已解决。**
§13 现在内容为："This supersedes the DEV-TASK-068 §18 quiescence-proof amendment (recorded in §14 below) and its corresponding R1 review questions; it does not authorize implementation." — 完全符合建议的最小修复方案。DEV-TASK-068 §18 是被引用的 "V0.5 R1 orderly-quiescence proof amendment"，且已提供了指向该候选版本自身 §14 记录的指针。悬空引用已消除。

**F-3 (退出证据机制 + Git 阶段排空覆盖) — 已解决。**
- (i) §2.1 丢失要点现在要求：通过"positive host-local process-supervision or OS termination evidence — never through a timeout"建立先前进程的退出，并且"If prior-process exit cannot be established, recovery remains blocked for adjudication." §6（"waits until that exit is established by positive host-local process-supervision or OS termination evidence and otherwise remains blocked for adjudication"）和 §12(19)（"established by positive host-local process-supervision or OS termination evidence (never a timeout) and otherwise blocked for adjudication"）保持一致。没有引入新的协议、记录或机制 — 已删除的机制保持删除状态（保留了 §6 的否定句子"No separate quiescence record, finalization guard, Writer generation or completion watermark is required"；在新的 blob 中已验证），且该证据与 §2.1 中取消超时资格的规定不矛盾（超时/PID 检查仍被取消作为*所有权*替代方案；终止观察是一种独特的、辅助性的恢复网关证据）。
- (ii) §2.1 有序关闭要点现在内容为："An in-flight Git staging/commit step of the current CUT is part of this drain; the lock is not released while a staging/commit sequence is in flight, and an interrupted commit remains handled by the §9 commit-recovery rules." §6 和 §12(19) 中的破折号条款保持一致。与 §7 的隔离暂存和 §9 基于身份的提交恢复一致。排空边界的歧义已关闭。所有三个位置均已验证（新的 blob 第 50, 119, 276 行）。

## D.3 新问题检查

Diff 没有在发现的位置之外引入任何矛盾、歧义、范围变更或规范性偏差：
- R2 内容未动（声明已验证）；无分布式机制；§2.2 的排除项未动；移除的机制未在任何地方重新引入。
- 头部和 §14 状态行准确更新且未过度声明：状态仍为 **DRAFT**，"not approved for implementation"保留，且原始复审判定（PASS WITH CONDITIONS，三个 MINOR 发现，O-1/O-2 未应用）被如实记录 — 对照原始复审报告已验证。
- 新的 §14 复审来源段落准确记录了 blob `9540faf2`, HEAD `c0bab94f`, 判定，发现 F-1/F-2/F-3，O-1/O-2 处置情况，且仅文档精确修复范围 — 全部对照实际复审内容已验证。

一个**新的、非阻塞的观察结果 (N-1)**：新的 §14 段落链接到 `../../result/DEV-TASK-068/DEV-REVIEW-068-V0.5-R1-R2-INDEPENDENT-REVIEW-2026-12-18.md`，该文件尚不存在（已通过目录列表验证 — 修复者将其披露为"即将发布"）。只要完整报告（包括本 D 部分）未存档到该特定路径，它就是一个悬空的相对链接。必须在 Owner 验收之前通过已批准的仅主线工作流作为证据存档步骤解决；这不是此判定的一项条件。

## D.4 最终判定

**PASS WITH CONDITIONS 的条件已全部满足 — 针对候选 blob `f99cdfe6b3a3ed2c8f187ee98682c38de2f06d18` 的最终判定：PASS。** 所有三个 MINOR 发现（F-1, F-2, F-3）均已通过符合原始复审意图的最小文本变更得到解决；此修复引入了除一个已披露的非阻塞前瞻链接 (N-1) 之外的新问题，该链接通过报告存档来满足。候选版本仍为 **DRAFT**；Owner 验收仍是一项独立的未决决定。

本次复审不授权实现，不构成 Owner 验收，不授权合并，也不会关闭 DEV-TASK-068。

*— End of Part D（定向复审原文）—*

## 6. 最终结论与开放问题

**最终结论：PASS**（针对候选 blob `f99cdfe6b3a3ed2c8f187ee98682c38de2f06d18`；初判 PASS WITH CONDITIONS 的全部条件已解除并经同一独立 Reviewer 定向复核确认）。

- **R1（简化单 Writer 锁）**：每产品目录一个 OS-managed 独占锁、句柄进程生命周期持有、重复启动拒绝写入、orderly shutdown 严格"停收→等当前操作→journal completion durable→释放"、崩溃后 OS 释放锁且 replacement 先取锁再恢复、意外锁丢失须停止退出且恢复须以正向宿主本地证据确立旧进程退出——六项属性全部满足，且经核查可用真实 OS 原语（flock/LockFileEx 族）实现；未重新引入 WriterQuiesced/finalization guard/generation/watermark 五项被 Owner 移除的机制；无分布式残留。
- **R2（move 双路径恢复）**：精确 before-state（source 存在且 digest 匹配 + destination 不存在）与精确 after-state（source 不存在 + destination 存在且 digest 匹配）之外的一切状态一律 recovery_blocked；基座已有 destination 与同 CUT 早建 destination 均拒绝移动、绝不覆盖；与 IV-COG-REWRITE-001 §16.1.2–§16.1.3 一致；无模糊部分匹配或猜测性恢复。
- **遗留开放问题**（有界，属实现设计 Task，不阻塞本判定；见 Part B §9）：① 具体 OS lock primitive 及各平台所有权丢失检测语义（须满足 §2.1 选择约束与 §12(19) 故障注入；O-1 建议列入 §11）；② 确立 prior-process exit 的具体宿主本地机制（process supervision / OS termination evidence，不可确立则 fail-closed）；③ orderly shutdown 中 Git staging/commit 阶段的精确 drain 边界；④ §11 中既有的 Owner 开放决策（journal 后端、digest 算法、adjudicator、backup/restore 等）保持开放。
- **N-1（非阻塞观察）**：候选 §14 新段落指向本报告的前向链接，已由本报告归档至该确切路径而解除。

## 7. 授权边界声明

本复审及其修复、归档**不授权**：`Idevance/congition` 或任何仓库的源码/测试实现；数据库/schema 选择或迁移；API/MCP 实现；部署；CUT Protocol V1 freeze 或状态晋升；实现 PR 创建或合并。**不构成** Candidate V0.5 的 Owner acceptance（V0.5 仍为 **DRAFT pending Owner acceptance**）。**不关闭** DEV-TASK-068（保持 **In Review**）。

## 8. 证据清单

| 工件 | 说明 |
|---|---|
| `c0bab94f476ea059d59183973d5abbe8d68caf6b` | 独立复审时的 main HEAD（目标 blob `9540faf2`） |
| `17fa45157e12f31d828054ad2a3880318fa331a3` | 修复提交（预重命名路径；候选 blob → `f99cdfe6`；本地 main 历史，provenance） |
| `b3651f19…` | 修复内容在重命名后路径的重新落盘（候选 blob `f99cdfe6`，origin/main 主线） |
| `1a31a952…` | 定向复核确认记录（候选状态行、cognition 索引 V0.5 条目、评审请求状态行） |
| `4b740c93…` | Task §20 与状态看板记录 |
| 本提交 | 本报告归档 + result/DEV-TASK-068/README.md 索引行（同时解除 N-1） |
| Reviewer 报告 | Part B / Part D 逐字归档于上文 §3/§5；Review 期间 Reviewer 未写入任何文件 |

*— End of DEV-REVIEW-068-V0.5-R1/R2-INDEPENDENT-REVIEW-2026-12-18 —*
