# AI-PM PC-01B and ProjC Detailed Model — Migration Review

- Date: 2026-12-16
- Source repository: Idevance/ai-pm
- Source review baseline: master@f040e94126f29132b48e8d1fde293a328c12ec42
- Central destination: Idevance/dev-ai-om
- Status: **PC-01B partially migrated with scope conflict; ProjC core model partially migrated**
- Review type: document and source-evidence reconciliation; no code, schema or runtime changes.

## 1. Executive decision

PC-01B and ProjC must remain separate.

- PC-01B V1.2 is a Product Cognition data-model design written under the older Project-scoped PC assumption. Owner decision PC-PROD-01 (2026-12-08) supersedes that scope: PC is Product-scoped by product_id; ProjC remains Project-scoped by project_id.
- The reusable PC-01B aggregate principles are retained in the central Product-scoped PC Data Model V1, but its Project-scoped physical keys, DDL, table count, FK matrix and old Project Lead/Approver authorization assumptions are not adopted as the Product-scoped target.
- ProjC remains Project-scoped and has its own frozen object taxonomy, relationship authority, source/evidence, proposal/publication and conflict model. Its core domain contract is now centralized in [ProjC Data Model and Governance Baseline V1](../../cognition/PROJC-DATA-MODEL-AND-GOVERNANCE-BASELINE-V1.md).
- The 2026-11-17 ProjC registry addendum V1.3 is a frozen decision record with bounded O-01…O-09 open items. Later migrations 0030…0037 materially update the earlier implementation evidence; the central rewrite records those as dated deltas rather than rewriting the old acceptance record.

## 2. PC-01B V1.2 source inventory and status

The seven source split documents were read at the source baseline above:

| Split | Source blob SHA | Subject |
|---|---|---|
| 00 | a44222b2142e4818b60c809ecd5de7f022ce3705 | Overview, decisions, source status, acceptance |
| 01 | 4d72ba17808e1f64d825ae5e86f2bedc59cd43db | Domain model and lifecycle |
| 02 | 8376098c83f994047da3b9e11169cd2a0216e135 | Cognition Object and Relationship tables |
| 03 | f098bf2827ffeb6741da1376b7b3275fcddec13f | Cognition Version, complete Version Member and endpoint closure |
| 04 | 9735932f337f20561bd697f18eef5d9ddbd58801 | Source, Evidence, Proposal, Approval and Conflict |
| 05 | bc23fdb5a79bc78f184b0520de6c9823f510e5a8 | Git/PostgreSQL consistency and cross-domain references |
| 06 | 704a0d8280b1d4a5af2a6e0fc91185df180404d4 | Tenant integrity, DDL, indexes, concurrency, publication transaction and test design |

The source header records PC-01B V1.2, service-compatibility review C-1…C-4 closed, but final Product Owner approval and the stated R1…R5 follow-up remain pending. The source also says the stage was a design deliverable and did not itself execute migrations or modify code.

### 2.1 PC-01B disposition matrix

| PC-01B material | Central disposition | Reason |
|---|---|---|
| Stable Object and Relationship identities | RETAIN, adapted | Compatible with Product-scoped PC |
| Append-only Object/Relationship Revisions | RETAIN, adapted | Immutable history remains valid; keys must be Product-scoped |
| Complete immutable Cognition Version snapshot | RETAIN, adapted | Product version must be a Product-wide complete snapshot |
| Relationship endpoint closure | RETAIN, adapted | Cross-Product/ProjC endpoints need explicit separate contract |
| Proposal/member hash anchoring and immutable Approval facts | RETAIN, adapted | Governance mechanics remain useful; Product authority policy has changed |
| Source/Evidence separation and confidence≠confirmation | RETAIN | Compatible with central PC/KB/ProjC boundaries |
| Git/PostgreSQL idempotency/reconciliation pattern | RETAIN as design principle | Exact PCGIT implementation must be Product-namespaced and separately approved |
| Project-scoped project_id keys, FK/unique matrix and per-Project version sequence | SUPERSEDED for PC target | Conflicts with PC-PROD-01 Product ownership |
| Project Lead/Project Approver formal approval gate | SUPERSEDED | Team-wide human collaboration baseline is now authoritative |
| Exact 17-table schema and migration sequence | NOT ADOPTED | Physical Product-scoped schema has not been Owner-approved or implementation-authorized |

PC-01B is therefore not marked MIGRATED. Its compatible logical principles are incorporated into the central Product-scoped PC model, while its scope assumptions are explicitly superseded and its physical design remains non-authoritative for Product scope.

## 3. Product-scoped PC reconciliation

The central [Product-scoped Product Cognition Data Model V1](../../designs/PRODUCT-SCOPED-PC-DATA-MODEL-V1.md) already translates PC-PROD-01 into a proposed logical model. This review adds an explicit PC-01B compatibility/supersession matrix and aligns its approval section with the current Team-wide human collaboration baseline.

Important preserved boundaries:

