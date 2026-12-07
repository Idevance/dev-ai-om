# ProjC Object Authoring Template

- Status: Draft
- Domain: Project Cognition (ProjC)
- Object type: <existing canonical ProjC object type: repository / tech_stack / repository_module>
- Stable ID: <canonical object ID>
- Project: <project identity>
- Repository: <owner/name, if applicable>
- Observed commit: <exact SHA>
- Last verified: YYYY-MM-DD

## Definition and responsibility

<What this object represents. For repository_module, state its architectural responsibility and boundary.>

## Scope and non-goals

- In scope: <facts/responsibilities>
- Out of scope: <explicit exclusions>

## Observed facts

| Claim | Evidence reference | Commit/revision | Verification scope | Notes |
|---|---|---|---|---|
| <fact> | <path/symbol/migration/config> | <SHA> | <scope> | <qualification> |

## Technology details (where applicable)

| Technology | Role | Version evidence | Usage scope | Direct/transitive | Status |
|---|---|---|---|---|---|
| <technology> | <role> | <manifest/lockfile/config> | <runtime/build/test> | <direct/transitive> | <observed/planned/retired> |

## Interfaces and contracts

| Interface | Direction | Contract/version | Evidence | Verification |
|---|---|---|---|---|
| <API/SDK/protocol/event/package> | <inbound/outbound> | <version> | <exact reference> | <scope> |

## Dependencies and relationships

| Relation type | Target ProjC/PC object | Direction | Evidence | Status |
|---|---|---|---|---|
| <supported relation> | <canonical ID> | <depends on / implements / etc.> | <source> | <verified/proposed/unknown> |

## Tests and operational evidence

- Tests: <names and exact commit>
- CI: <workflow/run URL, head SHA and result>
- Runtime: <environment, date and observed behavior, if applicable>
- Not verified: <explicit gaps>

## Known constraints, risks and unknowns

- <constraint or gap>
- <stale/conflicting evidence>
- <uninspected areas>

## Provenance and maintenance

- Sources inspected: <repository paths, documents, PRs>
- Baseline: <branch + exact SHA>
- Observed at: <date>
- Supersedes / superseded by: <references, if any>
- Next review trigger: <code change, release, dependency change, etc.>
