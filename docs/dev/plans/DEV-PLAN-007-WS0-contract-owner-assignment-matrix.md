# WS-0 Contract Owner Assignment Matrix

- Date: 2026-12-12
- Parent: [DEV-PLAN-007](DEV-PLAN-007-runner-cleanup-implementation-decomposition.md)
- Ratification response pack: [WS-0 Contract Owner Ratification Response Pack](DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md)
- Evidence register: [WS-0 Contract Owner Ratification Evidence](../reports/DEV-PLAN-007-WS0-contract-owner-ratification-evidence-2026-12-12.md)
- Status: **Assignment proposal · Awaiting Owner designation**
- Authorization: Read-only ownership discovery and documentation only. No external notifications, assignment of GitHub issues, repository writes outside dev-ai-om, implementation, API/DB changes, tests, host operations, physical cleanup, protocol freeze, merge, release or deployment.

## 1. Decision needed

WS-0 needs five component contract ratifications, but the current development-management records do not assign named technical contract owners. This matrix identifies the correct repository/component boundary and the evidence available to support designation.

**No individual is designated by this document.** The Owner must explicitly confirm the assignee(s). Repository permissions, commit authorship and contribution history are evidence of activity/access, not proof of authority to ratify a safety-critical contract.

## 2. Repository and component mapping

