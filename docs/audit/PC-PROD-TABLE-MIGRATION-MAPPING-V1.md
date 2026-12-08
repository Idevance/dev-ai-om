# PC-PROD Table Migration Mapping V1

- Status: **Static design artifact — proposed mapping, not approved for execution**
- Version: V1.0-draft
- Prepared: 2026-12-08
- Source repository: \`Idevance/ai-pm\`
- Pinned source baseline: \`1e85c77d75cf145838f1068f3c1850fe07261f3d\`
- Physical baseline: \`migrations/0001_baseline.sql\` @ blob \`6f1e9e59a4a539a26bf83d1826c48ddaf9fea566\`
- Parent: [PC-PROD Static Schema Inventory V1](PC-PROD-STATIC-SCHEMA-INVENTORY-V1.md)
- Migration plan: [PC-PROD Legacy Migration Plan V1](../../designs/PC-PROD-LEGACY-MIGRATION-PLAN-V1.md)

> **Authorization boundary:** Repository-only static analysis. No runtime database was queried. This document does not authorize data inventory, export, DDL/DML, migration, backfill, dual-write, deployment, publication, or cutover. PC-01A §6.7 remains effective until explicitly superseded by the Owner.

## 1. Executive result

The pinned physical baseline contains 18 PC tables (16 tenant-owned operational tables and two global dictionaries), one derived view, 79 foreign-key constraints, 35 UNIQUE constraints, 18 primary keys, and 17 PC trigger declarations.

The 79 foreign keys divide into:

- **39 PC-internal foreign keys**: connect PC operational tables to other PC tables or global PC type dictionaries.
- **40 platform/external foreign keys**: connect PC rows to \`core.tenant\`, \`core.project\` and \`core.principal\`.

The 39 internal edges are the core migration dependency graph. The 40 external edges are not all treated the same: tenant references remain tenant references; actor references remain principal references; Project ownership references must become Product ownership references for Product-owned records, while Project-origin references must remain Project references as provenance.

This is a logical mapping and dependency inventory, not a final physical DDL proposal.

## 2. Canonical table disposition

Disposition vocabulary:

- **Import candidate** — can be copied into a new Product-owned target only after object-level ownership mapping and approval.
- **Rebuild/seed** — target registry or derived structure is recreated from approved semantics, not copied row-for-row as history.
- **Legacy archive only** — preserve as immutable provenance/history; do not insert into active Product operational tables.
- **Conditional** — import only after the stated semantic or schema gate.
- **Derived** — rebuild from target authoritative records.

| Current PC table | Count class | Proposed disposition | Product-scope treatment and migration rule |
|---|---|---|---|
| \`pc.object_type\` | Global dictionary | Rebuild/seed | Retain canonical Product semantic types only in the Product PC registry. Four \`layer='snapshot'\` types (\`repository\`, \`tech_stack\`, \`delivery_activity\`, \`module\`) are not Product concepts; route to ProjC/project snapshot semantics or retire from the Product PC registry after consumer review. Do not migrate dictionary row IDs as history. |
| \`pc.relationship_type\` | Global dictionary | Rebuild/seed | Seed only the 17 PC-authority relationship types. Three KB-authority types remain KB-owned; ProjC implementation relationship types remain ProjC-owned. Preserve \`owner_domain\` separation where the registry is shared. |
| \`pc.cognition_object\` | Product identity root | Import candidate | New target object ID; add \`product_id\`; classify each source object as Product candidate / Project-local / shared / unassigned / excluded. Recompute Product-wide singleton and object-key conflicts; never auto-assign every object from every linked Project. |
| \`pc.cognition_revision\` | Immutable object history | Conditional | Import only revisions belonging to an accepted Product object. Preserve source revision ID/number/hash/time/author as provenance; target revision gets new identity and actual import time. Maintain revision sequence without backdating. |
| \`pc.document\` | PC document identity | Conditional | Import only documents required by accepted Product objects. New Product-scoped document identity; preserve old document ID, doc_key/path and source Project as provenance. Resolve key/path collisions across source Projects. |
| \`pc.document_revision\` | Authoritative Markdown body history | Conditional | Preserve exact PostgreSQL \`content\` and \`content_hash\`; PCGIT is not wired and \`git_commit_sha\` is NULL at the pinned baseline. New target revision identity and import event; do not invent Git commit provenance. Rebuild FTS. |
| \`pc.relationship\` | PC relationship identity | Conditional | Import only PC-authority relationships whose endpoints both map to the same Product, or whose external endpoint contract is explicitly approved. Product-scope identity/uniqueness must be recalculated. Do not import ProjC-authority \`implements\` relations as PC relationships. |
| \`pc.relationship_revision\` | Immutable relationship history | Conditional | Import only revisions of accepted relationships; preserve endpoint identity/revision provenance and source Project. Validate endpoint snapshots after target ID mapping. External ProjC references remain explicit and Project-qualified. |
| \`pc.cognition_version\` | Project-scoped published snapshot | Legacy archive only | Never convert a Project version into a historical Product version. Preserve version metadata as source provenance. A Product version is a new curated snapshot after Product governance approval. |
| \`pc.version_member\` | Snapshot membership | Legacy archive only | Preserve source membership and endpoint closure as provenance. Do not bulk insert old members into a new Product version. New Product version membership is curated from accepted Product object/relationship revisions. |
| \`pc.proposal\` | Project-scoped governance proposal | Legacy archive only | Preserve proposal body/hash/status/expected version/source and timestamps. Do not carry forward active state or imply Product approval. Create a new Product-scoped proposal for any imported candidate requiring publication. |
| \`pc.proposal_member\` | Proposal change set | Legacy archive only | Preserve exact source target IDs/revisions/change kinds. Use as migration lineage evidence only; do not attach old members to a new Product proposal without a fresh proposal construction. |
| \`pc.approval\` | Project-authority decision fact | Legacy archive only | Preserve immutable decision facts and actor IDs. Never treat Project-scoped approval as Product approval; re-approval is required under the approved Product authority model. |
| \`pc.conflict\` | Conflict record | Conditional | Preserve all source conflicts in archive. Recreate a Product conflict only when the underlying Product candidates still conflict after mapping; new conflict identity and explicit source lineage. |
| \`pc.conflict_object\` | Conflict target set | Conditional | Map only after every target endpoint has an explicit Product disposition. Keep unresolved or cross-Product targets in archive/review queue; never create dangling Product conflict members. |
| \`pc.source\` | Source registration | Conditional | Re-register sources needed by imported Product candidates, with new Product owner scope and preserved source domain/type/id/revision plus source Project origin. KB remains source authority; do not copy KB body content. |
| \`pc.evidence\` | Evidence attached to revision | Conditional | Import only when its subject revision and source are both mapped and target evidence contract is valid. Preserve source Project/repository/commit/locator/hash and verification state. Resolve the current physical NOT NULL/XOR mismatch before target DDL. |
| \`pc.write_operation\` | Project-scoped idempotency/recovery ledger | Legacy archive only | Preserve operation IDs, request fingerprints, command/status/error/output references for audit. Do not replay or import pending/failed/git_committed operations into the active Product ledger; operation IDs and request semantics are Project-scoped. |

### 2.1 Non-table artifact

| Artifact | Disposition | Rule |
|---|---|---|
| \`pc.v_revision_versioned\` | Derived | Recreate after target object/revision/version membership model is approved. Never migrate view rows. |

## 3. Foreign-key dependency graph

### 3.1 PC-internal dependency matrix (39 FK constraints)

The table lists every target family reached by each operational table. The exact source column tuples and target key tuples are defined by the pinned baseline's named constraints; all owner-bearing composite references currently include \`tenant_id, project_id\`.

| Source table | Internal FK targets | Target design rule |
|---|---|---|
| \`approval\` | \`proposal\` (1) | Re-key to \`tenant_id, product_id, proposal_id\`; approval rows themselves remain legacy-only provenance, not Product decisions. |
| \`cognition_object\` | \`cognition_revision\` (current pointer), \`cognition_object\` (supersession), \`object_type\` | Current-revision and supersession references become same-Product composite FKs; type registry is re-seeded. |
| \`cognition_revision\` | \`document\`, \`document_revision\`, \`cognition_object\` | All object/document/revision references become same-Product composite FKs; preserve document/revision provenance. |
| \`cognition_version\` | \`proposal\` | Historical versions remain archive-only; any new Product version points to a new Product proposal. |
| \`conflict_object\` | \`conflict\`, \`cognition_object\`, \`relationship\` | Product conflict targets require Product-local endpoint closure; unresolved targets remain archive-only. |
| \`document_revision\` | \`document\` | Product document revision must reference its same-Product document. |
| \`evidence\` | \`cognition_revision\`, \`relationship_revision\`, \`source\` | Evidence subject and source references must resolve within the Product target model; preserve Project origin separately. |
| \`proposal_member\` | \`proposal\`, \`cognition_object\`, \`cognition_revision\`, \`relationship\`, \`relationship_revision\` | Old members stay in archive; newly built Product proposal members require all Product-scoped endpoints and revisions to resolve. |
| \`proposal\` | \`source\` | New Product proposal source references must point to a Product-scoped source registration or an explicitly supported external source reference. |
| \`relationship\` | \`cognition_object\`, \`relationship_revision\`, \`relationship\` (supersession), \`relationship_type\` | Internal PC relationships become Product-local; ProjC-authority relationships stay in ProjC. |
| \`relationship_revision\` | \`relationship\`, \`document\`, \`document_revision\`, \`cognition_object\`, \`cognition_revision\` | Rebuild endpoint and document composite FKs with Product owner key; retain external Project/ProjC references as typed external anchors. |
| \`version_member\` | \`cognition_version\`, \`cognition_object\`, \`cognition_revision\`, \`relationship\`, \`relationship_revision\` | New Product version members must be same-Product and satisfy endpoint-closure trigger. Old memberships are archive-only. |
| \`proposal\` / \`source\` / \`write_operation\` | — | No additional PC-internal FK targets beyond those listed above. |

**Count reconciliation:** the matrix accounts for 39 PC-internal FK constraints. The two global dictionaries are targets, not Product-owned migration records. The derived view is not part of the FK graph.

### 3.2 Platform/external dependency matrix (40 FK constraints)

| Referenced platform table | Current FK role | Product target treatment |
|---|---|---|
| \`core.tenant\` | Tenant isolation anchors on approval, cognition_version, conflict/conflict_object, document/document_revision, proposal/proposal_member, relationship/relationship_revision, version_member and write_operation | Retain \`tenant_id\`; tenant consistency must be checked against \`core.product.tenant_id\`. Do not relax tenant isolation. |
| \`core.project\` | Current PC owner FK on all Project-scoped operational roots and several child tables | Replace with \`core.product(tenant_id,id)\` for Product-owned PC records. Keep nullable \`origin_project_id\` or typed Project references only where a source/evidence/implementation fact genuinely originates in a Project. |
| \`core.principal\` | created_by / updated_by / collected_by / confirmed_by / decided_by / resolved_by actor references | Keep actor provenance as principal references. Authorization must be re-evaluated under Product policy; actor history is not rewritten. |

### 3.3 Full internal edge inventory by source table

This is the explicit PC-to-PC edge list (39 constraints). Constraint names are retained here so a future migration can reconcile each edge one-for-one:

| Source table | Constraint | Source columns → target columns |
|---|---|---|
| approval | \`approval_tenant_id_project_id_proposal_id_fkey\` | \`(tenant_id,project_id,proposal_id) → proposal(tenant_id,project_id,id)\` |
| cognition_object | \`cognition_object_current_revision_fkey\` | \`(tenant_id,project_id,id,current_revision_id) → cognition_revision(tenant_id,project_id,object_id,id)\` |
| cognition_object | \`cognition_object_object_type_fkey\` | \`object_type → object_type(type_key)\` |
| cognition_object | \`cognition_object_superseded_by_fkey\` | \`(tenant_id,project_id,superseded_by_id) → cognition_object(tenant_id,project_id,id)\` |
| cognition_revision | \`cognition_revision_document_fkey\` | \`(tenant_id,project_id,document_id) → document(tenant_id,project_id,id)\` |
| cognition_revision | \`cognition_revision_document_revision_fkey\` | \`(tenant_id,project_id,document_id,document_revision_id) → document_revision(tenant_id,project_id,document_id,id)\` |
| cognition_revision | \`cognition_revision_object_composite_fkey\` | \`(tenant_id,project_id,object_id) → cognition_object(tenant_id,project_id,id)\` |
| cognition_version | \`cognition_version_tenant_id_project_id_source_proposal_id_fkey\` | \`(tenant_id,project_id,source_proposal_id) → proposal(tenant_id,project_id,id)\` |
| conflict_object | \`conflict_object_tenant_id_project_id_conflict_id_fkey\` | \`(tenant_id,project_id,conflict_id) → conflict(tenant_id,project_id,id)\` |
| conflict_object | \`conflict_object_tenant_id_project_id_object_id_fkey\` | \`(tenant_id,project_id,object_id) → cognition_object(tenant_id,project_id,id)\` |
| conflict_object | \`conflict_object_tenant_id_project_id_relationship_id_fkey\` | \`(tenant_id,project_id,relationship_id) → relationship(tenant_id,project_id,id)\` |
| document_revision | \`document_revision_tenant_id_project_id_document_id_fkey\` | \`(tenant_id,project_id,document_id) → document(tenant_id,project_id,id)\` |
| evidence | \`evidence_object_revision_fkey\` | \`(tenant_id,project_id,object_revision_id) → cognition_revision(tenant_id,project_id,id)\` |
| evidence | \`evidence_relationship_revision_fkey\` | \`(tenant_id,project_id,relationship_revision_id) → relationship_revision(tenant_id,project_id,id)\` |
| evidence | \`evidence_source_composite_fkey\` | \`(tenant_id,project_id,source_id) → source(tenant_id,project_id,id)\` |
| proposal_member | \`proposal_member_tenant_id_project_id_object_id_fkey\` | \`(tenant_id,project_id,object_id) → cognition_object(tenant_id,project_id,id)\` |
| proposal_member | \`proposal_member_tenant_id_project_id_object_id_object_revi_fkey\` | \`(tenant_id,project_id,object_id,object_revision_id) → cognition_revision(tenant_id,project_id,object_id,id)\` |
| proposal_member | \`proposal_member_tenant_id_project_id_proposal_id_fkey\` | \`(tenant_id,project_id,proposal_id) → proposal(tenant_id,project_id,id)\` |
| proposal_member | \`proposal_member_tenant_id_project_id_relationship_id_fkey\` | \`(tenant_id,project_id,relationship_id) → relationship(tenant_id,project_id,id)\` |
| proposal_member | \`proposal_member_tenant_id_project_id_relationship_id_relat_fkey\` | \`(tenant_id,project_id,relationship_id,relationship_revision_id) → relationship_revision(tenant_id,project_id,relationship_id,id)\` |
| proposal | \`proposal_tenant_id_project_id_source_id_fkey\` | \`(tenant_id,project_id,source_id) → source(tenant_id,project_id,id)\` |
| relationship | \`relationship_current_revision_fkey\` | \`(tenant_id,project_id,id,current_revision_id) → relationship_revision(tenant_id,project_id,relationship_id,id)\` |
| relationship | \`relationship_relationship_type_key_fkey\` | \`relationship_type_key → relationship_type(type_key)\` |
| relationship | \`relationship_tenant_id_project_id_source_object_id_fkey\` | \`(tenant_id,project_id,source_object_id) → cognition_object(tenant_id,project_id,id)\` |
| relationship | \`relationship_tenant_id_project_id_superseded_by_id_fkey\` | \`(tenant_id,project_id,superseded_by_id) → relationship(tenant_id,project_id,id)\` |
| relationship | \`relationship_tenant_id_project_id_target_object_id_fkey\` | \`(tenant_id,project_id,target_object_id) → cognition_object(tenant_id,project_id,id)\` |
| relationship_revision | \`relationship_revision_relationship_type_key_fkey\` | \`relationship_type_key → relationship_type(type_key)\` |
| relationship_revision | \`relationship_revision_tenant_id_project_id_document_id_doc_fkey\` | \`(tenant_id,project_id,document_id,document_revision_id) → document_revision(tenant_id,project_id,document_id,id)\` |
| relationship_revision | \`relationship_revision_tenant_id_project_id_document_id_fkey\` | \`(tenant_id,project_id,document_id) → document(tenant_id,project_id,id)\` |
| relationship_revision | \`relationship_revision_tenant_id_project_id_relationship_id_fkey\` | \`(tenant_id,project_id,relationship_id) → relationship(tenant_id,project_id,id)\` |
| relationship_revision | \`relationship_revision_tenant_id_project_id_source_object__fkey1\` | \`(tenant_id,project_id,source_object_id,source_object_revision_id) → cognition_revision(tenant_id,project_id,object_id,id)\` |
| relationship_revision | \`relationship_revision_tenant_id_project_id_source_object_i_fkey\` | \`(tenant_id,project_id,source_object_id) → cognition_object(tenant_id,project_id,id)\` |
| relationship_revision | \`relationship_revision_tenant_id_project_id_target_object__fkey1\` | \`(tenant_id,project_id,target_object_id,target_object_revision_id) → cognition_revision(tenant_id,project_id,object_id,id)\` |
| relationship_revision | \`relationship_revision_tenant_id_project_id_target_object_i_fkey\` | \`(tenant_id,project_id,target_object_id) → cognition_object(tenant_id,project_id,id)\` |
| version_member | \`version_member_tenant_id_project_id_object_id_fkey\` | \`(tenant_id,project_id,object_id) → cognition_object(tenant_id,project_id,id)\` |
| version_member | \`version_member_tenant_id_project_id_object_id_object_revis_fkey\` | \`(tenant_id,project_id,object_id,object_revision_id) → cognition_revision(tenant_id,project_id,object_id,id)\` |
| version_member | \`version_member_tenant_id_project_id_relationship_id_fkey\` | \`(tenant_id,project_id,relationship_id) → relationship(tenant_id,project_id,id)\` |
| version_member | \`version_member_tenant_id_project_id_relationship_id_relati_fkey\` | \`(tenant_id,project_id,relationship_id,relationship_revision_id) → relationship_revision(tenant_id,project_id,relationship_id,id)\` |
| version_member | \`version_member_tenant_id_project_id_version_id_fkey\` | \`(tenant_id,project_id,version_id) → cognition_version(tenant_id,project_id,id)\` |

### 3.4 External FK inventory by source table

| Source table | External FK targets |
|---|---|
| approval | \`core.principal\` (decided_by), \`core.tenant\`, \`core.project\` |
| cognition_object | \`core.principal\` (created_by, updated_by), \`core.project\` |
| cognition_revision | \`core.project\` |
| cognition_version | \`core.principal\` (confirmed_by), \`core.tenant\`, \`core.project\` |
| conflict | \`core.principal\` (created_by, resolved_by), \`core.tenant\`, \`core.project\` |
| conflict_object | \`core.tenant\` |
| document | \`core.tenant\`, \`core.project\` |
| document_revision | \`core.principal\` (created_by), \`core.tenant\`, \`core.project\` |
| evidence | \`core.principal\` (created_by), \`core.project\` |
| proposal | \`core.principal\` (created_by), \`core.tenant\`, \`core.project\` |
| proposal_member | \`core.tenant\`, \`core.project\` |
| relationship | \`core.principal\` (created_by), \`core.tenant\`, \`core.project\` |
| relationship_revision | \`core.principal\` (created_by), \`core.tenant\`, \`core.project\` |
| source | \`core.principal\` (collected_by), \`core.project\` |
| version_member | \`core.tenant\`, \`core.project\` |
| write_operation | \`core.principal\` (created_by), \`core.tenant\`, \`core.project\` |

## 4. Constraint and trigger migration requirements

### 4.1 Primary and unique constraints

The baseline has 18 primary keys and 35 UNIQUE constraints. The key Product-scope changes are:

- Preserve tenant-level stable IDs where they remain useful, but add Product-qualified composite keys for every target referenced by same-Product FKs.
- Re-key object-key uniqueness from \`(tenant_id, project_id, object_key)\` to \`(tenant_id, product_id, object_key)\`.
- Re-key object revision uniqueness from \`(tenant_id, project_id, object_id, revision_no)\` to Product scope; do the same for relationship revision numbering.
- Re-key Product version numbering from \`(tenant_id, project_id, version_no)\` to \`(tenant_id, product_id, version_no)\`.
- Recompute Product Profile/Vision singleton uniqueness across the Product, not per former Project.
- Re-key pending approval uniqueness, proposal-member target uniqueness, relationship identity uniqueness, evidence identity uniqueness and version-member uniqueness by Product.
- Preserve intentional partial-index predicates (pending-only, active singleton, member target kinds, pending/recovery write-operation statuses); do not broaden them accidentally.
- Resolve source-key uniqueness separately: identical source references from two Projects may be one shared external source, two provenance observations, or conflicting records. Do not assume either.

The complete unique-constraint and partial-index DDL must be re-read during physical design; this document records the migration dimensions, not replacement SQL.

### 4.2 Trigger and state-machine requirements

The pinned baseline contains 17 PC trigger declarations. Preserve their invariant intent, but do not mechanically copy Project predicates into Product SQL:

| Table | Existing trigger/invariant | Product target requirement |
|---|---|---|
| approval | Immutable approval anchors; pending → approved/rejected once | Legacy approvals remain archive-only; any new Product approval must bind Product proposal hash/version and authorized Product approver |
| cognition_object | Identity-only deletion; terminal lifecycle; supersession requires successor | Product-local lifecycle and successor references |
| cognition_revision | Append-only | Append-only Product revision history |
| document_revision | Append-only body history | Exact body/hash immutable after import |
| proposal | Proposal content anchors freeze after draft | Product proposal hash/expected-version anchors immutable after submission |
| proposal_member | Members anchored once proposal leaves draft | New Product proposal membership freezes at the same transition |
| relationship | Endpoint anchors immutable; terminal lifecycle; identity-only delete | Product-local endpoints or explicitly typed external ProjC references; preserve lifecycle |
| relationship_revision | Endpoint identity matches relationship; append-only | Validate mapped endpoints and revision IDs before insert; append-only |
| cognition_version | Immutable version anchors; published → archived only; delete forbidden | New Product versions immutable after publication |
| version_member | Immutable membership; relationship endpoint closure | Product version membership immutable and endpoint-closed |
| write_operation | Completed/abandoned terminal | Active Product ledger gets Product-scoped idempotency; legacy operations stay archive-only |

One additional trigger family is installed as **constraint triggers** on \`proposal_member\` for both insert and mutation/delete paths; the target must preserve proposal-member anchoring regardless of the trigger's exact DDL form. The endpoint-closure trigger on \`version_member\` is deferred to transaction end and must be recreated with Product keys.

### 4.3 Known schema mismatch retained as a blocking gate

The physical baseline marks \`pc.evidence.object_revision_id\` NOT NULL while its XOR check also permits the relationship-revision branch in logical form. Relationship-only Evidence cannot be inserted in the current physical schema. Product target DDL must explicitly choose and test the intended contract before the evidence mapping is frozen.

## 5. Dependency order for a future target build

This is a proposed target construction order, not an execution plan:

1. Product ownership root and approved Product type registries.
2. Product-scoped document identities and document revisions.
3. Cognition object identities and object revisions.
4. Relationship identities and relationship revisions after endpoint mapping rules are fixed.
5. Product source registrations and evidence after source/revision contracts are fixed.
6. Product proposal/member and approval schema after Product authority is approved.
7. Product cognition versions and members after Product snapshot semantics are approved.
8. Conflict records and conflict members after object/relationship mapping closure.
9. Product-scoped idempotency ledger, API/service guards and consumer projections.
10. Derived FTS, views and retrieval indexes rebuilt from target authority.

The final physical order may change to satisfy deferred FK cycles (notably object current-revision and relationship current-revision pointers). Those cycles require deferred constraints or a controlled two-stage target insert; do not weaken the constraints.

## 6. Migration mapping ledger contract

Before any dry run, each source row considered for import must have a ledger entry containing at least:

- source repository commit and schema baseline;
- source table, tenant ID, Project ID, source primary key;
- source object key/type and full source revision/version lineage where applicable;
- source document key/path/content hash and exact content snapshot reference;
- source Product–Project link evidence and its effective-time assessment;
- semantic disposition and rationale (\`product_candidate\`, \`project_local\`, \`shared_candidate\`, \`unassigned\`, \`excluded\`);
- target Product ID (nullable until decided), target table/type and target ID (nullable until created);
- source-to-target ID mapping for every internal FK endpoint;
- preserved source Project provenance and external domain references;
- conflict/duplicate decision, reviewer, approval reference and timestamp;
- deterministic transformation version, source hash and target hash;
- import batch ID, idempotency key, outcome and reconciliation status.

The ledger is not a substitute for Product governance and cannot itself publish cognition.

## 7. Blocking design decisions and unresolved questions

| ID | Issue | Why it blocks | Required next action |
|---|---|---|---|
| MAP-01 | Product Owner / delegated approver authority and quorum | Approval, proposal and version semantics cannot be finalized without a valid authority model | Complete PC-PROD-14 governance design and Owner decision |
| MAP-02 | Product-wide singleton collision handling | Former Project singletons may disagree or duplicate | Define candidate selection, merge/rewrite and rejection workflow |
| MAP-03 | Multi-Product Project mapping | A Project can link to multiple Products; link alone is not record ownership | Require per-record semantic mapping; decide shared-content policy |
| MAP-04 | Product/ProjC external endpoint contract | Current PC relationship model has typed external endpoints, while ProjC owns implementation assertions | Define stable ProjC target identity/revision references and source Project authority |
| MAP-05 | Evidence subject nullability | Physical baseline conflicts with logical XOR model | Decide whether relationship-revision evidence is supported; align DDL, service and tests |
| MAP-06 | Source/evidence identity across Projects | Shared source registration and provenance observations may differ | Decide canonical source identity vs per-Project observation identity |
| MAP-07 | Write-operation retention | Historical operations are Project-scoped and may include nonterminal recovery state | Define archive format/retention; never replay old operations into active Product ledger |
| MAP-08 | PCGIT and document authority | Current PC body is PostgreSQL content, not Git | Decide future Product PC Markdown/Git authority separately; do not rewrite historical provenance |
| MAP-09 | Taxonomy and relation registry split | 4 snapshot object types and 3 KB relation types must not leak into Product PC | Confirm registry ownership and ProjC/KB consumer replacements |
| MAP-10 | Physical table-count discrepancy in PC-01B | PC-01B count text still says 17 while current named physical inventory is 18 | Correct canonical PC-01B documentation during a separate documentation reconciliation task |

## 8. Readiness assessment

**Static mapping coverage: substantially complete for table/FK disposition; not ready for execution or final physical DDL.**

Before asking for read-only runtime inventory authorization, complete:

1. Full current source-consumer search at a fresh pinned AI-PM commit.
2. Product approval authority and delegated role model.
3. Product–Project historical association policy.
4. Object-type classification and ProjC/KB registry ownership.
5. Evidence/source identity contract.
6. Physical target model and explicit treatment of deferred FK cycles.
7. Exact read-only inventory SQL, environment identity checks and output minimization.

No runtime inventory or migration is authorized by this artifact.
