# Product PC WP-1 / WP-2 Implementation Task Package V1

- Date: 2026-12-16
- Status: **WP-1 IMPLEMENTATION AUTHORIZED — WP1-A THROUGH WP1-E ONLY (2026-12-16)**
- Governing repository: Idevance/dev-ai-om
- Implementation repository: Idevance/ai-pm
- Pinned source baseline: f040e94126f29132b48e8d1fde293a328c12ec42
- Related review: [WP-1/WP-2 Implementation Preparation Review](../governance/reviews/PRODUCT-PC-WP1-WP2-IMPLEMENTATION-PREPARATION-REVIEW-2026-12-16.md)
- Design authorities: WP-1 Product PC Physical Schema Design; WP-2 Product PC Typed Resolver and Read-Port Contract; WP-0 Product PC Logical Model and DomainRef Contract; PC / ProjC Implementation Readiness and Work Packages.

 > This package translates approved design into bounded implementation work and acceptance evidence. Owner authorization was given in the 2026-12-16 conversation (`go`, twice) for WP1-A through WP1-E only, on the pinned baseline. It does not authorize WP2-A/B, WP-3 D1–D5, production data operations, deployment or PR merge.

## 1. Objective and boundaries

Implement Product Cognition (PC) under the separate pcprod.* namespace, with a typed Product PC read port and explicit owner-aware DomainRef resolution. Keep Project Cognition (ProjC) under projc.*, Project-scoped and independently authorized.

The Product PC implementation must provide durable Product-owned identity, immutable revisions, complete published snapshots, human-governed publication, Git-authoritative Markdown, auditable transactional metadata, and safe read resolution from an explicitly authorized context.

### Explicit non-goals

- Do not reinterpret existing pc.* as Product PC. It is legacy Project-scoped cognition and remains ProjC-owned.
- Do not fall back to pc.*, projc.* or ai.cognition_item when Product PC resolution fails.
- Do not duplicate ProjC implements assertions in Product PC.
- Do not migrate/backfill legacy Project-scoped PC content into Product PC as part of V1.
- Do not change DomainRef's existing four-field wire shape.
- Do not introduce Product Member role as a Product PC read ACL.
- Do not grant Product administration, write, proposal approval or publication authority through a Project–Product association.
- Do not add automatic approval, AI self-approval, auto-publish or default-allow authorization.
- Do not add Product delete or published-history purge paths.
- Do not implement WP-3 association anchors/migration in this package.

## 2. Authorization model to implement

The implementation must have distinct, testable authorization paths.

### 2.1 Direct Product context

- Authenticate principal and tenant.
- Resolve the explicit Product within the tenant.
- Apply the owning-Team human membership policy specified by WP-1.
- For protected publication approval, require an eligible human Team member; AI/service identities cannot satisfy the human gate.
- Product Member roster/role is not the read ACL and must not silently replace Team membership.

### 2.2 Project context inherited Product PC read

- Require an explicit Project context.
- Apply existing require_project_visible policy to the caller, including AI/service callers under their own identity and grants.
- Require an explicit Product selection.
- Verify the active Product–Project association for that exact Product and Project, in the same tenant.
- Resolve only within that Product owner anchor.
- Every Project with an active association inherits the same Product PC read surface; no per-Project Product PC ACL.
- If a Project has multiple Product associations, never select the first, fan out, or merge contexts.
- An inactive/withdrawn association does not grant ordinary Product PC read access.
- This inherited read path grants no Product write, administration, approval or publication capability.

### 2.3 Non-disclosure and revision policy

- Inaccessible and nonexistent owner scopes return the same public NotFound behavior.
- Every read chooses an explicit revision policy: ObjectOnly, CurrentWorkingRevision, ExactRevision, ExactPublishedRevision, LatestPublishedObjectRevision, or LatestPublishedProductVersion.
- Formal evidence must prove exact immutable membership in a committed published Product version.
- Never substitute a mutable current pointer for exact historical publication proof.
- Never silently retarget a superseded revision.

## 3. Work breakdown

### WP1-A — Physical schema and migration

