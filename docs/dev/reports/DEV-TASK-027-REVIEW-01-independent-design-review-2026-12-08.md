# DEV-TASK-027 — REVIEW-01 Independent Design Review

- Review date: 2026-12-08
- Reviewed PR: [dev-ai-om PR #29](https://github.com/Idevance/dev-ai-om/pull/29)
- Reviewed head before review corrections: `53561995aef8f141c58f45bc85b03818bc8cf954`
- AI-PM implementation baseline: `master` at `3354921c992171343e7c285043942ee856327588`
- Runtime evidence: AUDIT-00 report, local non-production `aipm` database, runtime commit `7fc02cc7`, migrations through 0059
- Result: **PASS after corrections incorporated in the same documentation branch**
- Scope: documentation/source review only; no ai-pm source, migration, database or runtime changes

## 1. Review summary

The overall architecture direction is sound: keep Project, PC, ProjC and KB as separate authority domains; preserve transactional PC identity bootstrap; derive technical cognition per Repository from evidence; avoid empty KB placeholders; and do not dual-write Legacy cognition.

The first draft did, however, under-specify several existing S01 and Repository contracts. These were corrected in Design-01 and Validation-01 before recording the review as passed. No unresolved P0/P1 design contradiction remains in the revised draft. Owner decisions D-01–D-06 remain explicit decision gates and are not treated as approved.

## 2. Findings and incorporated corrections

### REVIEW-01-01 — S01 InitItem state vocabulary and contract mismatch

- Severity: **P1**
- Evidence:
  - `ai-frontend/src/api/command-center.ts` defines seven states, including `waiting_for_human`.
  - `crates/pm-application/src/command_center/mod.rs` defines the same seven-state vocabulary.
  - `crates/pm-application/src/command_center/project.rs` currently emits eight items: `project_basics`, `project_goal`, `repository_access`, `code_analysis`, `project_cognition`, `baseline`, `dev_environment`, `human_actions`; exactly three are required.
  - Existing completion remains `not_determinable`.
- Finding: Draft listed only six states and omitted `waiting_for_human`; it also proposed new cognition indicators without explicitly preserving existing keys and required-item semantics.
- Impact: A future implementation could flatten human-owned decisions into system progress, break the frontend contract, or redefine required initialization semantics.
- Correction: Design-01 now explicitly preserves all seven states, eight existing keys, three required keys and `not_determinable`; new domain indicators are optional/additive only.

### REVIEW-01-02 — Existing InitItem names conceal different domain semantics

- Severity: **P1**
- Evidence:
  - Existing `project_cognition` is derived from Discovery sessions/findings, not PC or ProjC.
  - Existing `code_analysis` is derived from `integration.repo_import`, not the repository snapshot → KB/ProjC intake chain.
  - Existing S01 logic maps zero repositories to `repository_access=not_started` and `code_analysis=not_applicable`.
- Finding: Without an explicit mapping, adding PC/ProjC/KB status to those existing items would conflate distinct domains.
- Correction: Design-01 preserves existing meanings and proposes separately named optional `product_cognition_identity` and `repository_cognition` projections. Legacy cognition is excluded from initialization completion.

### REVIEW-01-03 — Repository scope intent has no proven authoritative source

- Severity: **P1**
- Evidence: Current Command Center derives repository access from bindings; no distinct persisted Owner decision that a Project requires or excludes a Repository was identified in the reviewed read model.
- Finding: An empty binding list cannot distinguish "no Repository needed" from "Repository not connected yet".
- Correction: Design-01 prohibits inferring `not_applicable` from an empty table. Until an authoritative scope decision source is identified or separately designed, zero bindings remain `not_started` / `undetermined`. This is a future contract dependency, not an implementation assumption.

### REVIEW-01-04 — InitItem data shape was overstated

- Severity: **P2**
- Evidence: Current Rust and frontend InitItem contracts contain `key/title/status/required/source_state/detail`; they do not contain source-record IDs, action links or permission metadata. The Command Center already has separate `human_action_summary` and `risk_summary` blocks.
- Finding: Draft required richer fields without specifying a compatible wire contract.
- Correction: Design-01 reuses the existing shape initially and routes actionable links through existing action/risk blocks. Any richer fields require a separately specified backward-compatible API/frontend change.

### REVIEW-01-05 — Observed Repository HEAD vs selected/confirmed analysis commit

- Severity: **P1**
- Evidence:
  - Repository analysis reads `selected_commit` before `head_commit_sha`.
  - Repository-version confirmation is an explicit user action; a newly observed remote HEAD is not necessarily the accepted baseline.
  - Snapshot source payload preserves the observed HEAD and analysis mode.
- Finding: "Current verified commit" was ambiguous and could imply silently adopting/analyzing a new remote commit before the user's version-confirmation decision.
- Correction: Design-01 now distinguishes observed HEAD from selected/confirmed analysis anchor. A new unadopted commit is a human-action state (`waiting_for_human`); ProjC freshness is measured against the effective accepted anchor, not an unqualified remote HEAD.

### REVIEW-01-06 — Verify-to-intake failure retry is not achieved by re-running verify

- Severity: **P1**
- Evidence:
  - `verify_repository` commits the verification result and logs intake submission failure as a warning.
  - The automatic intake branch is guarded by `previous_head != Some(head)`.
  - After the first verification stores that HEAD, a second verify at the same HEAD does not enter the intake branch. The function comment's "re-run verify" recovery claim is therefore not supported by the current same-HEAD guard.
  - The outbox consumer chain begins only after an intake has been accepted; a pre-acceptance submission failure has no accepted intake task for that outbox to retry.
- Finding: The failure is not durably observable and no reliable same-commit retry path is established by the current implementation.
- Correction: Design-01 now requires an explicit same-commit retry operation and durable failure locator. It explicitly forbids assuming the outbox alone covers pre-acceptance failures or implementing retry as a plain repeated verify call. Persistence design remains open pending reuse analysis of existing durable ledgers.

### REVIEW-01-07 — Idempotency identity did not match current key families

- Severity: **P1**
- Evidence: Current implementation uses:
  - `repo_verify:{repository}:{commit}`
  - `repo_confirm:{repository}:{commit}`
  - `repo_analyze:{repository}:{commit}:{trigger_token}`
  Mode and incremental `since_commit` are payload metadata; manual analysis deliberately permits a new trigger at the same HEAD.
- Finding: The initial table's generic `Repository + commit + analysis mode` key could alter replay semantics and collapse distinct trigger families.
- Correction: Design-01 now records existing key families and requires retry semantics to preserve verify/confirm/manual-analysis distinctions. Any future key migration requires explicit compatibility and uniqueness design.

## 3. Additional consistency checks

- Project creation: `bootstrap_inner` inserts Project, membership/configuration and PC Profile/Vision skeletons in one transaction; skeletons are identity-only. Design preserves this.
- ProjC: current repository snapshot chain derives technical cognition into `projc.*`, while PC remains separate. Design preserves that authority split.
- KB: repository analysis creates source-backed Document/Revision; Document publication does not automatically create Memory. Design does not create blank placeholders.
- Human governance: Proposal/publication remain governed; no AI self-approval or bypass is introduced.
- Legacy: zero rows in the one AUDIT-00 environment is not generalized; active source paths remain preserved pending Owner decision.
- Tenant isolation: design requires tenant/project/repository binding checks and negative tests; no client-supplied Project ID is treated as authorization.

## 4. Residual risks / implementation prerequisites

These are not blockers to accepting the design direction, but must be resolved or explicitly deferred before an implementation Task is activated:

1. Identify the authoritative representation of "Repository is intentionally not in this Project's scope", or keep the state undetermined/not-started.
2. Decide whether new PC/ProjC/KB projections should be appended to the existing Command Center block or exposed through a separate read-only detail projection; preserve existing API compatibility either way.
3. Trace whether a durable operation/audit ledger can represent verify-to-intake submission failure and resume the same key. If not, propose a narrowly scoped persistence change.
4. Define commit adoption and analysis freshness around `selected_commit`, observed `head_commit_sha`, `last_analyzed_commit_sha` and report publication anchors.
5. Complete the exact frontend caller and display mapping before implementation; the existing Command Center API and S01 initialization UI must remain one derived source.

## 5. Review conclusion

**Design-01 / Validation-01 are acceptable as reviewed drafts after the corrections committed alongside this report.** No implementation authorization is implied. D-01–D-06 remain Owner decisions; the runtime inventory remains limited to one development/acceptance environment.

Recommended next step: Owner review of the six decision records, then activate the Proposed [DEV-TASK-028](../tasks/DEV-TASK-028-project-cognition-bootstrap-read-model-and-intake-recovery.md) only for the approved slice. The first implementation slice is read-only initialization observability plus explicit repository intake failure recovery, not a broad rewrite of PC, ProjC or KB.
