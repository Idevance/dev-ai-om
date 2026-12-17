# DEV-REVIEW-068-V0.4 — Author Adversarial Self-Review

- Review ID: DEV-REVIEW-068-V0.4-AUTHOR
- Parent Task: DEV-TASK-068
- Target: `docs/cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.4.md`
- Exact candidate blob: `71e4994d4850461afbd252ec175618561942de8a`
- Review date: 2026-12-18
- Independence: **NOT INDEPENDENT** — performed by the Candidate author.
- Verdict: **PASS WITH CONDITIONS — suitable for independent incremental review only**
- Source baseline retained: `Idevance/congition/main@ade66d5584856921bcddedcc451f46615bea211a`
- Prior independent target: V0.3 blob `75d81f40fab70ae0aba6b6adf972b8f8c76bc944`

## 1. Scope and materials

This self-review is limited to the documentation changes in V0.4. It does not claim to re-run source tests or independently re-perform WorkBuddy's V0.3 review.

Read:
- Central `AGENTS.md`, Cognition README and loading policy.
- KB/PC/ProjC architecture baseline, KB V1 baseline, PC V1 candidate, ProjC governance baseline and CUT Protocol V1.
- DEV-TASK-068 and V0.3 Candidate.
- V0.3 independent review result, now archived at `result/DEV-TASK-068/DEV-REVIEW-068-V0.3-independent-review-result-2026-12-18.md`.
- V0.3 author self-review and review request.
- V0.4 exact candidate blob above.
- Source-evidence baseline remains `congition@ade66d5584856921bcddedcc451f46615bea211a`; no source changes were made or required for this documentation revision.

## 2. Owner clarification recorded

The following Owner statement is treated as normative input:

- Cross-network direct directory/filesystem access is not allowed.
- Cross-network repository content synchronization occurs through Git.

V0.4 expresses this as host-local working copies/local clones, no NFS/SMB/network mounts or shared Git metadata/index/worktree, and Git-only cross-network synchronization.

The V0.4 global logical Writer lane across participating service instances is a conservative design interpretation to prevent concurrent same-logical-directory processing across independent clones. It is presented as a contract proposal for independent review, not as a newly approved runtime implementation.

## 3. V0.3 independent-review condition disposition

| Item | Self-review result | Evidence / remaining condition |
|---|---|---|
| C1 — physical topology and termination proof | Partially resolved | Owner's no-network-filesystem/Git-only boundary fixes the directory topology. Old-process termination/host-fencing mechanism remains open and must be proven before implementation-design sign-off. |
| C2a — instance-spanning Git lock | Addressed at contract level | V0.4 requires a durable repository-wide coordination lane across service instances/hosts, with local Git locks as defense-in-depth. Concrete backend, lock fencing and outage semantics remain open. |
| C2b — journal reachability | Addressed at contract level | Journal must be in a durable backend reachable by any eligible recovery instance; local-only journals are non-conforming. Concrete backend/durability contract remains open; KB must not require PostgreSQL. |
| C3 — stale-generation side-effect rejection | Addressed normatively | Mutation, journal completion, Git-lane entry, commit/ref/push and terminal persistence reject stale process identity/generation. Implementation fault-injection evidence remains required. |
| C4 — one Workspace per directory per process | Addressed normatively | Exactly one write-capable Workspace instance per canonical directory per process; a second open must be rejected by the service layer. |
| V3-05 — compensating pre-image | Addressed | Uncommitted speculative compensation uses the recorded Git HEAD blob only after digest verification against the journaled precondition. No unqualified checkout/reset. |
| V3-06 — heartbeat clock | Addressed at contract level | One authoritative coordination-time/lease-measurement model must be selected with fencing; skew, pauses and coordination-store outage fail closed. Concrete clock/tolerance semantics remain open. |

## 4. New V0.4 risks requiring independent challenge

1. **V4-01 — Remote divergence adjudication is not yet operationally specified (P2 candidate).** V0.4 correctly prohibits automatic merge/rebase/reset/force-push and blocks further repository commits after non-fast-forward divergence. It does not yet define the authorized adjudicator, required evidence packet, resolution operation, or how the repository returns from `remote_diverged`. Independent review should decide whether this is an implementation-design prerequisite or needs a normative allowlist now.
2. **V4-02 — Cross-host repository Git lane fencing (P1/P2 candidate).** The durable repository-wide Git coordination lane must not be a lease-only mutex. A paused former owner must not later fetch/commit/push after takeover. The same physical termination/fencing invariant applies to the repository lane; DB TTL/CAS/generation alone is not enough.
3. **V4-03 — Local clone synchronization and dirty-worktree safety (P2 candidate).** The pre-CUT synchronization rule must be tested for path-scoped ProjC updates while other Project directories contain active uncommitted mutations. KB/PC full-repository synchronization must only occur with their single service-wide lane quiescent.
4. **V4-04 — Remote branch authority and external writers (P2 candidate).** V0.4 assumes all legitimate content commits are coordinated through the Cognition repository lane. Branch protection, remote-side ref policy, and behavior if an administrator or external process advances the branch remain open; such movement must fail closed.
5. **V4-05 — Local acceptance versus remote push durability (P1/P2 candidate).** Existing CUT semantics treat push as independent of acceptance. Review must verify that a locally accepted commit remains durably recoverable if the host is lost before push, and that the accepted result's commit object is not stranded on an unavailable host. A durable replication/backup requirement may be needed before acceptance can be considered durable.
6. **V4-06 — Writer-lane / repository-lane lock ordering (P2 candidate).** V0.4 now requires logical directory lane acquisition before mutation and repository Git lane acquisition only after journal completion; no reverse acquisition is allowed. Review should inspect every Worker, scheduled Push, fetch and recovery path for deadlock/starvation.
7. **V4-07 — Cross-host recovery payload (P1/P2 candidate).** A journal digest alone cannot reconstruct uncommitted post-image bytes after loss of the old host-local working copy. V0.4 now requires durable immutable post-image bytes or a content-addressed payload reference for every content-bearing operation; review must challenge durability, access control, retention and the boundary between operational recovery metadata and canonical Git content.

These are deliberately surfaced as review questions, not silently resolved by the author.

## 5. Scope and authority checks

- KB, PC and ProjC remain independent authorities and repositories.
- Git commit history remains the canonical content/history authority; DB and journal remain operational coordination/recovery only.
- KB must not require PostgreSQL.
- CUT Protocol V1 remains Proposed; wire-level details remain TBD.
- No database product/schema, API/MCP, deployment, Git hosting product, remote transport, supervisor or fencing implementation is selected.
- No `Idevance/congition` source/tests were modified.
- No implementation authorization, PR, merge or Task completion is claimed.

## 6. Final statement

**PASS WITH CONDITIONS — suitable for independent incremental review only.**

V0.4 incorporates the V0.3 review conditions and the Owner-confirmed Git-only cross-network synchronization boundary. The new multi-host Git coordination, remote divergence, clone synchronization and pre-push durability risks above must be challenged independently.

This self-review is not independent acceptance and does not authorize source implementation, DB/schema selection, API/MCP, CUT Protocol V1 freeze, deployment, implementation PRs, merges or marking DEV-TASK-068 Completed.