Scope:
- Create Product-owned pcprod.* physical namespace and the exact WP-1 table inventory.
- Use tenant/Product composite ownership and child FKs; no required Project owner anchor.
- Implement immutable object/document/revision metadata, relationship revisions, Product-wide complete versions and exact version membership, proposals, approvals, receipts and write-operation ledger.
- Implement same-tenant/Product referential closure, uniqueness, lifecycle constraints and immutable-history protection.
- Reconcile the WP-1 naming discrepancy before generating DDL: V1 uses pcprod.document and pcprod.document_revision; do not create a parallel object_document pair unless the Owner separately changes the model.
- Publication only when Product status is normal; archival is terminal for ordinary restore; history remains readable and immutable; no hard-delete/purge path.
- No cascading deletion of published semantic history.

Acceptance evidence:
- Migration applies cleanly from the pinned baseline on a clean PostgreSQL 16 database.
- Schema catalog assertions prove all required composite FKs, uniqueness, checks, indexes and immutable-history controls.
- Negative tests prove cross-tenant/Product references cannot be inserted or updated.
- Tests prove version membership pins exact revisions and relationship endpoints are closed within the same Product version.
- Tests prove archived/suspended Product publication is rejected and history remains readable.
- Migration rollback/forward policy and operational recovery are documented; no destructive rollback of published data.

### WP1-B — PCGIT content authority and recovery

Scope:
- Provision a dedicated Product PC Git root; do not reuse the old AI Knowledge Git root.
- Canonical Product-scoped paths use immutable tenant and Product UUID anchors.
- One Product Cognition object maps to one Markdown document; each cognition revision pins one exact document revision.
- Git is authoritative for Markdown bytes; PostgreSQL stores immutable identity/revision metadata, commit SHA, canonical path, content hash and governance state.
- Serialize writes through a Git write coordinator (repository-wide lock or isolated worktrees with atomic ref update); a DB Product lock alone is insufficient for a shared Git index.
- Implement operation trailers and three-state write ledger/reconciliation for crashes before/after Git commit and before/after DB commit.
- Fetch exact content by immutable commit/path and verify SHA-256 against stored metadata; never read mutable branch head for an exact revision.

Acceptance evidence:
- Concurrent writes cannot corrupt or overwrite the shared Git worktree/index.
- Failure injection covers process termination before Git commit, after Git commit but before ledger update, after ledger update but before DB transaction, and after DB commit response loss.
- Reconciliation discovers and validates an already committed operation by stable operation ID, Product ID, canonical path and content hash.
- Hash mismatch, missing commit and missing blob fail closed and produce diagnosable states; they never silently substitute content.
- Product Profile/Vision projections are bounded metadata only, not competing Markdown body copies.

### WP1-C — Product PC application commands and human governance

Scope:
- Implement Product-owned object/revision draft operations and proposal submission.
- Freeze submitted proposal member set, canonical content hash and expected Product version.
- One terminal approval decision per submitted proposal; approval/rejection is one-way and replay-safe.
- Human-only protected approval and publication; AI/service principal receives denial for these commands.
- Publication is transactionally coherent across Product version, exact members, receipt, write-operation completion, tenant audit and outbox append.
- Enforce server-derived idempotency key and request fingerprint; same-key/same-fingerprint completed replay returns original receipt; same key/different fingerprint conflicts.
- Publication locks follow WP-1 order: Team membership barrier → approving Team member/principal → Product → operation/idempotency → proposal → approval → version/member → audit/outbox.
- Product lifecycle is revalidated under Product lock.

Acceptance evidence:
- Tests cover human vs AI/service identity, revoked Team membership race, principal deactivation race, Product lifecycle race, stale expected version, terminal approval decisions and idempotent replay.
- Same-fingerprint replay after later Product lifecycle changes returns original receipt without creating a new version/audit/outbox event.
- Different fingerprint under same idempotency key returns conflict.
- No publication can occur from a pending, rejected, withdrawn or expired proposal.
- No AI/service identity can approve its own or another proposal.

### WP1-D — Tenant-scoped audit and Product-aware outbox worker

Scope:
- Reuse governance.tenant_audit_log; do not create a duplicate Product PC audit ledger.
- Append Product PC events atomically with version, membership, receipt and audit.
- Adapt claimed outbox event representation to support nullable project_id and explicit tenant_id.
- Add Product-aware event consumption keyed by immutable Product version ID.
- Product events must not be sent through Project-scoped notification helpers or invent a Project context.
- Preserve existing Project-scoped event behavior.

Acceptance evidence:
- Product event can be appended, claimed, decoded, consumed and retried with project_id = NULL and explicit tenant context.
- Existing Project events still decode and dispatch unchanged.
- Duplicate delivery is idempotent by immutable version ID.
- Consumer failure/retry does not duplicate Product publication or audit.
- No Product event creates a Project notification.

