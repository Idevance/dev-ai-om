# DEV-DECISION-PACKAGE-006 — Workspace Lifecycle and Cleanup Protocol Decisions

- Date: 2026-12-12
- Scope: DEV-TASK-013 and DEV-TASK-014
- Status: **Owner Approved — Design Baseline (2026-12-12)**
- Authority: Documentation/design proposal only. This package does not approve implementation, protocol freeze, destructive operations, merge, release or deployment.
- Inputs:
  - `REPOSITORY-TASK-WORKSPACE-LIFECYCLE-DESIGN-V1.md`
  - `RUNNER-CLEANUP-AUTHORIZATION-PROTOCOL-DESIGN-V1.3.md`
  - DEV-REVIEW-020 and DEV-REVIEW-021
  - DEV-TASK-012 workspace lifecycle discovery

## 1. Executive recommendation

Adopt one coherent lifecycle baseline:

1. AI-PM remains the business authority for Task/Run/workspace retention and cleanup authorization.
2. SEM remains the execution coordinator and message relay; it does not mint cleanup authority or inspect host paths.
3. Runner remains the local resource owner/enforcement point for process containment, Worktree provisioning adapter operations, filesystem inventory and deletion.
4. Every Run attempt receives an independently identified Worktree and branch. Multi-repository execution is an aggregate container over independently identified Worktrees.
5. Dirty or uncertain work is preserved and sent to human resolution; it is never silently discarded.
6. Cross-host continuation reconstructs from Git commits plus explicitly recorded artifacts by default; raw host-directory migration is not implicit.
7. Retention is evidence-driven, not fixed-TTL. Disk pressure may throttle new admission but never authorizes deletion.
8. Cleanup first covers Run Worktrees and Runner execution directories. Repository caches/mirrors remain a separate resource policy.
9. Cleanup uses an opaque authorization reference with online issuer-side atomic consumption, plus Runner's durable local journal. SEM may relay the messages but cannot change their meaning or authority.
10. A human approval is required for business exceptions or protected-work disposition, never as a way to override missing identity, process, filesystem or inventory proof.

This architecture baseline was approved by the Owner on 2026-12-12. The approval covers design decisions and documentation reconciliation only; it does not freeze runtime protocols or authorize implementation.

## 2. DEV-TASK-013 — six lifecycle decisions

### D13-1. Git provisioning ownership

**Recommendation:** Define a Repository capability contract and keep the concrete Git provisioning adapter under Runner-controlled execution infrastructure for the first implementation. Do not assign Git provisioning to SEM. Keep the capability boundary explicit so a dedicated Repository service can replace the adapter later without changing Task/Run semantics.

**Why:** Git clone/fetch/worktree operations are host-local execution capabilities and must share the same filesystem identity, process and fencing boundary as the resource they create. SEM coordinates Runner capacity; it should not own repository content. AI-PM owns business intent and associations, not host Git commands.

**Boundary:** AI-PM records Repository/Worktree identity, base commit and Task/Run association. Runner performs Git operations through the Repository capability. SEM only schedules/relays execution.

### D13-2. Branch strategy

**Recommendation:** One unique branch per Run attempt, with explicit handoff/acceptance when work is promoted or continued.

**Why:** It gives each attempt isolated provenance and avoids two attempts silently writing the same branch. A retry is a new attempt and must not inherit mutable branch ownership accidentally.

**Boundary:** Record repository ID, branch name, base SHA, attempt ID and resulting commit SHA. Branch deletion or reuse is not implicit cleanup.

### D13-3. Dirty-work preservation

**Recommendation:** Human resolution is the mandatory first path for dirty, untracked, ignored, unpushed or otherwise unexported work. Snapshot/export may be added later as a separate, explicitly designed capability.

**Why:** Automated snapshots introduce completeness, secret handling, ignored-file, submodule, LFS and external-artifact questions. Until those are specified and tested, preserving the original resource is safer than claiming a backup is complete.

**Boundary:** Any unknown Git/content state means retain and request resolution. Human approval may choose preserve/export/discard only through an audited decision; it cannot waive identity or filesystem safety checks.

### D13-4. Multi-repository layout

**Recommendation:** Use an aggregate execution directory as a container only. Each repository Worktree remains independently identified, manifested, fenced and eligible for cleanup.

**Why:** A single aggregate identity must not hide repositories with different ownership, dirty state, retention or review holds. Container deletion is permitted only after every child resource independently qualifies and the container inventory proves there is no unclassified content.

**Boundary:** Parent/container identity is not a substitute for child Worktree identities or manifests.

### D13-5. Cross-host continuation

**Recommendation:** Reconstruct on the destination host from recorded Git commits plus explicitly referenced artifacts. Do not migrate raw host directories by default.

**Why:** Reconstructing from immutable inputs is easier to audit and avoids transferring stale handles, permissions, hidden files or host-specific execution state. Raw transfer may be introduced only as a separately authorized migration capability with its own integrity and identity proof.

**Boundary:** Continuation records must identify base/result commits, artifact references and provenance. A reconstructed Worktree is a new local resource generation, not the same filesystem object.

### D13-6. Retention policy

**Recommendation:** Evidence-driven retention; no fixed TTL as a deletion authority.

**Why:** Review, appeal, rework, incident, handoff and unaccepted output lifecycles do not map safely to a universal age threshold. Age may trigger a candidate report or review, never deletion.

**Boundary:** AI-PM evaluates business references and holds. Runner reports capacity and resource facts. Cleanup still requires a fresh, exact-generation authorization.

## 3. DEV-TASK-014 — seven cleanup protocol decisions

### D14-1. Transport topology

**Recommendation:** Use SEM as the normal message relay between AI-PM and Runner, while preserving a transport-neutral logical contract. Direct delivery may remain an operational fallback only if it uses the same issuer identity, authorization state and audit correlation.

