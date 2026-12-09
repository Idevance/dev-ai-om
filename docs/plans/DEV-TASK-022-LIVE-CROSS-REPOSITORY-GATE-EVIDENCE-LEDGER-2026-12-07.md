# DEV-TASK-022 — Live Cross-Repository Gate Evidence Ledger

- Ledger ID: `LEDGER-DEV-TASK-022-2026-12-07`
- Related task: [DEV-TASK-022](../dev/tasks/DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md)
- Related plan: [Cross-Repository Gate and Delivery Plan](DEV-TASK-022-CROSS-REPOSITORY-GATE-AND-DELIVERY-PLAN.md)
- Snapshot date: 2026-12-07
- Method: GitHub REST read-only inspection of default branches, open PRs, exact-head workflow runs/checks, branch comparisons and selected repository documents.
- Status: **Evidence snapshot; not an implementation approval or gate closure**

## 1. Executive result

The refreshed snapshot shows meaningful identity-client progress in both Runner repositories, but **the SEM Data Channel → Runner → AI-PM real Run path is still not available on the default branches**.

Key conclusions:

1. The four default-branch SHAs are unchanged from the previous audit anchors.
2. SEM PR #28 R2 has successful CI at its exact head, but remains Draft and explicitly requires R3 independent review before merge.
3. SEM PR #33 R6 has a successful protocol-contract validation run at its exact head, but its own PR body says fresh independent review and Owner decision IDL-OD-08 remain open.
4. Linux and Windows both have identity-client implementation branches with successful exact-head CI. Those are identity channel clients, not Data Channel clients; both README/plan documents explicitly keep dispatch/heartbeat/telemetry gated on the Data Channel contract.
5. Neither Runner repository has an open PR at this snapshot. The identity work is not on main.
6. AI-PM master remains at its audited SHA. AI-PM PR #26 (Runner retirement) remains Draft; PR #48 has failing PA-08 checks on its head. These are not proof of the real SEM→Runner→AI-PM Run path.
7. No gate in the implementation plan can be marked passed based on this snapshot. G0/G1 remain blocked; G2-L/G2-W have identity-only progress, not Data Channel acceptance; G3 onward remain blocked.

## 2. Exact default-branch heads

| Repository | Default branch | Current SHA | Prior audit SHA | Result |
|---|---|---|---|---|
| `smark-sem` | `main` | `4c4bce7038d1d67b49fdea13e74bf94ce85810a9` | same | unchanged |
| `smark-linux-runner` | `main` | `0e135683adf4744a845b8d80a33857c07287e264` | same | unchanged |
| `smark-window-runner` | `main` | `1203a07472177485f56e3d086225e2fc8f06b460` | same | unchanged |
| `ai-pm` | `master` | `c966f7ca421691e0676ccd965f38b81b46a35fa5` | same | unchanged |

The latest repository push timestamps are not a substitute for branch-head movement. The exact refs above are the controlling default-branch evidence for this snapshot.

## 3. SEM gate evidence

### 3.1 Data Channel PR stack

