# DEV-TASK-022 — Review Finding Reconciliation, Dependency Sequence and Owner Decision Register

- Document ID: `RECON-DEV-TASK-022-2026-12-09`
- Related task: [DEV-TASK-022](../dev/tasks/DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md)
- Related design: [Runner Evidence → AI-PM Cognition Integration Design V1](../designs/RUNNER-EVIDENCE-AI-PM-COGNITION-INTEGRATION-DESIGN-V1.md) (V1.2 candidate, §20)
- Related plan: [Cross-Repository Gate and Delivery Plan](DEV-TASK-022-CROSS-REPOSITORY-GATE-AND-DELIVERY-PLAN.md); [Live Gate Evidence Ledger](DEV-TASK-022-LIVE-CROSS-REPOSITORY-GATE-EVIDENCE-LEDGER-2026-12-07.md) (§12)
- Status: **Reconciliation record — candidate results only; no gate closure, approval or implementation authorization**
- Evidence baseline: 2026-12-09 read-only refresh; exact SHAs and CI runs cited in Ledger §12
- Source revisions actually consulted: dev-ai-om `main` @ `fb89f19` (working tree), cognition docs, both DEV-TASK-022 independent reviews, SEM R3 review incl. 2026-12-08 addendum; GitHub state at 2026-12-09 for `Idevance/ai-pm` @ `1e85c77d`, `Idevance/sem` @ `73e64369`, `Idevance/linux-runner` @ `59380b34`, `Idevance/window-runner` @ `1203a074`

## 1. Review finding reconciliation matrix

