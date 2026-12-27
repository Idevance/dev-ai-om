# DEV-TASK-170 — Remediation Round 3 Report

**Status:** READY_FOR_INDEPENDENT_REVIEW
**Base candidate:** `aaf7a5f8a4718de45305ccdbd56ff2ec5ec39808`
**Branch:** `docs/dev-task-170-auth-session-remediation`
**Candidate target:** `TO_BE_PINNED_AFTER_CANDIDATE_COMMIT`
**Boundary:** documentation-only; design not accepted.

## R3-01 — Review Brief candidate and version alignment

- Brief V3.0 §§1, 5, 7–11: exact candidate pin, correct filenames/versions, self-contained consistency checklist.
- Current set: Design V0.5, Matrix V1.2, Register V1.2, Implementation Plan V1.2, Mapping V0.5.
- V0.1–V0.4 Design candidates and Mapping V0.3/V0.4 remain historical.
- Candidate SHA is finalized in the later handoff commit, after candidate creation.

## R3-02 — Mapping and README alignment

- New Mapping V0.5 §§1, 7–11; Mapping V0.4 remains unchanged.
- Task README and root README identify one current candidate and distinguish historical candidates.
- This report records the R3-01…R3-04 file/section mapping.

## R3-03 — Logout result semantics

- Design V0.5 §§5.2–5.5; Register V1.2 Round 3; Plan V1.2 WP-06; Matrix V1.2 §12; Brief V3.0 §11.
- Separates HTTP 204 received, refresh-row operation completed, concurrent Refresh successor uncertainty, current Access JWT invalidation unconfirmed, and other-device Access JWT validity until natural expiry.

## R3-04 — B-03 single-tab Pilot boundary

- Design V0.5 §§4.5, 5.5, 10.1; Register V1.2 §§2 and Round 3; Plan V1.2 §§0, 0.1; Matrix V1.2 §12; Brief V3.0 §10.
- G-04 server-side fencing, G-05 refresh-authenticated/expired-access-safe Logout and G-07 distinct refresh errors remain mandatory for production Pilot.
- Client sequencing cannot resolve server-side concurrency. Local testing, controlled internal evaluation and production Pilot have distinct conditions.

## Governance attestation

- B-01…B-08: OPEN. OD-AUTH-01…OD-AUTH-05: PENDING. Connected Authentication: BLOCKED.
- No React authentication implementation, application code, backend, schema, dependency, config or deployment changes.
- No gate closure, Owner decision, merge, release, deployment or design acceptance.