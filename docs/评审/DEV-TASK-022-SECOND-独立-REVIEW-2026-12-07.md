# DEV-TASK-022 Second Independent Review — 2026-12-07

- Review ID: REVIEW-DEV-TASK-022-02
- Reviewed design: [Runner Evidence → AI-PM Cognition Integration Design V1](../designs/RUNNER-EVIDENCE-AI-PM-COGNITION-INTEGRATION-DESIGN-V1.md), including Section 18 V1.1 refinements
- Related task: [DEV-TASK-022](../dev/tasks/DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md)
- Disposition: **CONDITIONAL — V1.1 materially improved, but not design-frozen and not implementation-ready**
- Review date: 2026-12-07
- Review type: second-pass independent source-contract and cross-repository dependency review
- Source baselines:
  - AI-PM `master`: `c966f7ca421691e0676ccd965f38b81b46a35fa5`
  - SEM `main`: `4c4bce7038d1d67b49fdea13e74bf94ce85810a9`
  - Linux Runner `main`: `0e135683adf4744a845b8d80a33857c07287e264`
  - Windows Runner `main`: `1203a07472177485f56e3d086225e2fc8f06b460`
- PR state snapshot: 2026-12-07; exact open PR heads are recorded below.
- Not performed: local builds, runtime tests, CI execution, live host enrollment, G2/G3 interoperability, deployment or production-security testing.

## 1. Executive result

V1.1 corrects the largest domain-boundary errors from the first review:
- Runner host inventory remains SEM operational metadata by default.
- ProjC Runner-origin intake is explicitly a future source/origin contract, not an existing API.
- PC `test_result` evidence is recognized as an existing capability, while the missing Run/Delivery traceability pins are stated precisely.
- The design no longer assumes a new Runner signature layer is part of SEM Data Channel V1.

The responsibility split remains sound. However, current repository evidence proves that the two Runner implementations are still standalone local supervisors, while SEM Data Channel V1 remains Draft and review-gated. The current SEM contract also does not transport arbitrary evidence artifacts or define a Runner-signed evidence envelope. Therefore the cognition integration is still a future phase, not a feature that can be wired directly today.

## 2. Findings

### F-022-R2-01 — Do not treat the current SEM Data Channel as a general evidence/artifact transport
- Severity: **P1 — protocol scope**
- Evidence:
  - SEM `docs/protocol/RUNNER-SEM-DATA-CHANNEL-V1-DRAFT.md` declares itself Draft and not wire-frozen.
  - Its V1 scope is sessions, heartbeat, resource reports, pull/long-poll delivery, receipts, process observations and release instruction delivery.
  - Its non-goals explicitly exclude evidence-fetch endpoints and business Task semantics.
  - SEM Data Channel PR #24 remains Draft; PR #28 R2 hardening remains Draft and says not to merge before R3 independent review.
- Problem:
  - A process observation (`started` / `exited` / `uncertain`) is not a test report, artifact package, verifier result or product acceptance record.
  - The design's future evidence envelope and content-addressed artifact flow must not be described as capabilities of Data Channel V1.
- Required disposition:
  - Keep Data Channel V1 responsible only for its declared execution-control/observation scope.
  - Define test reports, logs, artifacts and evidence retrieval as a separate protocol/API extension or a separately owned artifact channel.
  - Do not route large evidence payloads through the existing heartbeat/resource/observation DTOs.
- Status: **Addressed in revised design as a V1 boundary; extension remains future design work.**

### F-022-R2-02 — Current Data Channel trust is not transport security or host-truth attestation
- Severity: **P1 — security/trust semantics**
- Evidence:
  - SEM Data Channel V1 draft reuses enrolled Runner identity, key-version-bound PoP sessions and SEM Service Identity signing.
  - The draft's `internal-http` mode explicitly sends session IDs, heartbeat/resource data and prompt bodies unencrypted on the controlled network segment; it is not transport security.
  - The V1 draft does not define a Runner-signed evidence envelope or hardware-backed attestation.
- Problem:
  - Authenticated Runner identity and a SEM receipt establish which enrolled identity submitted/was accepted for a payload. They do not prove that a compromised host reported truthful process/test facts.
  - A new signature profile designed only in AI-PM would conflict with SEM protocol authority.
