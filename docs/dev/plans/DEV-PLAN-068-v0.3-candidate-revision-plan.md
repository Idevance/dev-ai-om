# DEV-TASK-068 — V0.3 Candidate Revision Plan

- Plan ID: DEV-PLAN-068-V0.3-REVISION
- Parent Task: DEV-TASK-068
- Status: DRAFT / REVISION PLAN ONLY
- Date: 2026-12-17
- Documentation repository: `Idevance/dev-ai-om`
- Implementation repository: `Idevance/congition` (read-only; no changes authorized)
- V0.2 candidate branch: `design/dev-task-068-candidate-v0.2-remediation`
- V0.2 candidate blob: `a064d0eaa460dd89ed170184a12e148d1e065648`
- Independent review: `DEV-REVIEW-068-V0.2-IND`, dated 2026-12-17
- Independent review verdict: **REVISE**

> This document plans a documentation-only V0.3 revision. It does not itself revise or replace Candidate V0.2, approve implementation, select a database/lease backend, change CUT Protocol V1, or authorize source, test, API, schema, deployment, merge, or runtime work.

## 1. Purpose

Define the bounded V0.3 revision response to the independent adversarial review and the Owner-confirmed operating constraints:

1. Cognition services may run as **multiple service instances**.
2. Instances coordinate durable task state and Writer ownership through a **database-backed coordination mechanism**.
3. Only Cognition service instances may modify canonical Cognition working trees; manual and unrelated-program edits are prohibited.
4. An unfinished task must be recovered before later requests for the same logical Writer lane are allowed to execute.
5. Business correction of already accepted content is performed by creating a **new CUT** that writes the desired prior value. A business correction is not an in-place discard/revert of the old CUT.

The V0.3 candidate must retain the existing independent KB, PC and ProjC domain authorities and Markdown + Git content authority.

## 2. Reconfirmed architecture constraints

### 2.1 Runtime and scheduling

- Multiple instances of each Cognition service may exist.
- A service-owned coordination store records task state, lane ownership, Writer generation, operation ordering, recovery state and terminal evidence.
- KB and PC each retain one logical service-level FIFO Writer lane. Multiple instances may compete to consume work, but only the current owner may execute the lane.
- ProjC retains one FIFO lane per Project and at most one active CUT per Project. Different Project lanes may perform file mutations concurrently.
- ProjC Git operations remain serialized by one repository-wide Git lane.
- A process restart does not create a new task or allow a later request to bypass an unfinished task. Recovery of the oldest unfinished lane item has priority.

### 2.2 Working-tree access

- Canonical working trees are service-owned resources.
- Only authorized Cognition service instances may mutate them.
- Human/manual edits, editor integrations, unrelated programs and other services must not write directly into these working trees.
- This is an operating constraint, not a reason to omit integrity verification. Multiple authorized service instances remain potential concurrent actors, and bugs or stale generations must fail closed.

### 2.3 Database and authority boundary

- The database is an **operational coordination and recovery facility**, not the authority for canonical cognition content.
- Markdown + Git remain the sole canonical content authority under IV-COG-REWRITE-001.
- Coordination records must be sufficient to recover or diagnose work, but must not become a competing content store or domain decision authority.
- No concrete database product, schema, migration or shared cross-domain database is selected by this plan.
- The coordination contract must preserve the existing constraint that KB can operate without requiring PostgreSQL. The eventual backend may differ by service behind a neutral contract.
- KB, PC and ProjC retain independent repositories, credentials, domain decisions and authority. Shared coordination mechanics must not merge their domain lifecycles.

## 3. Reassessment of independent findings IND-068-01, 02 and 03

### 3.1 IND-068-01 — stale Writer after lease expiry

**Disposition: VALID / P1 / MUST FIX.**

The Owner-confirmed multi-instance model makes this finding directly applicable. A process can be paused or partitioned while another instance recovers the lane. A database lease record by itself does not prove that the old process has stopped executing.

V0.3 must specify all of the following:

1. **Durable lane record.** The coordination record identifies service, Workspace/Project lane, service request, CUT, owner instance, monotonically increasing generation, lease state and current recovery state.
2. **Recovery-first transition.** Lease expiry transitions the lane to `recovery_pending`; it does not immediately make the lane available to a new ordinary request.
3. **Generation advancement.** A recovery owner receives a strictly newer generation only after the prior generation is fenced from further side effects.
4. **Mandatory generation validation.** The current generation must be validated at each side-effect boundary: before filesystem mutation, before durable operation completion, before entering the Git critical section, and before terminal-state persistence.
5. **No stale side effects.** A stale generation must be unable to mutate the working tree, append authoritative completion records, advance a Git ref, or persist a terminal result.
6. **Queue blocking.** Later requests in the same logical lane wait until the unfinished request is recovered to a safe terminal state. A `recovery_blocked` lane remains occupied. Unrelated ProjC Project lanes may continue only when their worktree paths and repository operations remain isolated under the existing rules.

**Critical design clarification:** A compare-and-swap check in the database followed by an ordinary filesystem call is not, by itself, proof of fencing; the old process could pause after the check and resume after ownership changes. V0.3 must state the resource-side or infrastructure-side enforcement that closes this time-of-check/time-of-use gap. Acceptable design families to evaluate (without selecting an implementation here) are:

- a mutation executor/resource that enforces the current fencing generation at the actual side-effect boundary;
- infrastructure-level fencing that proves the previous instance can no longer execute before a new generation is activated; or
- a non-expiring ownership mechanism whose failure/release semantics prove the prior executor cannot continue, with the liveness trade-off explicitly stated.

If the candidate cannot establish one of these guarantees, it must not claim safe automatic takeover. The safe fallback is to keep the lane blocked pending proof that the previous owner is fenced. A lease TTL or DB row lock must not be described as sufficient without a failure-model argument.

The concrete database, lease backend and host-fencing technology remain open decisions.

### 3.2 IND-068-02 — Discard/revert lacks a pre-image

**Disposition: ORIGINAL BUSINESS SCENARIO NOT SUPPORTED / REFRAME; P1 revert-mechanism finding is not applicable to accepted-CUT business correction.**

The business rule is:

- An accepted CUT is immutable historical work.
- If business wants to restore an earlier value, it creates a new CUT.
- The new CUT writes the desired value as a new forward operation and receives its own manifest, commit and history.
- The old CUT is not deleted, rewritten or silently rolled back.

Example:

`CUT-1: A → B` is accepted and committed.
`CUT-2: B → A` is created later and independently accepted and committed.

V0.3 must remove any implication that the business uses the `discarded` transition as a mechanism to undo already accepted canonical content.

**Do not silently remove or redefine the CUT Protocol V1 terminal outcome vocabulary.** The protocol remains Proposed and unchanged by this task. The candidate must distinguish:

- business correction of an accepted CUT: always a new CUT;
- a CUT that has not yet been accepted and has made no canonical mutation: may follow the existing domain outcome rules;
- a failed or interrupted CUT that has already mutated the working tree: must first reconcile its own journaled operations before any terminal outcome can release the lane.

For the third case, V0.3 must define recovery of partial/unaccepted work without calling it business Discard. Any compensating file mutation must be a new, explicitly journaled service operation associated with the same recovery context and must not destroy unrelated state. If safe reconciliation cannot be proven, remain `recovery_blocked`.

This disposition removes the assumption that routine business correction requires storing a pre-image solely to support a Discard button. It does not remove the need for crash-recovery evidence for incomplete filesystem operations.

### 3.3 IND-068-03 — optional digest checks may permit an incorrect commit

**Disposition: EXTERNAL-ACTOR SCENARIO EXCLUDED BY OPERATING POLICY; CONTENT-INTEGRITY REQUIREMENT RETAINED / P1 MUST FIX.**

The Owner confirms that only Cognition service instances may modify canonical working trees. Manual and unrelated-program edits are prohibited. V0.3 should state this as an explicit invariant and remove the assumption that external edits are a supported concurrent workflow.

However, the multi-instance runtime still permits:
- another authorized instance to be the current or stale Writer;
- concurrent mutation in a different ProjC Project lane;
- a stale generation to resume;
- an implementation defect or recovery mismatch to produce unexpected bytes.

Therefore, digest verification remains mandatory as a commit-integrity proof, not as a concession to manual editing.

V0.3 must replace `where available` / `where determinable` with fail-closed requirements:

- create/replace: staged Git blob digest must equal the journaled completion digest;
- delete: the staged tree must show the expected path absence;
- move: source absence and destination digest must both match the journaled result;
- any missing required digest, unexpected staged path, path-prefix violation or mismatch is a manifest-integrity failure;
- a mismatch prevents commit and moves the lane to reconciliation or `recovery_blocked`.

The comparison must establish agreement between the journal completion evidence, the observed working-tree content and the private-index staged blob/tree. The private Git index remains necessary; it is not a snapshot of the working tree.

## 4. Multi-instance coordination contract to add to V0.3

V0.3 must make the logical coordination state explicit without selecting a physical schema:

| Logical record | Minimum responsibility |
|---|---|
| Request record | Stable service request ID, CUT identity, payload identity, enqueue sequence and lifecycle state |
| Lane record | Service/Workspace/Project lane, current owner instance, generation and lease/recovery state |
| Operation journal | Operation ID, monotonic per-request sequence, immutable envelope, intent/completion and integrity evidence |
| Manifest/commit evidence | Canonical manifest identity, digest, Git parent/tree/commit/ref evidence |
| Outbox state | Durable callback intent and delivery/retry state, reconstructable from terminal state |

Required coordination semantics:

- same request ID + same payload returns existing state; same ID + different payload conflicts;
- enqueue ordering is durable and independent of wall-clock timestamps;
- lane acquisition and generation advancement are atomic coordination transitions;
- no later request starts while an earlier request in that lane is unfinished or recovery-blocked;
- recovery can be resumed by another authorized instance only after the old generation is demonstrably fenced;
- database outage or loss of durable coordination state fails closed: no new mutation begins;
- the database stores operational identities and evidence references, not canonical Markdown content or domain approval decisions.

V0.3 must distinguish logical requirements from the still-open physical choices: database product, transaction/isolation model, lease representation, fencing enforcement, journal storage/flush contract, and multi-host working-tree topology.

## 5. Required disposition of remaining independent findings

| Finding | V0.3 disposition | Required revision |
|---|---|---|
| IND-068-04 P2 | Fix | Define recovery/idempotency predicates by operation kind: create, replace, delete and move. Conflicting existing content or ambiguous two-path move state must fail closed. |
| IND-068-05 P2 | Fix | Define a bounded recovery action allowlist: resume/reconcile exact intent; accept an observed postcondition only with exact evidence; perform a journaled compensating operation; or record an explicit adjudication that does not directly edit canonical files. Every content mutation remains inside the operation envelope/journal. |
| IND-068-06 P2 | Verify and disclose | Inspect the exact `congition/main@ade66d5584856921bcddedcc451f46615bea211a` audit-context API. Determine whether context is per-Workspace or shared mutable state. If shared mutable state cannot safely support concurrent service instances, disclose the required adapter/API design dependency; do not silently claim no cognition-fs change is needed. No source change is authorized. |
| IND-068-07 P2 | Fix at contract level | Define lease owner/generation/expiry/renewal and authoritative time source. Expiry triggers recovery, not automatic reassignment. Wall-clock timestamps remain diagnostic and do not order operations. |
| IND-068-08 P3 | Fix | Search only branch-reachable history using request/CUT/manifest identity plus parent/tree evidence. Unreachable dangling commit objects need not be searched if rebuilding from current HEAD is safe and verified. |
| IND-068-09 P3 | Fix | Define torn/partial journal record handling: reject invalid tail, preserve prior verified records, and enter recovery-blocked whenever truncation could hide a completed side effect or ordering ambiguity. |
| IND-068-10 P3 | Fix | On restart, reconstruct/retry outbox delivery from durable terminal accepted state using the same request identity; callback failure never reverses acceptance. |
| IND-068-11 P3 | Add operational requirement | Define periodic or event-triggered worktree/HEAD reconciliation. External modification is prohibited; detected drift is an integrity incident and must fail closed, not be silently adopted. |

## 6. Candidate section-by-section revision map