Every finding from the two independent design reviews, the SEM R3 review, and its 2026-12-08 addendum is reconciled below against the 2026-12-09 evidence. Disposition vocabulary: **Resolved** (evidence now supports the finding's required disposition), **Standing** (finding remains a live constraint), **Escalated** (new evidence widens or hardens the finding), **Open-Owner** (blocked on an Owner decision).

| Finding | Source | Required disposition | Status at 2026-12-09 | Reconciliation |
|---|---|---|---|---|
| F-022-01 host inventory is not a ProjC object | Review 1 | Keep host inventory as SEM operational metadata | **Resolved (as design contract)** | §18.1 ownership matrix holds; ProjC taxonomy re-verified unchanged at ai-pm `1e85c77d` (three object types; migrations 0025/0026) |
| F-022-02 no Runner-origin ProjC contract | Review 1 | Design distinct Runner-origin intake contract | **Standing** | `origin_kind` six values and `source_kind` nine values re-read unchanged at `1e85c77d` (`0025` lines 207/264; `proposal.rs` lines 51–56/595); no `runner_observation` anywhere |
| F-022-03 ProjC `implements` ≠ PC validation | Review 1 | Keep Run/Delivery authoritative; do not reuse `implements` | **Standing** | No opposing evidence; `pc.evidence` re-read unchanged (test_result on object revision, no Run pins) |
| F-022-04 separate transport auth / attestation / receipt proofs | Review 1 | Specify three distinct proofs; label trust level | **Standing** | Data Channel V1 draft still DRAFT/not wire-frozen on PR #23 branch only; internal-http still plaintext; new identity caveat (§3 below) reinforces this |
| F-022-05 validation dimensions are orthogonal | Review 1 | Model five orthogonal dimensions | **Standing** | No opposing evidence; no real-run evidence exists that would exercise the model |
| F-022-06 evidence vs ProjC source idempotency | Review 1 | Independent idempotency per layer; recheck schema | **Standing** | Re-check done at `1e85c77d`: source registration still has no natural-key uniqueness (0025 structure unchanged); no intake ledger exists |
| F-022-07 real Runner delivery is a hard upstream gate | Review 1 | Phase 2 real E2E before cognition ingestion | **Standing** | Still no real Runner E2E anywhere: SEM PR #28 unmerged; runners have no Data Channel clients; ai-pm `MockSemPort`/fake executor on master; DEV-TASK-021 Proposed |
| F-022-08 collection authorization / shared-host privacy | Review 1 | Separate SEM health vs project-authorized collection | **Standing** | §18.5 policy unchanged; no upstream contract movement touches it |
| F-022-R2-01 Data Channel ≠ general evidence transport | Review 2 | Keep V1 scope; extension is separate design | **Standing** | Draft unchanged at `d7301648` since 2026-12-04; non-goals unchanged; G6-A still not started |
| F-022-R2-02 internal-http is not transport security | Review 2 | Label trust level accurately; extensions under SEM authority | **Standing** | Draft unchanged; no new trust claims found |
| F-022-R2-03 PC `test_result` exists but lacks traceability pins | Review 2 | Reuse evidence mechanism; propose PC-owned extension for pins | **Standing** | Re-verified at `1e85c77d`: `pc.evidence` columns unchanged, no run/delivery/attempt/verifier/environment |
| F-022-R2-04 three seeded object types; separate allowlists | Review 2 | Keep taxonomy explicit; treat source_kind/origin_kind as distinct decisions | **Standing** | Re-verified unchanged |
| F-022-R2-05 source idempotency weaker than evidence idempotency | Review 2 | Transactional source idempotency before retryable intake | **Standing** | No change on master |
| F-022-R2-06 SEM Data Channel R2/R3 not approved; hard gate | Review 2 | R3 exact-head review; owner decisions; wire-freeze | **Partially resolved** | R3-01/R3-02 PASS (2026-12-08 addendum) closed the concurrency findings; PR #28 still Draft/unmerged with zero GitHub review events; §14.2/§14.3/§14.5 and wire-freeze open |
| F-022-R2-07 Runners are not Data Channel clients; stale Windows docs | Review 2 | No clients before freeze; reconcile Windows docs | **Standing** | Still true on both mainlines (window main unchanged → stale-WSS wording still on default branch); identity branches remain identity-only (+ mutual key rotation), unmerged, no PRs |
| F-022-R2-08 resource telemetry is operational, not cognition | Review 2 | Keep in SEM operational state | **Standing** | No opposing evidence |
| R3-01 claim/release lock-order deadlock | SEM R3 review | Fix + deterministic PG regression | **Resolved** | PASS at PR #28 exact head `1e29520` (2026-12-08 addendum); CI 47859635196 / 47859635294 success re-verified 2026-12-09 |
| R3-02 per-Runner retention serialization | SEM R3 review | Serialize insert/prune + regression | **Resolved** | PASS at same exact head (same addendum) |
| R3-X-01 planned-rotation exact-replay | PR #33 record | Independent closure | **Standing** | PR #33 body still lists it open at `eb4524b7` |
| §14.2 freshness/admission, §14.3 session-revocation CLI, §14.5 validator coverage | SEM Data Channel draft | Owner decisions / contract closure | **Partially changed → still Open-Owner** | §14.3 has a decided direction (IDL-OD-08: remove `recover-key`; revoke implemented in PR #35), but contract closure/wire-freeze has not happened; §14.2/§14.5 untouched |

New 2026-12-09 items that widen prior findings:

1. **Identity-lifecycle review independence withdrawn.** PR #33's R6 review is owner-directed same-executor, explicitly "not independent security review or production approval"; R4-X independent review had returned CHANGES_REQUIRED on R5. This escalates the trust side of F-022-04: the identity chain's upstream contract currently has weaker review evidence than the design assumed. Reconciliation: Design V1.2 §20.2 makes independent identity-lifecycle security review an explicit §18.6 gate-1 requirement; a permanent owner waiver must be recorded as risk acceptance.
2. **Revoke-path quiescence downgrade.** The 900-second quiescence gate is not enforced on the revoke path (recorded in PR #33). Reconciliation: listed in the Owner decision register (ODR-05) for explicit acceptance or remediation before gate 1 can pass.
3. **SDK distribution unsettled.** `idevance-sem-protocol 0.1.0` wrapper merged but unpublished (publish run 48064352956 failed; fix branch `e9b3fc68` CI failing, no PR; crates.io 404). Reconciliation: recorded in ODR-04; affects implementation logistics only.

## 2. Updated cross-repository dependency and implementation sequence

The dependency order in [Gate Plan §2](DEV-TASK-022-CROSS-REPOSITORY-GATE-AND-DELIVERY-PLAN.md) is unchanged and remains authoritative. This section restates the sequence with current entry-state evidence and the next concrete actions per node. No node is marked passed.

```text
[G0] SEM contract authority            — BLOCKED (unchanged core; identity sub-area progressed, review independence caveat added)
   ├─ next: SEM owner closes §14.2/§14.3/§14.5 and publishes a wire-freeze candidate of Data Channel V1 (PR #23/#24 stack)
   ├─ next: resolve publish-wrapper failure (fix/sem-contract-publish-api-guard) and publish or defer idevance-sem-protocol 0.1.0   [logistics, not a gate]
   └─ next: identity lifecycle: independent security review of R6 (PR #33) + PR #35, R3-X-01 closure, quiescence-downgrade decision (ODR-05)
[G1] SEM R3 + merge                     — R3 sub-gate passed at 1e29520; full gate BLOCKED (PR #28 unmerged)
[G2-L] Linux client                     — BLOCKED on G0/G1; linux main gained LNX-07 local containment (PR #19 merged; issue #18 open) — usable foundation, not gate progress
[G2-W] Windows client                   — BLOCKED on G0/G1; unchanged
[G3] Interop                            — BLOCKED (no clients)
[G4] AI-PM real Run                     — BLOCKED; prerequisite DEV-TASK-021 still Proposed; mock executor still current on master 1e85c77d
[G5] Delivery/Review/Acceptance         — BLOCKED on G4
[G6-A] Evidence transport extension     — CONDITIONAL on wire-freeze; unchanged
[G6-B] PC traceability extension        — CONDITIONAL; pc.evidence pins still absent (re-verified)
[G7] ProjC intake safety                — BLOCKED; allowlists and idempotency state unchanged
[G8] Quarantined pilot                  — BLOCKED (all upstream)
[G9] Independent closure                — NOT STARTED
```

Parallelization note (unchanged rule, updated evidence): Linux and Windows client work may proceed in parallel only after G0/G1; the two identity branches and the merged LNX-07 containment work are foundations only and confer no gate credit. AI-PM PR #26 (runner retirement) remains unmerged, so any G4 planning must still account for `apps/ai-pm-runner` being present on master.

## 3. Owner decision register

Register of decisions that are reserved to the Owner and currently unresolved or newly raised by this refresh. Existing decisions are listed with their state; none of the entries below authorizes implementation by itself.

| ID | Decision | Domain / repository | State at 2026-12-09 | Blocking effect |
|---|---|---|---|---|
| ODR-01 | ProjC Runner-origin intake: add `runner_observation` to `source_kind` and/or `origin_kind`, dedicated intake entry point, actor/audit semantics | ai-pm ProjC | **Open** (allowlists unchanged at `1e85c77d`) | Blocks G7 and any pilot |
| ODR-02 | PC-owned validation-evidence model (Run/Delivery/attempt/verifier/environment pins) vs staying with object-revision `test_result` | ai-pm PC | **Open** (`pc.evidence` unchanged) | Blocks G6-B and §16 item 3 |
| ODR-03 | Evidence transport extension (G6-A): whether Runner-produced test/artifact payloads need a SEM-owned channel; envelope, size, storage, fetch | SEM + runners + ai-pm | **Open** (Data Channel V1 scope still excludes it) | Blocks evidence-class intake beyond process observations |
| ODR-04 | Publish `idevance-sem-protocol 0.1.0` (crates.io/Kellnr) and reconcile the failed publish-guard run and `fix/sem-contract-publish-api-guard` | sem | **Open, logistics** (publish attempted 2026-12-08, failed; fix branch CI failing, no PR) | Affects SDK distribution assumptions only; not an architecture gate |
| ODR-05 | Accept or remediate the revoke-path quiescence-gate downgrade (900s not enforced on revoke) recorded in SEM PR #33 | sem identity | **Open, new 2026-12-09** | Gate 1 of §18.6 cannot pass without explicit acceptance or fix |
| ODR-06 | Independent security review for identity lifecycle R6/PR #35: commission it, or record a permanent, explicit risk-acceptance waiver of independent review | sem identity | **Open, new 2026-12-09** (R6 review is owner-directed same-executor by waiver) | Gate 1 of §18.6; also affects G0 exit credibility |
| ODR-07 | Retention classes, artifact retention, unattended vs request-only collection classes, corroboration level for high-impact claims, offline buffering limits, cross-repo protocol versioning (design §16 residual items) | cross-repo | **Open** (carried from §16) | Required before Phase 1 authorization |
| — | Previously decided (recorded for traceability): **IDL-OD-08** — remove legacy `recover-key` before `runner revoke` ships | sem identity | **Decided 2026-12-08**; implemented in Draft PR #35 | None; implementation merge still gated |
| — | Previously decided: Data Channel Scheme A — HTTP transport-replaceable (owner, 2026-12-05) | sem | Decided; wire-freeze still pending | None directly |

## 4. Implementation prerequisites before any tranche

Carried unchanged from the gate plan §7 sequencing prohibitions, restated with the two new 2026-12-09 emphases:

- No Runner Data Channel client work before Data Channel V1 wire-freeze and G1 closure; identity branches and LNX-07 containment do not change this.
- No cognition-ingestion work (G7–G8) before G4–G5 real-loop evidence; the mock-executor state on ai-pm master is unchanged.
- No retryable ProjC source intake before transactional source idempotency (ODR-01 context).
- Identity lifecycle requires the ODR-05/ODR-06 dispositions before §18.6 gate 1 can be marked passed; CI success on PR #35 (runs 47941824840 / 47941837171 / 47941837148) does not substitute for review.
- Every gate closure must be recorded against exact commits, CI runs and environment per Gate Plan §9; later HEADs do not inherit gate credit.

## 5. Disposition

DEV-TASK-022 remains **In Progress** and conditional for design continuation only. This reconciliation is a candidate record for independent Project Control Session review; it closes no review finding beyond those already closed by cited evidence, authorizes nothing, and does not mark any gate passed.
