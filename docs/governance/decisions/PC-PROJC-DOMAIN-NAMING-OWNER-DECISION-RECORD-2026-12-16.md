# PC / ProjC Cognition Domain Naming — Owner Decision Record

- Date: 2026-12-16
- Status: **OWNER-DIRECTED — canonical domain naming approved**
- Governing repository: `Idevance/dev-ai-om`
- Supersedes: [P4-03 DomainRef Protocol Identifier Owner Decision Record](PC-PROJC-P4-03-DOMAINREF-PROTOCOL-IDENTIFIER-OWNER-DECISION-RECORD-2026-12-16.md), only where its PC-P / PC-J naming and protocol identifiers conflict with this record.
- Related: [PC↔ProjC Physical/API Owner Decision Record](PC-PROJC-PHYSICAL-API-OWNER-DECISION-RECORD-2026-12-16.md); [Implementation Readiness and Work Packages](../../designs/PC-PROJC-IMPLEMENTS-IMPLEMENTATION-READINESS-AND-WORK-PACKAGES-V1-2026-12-16.md)

## Owner direction

The Owner clarified on 2026-12-16 that the system has not been released and has no historical business data that requires preserving the former naming split. The canonical Cognition model has exactly **two domains**:

| Domain | Full name | DomainRef `target_domain` | Business ownership scope |
|---|---|---|---|
| **PC** | Product Cognition | `pc` | Product; canonical owner anchor is `(tenant_id, product_id)` |
| **ProjC** | Project Cognition | `projc` | Project; canonical owner anchor is `(tenant_id, project_id)` |

There is no third Cognition family named PC-J. “PC-P” and “PC-J” are retired transitional labels and must not appear as canonical domain identities.

## Required contract consequences

1. DomainRef keeps its existing four-field shape: `target_domain`, `target_type`, `target_id`, `target_revision_id`.
2. The domain registry registers exactly the canonical values `pc` and `projc` for these two Cognition domains, with distinct resolver/read-port routing and owner-scope authorization.
3. `pc_product` is retired and must not be emitted as a canonical domain value. Pre-release code, schemas, fixtures, docs and API contracts should be normalized to `pc` / `projc`; do not add a permanent runtime alias solely for the superseded draft decision.
4. Global reference identity and uniqueness include `target_domain`; a Product Cognition object and a Project Cognition object with coincident local IDs cannot collide.
5. A DomainRef identifies the referenced domain/object and does not transfer ownership or read permission. Product–Project association remains a separate business relationship and does not grant visibility.
6. Cross-domain references use the canonical target identity: ProjC → PC uses `target_domain='pc'`; PC → ProjC uses `target_domain='projc'`, subject to the separately defined relationship authority and visibility checks.
7. The current AI-PM physical `pc.*` implementation is project-scoped. Its existing business responsibility is therefore **Project Cognition**, not Product Cognition. It must never be reinterpreted as Product Cognition merely because the protocol value `pc` now names Product Cognition.
8. Product Cognition remains a separate Product-owned model and physical namespace, provisionally `pcprod.*` under the previously approved P-1 direction. The physical namespace name is not the DomainRef value: `pc` is the domain identity; `pcprod.*` is a provisional storage namespace.
9. The eventual physical namespace and migration/reorganization of current project-scoped `pc.*` tables into the ProjC architecture remain explicit physical-design work. This naming decision alone does not rename schemas or authorize DDL.
10. No legacy-data compatibility layer, dual-write, backfill or historical-reference rewrite is required solely to preserve the superseded pre-release naming. Any actual repository/config/schema references must still be inventoried and normalized before release.

## Preserved decisions and boundaries

- The approved D-1…D-5 logical rules for exact historical Product revision pinning, publication-time validation, association concurrency, derived coverage and superseded-target behavior remain in force.
- The approved P-2…P-5 physical/API rules remain in force.
- P-1 remains in force as a separate Product-owned physical namespace direction (provisionally `pcprod.*`); only its former “PC-P” label is replaced by “PC”.
- ProjC relationship authority, human approval/publication lifecycle, association-first locking and provenance rules are unchanged.
- Domain naming approval is design/documentation direction only. It does not authorize source-code changes, schema changes, migrations, tests, runtime mutation, deployment or PR merge.
- WP-0 remains design-only; implementation remains BLOCKED pending the complete logical/physical contract and separate implementation authorization.

## Supersession and release hygiene

The prior narrow option-α decision remains in repository history as evidence of the earlier choice. Its current status is superseded by this record. Do not delete it or silently rewrite its historical approval. Update active central contracts and work packages to this canonical mapping, then inventory local repository references before release.

## Approval evidence

The Owner's statement on 2026-12-16 — “系统本身没有发布，没有历史数据。所以我觉得是可以改的” — is recorded as approval to normalize the canonical domain naming on the basis that there is no released system or historical business data requiring the old split. This record does not infer implementation authorization.
