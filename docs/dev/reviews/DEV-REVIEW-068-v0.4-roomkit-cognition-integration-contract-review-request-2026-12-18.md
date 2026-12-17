# DEV-REVIEW-068-V0.4 — Independent Incremental Review Request

- Review ID: DEV-REVIEW-068-V0.4-IND
- Parent Task: DEV-TASK-068
- Exact target: docs/cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.4.md
- Candidate blob: 71e4994d4850461afbd252ec175618561942de8a
- Review date: 2026-12-18
- Status: SUPERSEDED FOR FUTURE REVIEW BY V0.5 — retained as historical review request
- Prior independent target: V0.3 blob 75d81f40fab70ae0aba6b6adf972b8f8c76bc944
- Prior independent result: DEV-REVIEW-068-V0.3-IND, archived verbatim under result/DEV-TASK-068/; verdict PASS WITH CONDITIONS.
- Source baseline: Idevance/congition/main@ade66d5584856921bcddedcc451f46615bea211a

## 0. Supersession notice — 2026-12-18

The Owner confirmed a simplified V1 operating model: one independent directory/repository and one sequential Writer per product; same-product concurrent writing and distributed multi-host coordination are deferred. This V0.4 review request is retained only as historical evidence. Do not assign or conduct a new review against V0.4 as the current candidate. The current exact review target is DEV-REVIEW-068-V0.5-IND and Candidate V0.5.

## 1. Independence and exact-target rule

The reviewer must not be the V0.4 Candidate author. Review the exact Candidate blob above; do not silently substitute a later version. The V0.4 author self-review is a checklist only and is not independent evidence.

Do not grant PASS merely because V0.3 passed with conditions. V0.4 changes the topology and Git synchronization model materially; independently challenge whether the new cross-host model is safe and implementable.

## 2. Mandatory reading order

Follow the central Idevance/dev-ai-om/AGENTS.md and Cognition Loading Policy. Read audit/review evidence before design:

1. Archived V0.3 independent review result and its C1–C4 / V3-05 / V3-06 findings.
2. V0.3 Candidate, author self-review and review request.
3. V0.2 independent findings IND-068-01…09 and earlier V0.1 review/audit findings.
4. RoomKit Filesystem V1 Task 00–05 audit/taskbooks and exact source-evidence reports.
5. Exact source baseline congition@ade66d5584856921bcddedcc451f46615bea211a: cognition-fs workspace/audit/revision modules, mutation-audit, permit-binding, isolation and concurrency tests.
6. Central Cognition architecture baseline, KB V1, PC V1 candidate, ProjC data/governance baseline, CUT Protocol V1, Cognition README/loading policy and central AGENTS.
7. DEV-TASK-068 current Task and status record.
8. Exact V0.4 Candidate and V0.4 author self-review.

Record exact revisions read. If a required source is unavailable, disclose it and reduce the verdict accordingly.

## 3. Owner-confirmed network boundary

The Owner clarified:

- Cross-network direct directory/filesystem access is not allowed.
- Cross-network repository content synchronization occurs through Git.

V0.4 expresses this as independent host-local clones/working copies, no NFS/SMB/network mounts or shared Git metadata/index/worktree, and Git-only cross-network content synchronization.

V0.4 also proposes one globally exclusive logical Writer lane per KB/PC service directory or ProjC Project directory across participating service instances, and a durable repository-wide Git coordination lane across hosts. Challenge whether this is the correct and sufficiently precise interpretation; distinguish Owner-confirmed constraints from V0.4 design proposals.

## 4. Mandatory review questions

### A. Host-local clone and network boundary

1. Does V0.4 unambiguously prohibit remote filesystem access and shared worktrees, Git metadata directories and indexes?
2. Are host-local clones independent replicas while Git commit history remains the content/history authority?
3. Is it clear which identity defines a logical directory lane across different local clone paths?
4. Can one logical Project lane be owned by only one process across all participating hosts?
5. Does failover to another host avoid any direct access to the former host's working directory?
6. Does the candidate distinguish local filesystem ownership from cross-host Git synchronization?

### B. C1 — old-process termination / fencing

1. A process on host A pauses, loses heartbeat, and its lease expires. Can host B take over without the old process later committing or pushing stale content?
2. Does V0.4 correctly state that DB CAS/TTL/generation alone is insufficient?
3. What proves the old process is terminated or reliably fenced on its host?
4. Can a stale owner still enter the repository Git lane or push after its logical lane has been reassigned?
5. Is the takeover fail-closed rule testable?

### C. C2a — cross-instance repository-wide Git coordination

1. Is the durable repository-wide coordination lane global across all hosts and service instances, rather than a per-process mutex or local Git lock?
2. Does it serialize fetch, remote-head inspection, index construction, commit, ref update and push?
3. Can a stale former lock owner continue after lease expiry?
4. Are remote Git ref updates protected by non-forced fast-forward/CAS semantics as a final backstop?
5. Are different ProjC Project mutations still allowed concurrently while repository Git operations are serialized?

### D. C2b — journal reachability

1. Can any eligible recovery instance read the previous Writer's durable journal?
2. Is local-only journal storage prohibited?
3. Can journal reachability be achieved without requiring PostgreSQL for KB?
4. Does the design avoid solving journal reachability by mounting another host's canonical directory?

### E. C3/C4 and V3-05/V3-06

