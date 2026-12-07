# Authorization and Git Operation Discipline

- Status: **Approved — effective when merged into `dev-ai-om/main`**
- Owner: AI-PM project owner
- Authority: `dev-ai-om` is the canonical governance source for operation-level authorization and Git operation discipline across the AI-PM project ecosystem.
- Applies to: All AI-PM project repositories and their human contributors, AI Project Manager, Planners, Reviewers, external Agents/Harnesses, automation, CI, Runners and MCP integrations.
- Scope: Authorization to perform repository and delivery operations across the AI-PM project ecosystem. Product runtime authorization and domain access policies remain governed by their own authoritative documents.
- Effectivity: Owner approval is recorded by this status. This PR branch is the proposed integration; the standard becomes the active repository-governance baseline when this change is merged into `dev-ai-om/main`. Until then, consumers must not treat this unmerged branch as already integrated into their default branch.

## 1. Core principles

1. **Authority comes from an explicit human decision.** A Goal, Task, Role, assignment, model confidence, technical necessity, successful test, review result, available credential or tool capability does not independently grant permission to perform an operation.
2. **Authorization is operation-specific.** Authorization for one operation does not imply authorization for a different operation, a later lifecycle stage, a broader target or a higher-impact action.
3. **Authorization is bounded.** It applies only to the stated repository/system, branch/ref, target, scope, time/context and operation. If a material boundary is unspecified or ambiguous, stop and clarify.
4. **Dispatch communicates; it does not create authority.** A Task or prompt may faithfully transmit authorization already granted by the human. It must not enlarge, reinterpret or silently infer it.
5. **No delegated authority expansion.** Agent delegation, subtask decomposition, parallel execution, automation, retry, fallback, CI, Runner, MCP or Harness execution cannot expand the original authorization.
6. **Fail closed.** When authorization cannot be established, do not perform the operation. Report the missing decision and request clarification.
7. **Evidence is not approval.** Reviewer PASS, CI green, mergeability, successful tests and completion claims do not replace human authorization for an operation that requires it.

## 2. How to interpret human authorization

### 2.1 Explicit and contextual authorization

Authorization may be given in a Task, a direct human instruction or an explicit approval message. Interpret short confirmations such as “go”, “continue”, “yes” or “approved” in the context of the immediately preceding concrete request.

A short confirmation may authorize the clearly enumerated operations and scope in that request. It does not authorize operations omitted from the request, later lifecycle stages, a different target or higher-risk actions. Do not isolate the confirmation from its immediate context, and do not treat it as unrestricted standing permission.

If the preceding request contains several clearly listed operations, the confirmation covers those listed operations only. If the request is ambiguous about a material operation or target, ask before acting.

### 2.2 Task and Goal boundaries

- A Goal establishes intended outcome and broad boundaries; it is not blanket permission for every technically useful action.
- A Task must identify its authorization source and list allowed and prohibited tools/actions.
- Task execution authority does not automatically include Commit, Push, PR creation, PR lifecycle changes, Merge, Deploy or Release.
- A Task may carry forward an existing authorization only when its scope and operation are explicit and unchanged.
- Scope changes, new targets, additional repositories, elevated permissions and materially different operations require human authorization.

### 2.3 Roles and credentials

Agent Role describes responsibility, not permission. Assignment identifies who may execute an already authorized Task; it does not grant additional authority. Possession of a token, SSH key, GitHub App permission or administrative capability is technical capability, not human authorization.

## 3. Operation-level authorization matrix

Unless an explicit human authorization covers the specific operation and target, the default is **not authorized**.