| Ratification role | Primary repository/component | Default branch | Contract scope | Proposed accountable role | Assignment |
|---|---|---|---|---|---|
| AI-PM contract owner | [Idevance/ai-pm](https://github.com/Idevance/ai-pm) | `master` | Resource identity/generation issuance, cleanup reservation/authorization/consume, durable inbox, release-completion projection, legacy inventory isolation | AI-PM repository accountable maintainer | Unassigned |
| SEM contract owner | [Idevance/sem](https://github.com/Idevance/sem) | `main` | Bound/unbound release state machine, terminal release proof, event identity/sequence, durable relay/replay/ACK | SEM repository accountable maintainer | Unassigned |
| Windows Runner contract owner | [Idevance/window-runner](https://github.com/Idevance/window-runner) | `main` | Job Object positive-empty evidence, Windows containment identity, local filesystem identity and cleanup safety capabilities | Windows Runner platform maintainer | Unassigned |
| Linux Runner contract owner | [Idevance/linux-runner](https://github.com/Idevance/linux-runner) | `main` | cgroup v2 positive-empty evidence, Linux containment identity, descriptor and filesystem cleanup safety capabilities | Linux Runner platform maintainer | Unassigned |
| Repository/Git capability owner | AI-PM Repository/Workspace/Git integration, with Runner local adapter boundary | AI-PM `master`; Runner `main` per platform | Immutable `worktree_id`, Git lineage/content inventory/preservation capability; clear split between Git facts and host filesystem facts | Repository/Git capability maintainer | Unassigned |

### 2.1 Repository/Git ownership clarification

The Repository/Git role is a cross-component capability, not currently a separately registered Idevance repository in the inspected project registry.

Current evidence places Git repository/Run-worktree orchestration and the legacy cleanup ledger in AI-PM. Runner owns local process and filesystem operations. Therefore the proposed contract split is:

- AI-PM Repository/Git integration: authoritative Git lineage and capability result, including immutable `worktree_id` and content-preservation classification.
- Runner: local materialization identity, OS filesystem object identity, process containment and filesystem mutation/deletion facts.
- AI-PM business lifecycle: resource identity/generation, retention eligibility and cleanup authorization.

This is a responsibility proposal consistent with OR-01 and OR-08, not an accepted implementation mapping. If the actual Git adapter is moved or extracted, the role must follow the authoritative component rather than the repository name.

## 3. Ownership evidence checked

### 3.1 Assignment and role records

- `docs/dev/agents/assignments/` currently contains only its README; no concrete Assignment exists for WS-0 contract ratification.
- `docs/dev/agents/role-catalog.md` defines generic roles but does not designate repository contract owners.
- `docs/dev/projects/sem.md` and `docs/dev/projects/runner.md` define project/repository boundaries, not individual ratification authority.

### 3.2 Repository governance files

A read-only check of the following paths on all five repositories found no file at those locations:

- `.github/CODEOWNERS`
- `CODEOWNERS`
- `.github/CONTRIBUTING.md`
- `CONTRIBUTING.md`

This does not prove that no maintainers exist; it means these standard repository-local files do not establish the contract-owner mapping.

### 3.3 Recent contribution evidence

Latest default-branch commit snapshots checked:

| Repository | Latest inspected commit | GitHub author | Date (UTC) |
|---|---|---|---|
| `Idevance/ai-pm` | `515e2d1c30dd61e7642d45058529b6fb6e503d34` | `luqizheng` | 2026-12-12 |
| `Idevance/sem` | `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` | `luqizheng` | 2026-12-08 |
| `Idevance/window-runner` | `1203a07472177485f56e3d086225e2fc8f06b460` | `luqizheng` | 2026-12-05 |
| `Idevance/linux-runner` | `59380b34a1fdeb2d187099718250fb8d8927a37e` | `luqizheng` | 2026-12-08 |
| `Idevance/artifact-service` | `c83aa1c99b35cfb5490125ad7a2e18524fee8b1c` | `luqizheng` | 2026-12-08 |

The same GitHub author appears on these latest commits. This is a useful candidate-maintainer signal, but it is **not** proof of technical contract-owner designation or approval authority. No designation is inferred from it.

The connected GitHub integration also reports elevated repository permissions for the connected account on these repositories. Those permissions establish the ability to access/manage repositories through that connection; they do not by themselves establish a governance decision that the account is the contract owner.

## 4. Recommended assignment model

To avoid inventing a multi-person organization where none is documented:

1. The human Owner remains the final cross-system architecture and safety decision authority, as already established by DEV-DECISION-PACKAGE-007.
2. Each of the five rows receives an explicit **component contract owner** designation from the Owner.
3. The same human may hold multiple or all five component roles if the project is intentionally operated by one accountable maintainer. The role split remains logical so each contract boundary and evidence set is independently traceable.
4. A person who authored the implementation may provide the technical response, but authorship alone does not constitute ratification. The response must explicitly state the role under which it is submitted and the evidence reviewed.
5. Security-sensitive platform capability claims (Windows/Linux handle/descriptor non-escape, filesystem identity, hardlink and mutation exclusion) must remain **not independently verified** unless separate review/test evidence exists. Owner designation cannot manufacture missing technical evidence.
6. Repository/Git capability should be assigned to the maintainer responsible for the AI-PM Repository/Workspace/Git integration; Runner maintainers confirm only their local adapter boundary.

## 5. Owner designation record

The following choices require explicit Owner confirmation:

| Role | Proposed assignee | Owner disposition |
|---|---|---|
| AI-PM contract owner | Human Owner or explicitly designated AI-PM maintainer | Pending |
| SEM contract owner | Human Owner or explicitly designated SEM maintainer | Pending |
| Windows Runner contract owner | Human Owner or explicitly designated Windows Runner maintainer | Pending |
| Linux Runner contract owner | Human Owner or explicitly designated Linux Runner maintainer | Pending |
| Repository/Git capability owner | Human Owner or explicitly designated AI-PM Repository/Git maintainer | Pending |

An Owner response may designate the same person for all five roles or separate people. For each designation, record the exact GitHub identity (if applicable), role scope and whether the assignee accepts responsibility for semantic ratification, implementation-capability attestation, or both. These are separate declarations.

## 6. Next action after designation

After the Owner confirms the assignee mapping:

1. Create one bounded Assignment record per distinct assignee/role grouping, preserving the role IDs above.
2. Attach the exact response pack and repository baseline/commit references.
3. Request an evidence-backed ACCEPT / ACCEPT WITH CHANGES / REJECT response through the project's approved collaboration channel.
4. Keep the five ratification states Pending until the explicit response and evidence are received.
5. Consolidate cross-owner conflicts; do not freeze the protocol until a separate Owner authorization.

**Current result:** repository/component mapping is established; individual contract-owner assignments are not. All five ratification rows remain Pending.