| V0.2 section | V0.3 change |
|---|---|
| §1 Executive summary | Replace single-instance-implied Writer description with multi-instance coordination and recovery-first ownership. |
| §2 Baseline and scope | State service-owned canonical working trees and no external/manual mutation. Clarify operational DB vs Markdown + Git authority. |
| §3 Fixed topology and ownership | Preserve KB/PC single logical service lane and ProjC per-Project lanes; explicitly allow multiple service instances behind DB coordination. |
| §4 Operation envelope | Add owner instance and generation/fencing identity; preserve immutable request/CUT/operation identity. |
| §5 Journal and recovery | Add multi-instance replay ownership, operation-kind idempotency matrix, torn-record policy and recovery-blocked behavior. |
| §6 Writer ownership | Replace underspecified lease expiry with generation-based ownership, recovery-pending state and explicit fencing guarantee; make same-lane later requests wait. |
| §7 Private-index Git isolation | Make staged digest equality mandatory; clarify only service instances mutate worktree and cross-Project concurrency remains possible. |
| §8 Manifest and terminal protocol | Remove Discard as a business rollback mechanism; define new-CUT correction and partial-unaccepted-work recovery. Preserve protocol vocabulary unless separately approved. |
| §9 Idempotency and commit recovery | Use durable coordination identities and reachable-history evidence; define ref/commit recovery without blind retry. |
| §13 Error and recovery states | Add stale generation, coordination-store unavailable, fencing unavailable, integrity mismatch, and recovery-adjudication states. |
| §14 Open decisions | Retain DB/lease/fencing/journal backend and multi-host worktree topology as open decisions; no product selection. |
| §15 Conformance evidence | Add multi-instance stale-owner, lease-expiry, DB outage, fencing, digest-mismatch, new-CUT correction and recovery-blocked tests as future requirements only. |
| §16 Traceability | Add IND-068-01…11 mapping and dispositions. |

## 7. Required V0.3 traces and conformance scenarios

The revised candidate and its next review request must include at least:

1. Two service instances contend for the same KB or PC service lane; only one becomes active.
2. Two instances contend for one ProjC Project lane; only one CUT mutates.
3. Two different ProjC Project lanes mutate concurrently; Git commits remain repository-serialized.
4. Writer A pauses, lease expires, Writer B attempts recovery; prove A cannot perform any later side effect.
5. Writer pauses after generation validation but before filesystem mutation; prove the chosen fencing mechanism still prevents stale mutation.
6. Coordination database becomes unavailable before intent persistence; no filesystem mutation occurs.
7. Coordination database becomes unavailable during recovery; no later same-lane request starts.
8. A CUT is accepted (A→B); a later corrective CUT writes B→A; both commits and histories remain.
9. A failed/incomplete CUT has partial file mutation; recovery reconciles only its own journaled operations and does not use business Discard to erase accepted history.
10. Staged blob digest differs from journal completion digest; commit is rejected.
11. A stale generation attempts to append completion, enter Git commit, or persist terminal state; all are rejected.
12. Accepted terminal state exists but outbox delivery is missing; outbox is reconstructed without a second commit.
13. Journal tail is torn; prior verified records remain intact and ambiguous side effects block the lane.
14. A prohibited manual/external worktree edit is detected; service fails closed and does not absorb it into a CUT.

These are design-level required future tests. No tests are executed or changed by this plan.

## 8. Implementation and protocol gates

V0.3 remains a DRAFT candidate until:

- all P1 findings have normative mechanisms, not merely statements of intent;
- P2 findings are addressed or explicitly dispositioned with evidence;
- the exact baseline audit-context scope is verified and disclosed;
- the independent reviewer can reproduce the stale-writer and digest counterexamples against the revised contract;
- a new independent incremental review returns an acceptable verdict;
- the Owner separately decides whether to authorize a subsequent implementation-design task.

This plan does **not** authorize source implementation, tests, schema/migration work, database or lease product selection, API/MCP changes, deployment, merge, or CUT Protocol V1 freeze. The protocol remains Proposed with wire-level bindings TBD.

## 9. Provenance

- Independent review result: `DEV-REVIEW-068-V0.2-IND`, uploaded 2026-12-17; exact V0.2 blob reviewed: `a064d0eaa460dd89ed170184a12e148d1e065648`.
- Owner-confirmed constraints in this revision plan: multi-instance Cognition services coordinated through DB; canonical working trees writable only by Cognition service instances; business correction uses a new CUT.
- V0.2 remains unchanged and is retained as the historical review target.