### WP1-E — Typed Product PC read port

Scope:
- Provide a typed internal read port for Product PC; no caller-provided schema/table interpolation.
- Require explicit Product owner context, authenticated principal/tenant and revision policy.
- Resolve object/revision only within exact tenant/Product composite owner.
- Verify exact published version membership for formal historical reads.
- Return typed owner, object/revision identity, publication status and provenance.
- Apply non-disclosure mapping for inaccessible vs nonexistent owner scopes.
- No implicit Product selection from Project association when multiple Products are linked.

Acceptance evidence:
- Contract tests for all six revision policies.
- Cross-tenant/Product object and revision IDs never resolve.
- ExactPublishedRevision requires exact committed version membership.
- LatestPublishedProductVersion returns exact committed version ID/number/snapshot hash.
- LatestPublishedObjectRevision derives from the highest-numbered published version containing that object, not mutable current pointer.
- Superseded revisions remain resolvable as historical evidence and are never retargeted.

### WP2-A — Typed DomainRef resolver

Scope:
- Preserve existing four-field DomainRef wire format.
- Route target_domain=pc to Product PC typed read port; route target_domain=projc to Project-scoped ProjC read port.
- Keep owner context, tenant and caller authorization as server-side resolver inputs, not client-controlled schema names.
- Product PC Project-context path: Project visibility → explicit Product selection → exact active association → Product owner scope → typed object/revision read.
- Direct Product context: explicit Product → owning-Team policy → typed object/revision read.
- For persisted ProjC implements anchors, do not consume client-supplied Product/association IDs as authoritative. WP-3 server-derived anchors remain a later dependency; until present, do not invent pair-lookup or Project-wide fallback.
- Inaccessible/nonexistent owner returns the same public NotFound result.

Acceptance evidence:
- Contract tests prove pc and projc cannot cross-route.
- Missing/ambiguous Product context fails closed; multiple active Products require explicit selection.
- Inactive association denies inherited Product PC reads.
- Project visibility denial is enforced before Product data is disclosed.
- Active association does not grant write/approval/publication authority.
- No fallback to legacy pc.*, projc.* or ai.cognition_item.
- Client-supplied schema/table names, Product anchors or association IDs cannot override server-resolved ownership.

### WP2-B — API integration and compatibility

Scope:
- Expose only the API surface specified by WP-2; keep DomainRef wire contract unchanged.
- Preserve existing ProjC project visibility and APIs unless a separately reviewed compatibility change is required.
- Return stable typed errors for malformed DomainRef, ambiguous owner context, inaccessible/nonexistent owner, inactive association, unresolved target and invalid revision policy.
- Do not expose cross-tenant existence through error detail.
- Do not implement WP-3 association provenance as an API shortcut.

Acceptance evidence:
- OpenAPI/contract tests prove no wire-shape expansion.
- Error mapping is deterministic and non-disclosing.
- Existing ProjC regression suite passes.
- Product PC direct-context and Project-context authorization matrices pass.
- No route or repository path silently substitutes legacy project-scoped cognition.

## 4. Required test matrix

| Area | Positive case | Negative / race case |
|---|---|---|
| Tenant/Product ownership | exact owner resolves | cross-tenant/Product FK or lookup rejected |
| Product direct access | authorized Team member reads | non-member cannot read |
| Project inherited access | visible Project + active explicit Product association reads | invisible Project, inactive association, ambiguous Product rejected |
| Authority separation | association permits read | association does not permit Product write/approval/publish |
| Human gate | eligible human Team member approves | AI/service approval denied |
| Revision proof | exact published membership resolves | draft/current pointer without membership rejected |
| Snapshot integrity | same-version endpoint closure | cross-version or absent endpoint rejected |
| Lifecycle | normal Product may publish | suspended/archived Product cannot publish |
| PCGIT | exact commit/path/hash reads | missing commit/blob or hash mismatch fails closed |
| Git concurrency | serialized/isolated concurrent writes | shared index mutation race cannot corrupt |
| Recovery | ledger reconciles committed operation | ambiguous commit state is not blindly replayed |
| Outbox | Product event claimed/consumed | no Project notification; duplicate delivery idempotent |
| Idempotency | same key/fingerprint returns receipt | same key/different fingerprint conflicts |
| DomainRef routing | pc and projc route to distinct ports | no schema interpolation or legacy fallback |
| Non-disclosure | authorized owner reads | unauthorized and nonexistent owner indistinguishable |