- Required disposition:
  - V1 must reuse SEM's identity/session contract and accurately label the trust level.
  - Any Runner-origin signature, hardware attestation, or evidence artifact channel must be designed under SEM protocol authority first and separately approved.
  - Keep the internal-HTTP deployment risk visible; do not call the current channel production-secure.
- Status: **Addressed in revised design.**

### F-022-R2-03 — PC has test-result evidence attachment, but no proven Run/Delivery traceability contract
- Severity: **P1 — cognition association semantics**
- Evidence:
  - AI-PM `crates/pm-application/src/pc/evidence.rs` defines `register_evidence`.
  - PC evidence supports `evidence_type='test_result'` and attaches the evidence to a specific PC object revision; code/test/commit evidence requires a file path and commit SHA, and evidence has a content hash.
  - The current evidence row does not expose dedicated Run ID, Delivery ID/attempt, verifier-definition revision or environment snapshot fields.
  - ProjC `implements` remains a technical relation from repository_module to PC feature_module, not a test-validation relation.
- Problem:
  - It is inaccurate to say PC has no typed test evidence association at all.
  - It is equally inaccurate to treat the existing evidence row as a complete Run-to-Feature/Scenario verification record.
- Required disposition:
  - Reuse the existing PC evidence mechanism for the supported object-revision attachment semantics.
  - Keep Run/Delivery as authoritative execution records.
  - If product validation traceability is required, propose a PC-owned extension that pins the PC revision, acceptance criterion, verifier definition, repository commit, Run attempt, Delivery, environment and immutable evidence digest.
  - Do not reuse `implements`.
- Status: **Addressed in revised design; extension remains open.**

### F-022-R2-04 — ProjC has three seeded object types; relationship/conflict are separate aggregates
- Severity: **P2 — model precision**
- Evidence:
  - AI-PM migration `0025_projc_domain_bootstrap.sql` seeds exactly `repository`, `tech_stack` and `repository_module` in `projc.object_type`.
  - Migration `0026` separately introduces relationship and conflict aggregates.
  - Migration 0025 has a nine-value `projc.source.source_kind` CHECK; `projc.proposal.origin_kind` has a separate six-value CHECK.
- Problem:
  - Historical documentation uses “six-object” terminology for the wider ProjC model; that must not be interpreted as six rows in the `object_type` dictionary.
  - A Runner intake requires independent changes to source_kind and origin_kind; adding one does not imply the other.
- Required disposition:
  - Keep the exact three seeded object types and separate relationship/conflict aggregates explicit.
  - Treat Runner-origin source kind and proposal origin kind as distinct migration/API decisions.
- Status: **Addressed in revised design.**

### F-022-R2-05 — ProjC source idempotency remains weaker than evidence idempotency
- Severity: **P1 — data integrity**
- Evidence:
  - AI-PM `projc.register_source` inserts source rows without a natural-key uniqueness constraint.
  - Existing historical contract describes one source per analysis as a call convention.
  - `projc.evidence` has an evidence-identity uniqueness constraint.
- Problem:
  - The proposed end-to-end idempotency matrix is directionally correct but must not imply that current ProjC source registration is already retry-safe.
- Required disposition:
  - Before retryable Runner intake, add a transactional source idempotency ledger or database natural-key constraint, with conflict behavior for same key/different digest.
  - Keep evidence uniqueness and source idempotency as separate guarantees.
- Status: **Open — hard pre-implementation requirement.**

### F-022-R2-06 — SEM Data Channel R2 is not approved; R3 remains a hard gate
- Severity: **P1 — upstream delivery gate**
- Evidence:
  - SEM PR #24: Open / Draft, head `22a363a923d971adcde70854ae37a0d2041ed050`.
  - SEM PR #25: Open / Draft, R1 `CHANGES_REQUIRED`.
  - SEM PR #26: Open / Draft, cross-repository G1 `CHANGES_REQUIRED`.
  - SEM PR #28: Open / Draft, R2 hardening head `a62e728b2a810165597a652b5e84898d04159b14`; PR description explicitly requires R3 independent review before merge.
  - SEM PR #33 is a separate Runner identity revoke/re-enrollment design, also Draft and awaiting fresh independent review plus owner decision IDL-OD-08.
