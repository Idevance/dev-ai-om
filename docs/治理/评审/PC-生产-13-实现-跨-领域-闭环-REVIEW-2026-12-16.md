# PC-PROD-13 Follow-up Review — PC↔ProjC implements Cross-Domain Closure

- Date: 2026-12-16
- Status: **DESIGN_GAP_CONFIRMED — implementation not authorized**
- Central authority: `Idevance/dev-ai-om`
- AI-PM source baseline reviewed: `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`
- Related decisions: PC-PROD-01, PC-PROD-13 option B, PC-PROD-15A–15F target context/reference contract
- Scope: read-only source and migration review; no database access, runtime inventory, code/schema/migration changes, tests, deployment or data migration.

## 1. Executive conclusion

The Product-scoped PC target model and Project-scoped ProjC model are conceptually compatible, but the current ProjC relationship endpoint resolver does **not** close the `implements` edge against the Product-scoped PC target.

The target contract is already explicit:

- source: Project-owned ProjC `repository_module`;
- target: Product-owned PC `feature_module`;
- relationship authority: ProjC / Project;
- Product semantic authority: PC / Product;
- an active Product–Project association is required for a new Project-originated implementation assertion;
- the PC endpoint must be pinned to an exact Product PC revision;
- confirmation of the ProjC relationship must not mutate, approve or publish the Product PC endpoint.

However, at the reviewed AI-PM source baseline, `projc/relationship.rs::resolve_endpoint` validates ProjC-internal objects/revisions and selected external domains, but the Product PC domain falls through the generic external-domain branch. That branch performs channel-state checks only; it does not load the PC object, establish its Product owner, validate its Product tenant/team visibility, or verify that the supplied revision belongs to that object. The resolver also receives only the current `project_id`; it does not query `core.product_project_link` for an active association to the target Product.

**Disposition:** PC-PROD-13 planning must not treat the existing `implements` endpoint as migration-ready or as a complete cross-domain reference. A Product-aware endpoint contract and resolver design are prerequisites to freezing the physical migration plan. This is a design finding only, not authorization to implement the resolver.

## 2. Authority and scope are distinct

| Concern | Canonical owner / authority | Required behavior |
|---|---|---|
| Product capability / feature module meaning | PC, Product scope (`product_id`) | Only Product PC governance changes the target concept/revision |
| Repository module and implementation observation | ProjC, Project scope (`project_id`) | ProjC controls its own object/revision lifecycle |
| `implements` assertion | ProjC relationship authority (`owner_domain='project_cognition'`) | ProjC confirms that a specific Project repository module implements a specific Product PC revision |
| Product–Project association | `core.product_project_link` | Establishes a valid contribution/context relationship; it is not an implementation edge, ownership transfer or access grant |
| Evidence | Originating repository/Project and evidence domain | Preserve source Project, repository, commit/locator and verification provenance |

The ProjC addendum V1.3 explicitly prohibits collapsing relationship ownership and target-object ownership into one Domain field. The central Product-scoped model and Context/Reference Contract preserve this separation. Nothing in this review changes those decisions.

## 3. Current implementation evidence

### 3.1 ProjC resolver behavior

Reviewed file:
- `crates/pm-application/src/projc/relationship.rs`
- blob: `23bfcda9d696fac01fa10eac6612c01939adee0f`

Observed behavior:
1. For ProjC-internal `Object` endpoints, the resolver checks tenant + current Project + object identity, rejects deprecated/superseded objects, and validates a supplied revision against the same object; absent revision resolves to the current revision.
2. For `External` endpoints, it parses the domain and checks the channel state.
3. It requires revision IDs for Requirement and Knowledge Base targets and checks those revisions against their owning Project.
4. The remaining external domains fall through without existence/revision probing. The source comment explicitly describes Project Cognition as read-only/channel-checked and the generic branch does not perform target lookup.
5. `create_relationship_draft` uses the resolved endpoint representation to enforce allowed endpoint types and stores external domain/type/id/revision values in the relationship and first relationship revision.

Implication for `implements`:
- The ProjC source endpoint can be Project-validated.
- The Product PC target is not proven to exist or to be Product-owned.
- The external target revision is stored as supplied; it is not proven to belong to the referenced PC object.
- No Product context is selected or returned by the resolver.
- No active Product–Project association is checked before creating the relationship draft.

This is not a statement that every ProjC relationship type is broken. It is the specific closure gap for the cross-domain `implements` target.