| PR | Head SHA | State | Exact-head CI | Review status / consequence |
|---|---|---|---|---|
| [#23 protocol draft](https://github.com/luqizheng/smark-sem/pull/23) | `d7301648cf0ff621d102daae4af7c7acd8e23063` | Open / Draft | Not re-queried in this snapshot | HTTP Data Channel protocol remains draft |
| [#24 Data Channel implementation](https://github.com/luqizheng/smark-sem/pull/24) | `22a363a923d971adcde70854ae37a0d2041ed050` | Open / Draft | CI success; contract validation success | Not merged; dependent on review stack |
| [#25 R1 independent review](https://github.com/luqizheng/smark-sem/pull/25) | `0ee2cae44175ec8c19a7ac53179d0e93cf264400` | Open / Draft | CI success | Review artifact PR remains Draft; do not infer accepted R1 |
| [#26 cross-repo G1 review](https://github.com/luqizheng/smark-sem/pull/26) | `deb50745646b2ea1e432c5d10c761fac5518d44a` | Open / Draft | CI success | Review artifact PR remains Draft; do not infer accepted G1 |
| [#28 R2 hardening](https://github.com/luqizheng/smark-sem/pull/28) | `a62e728b2a810165597a652b5e84898d04159b14` | Open / Draft | CI + SEM Protocol Contract Validation all success at exact head | PR body explicitly says do not merge before R3 independent review |

PR #28 exact-head runs:
- [CI run 47538727335](https://github.com/luqizheng/smark-sem/actions/runs/47538727335) — success.
- [CI run 47538723408](https://github.com/luqizheng/smark-sem/actions/runs/47538723408) — success.
- [SEM Protocol Contract Validation run 47538727340](https://github.com/luqizheng/smark-sem/actions/runs/47538727340) — success; contract validator steps all passed.

The checks prove the code and contract validation workflows passed at PR #28's exact head. They do not prove R3 review acceptance, protocol freeze, production security approval or merge readiness. The PR currently has no submitted review records or review comments in the queried GitHub endpoints.

### 3.2 Runner identity revoke/re-enrollment design

[SEM PR #33](https://github.com/luqizheng/smark-sem/pull/33):
- Head: `2bb425f42b3666a771bcd865e03bed9a40f77854`.
- Open / Draft; 23 commits; docs-only 3-file change.
- [Exact-head SEM Protocol Contract Validation run 47621925076](https://github.com/luqizheng/smark-sem/actions/runs/47621925076) — success.
- PR body: R6 has not received fresh independent review; Owner decision IDL-OD-08 remains open; no implementation or merge approval.
- PR body also identifies R3-X-01 planned-rotation exact-replay defect as independently open.
- GitHub PR review and issue-comment endpoints returned no submitted review records/comments at snapshot time.

Therefore SEM identity lifecycle is not fully closed for G0, despite contract CI success.

## 4. Linux Runner evidence

### 4.1 Mainline and feature branch

- Main: `0e135683adf4744a845b8d80a33857c07287e264` (unchanged).
- Identity branch: `feat/linux-sem-identity-v1` at `f78dca33853ce7876f62606735aacaf55ad51083`.
- Branch comparison to main: 3 commits ahead, 2 behind; 21 files changed.
- No open PRs in `smark-linux-runner` at snapshot time.

### 4.2 Exact-head CI

[Linux process core run 47647836810](https://github.com/luqizheng/smark-linux-runner/actions/runs/47647836810):
- Head: `f78dca33853ce7876f62606735aacaf55ad51083`.
- Result: success; Format, Clippy and Tests all passed.

### 4.3 Scope qualification

The identity branch README and plan describe a SEM Runner Identity HTTP Protocol V1 client under `src/sem_identity` and `smark-identity-ctl`, consuming shared SEM crypto fixtures. The plan explicitly says LNX-03 is identity-only and LNX-06 dispatch integration remains blocked on a separate execution/Data Channel protocol. No heartbeat, dispatch or telemetry Data Channel client is claimed.

**Gate assessment:** identity-client progress exists, but G2-L Data Channel acceptance is not met. The branch is not merged, and there is no real-host SEM Data Channel interoperability evidence in this snapshot.

## 5. Windows Runner evidence

### 5.1 Mainline and feature branch

- Main: `1203a07472177485f56e3d086225e2fc8f06b460` (unchanged).
- Identity branch: `feat/windows-sem-identity-v1` at `c287991336beafe836723aff20bd82463b844080`.
- Branch comparison to main: 13 commits ahead, 2 behind; 31 files changed.
- No open PRs in `smark-window-runner` at snapshot time.

### 5.2 Exact-head CI

[Windows Desktop Agent CI run 47647850315](https://github.com/luqizheng/smark-window-runner/actions/runs/47647850315):
- Head: `c287991336beafe836723aff20bd82463b844080`.
- Result: success; Release x64 build, Release x64 tests and default-platform tests passed.

### 5.3 Scope and transport-document reconciliation

The feature-branch [SEM integration boundary](https://github.com/luqizheng/smark-window-runner/blob/feat/windows-sem-identity-v1/docs/architecture/SEM-INTEGRATION.md) explicitly states:
- Identity channel implemented and fixture-tested; live-SEM joint test pending.
- Data Channel integration is gated on SEM Draft PRs #23/#24.
- WSS-era mapping is superseded by the HTTP Data Channel direction; WSS is deferred and not implemented.

The feature-branch README likewise says identity client exists, but is not yet wired into the Desktop Agent; Data Channel and AI-PM delegated-grant integration remain undone. This resolves the stale WSS wording **on the identity feature branch**, not on the default branch. Since the feature branch is not merged and no PR is open, do not treat the default-branch documentation mismatch as resolved.

**Gate assessment:** identity-client progress exists, but G2-W Data Channel acceptance is not met. No real-host SEM Data Channel interoperability evidence is recorded.

## 6. AI-PM evidence

### 6.1 Mainline

- `master`: `c966f7ca421691e0676ccd965f38b81b46a35fa5` (unchanged).

### 6.2 Relevant open PRs

- [AI-PM PR #26 — retire in-repository Runner implementation](https://github.com/luqizheng/ai-pm/pull/26): Open / Draft, head `86c0d3b7e70eced314ebe71afd84711f5b5badcb`. Its body documents the intended split: AI-PM owns business Task/Run state; SEM owns execution coordination; standalone Runner repositories own host execution. It is not merged at snapshot time.
- [AI-PM PR #48 — PA-08 trusted-human/tool permission fix](https://github.com/luqizheng/ai-pm/pull/48): Open / Draft, head `312618729a42d47b5115846f6b236496263b6050`. This is not the Runner integration workstream.

### 6.3 CI qualification

[AI-PM PR #48 PA-08 run 47831850029](https://github.com/luqizheng/ai-pm/actions/runs/47831850029) failed at exact PR head. Failed steps include public-registry dependency resolution, Windows OS-backed mirror lock semantics, Linux workspace test archive and Linux workspace doctests. This is a separate PR/workflow, not direct evidence about the Runner gate; nevertheless it is a current AI-PM validation signal that must not be described as green.

The latest queried master-branch workflow run was on an earlier SHA (`cfb75f644133ad30f137cf4ea00bd1893d0e25b1`), not the current master SHA. Therefore this snapshot does **not** establish green CI for current AI-PM master.

**Gate assessment:** no evidence that AI-PM has completed a real SEM→Runner→Run reconciliation loop. The audited fake-executor qualification remains in force. AI-PM PR #26 being open also means the runner-retirement change is not yet on master.

## 7. Updated gate disposition

| Gate | Snapshot disposition | Evidence / blocker |
|---|---|---|
| G0 — SEM contract authority | **Blocked** | Data Channel #23/#24 still Draft; identity lifecycle PR #33 R6 awaiting fresh independent review and IDL-OD-08 |
| G1 — SEM R3 | **Blocked** | PR #28 exact-head CI green, but R3 review absent and PR explicitly says do not merge before R3 |
| G2-L — Linux Data Channel client | **Blocked; identity-only progress** | Identity branch CI green; no Data Channel client, no PR, main unchanged |
| G2-W — Windows Data Channel client | **Blocked; identity-only progress** | Identity branch CI green; no Data Channel client, no PR, main unchanged |
| G3 — Cross-platform Data Channel interop | **Not started / blocked** | No Data Channel clients to interoperate |
| G4 — AI-PM real Run reconciliation | **Not started / blocked** | No real SEM Data Channel delivery loop; fake executor is not acceptance evidence |
| G5 — Delivery/Review/Human Acceptance | **Not proven** | Requires G4 real execution evidence |
| G6-A — Evidence transport extension | **Not started / conditional** | Current Data Channel scope excludes arbitrary test/artifact evidence |
| G6-B — PC traceability extension | **Not started / conditional** | Existing `test_result` attachment lacks dedicated Run/Delivery/attempt/verifier/environment pins |
| G7 — ProjC intake safety | **Blocked** | Source registration requires transactional idempotency and explicit Runner-origin contract |
| G8 — Quarantined cognition pilot | **Blocked** | All applicable upstream gates must pass |
| G9 — Independent closure | **Not started** | No pilot evidence package |

## 8. Recommended next sequence

1. SEM owner/reviewer closes R3 for PR #28 and records the exact reviewed head; do not treat CI success as a substitute.
2. SEM completes PR #33 fresh independent review and IDL-OD-08 owner decision, plus resolves the remaining R3-X-01 replay issue.
3. SEM publishes/finalizes the Data Channel wire contract and fixtures; establish a clear implementation-authorizing protocol version.
4. Open and review Linux/Windows Runner PRs for the Data Channel clients only after the protocol gate. Their existing identity branches are useful foundations, not proof of Data Channel readiness.
5. Run live cross-platform SEM↔Runner integration tests, then proceed to AI-PM real Run reconciliation.
6. Re-audit AI-PM PR #26 and current CI before planning the business execution handoff; keep the business Run authority in AI-PM.
7. Defer PC/ProjC intake work until real execution provenance and source idempotency requirements can be tested end to end.

## 9. Evidence limitations

- This is a GitHub snapshot, not a local checkout, production-host inspection or live SEM/Runner interoperability test.
- CI success is scoped to the exact commit and workflow named; it does not transfer to another commit or prove runtime behavior.
- GitHub PR review/comment endpoints were empty for PRs #28 and #33 at query time. External review records, if any, were not independently available through these endpoints.
- Feature branches are not default branches and are not accepted as merged product capability.
- No source, configuration, secrets, credentials, runner enrollment, host execution, runtime data, PR state or deployment was changed during this refresh.


## 10. SEM PR #28 R3 exact-head re-review refresh — 2026-12-08

This section refreshes **only** the SEM PR #28 R3 evidence. Sections 2 and 4–6 above remain the historical 2026-12-07 snapshots for default branches, Linux/Windows Runner and AI-PM; they have not been revalidated by this update.

### SEM PR #28

- PR: [#28 — Runner Data Channel V1 R2 hardening](https://github.com/luqizheng/smark-sem/pull/28).
- Branch: `fix/rdc-r1-hardening`.
- Exact PR head: `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`.
- PR state: Open / Draft / unmerged.
- Exact-head CI [run 47859635196](https://github.com/luqizheng/smark-sem/actions/runs/47859635196): SUCCESS; Format, Test and Clippy succeeded.
- Exact-head SEM Protocol Contract Validation [run 47859635294](https://github.com/luqizheng/smark-sem/actions/runs/47859635294): SUCCESS.
- Fresh independent source review: R3-01 PASS and R3-02 PASS. Detailed evidence is recorded in the R3 review addendum.

### Updated gate disposition

| Gate | Updated disposition | Evidence / remaining condition |
|---|---|---|
| G0 — SEM contract authority | **Blocked** | Protocol remains DRAFT / not wire-frozen; §14.2, §14.3 and §14.5 remain open |
| G1 — SEM R3 | **R3 review sub-gate passed; full gate blocked** | Both R3 findings independently pass at exact head; PR #28 remains Draft/unmerged and full owner-controlled gate exit is not met |
| G2-L — Linux Data Channel client | **Blocked; historical identity-only progress** | No new Linux Runner refresh in this update |
| G2-W — Windows Data Channel client | **Blocked; historical identity-only progress** | No new Windows Runner refresh in this update |
| G3 onward | **Blocked / not proven** | No new cross-platform, AI-PM real Run, Delivery/Acceptance or cognition-intake evidence in this update |

### Next cross-repository action

Refresh live SEM protocol/identity PRs and owner decisions first; separately refresh Linux/Windows Runner branches and AI-PM current PR/default-branch/CI evidence before authorizing or accepting any downstream integration work. Do not infer downstream readiness from the R3 review pass.


## 11. Cross-repository prerequisite refresh — 2026-12-08

Method: live GitHub API metadata for default branch refs, open PR lists, selected feature branch refs and exact-SHA check runs. This is not a local source checkout, runtime inspection or interoperability test.

### 11.1 Current branch and PR evidence

| Repository | Default branch / SHA | Relevant evidence |
|---|---|---|
| `smark-sem` | `main` / `4c4bce7038d1d67b49fdea13e74bf94ce85810a9` | PR #28 Open/Draft at `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`; R3-01/R3-02 independent review PASS; exact-head CI and contract validation success. PRs #23/#24/#25/#26 remain Open/Draft. PR #33 R6 Open/Draft at `2bb425f42b3666a771bcd865e03bed9a40f77854`; exact-head `validate-contracts` check success, but fresh independent review and IDL-OD-08 remain outstanding. |
| `smark-linux-runner` | `main` / `0e135683adf4744a845b8d80a33857c07287e264` | No open PR. Identity-only branch `feat/linux-sem-identity-v1` at `f78dca33853ce7876f62606735aacaf55ad51083`; exact-head `linux` check success. |
| `smark-window-runner` | `main` / `1203a07472177485f56e3d086225e2fc8f06b460` | No open PR. Identity-only branch `feat/windows-sem-identity-v1` at `c287991336beafe836723aff20bd82463b844080`; exact-head `build-and-test-windows-x64` check success. |
| `ai-pm` | `master` / `c966f7ca421691e0676ccd965f38b81b46a35fa5` | PR #26 runner retirement remains Open/Draft at `86c0d3b7e70eced314ebe71afd84711f5b5badcb`. PR #48 remains Open/Draft and is unrelated to SEM Runner integration. Checks API returned zero check runs for current master SHA. |

### 11.2 Gate status

- G0: **Blocked** — PR #33 R6 needs fresh independent review; IDL-OD-08 remains an owner decision; SEM protocol/implementation stack is still Draft.
- G1: **R3 review sub-gate passed; full G1 blocked** — PR #28 remains Draft/unmerged and PRs #23/#24/#25/#26 remain Draft.
- G2-L/G2-W: **Blocked** — only identity-client branches exist, with successful exact-head checks; no Data Channel client PRs and no merge to main.
- G3 onward: **Blocked/not proven** — no new cross-platform Data Channel, AI-PM real Run, Delivery/Acceptance or cognition-intake evidence.

No default branch moved relative to the prior snapshot. This update did not inspect or execute Runner/AI-PM source tests and does not infer runtime readiness from CI. The next upstream item is fresh independent review of SEM PR #33 R6 and resolution of IDL-OD-08; then the protocol stack and owner gates must be refreshed again before downstream implementation.


## 12. Cross-repository live refresh — 2026-12-09

Method: read-only GitHub REST API (metadata, PRs, check runs, workflow runs, selected file contents at exact SHAs) plus `git ls-remote` over SSH. No local checkout mutation, no build/test execution, no runtime or host operation.

Repository-name note: the implementation repositories were renamed/transferred to the Idevance organization. Current canonical names: `Idevance/ai-pm`, `Idevance/sem` (formerly `smark-sem`), `Idevance/linux-runner` (formerly `smark-linux-runner`), `Idevance/window-runner` (formerly `smark-window-runner`). Older `luqizheng/...` URLs redirect; new evidence below uses Idevance URLs.

### 12.1 Exact default-branch heads

| Repository | Default branch | Current SHA (2026-12-09) | Prior anchor (2026-12-07/08) | Movement and cause |
|---|---|---|---|---|
| `Idevance/ai-pm` | `master` | `1e85c77d75cf145838f1068f3c1850fe07261f3d` | `c966f7ca421691e0676ccd965f38b81b46a35fa5` | +2 commits: PR #51 (ADR-IDE-001 docs) merged `3354921c` 2026-12-08; PR #53 (SEM/Artifact SDK consolidation) merged `1e85c77d` 2026-12-08T11:39Z |
| `Idevance/sem` | `main` | `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` | `4c4bce7038d1d67b49fdea13e74bf94ce85810a9` | +2 commits: PR #36 (idevance-sem crate naming) merged `b9068861` 2026-12-08T11:44Z; PR #38 (publish wrapper + release workflow) merged `73e64369` 2026-12-08T12:08Z |
| `Idevance/linux-runner` | `main` | `59380b34a1fdeb2d187099718250fb8d8927a37e` | `0e135683adf4744a845b8d80a33857c07287e264` | +1 merge commit: PR #19 (LNX-07 real cgroup acceptance) merged 2026-12-08T04:43Z; `merge_commit_sha` = `59380b34` (verified via PR API) |
| `Idevance/window-runner` | `main` | `1203a07472177485f56e3d086225e2fc8f06b460` | `1203a07472177485f56e3d086225e2fc8f06b460` | unchanged |

Exact-head CI on default branches:

| Repository / SHA | Workflow run | Conclusion |
|---|---|---|
| ai-pm `1e85c77d` | PA-07 Blast Radius Regression [run 48051868494](https://github.com/Idevance/ai-pm/actions/runs/48051868494) | success |
| ai-pm `1e85c77d` | PA-08 Registry Portability [run 48051868498](https://github.com/Idevance/ai-pm/actions/runs/48051868498) | success |
| sem `73e64369` | CI [run 48056640848](https://github.com/Idevance/sem/actions/runs/48056640848) | success |
| sem `73e64369` | SDKs [run 48056640776](https://github.com/Idevance/sem/actions/runs/48056640776) | success |
| sem `73e64369` | Publish SEM Protocol Contract [run 48064352956](https://github.com/Idevance/sem/actions/runs/48064352956) (workflow_dispatch 2026-12-08T12:53Z) | **failure** — job `publish` failed at step “Refuse an already occupied immutable version” |
| linux-runner `59380b34` | Linux process core [run 47988729595](https://github.com/Idevance/linux-runner/actions/runs/47988729595) | success |
| window-runner `1203a074` | — | no workflow runs recorded at this SHA (Checks/Actions query returned none) |

SEM publish follow-up: branch `fix/sem-contract-publish-api-guard` exists at `e9b3fc68ce4d6c36dabbb88c4dba8b80d071c528` (push 2026-12-08T14:00Z, CI run 48076291716 **failure**); no PR is open from it. crates.io: `idevance-sem-protocol` returns “does not exist” (queried 2026-12-09). Therefore `idevance-sem-protocol 0.1.0` is prepared but **not published**; publication remains an owner-executed release step.

### 12.2 SEM gate evidence

Data Channel / review PR stack (all Open / Draft, unchanged heads):

| PR | Head SHA | updated_at | Exact-head CI | Note |
|---|---|---|---|---|
| [#23 protocol draft](https://github.com/Idevance/sem/pull/23) | `d7301648cf0ff621d102daae4af7c7acd8e23063` | 2026-12-04 | not re-run | Draft doc lives on this branch only; **not on main** |
| [#24 Data Channel implementation](https://github.com/Idevance/sem/pull/24) | `22a363a923d971adcde70854ae37a0d2041ed050` | 2026-12-05 | not re-run | Unchanged |
| [#25 R1 review](https://github.com/Idevance/sem/pull/25) | `0ee2cae44175ec8c19a7ac53179d0e93cf264400` | 2026-12-05 | not re-run | Unchanged |
| [#26 G1 review](https://github.com/Idevance/sem/pull/26) | `deb50745646b2ea1e432c5d10c761fac5518d44a` | 2026-12-05 | not re-run | Unchanged |
| [#28 R2 hardening](https://github.com/Idevance/sem/pull/28) | `1e29520cfddf7f35e003f65fbcd84de1bacd62c1` | 2026-12-07 | CI [47859635196](https://github.com/Idevance/sem/actions/runs/47859635196) success; Contract Validation [47859635294](https://github.com/Idevance/sem/actions/runs/47859635294) success (re-verified 2026-12-09) | Unchanged head; PR reviews/comments endpoints still return zero records; unmerged |

The Data Channel V1 draft at PR #23's head still declares: **DRAFT — owner direction approved 2026-12-05; not wire-frozen; not implementation-authorizing until §14 items close** (file `docs/protocol/RUNNER-SEM-DATA-CHANNEL-V1-DRAFT.md` read at `d7301648`). `docs/protocol/` on main at `73e64369` contains identity/D04 protocol documents but no Data Channel V1 document, confirming the Data Channel contract is not on the default branch.

Identity lifecycle (changed since 2026-12-08):

- PR #34 (SEM ↔ Runner mutual key rotation V1) **merged to main** 2026-12-06T12:20Z.
- [PR #33](https://github.com/Idevance/sem/pull/33) (revoke/re-enrollment design) head moved `2bb425f4` → `eb4524b7ea5f16b4f07bd7c48ae0154849ab2f3a` (R6 corrective revision). PR body states: R4-X independent expert review returned CHANGES_REQUIRED on R5; on 2026-12-08 the owner **waived a separate independent reviewer** and directed same-executor continuation — the recorded review is explicitly **not independent security review or production approval**. **IDL-OD-08 is decided** (remove/disable legacy `recover-key` before `runner revoke` ships). Exact-head Contract Validation [run 47867339739](https://github.com/Idevance/sem/actions/runs/47867339739) success (verified). PR body also records: revoke path does not enforce the prior 900-second quiescence gate (explicit security downgrade); R3-X-01 planned-rotation exact-replay defect remains open.
- [PR #35](https://github.com/Idevance/sem/pull/35) (revocation + B-same re-enrollment implementation, base `main`) is new: Open / Draft, head `f77405106698aed122d15930687a14ba5eeb664e`. Cited and verified runs: push CI [47941824840](https://github.com/Idevance/sem/actions/runs/47941824840), PR CI [47941837171](https://github.com/Idevance/sem/actions/runs/47941837171), Contract Validation [47941837148](https://github.com/Idevance/sem/actions/runs/47941837148) — all success. PR body records orchestrated PostgreSQL redeem-vs-revoke interleavings passing. Not merged; no GitHub review events.

No GitHub review events exist on PRs #28/#33/#35 at query time; all independent review evidence for these PRs resides in dev-ai-om records, not GitHub review state.

### 12.3 Linux Runner evidence

- Main `59380b34` = merge of PR #19 (LNX-07 real cgroup acceptance, head `e1f839086847dbf74f97375476d16013fae78e88`): exact-head Linux process core run [47988190887](https://github.com/Idevance/linux-runner/actions/runs/47988190887) success; main-head run [47988729595](https://github.com/Idevance/linux-runner/actions/runs/47988729595) success. This lands real cgroup-v2 acceptance **for local containment** on the default branch.
- Tracking issue [#18](https://github.com/Idevance/linux-runner/issues/18) (“Complete LNX-07 launch-before-exec cgroup v2 integration”) remains **open** — LNX-07 integration is not declared complete.
- Identity branch `feat/linux-sem-identity-v1` unchanged at `f78dca33853ce7876f62606735aacaf55ad51083`; exact-head run [47647836810](https://github.com/Idevance/linux-runner/actions/runs/47647836810) success (re-verified). It now contains the mutual-key-rotation work (PR #17 merged into the branch 2026-12-06) but remains **identity-only, unmerged, no open PR**.
- Open PR [#20](https://github.com/Idevance/linux-runner/pull/20) (docs/idevance public brand, head `4b2b0c651a7b6467fc61c486713ee293239641d2`), CI run [48007705005](https://github.com/Idevance/linux-runner/actions/runs/48007705005) success; docs-only, not a Data Channel client.
- No SEM Data Channel client exists on main or in any PR.

### 12.4 Windows Runner evidence

- Main unchanged `1203a074`; no workflow runs recorded at this SHA.
- Identity branch `feat/windows-sem-identity-v1` unchanged at `c287991336beafe836723aff20bd82463b844080`; exact-head run [47647850315](https://github.com/Idevance/window-runner/actions/runs/47647850315) success (re-verified). Contains mutual key rotation (PRs #9/#10 merged into the branch 2026-12-06). Remains identity-only, unmerged, no open PR.
- Open PR [#11](https://github.com/Idevance/window-runner/pull/11) (docs/idevance public brand, head `e6ac03b53a3209f4c1b6534e4173802a0c9c33bc`), CI run [48007697053](https://github.com/Idevance/window-runner/actions/runs/48007697053) success; docs-only.
- No SEM Data Channel client exists on main or in any PR; default-branch transport documentation has not been re-audited beyond the unchanged main head (the 2026-12-07 stale-WSS finding therefore still stands on the default branch).

### 12.5 AI-PM evidence

- Master `1e85c77d` now has exact-head green CI (PA-07/PA-08, runs above) — this resolves the 2026-12-07 snapshot's “no exact-head CI on current master” gap for the two named workflows.
- PR #26 (runner retirement) unchanged: Open / Draft, head `86c0d3b7e70eced314ebe71afd84711f5b5badcb`; `apps/ai-pm-runner` is still present on master at `1e85c77d`. PR #48 unchanged: Open / Draft, head `312618729a42d47b5115846f6b236496263b6050`.
- Team-collaboration stack: PR #55 (greenfield, head `f4c566b58ae984db8127e08d4e3b7b60a6552f1a`, base master) and PR #57 (DEV-TASK-030 security closure, head `55bc74783afd0b83216860ce86623d8f46313900`, base `feat/team-wide-collaboration-greenfield`) are Open/unmerged. Team-wide PC/ProjC/KB governance therefore remains branch-level only, consistent with the cognition docs' “branch-level, unmerged” labels.
- Source contracts re-read at exact master SHA `1e85c77d`:
  - `migrations/0025_projc_domain_bootstrap.sql` line 207: `proposal_origin_kind_check` = six values (`ai_agent`, `kb_memory`, `manual_input`, `requirement_change`, `conflict_resolution`, `repo_analysis`). Line 264: `source_kind_check` = nine values. **No Runner-origin value in either allowlist.**
  - `crates/pm-application/src/projc/proposal.rs` lines 51–56: `ORIGIN_KINDS: [&str; 6]`, enforced at runtime (line 595). Unchanged.
  - `migrations/0001_baseline.sql` `pc.evidence`: `evidence_type_check` includes `test_result` (seven-value CHECK); test/code/commit evidence requires `file_path` + `commit_sha` and binds to `object_revision_id`. **No run/delivery/attempt/verifier/environment columns.** (Grep of `crates/pm-application/src/pc/evidence.rs` confirms the application contract matches.)
  - `crates/pm-application/tests/sem_dispatch.rs` dispatches through `MockSemPort` (mock `SemExecutionPort`); `run_executor` test uses fake executor sessions. The in-tree real-Runner E2E gap is unchanged.
- [DEV-TASK-021](../dev/tasks/DEV-TASK-021-s05-real-runner-delivery-acceptance-validation.md) remains **Proposed**; its observed baseline (P0-05 uses `AI_PM_RUN_EXECUTOR=mock`; MCP delivery-result callback NOT_IMPLEMENTED; no real SEM → Runner → Harness → Delivery → Review → human Acceptance round trip) is still the current evidence state. AI-PM master now consumes the consolidated `crates/idevance-sem-sdk` (PR #53) — an SDK packaging change, not new runtime delivery evidence.

### 12.6 Updated gate disposition

| Gate | 2026-12-09 disposition | Change vs 2026-12-08 | Evidence / remaining condition |
|---|---|---|---|
| G0 — SEM contract authority | **Blocked** | unchanged in substance; identity sub-area progressed with a new caveat | Data Channel stack #23/#24/#25/#26 unchanged Draft; wire-freeze and §14.2/§14.3/§14.5 open. Identity: IDL-OD-08 decided, PR #34 merged, PR #35 exists — but the R6 design review is owner-directed same-executor (explicitly not independent), R3-X-01 open, and the revoke path drops the 900s quiescence gate |
| G1 — SEM R3 | **R3 review sub-gate passed; full gate blocked** | unchanged | PR #28 head/CI unchanged; R3-01/R3-02 PASS stands (dev-ai-om addendum); PR unmerged, zero GitHub review events |
| G2-L — Linux Data Channel client | **Blocked; local-containment progress** | improved on a non-gate axis | LNX-07 PR #19 merged to main with real cgroup acceptance; issue #18 open; identity branch unchanged; still no Data Channel client |
| G2-W — Windows Data Channel client | **Blocked; identity-only progress** | unchanged | Main and identity branch unchanged; no client, no PR |
| G3 — Cross-platform interop | **Blocked / not started** | unchanged | No Data Channel clients on either platform |
| G4 — AI-PM real Run reconciliation | **Blocked / not proven** | unchanged | Mock executor still current on master; DEV-TASK-021 Proposed |
| G5 — Delivery/Review/Human Acceptance | **Not proven** | unchanged | Depends on G4; no real-loop evidence |
| G6-A — Evidence transport extension | **Not started / conditional** | unchanged | Data Channel V1 scope still excludes evidence/artifact transport |
| G6-B — PC traceability extension | **Not started / conditional** | unchanged | `pc.evidence` still lacks Run/Delivery/attempt/verifier/environment pins (re-verified at `1e85c77d`) |
| G7 — ProjC intake safety | **Blocked** | unchanged | `origin_kind` (6) / `source_kind` (9) allowlists unchanged; no `runner_observation`; source-registration idempotency still absent |
| G8 — Quarantined cognition pilot | **Blocked** | unchanged | Upstream gates all open |
| G9 — Independent closure | **Not started** | unchanged | No pilot evidence package |

New owner-visible items from this refresh: (1) SEM publish wrapper landed but `idevance-sem-protocol 0.1.0` is unpublished with one failed publish attempt and an unreconciled fix branch (`fix/sem-contract-publish-api-guard` @ `e9b3fc68`, CI failing, no PR); (2) the identity-lifecycle design review is now explicitly non-independent by owner direction — any downstream gate that assumed independent review must treat it as not satisfied; (3) `idevance-sem-sdk` consolidation changed ai-pm's dependency surface (PR #53) without changing runtime delivery capability.

### 12.7 Evidence limitations

- GitHub metadata/CI snapshot, not a local build, runtime test or interoperability run; no SEM/Runner/AI-PM process was executed.
- CI success is scoped to the exact commit and workflow named.
- PR review/comment endpoints returned zero records for PRs #28/#33/#35; independent review evidence lives in dev-ai-om records.
- crates.io and registry publication state was checked read-only via public API; no publish/release was triggered by this refresh.
- The window-runner main head has no recorded workflow runs at this SHA; its CI state is unknown, not green.
