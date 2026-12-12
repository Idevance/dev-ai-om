# DEV-TASK-056 — WS-0 Interim Source Reconciliation

- Date: 2026-12-12
- Status: **Interim evidence refresh · Ratification blocked**
- Authorization: Owner authorized DEV-TASK-056 read-only analysis/documentation by replying `ok` to the recommendation to start WS-0. No external contact, assignment, implementation, API/DB changes, tests, host operations, filesystem mutation, protocol freeze or physical cleanup.
- Design baseline: DEV-TASK-014 V1.3; DEV-DECISION-PACKAGE-006; DEV-DECISION-PACKAGE-007 (OR-01…OR-09).
- Prior evidence report: [WS-0 contract-owner ratification evidence](DEV-PLAN-007-WS0-contract-owner-ratification-evidence-2026-12-12.md)
- Response pack: [WS-0 contract-owner response pack](../plans/DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md)
- Assignment matrix: [WS-0 contract-owner assignment matrix](../plans/DEV-PLAN-007-WS0-contract-owner-assignment-matrix.md)

## 1. Scope and method

Read-only refresh of the source files previously identified as the strongest evidence for AI-PM cleanup ledger/release disposition, SEM release API, Windows process containment/workspace discard, and Linux cgroup/process lifecycle. Each SHA below is the exact file blob returned by GitHub during this review. No source files were modified.

## 2. Refreshed source evidence

| Component | File | Blob SHA | Interim finding |
|---|---|---|---|
| AI-PM | `crates/pm-application/src/workspace_reclamation.rs` | `f430ed9e2969baaa02c90baa5c968e6a286e2b52` | Ledger remains database-side candidate staging/bookkeeping; comments state physical deletion execution was removed. Existing legacy candidate kinds still require explicit exclusion from V1 destructive eligibility, especially repository mirrors/caches. |
| AI-PM | `crates/pm-application/src/run_dispatch/sem_dispatch.rs` | `3d3205134f559a5545d7ad15b859f57b39678132` | Existing dispatch/release lifecycle must not be interpreted as the new authoritative release-completion proof. Preserve legacy `sem_released_at` semantics. |
| AI-PM | `crates/pm-application/src/sem_execution.rs` | `fd2da676d62d84709b5a9b43bcd7f78456f85a25` | Current business port is execution submit/snapshot/release-request oriented; inspected interface does not establish a distinct authoritative release-completion evidence operation. |
| SEM | `crates/sem-infrastructure/src/execution_api.rs` | `070223570869e50bb58a95491a8831959c5f9caa` | Current release API documents binding-fenced release request and HTTP 202 acceptance. This is request acceptance, not terminal completion proof. |
| Windows Runner | `src-csharp/WindowRunner.Windows/WindowsProcessContainment.cs` | `ce255e243bbafcf81ffc91713e19e85abf95da79` | Job Object membership query is relevant positive process-containment evidence. It does not establish handle non-escape or filesystem cleanup safety. |
| Windows Runner | `src-csharp/WindowRunner.Windows/FileSystemWorkspacePreparer.cs` | `93d77ed100132d5bc2e3ca974bda84237f752845` | Existing discard path is not demonstrated as the V1.3 handle-relative, manifest-bound, hard-link-aware and journaled deletion protocol. |
| Linux Runner | `src/cgroup.rs` | `0799795beeb439f624deff882e17c9223d4d8bc4` | cgroup v2 containment primitives provide process-scope evidence; this is not filesystem cleanup proof. |
| Linux Runner | `src/execution.rs` | `b6c4185a9059f584566a68f4947e474c64efc6e1` | Launch-before-exec barrier and uncertain-on-unproven-empty behavior are present in the inspected implementation. This remains process containment, not descriptor non-escape. |
| Linux Runner | `src/supervisor.rs` | `de48b4ccd71ecf113e3cfeaca2304fa5e0eb8212` | Supervisor owns local process facts; PID/starttime identity and process-group signaling do not replace cgroup-wide process-empty evidence. |

## 3. Ratification and ownership status

The current Assignment register still has no concrete Assignment records. The Assignment README defines required fields but does not itself designate people. The assignment matrix maps the five component roles to repositories/components, but every role remains unassigned.

| Role | Component boundary | Designation | Ratification |
|---|---|---|---|
| AI-PM contract owner | `Idevance/ai-pm` | Pending | Pending |
| SEM contract owner | `Idevance/sem` | Pending | Pending |
| Windows Runner contract owner | `Idevance/window-runner` | Pending | Pending |
| Linux Runner contract owner | `Idevance/linux-runner` | Pending | Pending |
| Repository/Git capability owner | AI-PM Repository/Git integration + Runner local adapter boundary | Pending | Pending |

The Owner previously declined the proposed single-person designation model. Accordingly, this review does not assign the same person to all roles, infer authority from commit authorship or repository permissions, create GitHub issues, or send external requests.