### 3.2 Relationship dictionary and authority

Reviewed source:
- `docs/architecture/four-domain/object-registry-v1.1-projc-addendum.md`
- blob: `d36fdf4c58c1df225a21d853c5381bc39249e1fd`

The V1.3 addendum defines:
- `implements`: ProjC `repository_module` → PC `feature_module`;
- `owner_domain` constrained to `project_cognition`;
- relationship confirmation authority remains ProjC;
- endpoint ownership is not transferred by the relationship.

It also records that the relationship capability was IMPLEMENTED but its production drafting entry point was pending in the V1.3 historical status. Later source review confirms the service function exists, but this review did not establish a production caller or re-run the historical integration tests. Do not upgrade the V1.3 implementation status based only on the function's presence.

### 3.3 Product–Project link physical model and service behavior

Reviewed migrations:
- `migrations/0038_org_model_phase1.sql` — blob `2c02b885dcaa2437b038c453e1dc238985e31837`
- `migrations/0047_product_link_withdraw.sql` — blob `0307fc96b553151bdeb91098cd2f03927f988121`
- `migrations/0063_team_project_ownership.sql` — blob `9aa154f7efa2ee980b3b0c63d05494199dc0bb8c`

Reviewed service:
- `crates/pm-application/src/product.rs` at the same source commit.

Current physical/service facts:
- Product–Project is many-to-many.
- Migration 0047 adds `withdrawn_by` / `withdrawn_at`; the effective link predicate is `withdrawn_at IS NULL`, with a partial unique index allowing a new row after withdrawal.
- Migration 0063 adds same-Tenant composite FKs for both Product and Project sides.
- The current service's create path additionally checks that Product and Project have the same owning Team, and that the Product is in `normal` state; only an active human Team Member of that Team can create the link.
- The end path sets `withdrawn_at` and `withdrawn_by`; it does not hard-delete the row. Reads of current links filter `withdrawn_at IS NULL`.
- The row has `created_at` and `withdrawn_at`, but the schema reviewed here does not expose a separate effective-from/effective-to interval model or an explicit historical validity query API.

Important documentation reconciliation:
- P4-02's earlier frozen design describes `status=active|ended` and ended terminal rows.
- The later physical implementation expresses current validity with `withdrawn_at IS NULL` and `withdrawn_by/at`, not a `status` column.
- The Context/Reference Contract correctly warns that the current link schema and withdrawal history must be checked before physical design. The reviewed source confirms the concrete predicate and service path.
- For current-time assertion validation, `withdrawn_at IS NULL` is the implemented active predicate. For historical assertion-time validation, the design must explicitly define whether `created_at <= asserted_at < withdrawn_at` is sufficient and how clock/transaction ordering is treated. Do not infer this policy from the boolean current-active predicate.

### 3.4 Cross-domain resolver status remains partial

The historical PC/ProjC code evidence package records no single unified resolver and marks complete cross-schema resolution Partial (O-01). The reviewed source is consistent with that limitation. The Product-scoped PC migration must not claim O-01 closed by virtue of DomainRef's four-field shape or the existence of the ProjC relationship service.

## 4. Required design closure before physical migration design is frozen

The following is the minimum contract to design and later test; it is **not** implementation authorization.

1. **Typed target identity:** Resolve the external PC endpoint as Product Cognition, never by falling back to a Project-scoped PC interpretation. Return `tenant_id`, `product_id`, object type/id, exact revision id, lifecycle/publication state and authority domain.
2. **Exact target revision:** Require a non-null Product PC revision for `implements`; prove it belongs to the exact target PC object and Product. Decide whether only current published revisions, or also a specifically permitted historical published revision, may be targeted. Draft/unpublished Product candidates must not be treated as formal implemented capability.
3. **Association closure:** Resolve the Product owner from the PC object, then verify a current active Product–Project link between that Product and the ProjC relationship's owning Project. Do not infer a Product from the Project when multiple Product links exist.
4. **Tenant and Team closure:** Verify Product and Project tenant equality and same owning Team under the current V1 policy. Enforce both endpoint visibility/authorization independently; the link itself grants no access.
5. **Authority separation:** ProjC may create/confirm/withdraw its `implements` assertion under ProjC human approval rules. It may not revise PC content, approve a Product proposal, publish a Product version or otherwise mutate Product state.
6. **Immutable assertion snapshot:** Relationship Revision must preserve the exact Product object and revision identity it asserted against, plus Project repository-module identity/revision and relevant evidence references. Later PC revision changes must not silently retarget an old assertion.
7. **Withdrawal semantics:** A withdrawn link blocks new `implements` assertions. Existing relationship history remains; current coverage must be marked inactive/stale or otherwise interpreted by an explicitly approved read-model rule. Link withdrawal must not rewrite historical ProjC relationship revisions or Product PC history.
8. **Failure semantics:** Distinguish missing target, wrong owner/scope, missing revision, inaccessible endpoint and inactive association without leaking protected endpoint existence. Align with the frozen DomainRef/R37 error contract before claiming code completeness.
9. **Concurrency:** Association withdrawal and relationship creation must have a defined serialization/locking rule so a concurrent withdrawal cannot race through an assertion using a stale active-link check.
10. **Migration mapping:** Historical PC relationship rows whose external endpoint points to Project-scoped PC must not be mechanically reinterpreted as Product PC. Preserve original identifiers and source Project; require explicit Product mapping, exact target revision mapping and human disposition for ambiguous/multi-Product cases.

