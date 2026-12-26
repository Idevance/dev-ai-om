# DEV-TASK-169 — CR-01…CR-04 Response Matrix V0.1

- Date: 2026-12-26
- Candidate status: **DESIGN REVISION / NOT YET INDEPENDENTLY REVIEWED**
- Historical candidate superseded: `68cf84ea6deea6eee4ab55aade103444301228a9`
- Authoritative decisions: OD-01=A, OD-02=A, OD-03=A, OD-04=B in `OWNER-DECISION-RECORD-V0.1.md`.
- Scope: governance/design artifacts in `Idevance/dev-ai-om` only.

| Review item | Response | Changed artifacts | Evidence / acceptance boundary |
|---|---|---|---|
| CR-01 — Owner decision drift | **ADDRESSED IN CANDIDATE** | Routing V0.2; Goal-chat Contract V0.2; Task contract; i18n decision; archive/review handoff | OD-03=A explicitly preserves V1 Shell and persistent Project-bound Chat. OD-04=B explicitly gates relevant protected Goal-chat writes on backend audit model and independently accepted evidence. No pending language remains in current decision statements. |
| CR-02 — Subject create/fork mapping | **ADDRESSED IN CANDIDATE; API GAP RETAINED** | Goal-chat Contract V0.2; Runtime V0.2; Source Baseline addendum | Pinned router maps POST /subjects to `fork_subject`; request requires parent_subject_id + fork_message_id. `fork` requires a real server-visible lineage message resolved from sequence; `create` is non-actionable unsupported for an existing Goal-chat. No endpoint or lineage is invented. |
| CR-03 — OD-02 session/security reviewability | **BOUNDED DEFERRAL; CONNECTED GATE REMAINS BLOCKED** | React Architecture V0.2 §5.1; R-07…R-20 Matrix; this response matrix | Detailed threat/session design is deferred to a separately authorized security/integration task. Objective evidence gates are enumerated: XSS/CSP/safe rendering, access-refresh lifecycle and concurrency, logout/tenant cleanup, exact origin/path topology and cross-app behavior, private SDK/CI access, browser/integration tests and independent security sign-off. OD-02=A is not reversed; localStorage is not approved. |
| CR-04 — OD-04 protected-write inventory | **PROVISIONAL INVENTORY ADDED; FINAL CLASSIFICATION DEFERRED TO BACKEND TASK** | Goal-chat Contract §5.1; Runtime V0.2; R-07…R-20 Matrix; this response matrix | All mutating Goal-chat routes at pinned backend baseline are listed as a provisional inventory. The separately authorized backend audit task must classify the full mutation set, resolve Product-scoped ownership, and independently accept the inventory + audit model/query evidence before any relevant protected write is enabled. No backend task is created and no current audit coverage is claimed. |

## Source pins used for this remediation

- Backend repository: `Idevance/ai-pm@a226774d64a5c0af5de09beeec98c89343aa85c7`
- Router: `apps/pm-api/src/pm_goal_chat.rs`, blob `5fb714c51b4a559aa7e5278d955b15c645934888`
- Model prompt/parser: `crates/pm-application/src/goal_chat/orchestration.rs`, blob `7d92b21de74d0e27d759d36ab651e01a44b93f5b`
- Fork request: `crates/pm-application/src/goal_chat/mod.rs`, blob `142533750b448e6cbb3b8e14869c1ba14b9d82b2`
- Owner Decision Record: `Idevance/dev-ai-om`, blob `955ef718f39ad1948c2c5f94865f8598e2aaed74`

## Verification performed

1. Re-read the Owner Decision Record and compared every OD-01…OD-04 status against the candidate text.
2. Re-read the pinned backend router, model prompt and ForkSubjectRequest declaration.
3. Searched all DEV-TASK-169 artifacts for stale OD-03/OD-04 pending-state language.
4. Confirmed the candidate does not create backend tasks, change implementation repositories, change APIs/schemas/protocols, or claim tests/builds.
5. This matrix records coordinator remediation claims only. **It does not close CRs or R-01…R-20.** An independent reviewer must verify the exact commit and blobs, preserve original finding severities, and issue the next review verdict.