## 4. WS-0 interim conclusion

**Read-only source refresh complete; WS-0 ratification is NOT complete.**

The current source evidence continues to support the existing gap assessment:
- AI-PM does not yet expose the proposed distinct release-completion authority in the inspected port.
- SEM release acceptance is not terminal release completion.
- Windows Job Object and Linux cgroup evidence can establish process containment facts only; neither by itself establishes filesystem cleanup safety.
- V1.3 filesystem safety requirements (stable resource identity, writer exclusion, handle/descriptor non-escape, complete manifest, hard-link accounting and durable per-entry journal/recovery) remain unproven in the inspected implementations.
- Legacy repository mirrors/caches must remain excluded from V1 destructive eligibility even if present in legacy metadata inventory.

This report is an interim source-evidence refresh, not component-owner acceptance, capability sign-off, independent security review, protocol freeze or implementation approval.

## 5. Next blockers

1. Owner must explicitly designate the five component contract owners individually (one person may not be presumed to hold all roles; each role needs an explicit designation).
2. Each designated owner must respond ACCEPT / ACCEPT WITH CHANGES / REJECT against exact numbered contract clauses and exact source/contract revisions.
3. Repository/Git capability owner must confirm the authoritative owner of immutable `worktree_id`, Git lineage and content-preservation capability; Runner remains responsible for local materialization and OS filesystem facts.
4. Conflicts and unsupported platform/filesystem cases must be reconciled into the WS-0 conformance baseline.
5. WS-0 exit decision remains separate from protocol freeze and any implementation/schema authorization.

## 6. Verification limits

- This was a targeted read-only refresh of the listed files, not a full repository audit or exhaustive test review.
- No code, tests, schemas, migrations, host state or filesystems were changed.
- No independent reviewer participated.


---

## 7. Governance correction and DEV-REVIEW-023 update — 2026-12-12

This addendum supersedes the organizational assumptions in §§3 and 5 above. The earlier five-role Pending table described a proposed assignment process that the Owner has since explicitly rejected as unnecessarily complex for a one-person company.

**Current governance model:**
- The Idevance Owner is the single final decision authority for the unified cross-repository contract.
- AI-PM, SEM, Windows Runner, Linux Runner and Repository/Git remain five technical evidence boundaries. They are not five separate human approval roles; no individual appointment records or five signatures are required.
- The coordinating assistant consolidates exact source revisions, implementation facts, tests, platform capability evidence and contradictions for one Owner decision.
- Optional independent LLM reviews are advisory technical evidence only and do not possess approval authority.

The component evidence table in §3 is therefore historical as a five-person designation/ratification register; its component boundaries remain useful and are now maintained in the [WS-0 component evidence matrix](../plans/DEV-PLAN-007-WS0-contract-owner-assignment-matrix.md). The [unified response aid](../plans/DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md) replaces the former five response sheets.

### DEV-REVIEW-023 disposition

The independent review of exact V1.3 blob `0457035547eb1eb467f00037e578c51ccef5aefc` returned **CHANGES_REQUIRED before protocol freeze; design-baseline direction accepted**:
- P0: none.
- P1 R-1: Git evidence omitted stash, reflog-only/dangling objects, in-progress Git operation state and actual Git topology/shared object-database locations. A clean `git status` is not sufficient.
- P1 R-2: Windows/Linux mutation-exclusion and writable handle/descriptor non-escape platform capabilities remain unproven. This blocks WS-3/WS-4 destructive enforcement, not non-destructive preparation.
- P2 R-3…R-7: overlapping physical scope exclusion, explicit child Worktree qualification, read-only reconciliation, message-family convergence with OR-01/OR-05 and current fencing-token validation.
- P3 R-8…R-16: receipt wording, canonical manifest digest, strict filesystem wording, journal durability/performance, Runner compromise boundary, DB restore monotonicity, evidence-snapshot loss limitation, provisioning interlock and platform path/filesystem specifics.
- Acceptance scenarios 56–67 are added to the proposed V1.3.1 revision.
- DEV-REVIEW-023 confirmed F-1…F-11 closed with no reopened finding.

### Updated implementation and authorization facts

- [V1.3.1 proposed bounded amendment](../../designs/RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.1.md) records the amendments and scenarios 56–67. It is a proposed text revision pending exact-blob Owner review; it is not a frozen protocol.
- OR-01…OR-09 remain Owner-approved without semantic change.
- Legacy `sem_released_at` remains Platform release-request disposition only. OR-03 requires a distinct authoritative SEM release-completion evidence projection before release completion can satisfy cleanup eligibility.
- Non-destructive contract/model preparation and read-only platform capability work may proceed within their separately authorized documentation scope.
- No destructive filesystem operation, WS-3/WS-4 enforcement implementation, real-workspace test, host operation, physical cleanup or protocol freeze is authorized by this report.
