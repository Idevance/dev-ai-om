# DEV-TASK-068 — Owner Scope Amendment for V0.5

- Date: 2026-12-18
- Parent Task: DEV-TASK-068
- Status: OWNER-CONFIRMED SCOPE DIRECTION; V0.5 design candidate pending independent review
- Authorization: WP-0 design/documentation only in Idevance/dev-ai-om
- Exact candidate: ../../cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md

## 1. Owner decision

The Owner confirmed: one product has one independent directory/workspace; products are separate; same-product concurrent writing is not a V1 problem to solve.

The V1 design direction is **Single-Product / Single-Directory / Single-Writer**.

## 2. Binding V1 scope

1. KB, PC and ProjC each own an independent canonical directory and independent Git repository.
2. One designated Cognition service runtime is the sole writer for each product directory.
3. Requests within one product are processed sequentially by one Writer.
4. No concurrent Writer for the same product is supported or designed, on the same host or across hosts.
5. No cross-host Writer election, distributed lease/fencing, distributed FIFO, cross-host journal recovery or repository-wide distributed Git lock is required in V1.
6. Cross-network direct filesystem/directory access remains prohibited. Content/history synchronization between clones or hosts is Git-only.
7. A passive clone is not a second authorized Writer.
8. Git divergence, unexpected external edits and ambiguous recovery fail closed.
9. Accepted CUT correction remains a new CUT; accepted history is immutable.

## 3. Deferred, not V1 blockers

Multiple active service instances for one product, distributed Writer ownership/fencing, cross-host takeover/recovery, cross-host post-image payload replication, concurrent ProjC Project writers and distributed repository Git coordination are deferred future capabilities.

If any becomes necessary, create a separately authorized design/task and review the topology, failure model and durability guarantees.

## 4. Retained V1 correctness requirements

This simplification does not remove trusted service-derived Workspace roots and Project scope; bounded cognition-fs operations and service-owned mutation envelopes; local durable operation journal and same-host crash recovery; sequential FIFO processing; exact mutation manifest and staged Git tree verification; Git commit evidence and request idempotency; immutable accepted CUT history and corrective new CUT; fail-closed handling for ambiguous journal state, unexpected working-tree changes and remote divergence; or separate KB/PC/ProjC domain authority.

## 5. Explicit limitations

V1 does not claim automatic high availability. If the sole Writer host is permanently lost before an accepted local commit is pushed/synchronized to the Git remote, recovery may require operational backup/restore and may not be automatic. This limitation must be visible; do not silently solve it by making normal Push an acceptance prerequisite.

## 6. Authorization boundary

This amendment authorizes only the V0.5 design/documentation revision and its independent design review request in Idevance/dev-ai-om. It does not authorize congition source/tests/manifests/runtime changes, database/schema selection or migration, API/MCP or deployment work, CUT Protocol V1 wire-level freeze/status promotion, implementation PR creation, merge or release.

## 7. Status

V0.4 is retained unchanged as historical evidence. V0.5 is the current candidate and remains DRAFT until independently reviewed and Owner acceptance is recorded. DEV-TASK-068 remains In Review.