## 5. Delivery order and gates

1. Pre-implementation document reconciliation: F-01 and F-03 are closed by WP-1 document commit 991451b79a05f1062810ff8e50e5c2665e436920; F-04 is clarified as a mandatory runtime dependency. Carry F-02 into the explicit authorization test matrix and F-05 into WP1-B acceptance. No DDL before the remaining design review and implementation authorization gates are satisfied.
2. WP1-A schema: only after separate explicit WP-1 implementation authorization.
3. WP1-B PCGIT and WP1-C commands: coordinate so Git ledger, immutable metadata and publication transaction are coherent; no publication endpoint enabled before both are ready.
4. WP1-D outbox: required before enabling Product publication events.
5. WP1-E typed read port: complete and contract-test before WP2 resolver integration.
6. WP2-A/B resolver/API: only after WP1 read port and ownership data are available.
7. WP-3 D1–D5: separate Owner decision and implementation authorization; server-derived association anchors are required before gated ProjC corrections that depend on them.
8. WP-5 RC-1/RC-3 corrections: only after WP-3 anchors and resolver prerequisites are present.
9. WP-6 dynamic PostgreSQL acceptance: rerun all preserved deterministic race/serialization tests; do not weaken or delete gate tests.
10. WP-7 readiness review: only after implementation evidence and CI evidence meet the governing acceptance matrix.

## 6. Branch, PR and verification discipline

- Pin implementation work to the stated source baseline or record explicit baseline change review before coding.
- Use isolated feature branches and Draft PRs for reviewable work; no direct push to protected main.
- Keep schema/API changes traceable to design sections and acceptance IDs.
- CI must run PostgreSQL 16 migration acceptance, application tests, contract tests, concurrency/failure-injection tests, existing ProjC regression suites, and Windows mirror/compatibility gates where applicable.
- Report each result as PASS / FAIL / BLOCKED with exact command, commit, CI run and evidence artifact.
- A green test suite does not itself authorize PR merge or deployment.
- Do not merge PRs or deploy without separate explicit authorization.

## 7. Authorization checklist

The following approvals are separate and must not be inferred from a general go to continue planning:

- [x] Owner authorizes WP-1 implementation (WP1-A through WP1-E) on the pinned baseline — 2026-12-16 (`go`, twice); staged Draft PR delivery, no merge.
- [ ] Owner authorizes WP-2 implementation (WP2-A and WP2-B) after WP-1 read-port prerequisite.
- [ ] Owner separately resolves WP-3 D1–D5 and authorizes its physical migration.
- [ ] Owner separately authorizes any production deployment or data operation.
- [ ] Owner separately authorizes PR merge.

Until the applicable box is explicitly approved and recorded, the corresponding implementation remains blocked.

## 8. Review findings disposition

| Finding | Required action | Gate |
|---|---|---|
| F-01 table inventory mismatch | CLOSED in WP-1 commit 991451b79a05f1062810ff8e50e5c2665e436920 | DDL may proceed only after separate authorization |
| F-02 access path ambiguity | Carry direct Product and Project-inherited read as distinct implementation/test paths | Before WP-1/WP-2 acceptance |
| F-03 stale WP-1 §16 | CLOSED in WP-1 commit 991451b79a05f1062810ff8e50e5c2665e436920 | No remaining editorial blocker |
| F-04 outbox runtime dependency | Mandatory WP1-D worker adaptation; Product events disabled until verified | Before Product events enabled |
| F-05 PCGIT dependency | Mandatory WP1-B coordinator, ledger, reconciliation and failure injection | Before WP-1 acceptance |

## 9. Authorization record and current execution state

- Owner authorization: **WP1-A through WP1-E authorized on 2026-12-16** in the conversation (`go`, twice), using the pinned baseline `f040e94126f29132b48e8d1fde293a328c12ec42`.
- Delivery: staged, isolated implementation on the pre-existing `feat/product-pc-wp1a-schema` branch; Draft PR review; no direct main changes and no merge.
- Sequencing: WP1-A first; WP1-B/WP1-C coordinated; WP1-D before Product publication events; WP1-E before any WP-2 resolver work.
- Explicitly not authorized: WP2-A/B, WP-3 D1–D5 or migration, production data operations, deployment, PR merge.
- No production database has been accessed or changed by this authorization record.