- Problem:
  - The implementation branch and R2 fixes are not merged or wire-frozen. CI success on a branch is not equivalent to approval or cross-platform interoperability.
- Required disposition:
  - Complete R3 independent source review against the exact PR #28 head.
  - Resolve remaining owner decisions and identity lifecycle dependencies.
  - Obtain exact-head CI and real Linux/Windows interoperability evidence before treating Data Channel as a stable dependency.
- Status: **Open — hard gate.**

### F-022-R2-07 — Linux and Windows Runners are not yet SEM Data Channel clients
- Severity: **P1 — cross-repository integration**
- Evidence:
  - Linux Runner README at main states SEM enrollment/key-rotation is external and dispatch integration is gated on ratified protocol/SDK.
  - Windows Runner README states SEM enrollment and integration remain gated on frozen contracts; it has no protocol client or field invented.
  - No open PRs were found in either Runner repository at the review snapshot.
  - Windows README still describes the outbound protocol as authenticated WSS, while the newer SEM Data Channel V1 owner-approved direction is HTTP (transport-replaceable) and explicitly defers WSS to later evaluation.
- Problem:
  - The Linux and Windows local supervisors cannot yet consume SEM deliveries or return SEM receipts through a merged, shared contract.
  - Windows documentation contains a stale transport description relative to the newer SEM protocol decision.
- Required disposition:
  - Do not implement Runner-side protocol clients until SEM protocol is wire-frozen and SDK/fixtures are available.
  - Reconcile Windows README/architecture docs with the owner-approved HTTP V1 direction, retaining the explicit gate and not implying implementation.
  - Require shared fixtures and platform parity tests, with platform-specific process containment semantics preserved (Linux cgroup/systemd scope vs Windows Job Object/session behavior).
- Status: **Open — hard gate.**

### F-022-R2-08 — Runner host resource telemetry is operational data, not ProjC cognition
- Severity: **P1 — data ownership**
- Evidence:
  - SEM Data Channel V1 resource reports are CPU/memory/disk/Runner-load snapshots.
  - Linux and Windows implementations collect host/runtime capability and load data with platform-specific availability semantics.
  - ProjC's object taxonomy deliberately excludes dynamic snapshots as formal cognition objects.
- Problem:
  - Resource telemetry changes over time and is host-scoped. It must not become a project-wide technical-stack fact or be promoted as durable ProjC knowledge.
- Required disposition:
  - Keep resource telemetry in SEM operational state with bounded freshness/retention.
  - If a Run needs a resource snapshot for diagnosis, pin it to that Run as execution evidence; do not publish it as project cognition.
- Status: **Addressed in revised design.**

## 3. Required gates before implementation

1. SEM PR #28 exact-head R3 independent review and all findings closed.
2. SEM Data Channel V1 protocol/OpenAPI/JSON Schema/fixtures wire-freeze and owner approval.
3. Runner identity lifecycle design/owner decisions reconciled with Data Channel enrollment and revocation.
4. Linux and Windows Runner protocol clients implemented against the same frozen SEM contract, with shared fixtures and platform-specific containment tests.
5. Real Linux and Windows enrollment → session → poll → claim → start → exit/uncertain → receipt → release interoperability.
6. AI-PM real Run reconciliation against SEM/Runner, without mock executor; retry, late event, duplicate and process-exit cases covered.
7. Separate artifact/test-evidence transfer contract designed and security-reviewed if cognition ingestion requires those payloads.
8. ProjC source idempotency made transactional before retryable Runner-origin ingestion.
9. PC validation extension approved only if first-class Run/Delivery/Scenario traceability is required.

## 4. Disposition

**Conditional acceptance for continued design only. Not design freeze. Not implementation-ready.**

V1.1 is materially more accurate after the source-contract corrections. The core ownership model is acceptable as a target architecture. The delivery dependencies are not yet satisfied, and the data channel currently does not carry the richer test/artifact evidence assumed by a complete cognition pipeline.

DEV-TASK-022 remains In progress. A further design revision may be limited to incorporating these clarifications and mapping the phase gates; implementation must wait for the upstream SEM/Runner contract gates and separate owner authorization.

No source code, migrations, protocol, Runner configuration, credentials, hosts, CI, tests, PR state, deployments or releases were changed by this review.