| Operation | Default | Required boundary / notes |
|---|---|---|
| Read repository, files, history, logs, diffs, PRs and CI evidence | Allowed when repository access is granted | Read-only inspection; respect confidentiality and project access policy |
| Query remote refs/status (for example `git ls-remote`) | Allowed when repository access is granted | No remote mutation |
| `git fetch` | Allowed when repository access is granted | Updates local remote-tracking refs and FETCH_HEAD; disclose this local metadata change where relevant |
| Create or switch local branch | Not authorized by default | Name and exact base/ref must be within task scope |
| Delete local or remote branch | Not authorized by default | Explicitly name the branch and confirm it is not carrying unmerged/unpublished work; remote deletion is a remote ref mutation |
| Create or delete a Git tag | Not authorized by default | Name the exact tag and target commit; pushing or deleting a remote tag is a separate Push/ref operation |
| Modify/create/delete task-scoped files | Not authorized by default | Must be explicitly included in implementation authorization |
| Stage files (`git add`) | Not authorized by default | Must not stage unrelated or user-owned changes |
| Commit | Not authorized by default | Separate explicit authorization; exact repository/branch and intended change scope |
| `git commit --amend` | Not authorized by default | Rewrites the existing commit; requires explicit authorization naming the commit and whether its ref has been published |
| `git rebase` / interactive rebase | Not authorized by default | Rewrites commit history; requires explicit authorization naming the branch/range and confirming whether commits are shared |
| `git cherry-pick` | Not authorized by default | Adds existing commits to the current branch and changes its history; must be explicitly included in the task scope |
| `git merge` (local branch merge) | Not authorized by default | Names the source commit/branch and target branch, states the merge policy (fast-forward or merge commit), and requires explicit authorization; does not authorize Push or PR Merge |
| `git revert` | Not authorized by default | Creates a new inverse commit; requires Commit authorization and explicit target commit(s) |
| Push branch/ref | Not authorized by default | Separate explicit authorization; exact remote and target branch/ref |
| Create Pull Request | Not authorized by default | Separate explicit authorization; exact head, base, title/purpose and draft intent |
| Ordinary PR metadata update (title/body/labels/assignees/reviewers) | Not authorized by default | Must specify the permitted metadata change; does not include state/base changes |
| Draft → Ready for review | Not authorized by default | Separate explicit authorization |
| Close or reopen PR | Not authorized by default | Separate explicit authorization |
| Change PR base branch | Not authorized by default | Separate explicit authorization and target base |
| Merge PR | Not authorized by default | Separate explicit human authorization; Reviewer PASS and CI green are insufficient |
| Deploy | Not authorized by default | Separate explicit authorization for environment, artifact/version and rollout scope |
| Release or publish | Not authorized by default | Separate explicit authorization for product/version/channel and publication target |
| Read Secrets or credential metadata | Not authorized by default | Requires explicit authorization and applicable security policy |
| Create, rotate, modify or delete Secrets/credentials | Not authorized by default | Separate explicit authorization; never expose secret values in reports |
| Change repository/org permissions, roles, teams, branch protection or access policy | Not authorized by default | Separate explicit authorization; security-sensitive |
| `git reset --hard` | Prohibited by default | Requires explicit authorization naming exact target and expected data loss |
| `git clean -fd` / `git clean -fdx` | Prohibited by default | Requires explicit authorization naming exact paths and expected data loss |
| Force Push / non-fast-forward ref rewrite | Prohibited by default | Requires explicit authorization naming exact remote/ref and recovery plan |
| `git stash` / stash pop / apply / drop | Not authorized by default | Alters or temporarily relocates working-tree/index state; never stash, pop, apply or drop pre-existing user changes without explicit authorization and exact scope |
| Delete branch/tag/repository or rewrite shared history | Prohibited by default | Requires explicit authorization naming exact target and impact |

An authorization for a combined request covers only the operations explicitly named in that request. For example, authorization to implement and commit does not imply Push; authorization to Push does not imply PR creation; authorization to create a PR does not imply Ready or Merge.

## 4. Git operation discipline

### 4.1 Before any Git operation

Record and verify:

- Repository identity and remote URL(s); ensure the target repository is the one named by the Task.
- Current branch, HEAD commit and relevant base commit/ref.
- Working-tree and index state; identify all pre-existing user changes.
- Exact files/paths in scope and any untracked files.
- Remote name, target ref and current remote state for any operation that contacts or changes a remote.
- Whether the intended operation is authorized by the applicable human decision.

Do not overwrite, reset, clean, stash, stage or otherwise manipulate pre-existing user changes merely to make the task proceed. Stash is not a neutral inspection operation: it changes working-tree/index state and creates or modifies stash refs. If the worktree is dirty or branch/base differs from the task boundary, stop unless the task explicitly defines a safe reconciliation procedure and the required operations are authorized.

### 4.2 Before modifying files

- Confirm the target branch and base are the intended ones.
- Read current versions of all files to be changed and relevant linked/adjacent authority documents.
- Check for in-flight PRs, branch changes and concurrent edits that may conflict.
- Keep changes within the approved file/path scope.
- Preserve unrelated content and document lifecycle statuses.
- Do not modify Proposed/Approved/Active status or activate another standard unless separately decided by the Owner.

### 4.3 Before staging and committing

Commit requires its own explicit authorization. Before committing:

- Inspect the complete staged diff, not only the intended file.
- Confirm every staged path is within the authorized scope.
- Confirm no user changes, generated artifacts, credentials, tokens, private data or unrelated changes are included.
- Verify the required tests, checks and documentation/link validation have completed; report skipped checks and reasons.
- Confirm commit message and target branch.
- If any unexpected path or content is staged, stop and obtain direction; do not silently unstage or discard user content.

### 4.4 Before pushing

Push requires its own explicit authorization. Before pushing:

- Verify remote URL and remote name.
- Verify exact destination branch/ref and current remote HEAD.
- Verify the local commit(s) to be pushed and their diff against the remote target.
- Confirm the push is a fast-forward; do not force push or rewrite shared history.
- Confirm no unrelated commits or user work are included.
- If the remote moved or the push would not be a fast-forward, stop and re-evaluate; never force-push as an automatic retry.

### 4.5 Before PR operations

Each PR operation is separately authorized. Before creating or changing a PR, verify:

- Repository, head repository/branch and base repository/branch.
- Exact head SHA and base SHA.
- Changed-file list and diff scope.
- Existing PRs for the same head/base or overlapping work.
- Draft/Ready state and requested reviewers where applicable.
- The exact PR operation authorized.

Creating a PR does not authorize metadata changes, Draft → Ready, closing/reopening, base retargeting or Merge. Treat each as a separate operation.

### 4.6 After each operation

Verify and record the actual result rather than relying on command success text:

- Repository, branch/ref and resulting HEAD.
- Working-tree and index state when a local worktree is used.
- Remote ref/HEAD after Push.
- Commit SHA and changed paths after Commit.
- PR number, URL, head/base refs and SHAs, draft/state after PR operations.
- CI/check results and any failures or skipped checks.
- Any deviation, partial success or unexpected side effect.

Never claim an operation succeeded until the authoritative remote/local state confirms it.

## 5. Agent delegation, automation and approval gates

- Delegated Agents receive only the same bounded authorization as the delegating Agent; no subtask or child Agent may broaden it.
- Retries, fallback providers, parallel branches and automated repair inherit the original limits. A failed operation does not create permission to try a more destructive alternative.
- CI, Runner, MCP, Harness and bots may execute only explicitly authorized operations under the same constraints. Technical permissions or workflow configuration do not bypass human approval.
- A Reviewer evaluates correctness and evidence. A Reviewer cannot grant missing authorization, approve their own high-impact action or substitute for Owner approval.
- Merge, Deploy, Release, destructive Git operations and security/permission changes remain human-controlled approval gates.
- Where a workflow cannot enforce a required approval gate, it must stop before the gated operation and request human action.

## 6. Relationship to other standards and policies

- `dev-ai-om` is the canonical governance source for this standard across all AI-PM project repositories. Consumer repositories must link to this standard (preferably at a pinned commit for auditable tasks) rather than maintaining a competing or copied operation-level matrix.
- A consumer repository may impose stricter local controls or additional approval gates for its own systems, but must not weaken, contradict or redefine this common authorization baseline. If a local rule appears to conflict, stop and resolve the conflict with the Owner; apply the stricter safe boundary in the meantime.
- This standard governs development/repository operations regardless of which AI-PM project repository hosts the code or documents. Product runtime authorization, tenant/project data access and domain-specific approval workflows remain governed by their respective product/architecture authorities.
- The Harness Task Dispatch Contract remains a separate dispatch-format standard with its own lifecycle status. This document does not activate, amend or supersede it.
- Cognition loading and feature-development workflow documents retain their own lifecycle status. This document does not activate or amend them; their Proposed status and separate Owner activation decisions are unaffected by this standard.
- This standard does not activate any other Proposed document merely by referencing it, being referenced by it, or being merged.
- Where a Task imposes stricter limits than this standard, follow the stricter Task boundary. A Task cannot weaken this standard without explicit Owner decision and corresponding policy change.

## 7. Required authorization record

For material operations, the Task or execution record should capture:

- Human authorization source and exact instruction/reference.
- Repository/system and branch/ref/environment target.
- Explicitly authorized operation(s).
- Scope, exclusions and relevant time/context.
- Executor/Agent and any delegated participants.
- Pre-operation state and evidence.
- Resulting commit/ref/PR/deployment/release identifiers, as applicable.
- Any deviation, failure, retry or approval still outstanding.

If a required field is unknown, record it as unknown and stop before the affected operation.

## 8. Change history

- 2026-12-08 — Established the operation-level authorization matrix, contextual confirmation rule, delegation boundary and Git pre/post-operation discipline following the TASK-A audit and Owner decision.