- PC owns Product semantics and is keyed by product_id.
- ProjC owns Project technical facts and remains keyed by project_id.
- PC feature_module and ProjC repository_module are distinct types.
- Product–Project association is not an implements assertion.
- ProjC owns confirmation of its implements relationship; it cannot approve or mutate the referenced Product PC object.
- PC-01B's Project-scoped physical schema is not to be ported by renaming one column. All identity, FK, uniqueness, version, document namespace and authorization scopes require a separately approved Product-scoped physical design.
- PC-PROD-13 reopens historical migration design only. It does not authorize runtime inventory, DDL/DML, backfill, dual-write, publication or cutover.

## 4. ProjC source inventory and frozen decisions

Primary source: ProjC Object Registry Addendum V1.3, blob d36fdf4c58c1df225a21d853c5381bc39249e1fd. It records the 2026-11-17 P3-11 architecture freeze, engineering acceptance, R-01…R-10 decisions (7 approved, 3 approved with modification) and bounded open items O-01…O-09.

The central baseline carries forward:

- Object types: repository, tech_stack, repository_module.
- Relationship seeds: depends_on and implements.
- Relationship owner_domain is confirmation authority, not target object ownership.
- ProjC owns its conflict records; legacy pc.conflict is not repurposed.
- Source and Evidence are distinct; source registration was INTEGRATED, evidence COMPLETE in the frozen V1.3 status rubric.
- Proposal/publication uses expected-version CAS, content-hash anchoring, immutable complete version membership, idempotency ledger, audit and outbox.
- Analysis marks both PC and ProjC sources and report close publishes the two domains through separate publication paths.
- Team-wide human confirmation policy supersedes the older Project Lead/Approver-only wording.
- Cross-schema resolver and ProjC retrieval are not declared complete; O-01/O-02/O-07/O-09 remain open.

## 5. Later ProjC implementation deltas

The V1.3 addendum is retained as a dated architecture/implementation-status record. The following later source evidence must be considered when reading it:

| Migration | Later delta | Evidence |
|---|---|---|
| 0030 | Adds UPDATE/DELETE immutable guards for projc.cognition_revision and projc.version_member | migrations/0030_projc_mirror_guards.sql; Step 5 Batch 1 report |
| 0035 | Adds ProjC cognition_version DELETE guard | migrations/0035_projc_version_delete_guard.sql |
| 0036 | Adds ProjC primary/business identity constraints | migrations/0036_projc_pk_business_unique.sql |
| 0037 | Adds 79 foreign-key edges and 12 FK-reference uniqueness constraints after zero-orphan preflight | migrations/0037_projc_foreign_keys.sql; current test fixture comments |

The 2026-11-18 Step 5 Batch 1 report records actual migration/test execution, including 3 new mirror-guard tests and historical full-suite evidence. The current source test projc_mirror_guards.rs describes migration fixture coverage through 0037. This review did not execute these tests or apply migrations to a live database.

The old P4 evidence snapshot that said ProjC had zero FKs and lacked a cognition_revision immutable guard is pre-hardening historical evidence and must not be repeated as current state.

## 6. Remaining issues and explicit non-claims

1. ProjC V1.3 status remains split by capability: Source INTEGRATED; Relationship and Conflict IMPLEMENTED but production entry-point gaps were recorded. This review does not silently upgrade those statuses.
2. The implements edge's old target is pc.feature_module under Project-scoped PC. Reconcile it against Product-scoped PC and the explicit Product–Project association before asserting end-to-end correctness.
3. The DomainRef abstract revision_context versus stored target_revision_id mapping remains O-09.
4. Complete cross-schema resolver remains O-01 Partial; O-02 reference semantics remain open.
5. ProjC retrieval remains a separate gated capability (O-07); this document does not open the Project Cognition target channel.
6. O-06 ProjC Conflict production registration/resolution entry and product scenarios remain open.
7. No current production database/runtime inspection or fresh CI/test execution was performed in this migration.
8. No source document was deleted, no source status was upgraded, and no code/schema/API/permission behavior was changed.

## 7. Central destinations and migration status

- [Product-scoped PC Data Model V1](../../designs/PRODUCT-SCOPED-PC-DATA-MODEL-V1.md) — PC-01B compatibility and supersession matrix.
- [ProjC Data Model and Governance Baseline V1](../../cognition/PROJC-DATA-MODEL-AND-GOVERNANCE-BASELINE-V1.md) — ProjC logical model and frozen decisions.
- [Product Cognition](../../cognition/product-cognition.md) and [Project Cognition](../../cognition/project-cognition.md) — concise domain entry points.
- [Cognition README](../../cognition/README.md) — central index.
- [Cross-Repository Documentation Migration Register](../CROSS-REPOSITORY-DOCUMENTATION-MIGRATION-REGISTER.md) — document-level state.

**PC-01B: PARTIAL_MIGRATION with scope conflict explicitly resolved by PC-PROD-01. ProjC: PARTIAL_MIGRATION.** Detailed DDL, migration scripts, source test files, run logs and O-01…O-09 decision ledger remain in AI-PM as implementation evidence and decision history.
