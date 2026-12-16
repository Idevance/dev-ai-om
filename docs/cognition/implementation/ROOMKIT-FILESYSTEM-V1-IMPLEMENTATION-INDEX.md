# RoomKit Filesystem V1 — Codex Implementation Taskbooks

- Status: Owner-authorized implementation task plan
- Date: 2026-12-16
- Target: Idevance/congition
- Architecture authority: [KB / PC / ProjC Independent Rewrite Architecture Baseline V1](../KB-PC-PROJC-INDEPENDENT-REWRITE-ARCHITECTURE-BASELINE-V1.md)
- KB authority: [KB V1 Service Design Baseline](../KB-V1-DESIGN-BASELINE.md)

## Purpose

This plan divides the Owner-confirmed RoomKit filesystem V1 design into sequential, independently verifiable Codex taskbooks. Execute them in order. Do not skip or combine taskbooks into one unreviewed implementation pass.

The implementation repository is currently an initial skeleton. Task 00 is therefore a mandatory repository and upstream dependency audit. Later tasks must adapt to the actual repository and actual RoomKit Tools API; they must not assume service Workers or domain code already exist.

## Execution order

| Order | Taskbook | Scope |
|---|---|---|
| 00 | [Repository and upstream audit](./ROOMKIT-FS-V1-TASK-00-AUDIT.md) | Inspect repo, Rust baseline, RoomKit crate/API/license; no production code |
| 01 | [Dependency and Workspace foundation](./ROOMKIT-FS-V1-TASK-01-WORKSPACE.md) | Approved dependency and bounded Workspace/root model |
| 02 | [Read and search operations](./ROOMKIT-FS-V1-TASK-02-READ-SEARCH.md) | read/list/glob/grep, UTF-8, size validation and pagination |
| 03 | [Revision-safe mutations](./ROOMKIT-FS-V1-TASK-03-MUTATIONS.md) | write/edit/diff, expected_revision and atomic temp+rename |
| 04 | [Move/delete and mutation audit](./ROOMKIT-FS-V1-TASK-04-MOVE-DELETE-AUDIT.md) | Restricted move/delete and append-only audit seam |
| 05 | [Consolidated security verification](./ROOMKIT-FS-V1-TASK-05-VERIFY.md) | Adversarial tests, concurrency tests, final audit |

## How to use

Give Codex one taskbook at a time, in order. Paste the Execution prompt from that taskbook. Codex must stop after completing that taskbook and return its report. Do not give it the next taskbook until the current result has been reviewed.

## Global instructions for every task

1. Read repository AGENTS.md first, then the current central architecture and KB V1 baselines. Central documents govern.
2. Work only in Idevance/congition. Do not edit dev-ai-om from an implementation task.
3. Do not port legacy code from Idevance/ai-pm. It is historical evidence only.
4. Do not introduce PostgreSQL, schemas, migrations, service APIs, deployment topology, service/domain models, new queues or a global Coordinator as part of this filesystem component.
5. Reuse the RoomKit Rust filesystem component/library only. Do not adopt the RoomKit Agent framework.
6. Verify the real upstream package, release/version, license, source and exact API before coding. Pin a specific reviewed version/commit. If unavailable, unmaintained, incompatible, or missing a required safety property, stop and report the blocker instead of silently substituting another library.
7. The filesystem component must not own Git, CUT lifecycle, Task lifecycle, approval, publication, domain authorization or cross-service cognition decisions.
8. The Worker/service adapter owns authorization and chooses the Workspace root. The LLM cannot choose an arbitrary root or access another service/Project.
9. Keep implementation small. Do not add abstractions, dependencies or features without a concrete requirement in the governing baseline.
10. Do not weaken tests or security checks. Do not claim a test passed unless it was run and its output inspected.
11. Do not make unrelated refactors. Preserve user changes and inspect git status before editing.
12. Do not merge or push unless explicitly authorized. Use a clearly named feature branch if repository policy/tooling allows; otherwise report the current branch and avoid destructive Git actions.

## Required completion report

Every taskbook must report:
- outcome: DONE, BLOCKED or PARTIAL;
- exact files changed;
- exact RoomKit version/commit and API decisions where applicable;
- commands executed and actual results;
- tests added and tests run;
- security properties verified and not yet verified;
- known limitations and deferred work;
- local commit SHA if one was created;
- the next taskbook safe to execute.

A task is not DONE merely because code compiles. Its acceptance criteria and tests must pass.
