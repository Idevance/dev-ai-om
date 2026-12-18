# DEV-TASK-022 — Cross-Repository Gate and Delivery Plan

- Plan ID: `PLAN-DEV-TASK-022-GATES-01`
- Related task: [DEV-TASK-022](../dev/tasks/DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md)
- Related design: [Runner Evidence → AI-PM Cognition Integration Design V1](RUNNER-EVIDENCE-AI-PM-COGNITION-INTEGRATION-DESIGN-V1.md)
- Status: **Planning baseline — dependency order only; no implementation authorization**
- Date: 2026-12-07

## 1. Purpose and disposition

Turn the second independent review findings into an executable, repository-owned sequence of gates. This plan clarifies which repository must establish which contract before the next repository can safely depend on it.

The current disposition remains:

**Conditional acceptance for continued design only. Not design freeze. Not implementation-ready.**

The plan is a dependency and acceptance baseline, not an instruction to begin source changes. Each implementation tranche, runner enrollment, credential operation, host execution, PR creation, merge, deployment or release requires separate explicit Owner authorization.

## 2. Dependency graph

```text
SEM identity lifecycle + Data Channel contract
                |
                v
SEM R3 independent review and protocol wire freeze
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
AI-PM real Run reconciliation and Delivery loop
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

## 3. Gate register

| Gate | Owning repository/domain | Required work | Entry criteria | Exit evidence | Blocks |
|---|---|---|---|---|---|
| G0 — Contract authority | SEM | Resolve identity lifecycle and Data Channel contract decisions; publish one authoritative protocol version and fixtures | Current SEM PR/review state refreshed; owner decisions recorded | Approved protocol specification, versioned schemas, canonicalization/signature rules, error/retry semantics, compatibility policy and test vectors | All Runner clients |
| G1 — SEM R3 | SEM | Complete independent R3 review of Data Channel hardening PR #28 and close all blocking findings | PR #28 exact head and CI captured; R2 findings enumerated | R3 disposition accepted; required changes merged under SEM owner authority; exact-head CI green | Wire freeze and clients |
| G2-L — Linux client | smark-linux-runner | Implement SEM enrollment/session/data-channel client against frozen contract; preserve Linux-specific supervision behavior | G0/G1 complete; Linux platform requirements and identity lifecycle approved | Exact-head CI; protocol fixture tests; enrollment/revocation tests; heartbeat, dispatch, receipt, process started/exited/uncertain tests; real Linux host evidence | Interop and AI-PM real Run |
| G2-W — Windows client | smark-window-runner | Implement SEM enrollment/session/data-channel client against frozen contract; reconcile stale WSS documentation with approved transport; preserve Windows Job Object and service/session distinctions | G0/G1 complete; Windows transport and identity decisions approved | Exact-head CI; protocol fixture tests; enrollment/revocation tests; heartbeat, dispatch, receipt, process started/exited/uncertain tests; real Windows host evidence; docs match contract | Interop and AI-PM real Run |
| G3 — Cross-platform interop | SEM + both Runner owners | Prove both platforms interoperate with the same frozen contract and fixtures | G2-L and G2-W accepted at exact commits | Cross-platform matrix, replay/sequence/fencing tests, reconnect/offline recovery, duplicate receipt behavior, platform-specific qualification | AI-PM real Run |
| G4 — AI-PM real Run | ai-pm | Reconcile authenticated SEM/Runner events with server-owned Run/Task/revision bindings; exercise real process lifecycle and failure recovery | G3 complete; AI-PM adapter contract and test environment authorized | Real-host E2E (not fake executor); start/exit/uncertain; retries, late/duplicate events, fencing, cancellation/termination, reconciliation and audit evidence | Delivery/Acceptance validation |
| G5 — Delivery/Review/Acceptance | ai-pm | Prove execution completion, delivery submission, review and human acceptance remain distinct and correctly linked | G4 accepted | E2E records and tests showing separate state transitions, evidence links, human-only acceptance, no process-exit auto-acceptance | Cognition ingestion |
| G6-A — Evidence transport extension | SEM + Runner + ai-pm | Add bounded test/artifact evidence transport only if the product needs Runner-produced payloads beyond current process observations/receipts | G0 wire freeze; explicit evidence classes, size limits, storage/fetch ownership and threat model approved | Versioned envelope, integrity/authenticity claims, digest verification, fetch/retention policy, cross-platform fixtures and adversarial tests | Test/artifact evidence intake only |
| G6-B — PC traceability | ai-pm PC | Extend current `test_result` attachment with immutable Run/Delivery/attempt/verifier-definition/environment pins if validation claims require them | G4/G5 evidence model stable; exact current PC schema/API re-audited | Migration/API contract, revision pin semantics, verifier identity/version, environment snapshot identity, negative tests and compatibility policy | PC validation association |
| G7 — ProjC intake safety | ai-pm ProjC | Add transactional natural-key idempotency for source registration and explicitly designed Runner-origin source/proposal contracts | Runner source identity and evidence envelope frozen; G4 accepted; current ProjC schema re-audited | Unique/transactional source-intake identity; retry/concurrency tests; separate source_kind/origin_kind allowlist changes; audit/provenance; no direct publication | ProjC pilot |
| G8 — Quarantined pilot | ai-pm + SEM | Accept a restricted, read-only/quarantined stream of eligible evidence into candidate ProjC records; no automatic publication or PC truth mutation | G4/G5/G7 complete; G6 gates complete when applicable; security review passed | End-to-end evidence lineage, deduplication, stale/revoked identity rejection, project-scope isolation, redaction, conflict handling, operator rollback/disable procedure | Broader rollout |
| G9 — Independent closure | Independent reviewers + Owner | Review exact deployed/released versions, source, CI, security evidence and operational controls | G8 evidence package complete | Findings resolved; explicit Owner decision on scope and rollout | Any broader rollout |

## 4. Current known blockers

These are the blockers recorded by the 2026-12-07 second independent review. They must be refreshed against live repository heads before any tranche starts.

1. **SEM PR #28 is still Draft and requires R3 independent review before merge.** SEM PR #24 Data Channel V1 is also Draft; R1 PR #25 and cross-repository G1 PR #26 remain review-gated.
2. **SEM identity lifecycle is not closed.** PR #33 (revoke/re-enrollment design) remains Draft and has a separate fresh-review/Owner-decision dependency.
3. **The Data Channel contract is not frozen.** Current V1 covers identity-bound sessions, heartbeat/resource reports, pull/long-poll dispatch, receipts, process observations and release instructions. It does not define arbitrary test/artifact transfer or a Runner-signed evidence envelope.
4. **Transport security must not be overstated.** SEM internal-http is plaintext and is not transport security. A signed SEM receipt is not proof that a host observation is true.
5. **Neither Runner mainline contains a SEM Data Channel client** at the audited snapshot.
6. **Windows transport documentation is inconsistent.** Its README describes WSS while the newer SEM V1 direction is HTTP/transport-replaceable. Do not choose or implement transport from stale documentation; reconcile against the frozen SEM contract.
7. **AI-PM real Run loop is not proven.** The audited S05 E2E uses a fake executor. Real process lifecycle, retries, late events and Delivery/Review/Acceptance still require real integration evidence.
8. **ProjC source intake is not retry-idempotent at the database boundary.** `projc.register_source` lacks a natural-key uniqueness constraint/transactional intake ledger; evidence identity uniqueness does not repair source-registration duplication.
9. **PC traceability is incomplete for the intended claim.** `test_result` can attach to a PC object revision, but the audited model has no dedicated Run/Delivery/attempt/verifier/environment pins.
10. **ProjC and PC must remain separate.** Repository/module facts are ProjC candidates; product Feature/Scenario validation is a PC concern. A ProjC `implements` relationship is not test validation.

## 5. Required contract decisions before implementation

The following must be settled by the owning repository/Owner and reflected in versioned specifications before dependent implementation:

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

## 6. Cross-platform acceptance matrix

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

## 7. Explicit sequencing rules

- Do not start either Runner's protocol client against an unfrozen SEM draft. Local scaffolding may only be separately authorized and must not be represented as interoperable.
- Linux and Windows may implement in parallel after G0/G1, but both must consume the same published schema and fixture version.
- Do not begin AI-PM cognition ingestion as a shortcut around the real Run and Delivery loop.
- Do not use SEM receipts as Runner truth attestation.
- Do not treat host capacity/resource reports as ProjC facts or PC validation evidence.
- Do not enable retrying source intake before transactional idempotency exists.
- Do not create a PC validation relation by overloading ProjC relationships.
- Do not enable a cognition pilot until cross-project isolation, revocation, replay, digest substitution and redaction tests pass.
- A passed gate is recorded against exact repository commit(s), CI run(s), environment and evidence artifact references. A later HEAD does not inherit a prior gate automatically.

## 8. Repository ownership and change inventory

| Repository | Likely change area (proposal only) | Owner's proof obligation |
|---|---|---|
| `smark-sem` | Identity lifecycle, Data Channel schema/state machine, fixtures, security claims, optional evidence transport | Protocol authority, R3 closure, versioning and server-side verification |
| `smark-linux-runner` | Enrollment/session client, event mapping, local buffering/retry, Linux-specific supervisor integration | Real Linux-host evidence and fixture conformance |
| `smark-window-runner` | Enrollment/session client, transport-doc reconciliation, event mapping, local buffering/retry, Job Object integration | Real Windows-host evidence and fixture conformance |
| `ai-pm` | Run reconciliation, Delivery evidence, optional PC traceability, ProjC intake/idempotency | Project-scope enforcement, transactional correctness, governance and audit |
| `dev-ai-om` | Cognition contract, gate plan, task tracking, review records and product decisions | Accurate authority map; never substitute docs for source proof |

## 9. Gate evidence record template

Every gate closure must record:

- Gate ID and disposition.
- Repository and exact commit SHA(s).
- Protocol/schema/fixture version.
- CI workflow run IDs and conclusion at those exact heads.
- Test environment and whether it was real-host, simulated or mocked.
- Test cases, results and evidence artifact digests/locations.
- Independent reviewer and review date.
- Open findings, accepted limitations and expiry/revalidation triggers.
- Explicit Owner authorization reference for implementation/runtime operations where applicable.

## 10. Status and next action

- DEV-TASK-022 remains **In progress**.
- Design remains conditional for continued design only.
- This plan does not close any upstream gate and does not claim current implementation progress.
- Next valid work item is an explicitly scoped, read-only refresh of live SEM/Runner/AI-PM PRs, default-branch heads and CI evidence, followed by a gate-by-gate evidence ledger. Any source implementation must wait for separate authorization.



## Live evidence snapshot — 2026-12-07

The live refresh is recorded in [DEV-TASK-022 Live Cross-Repository Gate Evidence Ledger](DEV-TASK-022-LIVE-CROSS-REPOSITORY-GATE-EVIDENCE-LEDGER-2026-12-07.md).

Important delta from the historical audit:
- Linux `feat/linux-sem-identity-v1` and Windows `feat/windows-sem-identity-v1` now contain SEM Runner Identity clients with successful exact-head CI. These are identity-only feature branches, not Data Channel clients, and neither is merged or has an open PR at snapshot time.
- Windows feature-branch SEM integration documentation now explicitly supersedes WSS with the HTTP Data Channel direction. This does not resolve the default-branch documentation until that branch is integrated.
- SEM PR #28 R2 has successful exact-head CI but remains Draft pending R3 independent review.
- SEM PR #33 R6 has successful exact-head contract validation but remains Draft pending fresh independent review and IDL-OD-08.
- All four relevant default-branch heads remain unchanged from the prior audit anchors.
- AI-PM current master has no exact-head green CI evidence in this snapshot; PR #48 has a failing PA-08 run on its own head and is unrelated to the Runner integration gate.

No implementation gate is marked passed by this snapshot.


## SEM Data Channel R3 review snapshot — 2026-12-07

The exact-head read-only review is recorded in [SEM Data Channel V1 R3 Independent Source Review](../reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md).

- Target: SEM PR #28, head `a62e728b2a810165597a652b5e84898d04159b14`, base PR #24 head `22a363a923d971adcde70854ae37a0d2041ed050`.
- Exact-head CI: `47538727335` and contract validation `47538727340` both SUCCESS.
- R3 disposition: **CHANGES_REQUIRED**. R3-01 identifies a claim/release execution↔delivery row-lock order inversion that can deadlock. R3-02 identifies a concurrent resource-report insert/prune race that can exceed keep-last-N.
- PR #28 remains Open/Draft/unmerged. This review is not a GitHub review event or approval.
- §14.2/§14.3 Owner decisions and §14.5 validator extension remain open; Data Channel V1 remains DRAFT / NOT wire-frozen.

G0/G1 remain blocked. Do not begin Runner Data Channel implementation, mark protocol frozen, or treat CI success as acceptance until both findings are fixed, exact-head regression tests and CI pass, a fresh review accepts the new head, and the outstanding Owner/contract gates are resolved.


## SEM R3 remediation task registration — 2026-12-07

Registered [DEV-TASK-023 — SEM Data Channel R3 Concurrency Remediation](../dev/tasks/DEV-TASK-023-sem-data-channel-r3-concurrency-remediation.md) from the two findings in the exact-head R3 review.

- R3-01: align claim/release execution↔delivery row lock ordering and add a deterministic real-PostgreSQL concurrency regression test.
- R3-02: serialize per-Runner resource report insert/prune and add a concurrent keep-last-N PostgreSQL regression test.
- Required proof: exact new PR head, targeted PostgreSQL tests, full CI and contract validation, followed by a fresh independent review.

DEV-TASK-023 is Proposed and awaits explicit SEM Owner authorization/implementation assignment. G0/G1 remain blocked; this task registration does not change SEM source or authorize Runner Data Channel integration, protocol freeze, PR merge or deployment.


## SEM R3 fresh independent review result — 2026-12-08

The prior R3 review snapshot above is historical and is superseded for the R3 concurrency findings by the fresh exact-head review addendum in [SEM Data Channel V1 R3 Independent Source Review](../reviews/SEM-DATA-CHANNEL-R3-INDEPENDENT-REVIEW-2026-12-07.md).

- SEM PR #28 exact head: `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`; PR remains Open / Draft / unmerged.
- Exact-head CI run `47859635196`: SUCCESS.
- Exact-head SEM Protocol Contract Validation run `47859635294`: SUCCESS.
- R3-01 claim/release lock-order finding: **independently reviewed PASS**.
- R3-02 per-Runner resource retention finding: **independently reviewed PASS**.
- DEV-TASK-023 R3 remediation and independent-review work: **complete**.

### Gate interpretation

- The **R3 technical-review sub-gate is satisfied** at the exact SEM PR #28 head above.
- **G1 is not declared fully passed**: PR #28 remains unmerged, and the gate's owner-controlled integration/merge and complete exact-gate evidence criteria remain outstanding.
- **G0 remains blocked**: Data Channel V1 is still not wire-frozen. The separate §14.2 freshness/admission policy, §14.3 session-revocation CLI decision and §14.5 contract-validator coverage remain open; §14.4 uncertain/unreachable reconciliation remains outside V1 as specified.
- G2-L/G2-W Data Channel client implementation must remain gated on G0/G1 closure. Identity-only Runner feature branches are not Data Channel clients.
- This refresh did not re-audit current Linux Runner, Windows Runner or AI-PM heads/PRs. The 2026-12-07 ledger entries for those repositories remain historical snapshots and must be refreshed before their gates are reconsidered.

No PR merge, protocol freeze, Runner/AI-PM source change, enrollment, host operation, deployment or release was performed or authorized by this documentation update.


## Cross-repository prerequisite refresh — 2026-12-08

This is a live GitHub metadata/check-run refresh, not a source audit or runtime test. It updates the 2026-12-07 ledger only for the explicitly listed refs.

| Repository | Default branch head | Current relevant branch/PR evidence | Gate consequence |
|---|---|---|---|
| `smark-sem` | `main` `4c4bce7038d1d67b49fdea13e74bf94ce85810a9` | PR #28 head `1e29520cfddf7f35e003f65fbcd84de1bacd62c1`, Open/Draft; R3 review PASS and exact-head CI/contract validation success. PRs #23/#24/#25/#26 remain Open/Draft. PR #33 R6 head `2bb425f42b3666a771bcd865e03bed9a40f77854`, Open/Draft; exact-head `validate-contracts` check success, but fresh independent review and IDL-OD-08 owner decision remain open. |
| `smark-linux-runner` | `main` `0e135683adf4744a845b8d80a33857c07287e264` | No open PR. Identity feature branch `feat/linux-sem-identity-v1` at `f78dca33853ce7876f62606735aacaf55ad51083`; exact-head Linux check success. |
| `smark-window-runner` | `main` `1203a07472177485f56e3d086225e2fc8f06b460` | No open PR. Identity feature branch `feat/windows-sem-identity-v1` at `c287991336beafe836723aff20bd82463b844080`; exact-head Windows build/test check success. |
| `ai-pm` | `master` `c966f7ca421691e0676ccd965f38b81b46a35fa5` | PR #26 runner-retirement remains Open/Draft at `86c0d3b7e70eced314ebe71afd84711f5b5badcb`; PR #48 is also Open/Draft but is unrelated MCP permission work. Current master has no check runs on this exact SHA in the queried Checks API. |

### Updated gate assessment

- **G0 — Blocked.** R3 is no longer the blocker, but the SEM Data Channel contract stack remains Draft. SEM identity lifecycle PR #33 R6 still needs fresh independent review; IDL-OD-08 is unresolved; the PR #33 exact-head contract check does not replace source/security review or owner decision.
- **G1 — R3 review sub-gate passed; full gate remains blocked.** PR #28 is still Draft/unmerged, and the upstream protocol/implementation review stack (#23/#24/#25/#26) remains Draft.
- **G2-L/G2-W — Blocked.** Identity-only feature branches have exact-head CI success but are not Data Channel clients, are not merged and have no open PRs. Do not begin Data Channel client implementation until G0/G1 closure.
- **G3+ — Blocked/not proven.** No new cross-platform Data Channel interop, real AI-PM Run reconciliation, Delivery/Review/Human Acceptance or cognition-ingestion evidence was found in this metadata refresh.

The default-branch heads above are unchanged from the prior audit anchors. This refresh does not claim that the source trees or runtime environments were re-tested. The next upstream review item is SEM PR #33 R6 identity-lifecycle design review plus resolution of IDL-OD-08; afterward, refresh the SEM protocol stack before considering Runner Data Channel implementation.


## Live refresh — 2026-12-09

The full 2026-12-09 refresh is recorded in [Ledger §12](DEV-TASK-022-LIVE-CROSS-REPOSITORY-GATE-EVIDENCE-LEDGER-2026-12-07.md) and reconciled per finding in [DEV-TASK-022 Review Reconciliation and Owner Decisions](DEV-TASK-022-REVIEW-RECONCILIATION-AND-OWNER-DECISIONS-2026-12-09.md). Gate-level deltas:

- All four default branches refreshed (ai-pm `1e85c77d`, sem `73e64369`, linux-runner `59380b34`, window-runner unchanged); repositories renamed under the Idevance org.
- **G0** — still Blocked. Identity sub-area progressed (IDL-OD-08 decided; PR #34 mutual key rotation merged; revoke design PR #33 R6 and implementation PR #35 Draft with verified green CI), but the R6 review is owner-directed same-executor and explicitly not independent; R3-X-01 and the revoke-path quiescence downgrade remain open. The §18.6/§20.2 gate-1 requirement now explicitly demands independent identity-lifecycle security review.
- **G1** — unchanged: R3 review sub-gate passed at PR #28 `1e29520`; full gate blocked (unmerged).
- **G2-L** — still Blocked as a Data-Channel gate; non-gate progress: LNX-07 real cgroup acceptance merged to main (PR #19), issue #18 open.
- **G2-W** — unchanged Blocked (main and identity branch untouched).
- **G3–G9** — unchanged Blocked/not proven; ai-pm real Run still unproven (mock executor on master `1e85c77d`; DEV-TASK-021 Proposed).
- New logistics item (not a gate): `idevance-sem-protocol 0.1.0` publish wrapper merged but unpublished; publish attempt failed; fix branch `fix/sem-contract-publish-api-guard` @ `e9b3fc68` CI failing, no PR.

No gate is passed by this plan update. Owner decisions are registered as ODR-01…ODR-07 in the reconciliation document.