**Why:** This follows the existing separation: SEM coordinates Runner execution; Runner performs local enforcement. It avoids introducing a second business-authority path.

**Non-negotiable:** AI-PM is the only business authorization issuer. SEM cannot mint, broaden, consume on behalf of AI-PM, or reinterpret authorization. Runner independently validates and may refuse.

### D14-2. Token model

**Recommendation:** Opaque authorization handle with online issuer lookup and atomic consume. Do not introduce a self-contained signed-token fallback in V1.

**Why:** Cleanup is destructive. An online authority is already required for revocation ordering and single-use consumption. Supporting offline signed-token semantics would add key lifecycle and revocation complexity without removing the need for Runner-local checks.

**Non-negotiable:** If the issuer/consume authority is unavailable, new destructive work does not start. A consumed operation may recover only through its exact durable Prepared record and original consume receipt.

### D14-3. Atomic consumption

**Recommendation:** Issuer-side AI-PM transaction is the global linearization point; Runner's durable Prepared/consume journal is the local crash-recovery record. Both are required.

**Why:** A Runner-only nonce journal cannot globally serialize competing authorizations, while an issuer-only record cannot prove what exact local resource was prepared before consumption.

**Non-negotiable:** Same authorization plus same Prepared digest is idempotent. Different claimant/digest is refused. SEM is not the consume authority.

### D14-4. Human approval boundary

**Recommendation:** No universal per-cleanup human approval for resources that satisfy all published eligibility gates. Require audited human disposition for business exceptions, protected work or unresolved preservation decisions.

**Why:** Requiring human approval for every routine cleanup would make safe lifecycle maintenance operationally expensive. Conversely, human approval must not turn unknown technical state into safe state.

**Non-negotiable:** Human approval cannot override missing process-empty proof, identity mismatch, incomplete inventory, escaped writable handles/descriptors, unresolved hard links, uncertain journal state or unsupported filesystem semantics. Those conditions remain fail-closed.

### D14-5. Git preservation evidence

**Recommendation:** Define conservative capability levels per resource class and platform. A capability level is eligible only when its checks cover the relevant content and are tested. Unsupported or unknown checks mean retain.

**Minimum evidence dimensions:** tracked modifications; staged changes; untracked files; ignored files; nested repositories; submodules; LFS objects/pointers; local commits not pushed; remote divergence; branch/base SHA; external artifacts and delivery references; review/acceptance/retention holds.

**Why:** A single `git status` cleanliness result is not a complete preservation proof. The capability declaration must state what is and is not inspected.

### D14-6. Emergency disk pressure

**Recommendation:** Permit independent non-destructive admission throttling (reduce/stop new Runner admissions, report capacity pressure, prioritize capacity alerts). Do not authorize emergency deletion or weaken cleanup gates.

**Why:** Capacity protection is operationally urgent but must not convert a resource-age or disk-pressure signal into business authorization.

**Non-negotiable:** Disk pressure may change admission, scheduling or alerting only. Existing resources remain subject to ordinary evidence-driven retention and exact cleanup authorization.

### D14-7. Resource classes

**Recommendation:** V1 cleanup protocol covers only Run Worktrees and Runner execution directories. Repository caches/mirrors are excluded and require a separate policy and integrity/dependency contract.

**Why:** Caches and mirrors may be shared, reconstructible, referenced by multiple projects or required for offline operation. Their safety conditions differ from per-Run writable resources.

**Non-negotiable:** No broad “delete Runner data” operation. Every resource class needs its own identity, inventory, references, retention and authorization semantics.

## 4. Cross-task consistency rules

If the recommendations are accepted, both designs must be updated to state:

1. Worktree identity is per Run attempt; the filesystem resource generation is distinct from the logical Worktree ID and changes after partial destructive mutation.
2. Aggregate execution directories contain child Worktrees but do not collapse their identities or cleanup decisions.
3. Cross-host reconstruction creates a new host-local resource identity/generation linked to source provenance.
4. Dirty/unknown Git state blocks cleanup; human disposition is audited and cannot bypass technical safety.
5. SEM may relay authorization messages and provide release/compensation facts, but AI-PM owns authorization and Runner owns local enforcement.
6. Admission throttling and retention/cleanup are separate state machines.
7. Cache/mirror pruning is outside DEV-TASK-014 V1.

## 5. Decision and implementation gates

The Owner may accept all recommendations as a package or override individual items. Until that disposition is recorded:

- DEV-TASK-013 and DEV-TASK-014 remain In Review.
- The recommendations are not treated as approved architecture.
- No API, database schema, wire format, protocol freeze, implementation, tests, host operation or physical cleanup is authorized.
- After Owner disposition, update both design documents and their result archives, then perform a consistency review against the exact resulting blobs.
- Platform-specific security review and Windows/Linux capability evidence remain mandatory before protocol freeze or implementation acceptance.

## 6. Owner disposition — approved 2026-12-12

The Owner approved the complete recommendation package as the default design baseline, including all six DEV-TASK-013 decisions (D13-1…D13-6), all seven DEV-TASK-014 decisions (D14-1…D14-7), and the cross-task consistency rules in §4. No item was excluded or overridden.

This approval authorizes:
- recording the 13 decisions as accepted design baselines;
- reconciling DEV-TASK-013 and DEV-TASK-014 design documents and result archives;
- consistency review of the exact updated document blobs;
- updating task governance records to reflect Owner acceptance of the design decisions.

This approval does **not** authorize wire/API/DB protocol freeze, implementation, code changes, test execution, host operations, physical cleanup, destructive Git/filesystem operations, PR merge, release or deployment. Platform-specific security/capability evidence and separate implementation authorization remain mandatory.