- Verify stale generation rejection at every filesystem mutation, journal completion append, Git-lane entry, commit/ref/push and terminal-state persistence.
- Verify exactly one write-capable Workspace per canonical directory per process, including same-process double-open.
- Verify compensating pre-image comes from the recorded Git HEAD blob only after digest equality with the journaled precondition.
- Verify heartbeat expiry uses one authoritative measurement model and fails closed under clock skew, process pauses and coordination-store outage.

### F. V4-01 — remote divergence adjudication

V0.4 blocks repository commits on non-fast-forward divergence and prohibits automatic merge/rebase/reset/force-push. Is this sufficient? Identify the minimum normative recovery allowlist, authorized adjudicator, evidence packet, resolution operation, and safe return transition from remote_diverged. Determine whether this must be specified before implementation design.

### G. V4-02 — repository Git lane fencing

Can a paused former owner resume and perform fetch/commit/push after a new owner acquires the repository lane? Does the contract require resource-enforced fencing or old-process termination for the repository lane too?

### H. V4-03 — host-local clone synchronization

1. Before a new CUT, how is the host-local Project directory reconciled from the latest remote branch?
2. Can synchronization update only the authorized Project directory while other Project directories contain active uncommitted mutations?
3. Are KB/PC full-repository syncs restricted to a quiescent service-wide lane?
4. How are untracked files, dirty paths, local commits and remote changes detected without destructive checkout/reset?
5. If remote advances in the same Project path during an active CUT, does the lane block rather than overwrite?

### I. V4-04 — remote branch authority and external writers

- Does the candidate clearly assume all legitimate content commits are coordinated through the Cognition repository lane?
- What happens if an administrator, bot or external process advances the remote branch?
- Are server-side ref policy, branch protection and non-fast-forward guarantees sufficiently called out as open decisions?
- Does all unexpected remote movement fail closed?

### J. V4-05 — accepted local commit durability before push

V0.4 preserves the existing rule that Push is independent of CUT acceptance. Challenge this under multi-host clones:

1. A CUT is locally committed and marked accepted, but the host fails before Push. Is the commit object durably recoverable by another host?
2. Can the accepted commit be stranded on a lost host?
3. Is durable replication/backup before acceptance required, or is another recovery invariant needed?
4. Does the design preserve CUT semantics without silently making Push part of acceptance?

### K. V4-06 — Writer-lane / repository-lane lock ordering

1. Does every mutation path acquire the logical directory lane before filesystem mutation?
2. Is the repository Git lane acquired only after journaled mutations are complete?
3. Can any scheduled Push, fetch, recovery or callback path acquire the repository lane and then wait for a Writer lane?
4. Are deadlock, starvation and lock-hold duration tested?

### L. V4-07 — cross-host recovery payload

1. Does every content-bearing operation have durable exact post-image bytes or an immutable content-addressed payload reference, rather than only a digest?
2. Can a recovery instance on another host reconstruct the uncommitted operation without accessing the old host's directory?
3. Are payload integrity, access control, encryption, retention and deletion semantics defined?
4. Is the payload strictly operational recovery metadata, with Git remaining the canonical content/history authority?
5. If the payload is unavailable or digest-mismatched, does recovery remain blocked?

## 5. Required concurrency and crash traces

Provide full state traces covering at least:

1. Two hosts with independent local clones contend for the same logical KB/PC Writer lane.
2. Two hosts contend for the same ProjC Project lane.
3. ProjC Project A and B mutate concurrently on different hosts; repository Git phases serialize globally.
4. Host A Writer pauses and lease expires; host B is considered for takeover; host A later resumes.
5. A remote branch advances with changes to a different Project path while a local Project CUT is active.
6. A remote branch advances with changes to the same Project path while a local Project CUT is active.
7. Push returns non-fast-forward; local commit is preserved and repository enters remote_diverged.
8. Host loss after local accepted commit but before remote Push.
9. Crash after journal intent, after filesystem mutation, after commit creation, after remote ref update, after terminal persistence and during outbox delivery.
10. Journal recovery on a different host using the selected durable journal backend and exact post-image payload references.
11. Host loss after a local accepted commit but before Push, proving whether the exact commit object/SHA remains recoverable.
12. Writer-lane and repository-lane acquisition order under simultaneous CUT processing and scheduled Push.

For every trace state: DB/lane owner, process/host, local clone, journal, working tree, local Git refs, remote Git ref, accepted/terminal state, whether later requests may proceed, and recovery evidence.

## 6. Required findings and verdict

Use one of:

- PASS
- PASS WITH CONDITIONS
- REVISE
- REJECT

For each finding provide severity, exact section, evidence, impact, disposition and required action. Explicitly disposition C1–C4 and V3-05/V3-06, and report V4-01…V4-07 as confirmed findings, clarifications or rejected concerns.

Include:
- exact materials/versions read;
- source verification and limitations;
- concurrency/crash traces;
- Owner decisions still open;
- required conformance/fault-injection tests;
- implementation-design prerequisites.

## 7. Scope and authorization

Independent design review only.

Do not:
- modify Idevance/congition source or tests;
- select a database, schema or migration;
- implement APIs/MCP/deployment;
- freeze CUT Protocol V1;
- create implementation PRs or merge;
- mark DEV-TASK-068 Completed.

V0.4 remains DRAFT until independently reviewed and Owner decisions are resolved. The review does not authorize source implementation.