## 5. PC-PROD-13 migration implications

The proposed Strategy C (immutable legacy Project-scoped source plus provenance-preserving Product-scoped import candidates) remains a reasonable planning direction, but the `implements` edge needs a distinct disposition:

- Do not migrate a Project-scoped PC endpoint by merely replacing `project_id` with a linked `product_id`.
- Do not create one Product copy for every Product linked to the source Project.
- Do not treat `core.product_project_link` as proof that a particular Product feature is implemented.
- Keep the historical ProjC relationship and its source Project provenance immutable.
- Import or reconstruct a Product-targeted implementation assertion only after the exact Product object/revision mapping and association-at-assertion-time evidence are established.
- If mapping is ambiguous, preserve the legacy reference and leave the Product-scoped relationship unresolved/unmigrated for human disposition.

PC-PROD-13 option B reopens design only. PC-01A §6.7's zero-history-migration prohibition remains effective until a separate explicit Owner approval. No runtime inventory, database read, export, migration, backfill, dual-write, publication or cutover is authorized by this report.

## 6. Findings and disposition

| ID | Finding | Severity | Disposition |
|---|---|---|---|
| XDR-01 | ProjC resolver does not resolve Product PC object ownership for `implements` target | BLOCKER | Product-aware typed endpoint resolution required |
| XDR-02 | Supplied Product PC revision is not checked for existence/object/Product ownership | BLOCKER | Exact revision pinning required |
| XDR-03 | No active Product–Project association check in ProjC relationship creation path | BLOCKER | Association-aware validation required |
| XDR-04 | Same-Tenant/Team and endpoint authorization are not closed at the cross-domain target boundary | BLOCKER | Independent endpoint scope/visibility validation required |
| XDR-05 | Link current-active predicate is implemented as `withdrawn_at IS NULL`; historical assertion-time validity semantics need explicit contract | DESIGN_GAP | Define time and concurrency semantics |
| XDR-06 | P4-02 status/ended vocabulary differs from physical `withdrawn_at` representation | DOC_RECONCILIATION | Treat migrations and current service as physical authority; update future schema design accordingly |
| XDR-07 | Existing Project-scoped PC endpoint history cannot be mechanically mapped to Product PC | MIGRATION_BLOCKER | Provenance-preserving explicit mapping and human disposition |

**Overall:** `DESIGN_GAP_CONFIRMED / NOT READY FOR PHYSICAL MIGRATION DESIGN FREEZE`.

## 7. Verification limits and non-claims

- Reviewed source files and migration contents at the pinned AI-PM commit; this is a static code/migration review.
- No Cargo tests, integration tests, migration replay, database query, production data inventory or runtime behavior were executed.
- No assertion is made about current production row counts or whether any live `implements` rows exist.
- No source code, schema, migration, API, test, deployment or data was changed.
- No PR was merged and no migration execution was authorized.

## 8. Sources

- Central Product-scoped PC Data Model V1.
- Central PC-PROD Context and Reference Contract V1.1.
- Central PC-PROD Legacy Migration Plan V1.0-draft.
- AI-PM `projc/relationship.rs` at `f040e94126f29132b48e8d1fde293a328c12ec42`.
- AI-PM ProjC Object Registry Addendum V1.3 at blob `d36fdf4c58c1df225a21d853c5381bc39249e1fd`.
- AI-PM migrations 0038, 0047 and 0063 and `product.rs` at the pinned source commit.
