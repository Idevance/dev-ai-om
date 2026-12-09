# KB Memory Freshness Source Contract Audit — 2026-12-09

- Status: **Source-level audit complete for the inspected paths; runtime/API integration validation remains open**
- Scope: identify usable source-version tokens, exact revision pins, change-event coverage and current gaps for KB Memory freshness and Context Assembly.
- AI-PM source files were read from the repository default branch on 2026-12-09. Per-file blob SHAs are recorded in §8. This is not a live production database audit.
- Related:
  - [KB Memory Freshness and Context Assembly Design V1](../../designs/KB-MEMORY-FRESHNESS-AND-CONTEXT-ASSEMBLY-V1.md)
  - [KB cognition baseline](../../cognition/kb.md)
  - [Outbox Contract and Delivery Readiness Audit](./IDEVANCE-OUTBOX-CONTRACT-AND-DELIVERY-READINESS-2026-12-08.md)

## 1. Executive conclusions

1. **Task has a usable mutable CAS token:** delivery.task.revision, with updated_at as supporting metadata. Status transitions and the REST task update path increment revision. The separate current_task_revision_id points to an immutable execution-contract snapshot; that snapshot is not a substitute for the mutable Task revision because status transitions do not create a new contract snapshot.
2. **Requirement has the strongest explicit current-revision pair:** requirement.current_revision_id plus requirement.row_revision. The referenced revision also has version, state and content_hash. Only an approved revision is a formal basis. Requirement event types remain registered but disabled/unhandled, so direct reads are required.
3. **PC and ProjC expose immutable published aggregate versions:** cognition_version id + version_no + snapshot_hash, with version_member rows pinning exact object/relationship revisions. The inspected implementation is project-scoped in both schemas; the PC name must not be mistaken for a Product-global version boundary. Read the current aggregate version directly.
4. **KB Document has an exact revision token:** document_revision id + revision_no + content_hash + status. The current indexer selects the highest revision_no among published revisions. However, current KB Document body is physically stored in PostgreSQL; Markdown + Git remains the target authority, not the current implementation.
5. **KB Memory already implements the confirmed C revision transition:** candidate revision enters PENDING_REVIEW; human approval makes it CURRENT and supersedes the prior CURRENT; rejected/revised candidates do not become current. But current Memory taxonomy, scope and body storage do not yet match the newly clarified working-context semantics.
6. **Outbox events are not a complete invalidation contract.** TaskReady, DeliverySubmitted and RunCompleted exist, but do not cover every Task mutation. Requirement and Design/ADR event families are disabled. PC/ProjC/KB events may be useful signals, but direct source-version reads remain the correctness mechanism.
7. **Cross-domain resolution is partial.** The shared DomainRef shape and domain registry exist, but the audit baseline records multiple resolver implementations and an incomplete unified cross-schema resolver. A stored reference is not proof that it can be resolved, authorized and freshness-checked end to end.

## 2. Source Version & Freshness Contract Matrix

| Source | Canonical source token for freshness | Exact historical pin | Change detection available now | V1 Context Assembly rule |
|---|---|---|---|---|
| Task | delivery.task.revision; read updated_at as supporting metadata | Task ID + current_task_revision_id when execution-contract history is needed; Run may pin task_revision_id | TaskReady / DeliverySubmitted / RunCompleted cover selected lifecycle points, not every field/status mutation | Re-read live Task row and compare revision on every current-context assembly. Use Task Revision ID separately for execution-basis claims |
| Delivery / Run | Owning Delivery or Run row identity plus its own mutable revision/status/attempt fields where exposed; do not infer from Task revision alone | Exact delivery/run ID and pinned Task Revision ID where present | DeliverySubmitted and RunCompleted are selected events; not a complete event stream for all run changes | Read the specific active/latest Run and Delivery records directly. Do not use an event payload as a complete current snapshot |
| Requirement | requirement.current_revision_id + requirement.row_revision | Requirement ID + approved requirement_revision ID + version + content_hash | Requirement event family is registered but disabled/unhandled | Directly read current pointer and row_revision. Pin approved revision for execution basis; a new draft must not silently rebaseline a Task |
| PC | pc.cognition_version ID + version_no + snapshot_hash | Version ID plus version_member pins to exact object_revision / relationship_revision IDs | pc.cognition.version_published producer/consumer exists; other registered PC event paths include stubs or missing producer evidence | Directly read latest published project-scoped PC version and exact members. Event is an early invalidation hint only |
| ProjC | projc.cognition_version ID + version_no + snapshot_hash | Version ID plus version_member pins to exact object_revision / relationship_revision IDs | projc proposal/publication paths exist; payload/coverage gaps remain | Directly read latest published project-scoped ProjC version and exact members. Event is an early invalidation hint only |
| KB Document | document_revision ID + revision_no + content_hash + status | Exact Document ID + Document Revision ID; use the revision's content hash | kb.document_revision.published exists; indexer now has a published-revision consumer in current source | Resolve the exact revision and compare with the latest published revision when current mode is requested. Historical mode keeps the explicit pin |
| KB Memory | Memory ID + CURRENT revision ID + version_no + content_hash + typed refs | Exact Memory Revision ID + its evidence refs and their own source pins | kb.memory.approved is emitted on human approval; this is a lifecycle signal, not source invalidation | Read the CURRENT revision; independently assess its evidence refs. CURRENT does not imply Fresh |
| Design / ADR / Baseline | No single uniform token established by this audit. Frozen baseline ID/status is usable for baseline identity, but not a universal ADR revision token | Exact approved/accepted Design or ADR revision only where the owning API exposes one; otherwise mark unresolved | DesignRevisionSubmitted, DesignApproved, AdrAccepted, AdrSuperseded and BaselineFrozen are registered but disabled/unhandled | Fail closed to Unknown freshness until the owning domain's current pointer/version contract is verified. Do not invent a synthetic version |
| Product identity / Product-to-Project scope | No reliable Product-global PC token established by the inspected PC schema | Explicit Product ID plus its owning Product Cognition version if/when a Product-scoped model exists | Project association alone is not a Product change event | Do not infer Product scope from Project. Require explicit Product scope and disclose current PC project-scoped model limitation |

## 3. Detailed findings

### 3.1 Task and execution progress

The current Task row has an integer revision used for optimistic concurrency. The REST update path increments revision and updated_at. The shared command transition path also increments revision and updated_at for state transitions.

A separate immutable delivery.task_revision snapshot captures execution-contract fields such as goal, constraints/scope, acceptance criteria and execution contract. Its revision_no is the Task revision epoch at snapshot creation; it can have gaps because status-only transitions advance Task revision without creating a new contract snapshot. The current_task_revision_id pointer advances with the snapshot in the same transaction.

Therefore:
- For current execution status, compare delivery.task.revision.
- For the exact execution contract, pin current_task_revision_id or the Task Revision ID captured by the Run.
- Never treat Task Revision ID as a complete status-change token.
- Do not assume TaskReady, DeliverySubmitted or RunCompleted covers every mutation. The source has direct mutation paths beyond those events.

The current code also shows TaskReady being emitted on the ready transition; the three event types are not a generic change feed.

### 3.2 Requirement

RequirementEntry exposes row_revision and current_revision_id, as well as current_version and current_content_hash. RevisionView exposes revision ID, version, state and content_hash. The formal state vocabulary includes draft, pending_confirmation, approved, rejected and superseded; approved is the formal execution basis.

Use the pair current_revision_id + row_revision as the current aggregate token. The immutable revision ID/content_hash is the exact content pin. A Task or WorkPackage execution basis should remain pinned to the previously approved revision until an explicit human re-baseline; a newer draft or approved revision must not silently rewrite the pin.

Requirement events are present in the runtime catalog but have_handler=false and enabled_by_default=false. No event-driven freshness guarantee exists today.

### 3.3 PC and ProjC

Both publish paths create a cognition_version row containing tenant_id, project_id, version_no, confirmed_by, confirmed_at, source_proposal_id, snapshot_hash and predecessor_version_id. The version members pin exact object or relationship revision IDs. Version creation and members are inserted as one publication transaction.

The inspected code selects the previous aggregate version by tenant/project ordered by version_no descending and enforces the proposal's expected_version_no. Thus version ID + version_no + snapshot_hash is a useful aggregate token; member pins are required for claim-level evidence.

Important scope qualification: the inspected PC code stores project_id and computes current version per tenant/project. It does not establish a Product-global PC aggregate. ProjC is also project-scoped by design. A Project associated with multiple Products must not cause the context assembler to merge Product facts without explicit Product selection.

### 3.4 KB Document

The Document Revision carries id, revision_no, content_hash, status and content. The publication path is a human-only draft-to-published transition and emits kb.document_revision.published in the same transaction. The current indexer does not trust event order as authority: it reads the highest revision_no whose status is published, then indexes that revision and prevents an older event from overwriting a newer published revision.

This is stronger than the older 2026-12-08 audit snapshot, which described a notification/trace handler before the WP-3 indexer was wired. The source inspected on 2026-12-09 includes kb_service/indexer.rs and its published-revision consumer. The older audit must therefore be read as a dated snapshot, not as a permanent current-state claim.

Nevertheless, the storage-authority gap remains: the current Document body is the PostgreSQL content column. Git-backed Markdown is the target authority, not yet the physical authority for this implementation.

### 3.5 KB Memory

The current implementation documents and enforces:
- New or changed content creates a PENDING_REVIEW revision.
- Approval is human-only.
- Approval checks that the proposal base is still the current version.
- The new approved revision receives an incremented version_no and becomes CURRENT (or WITHDRAWN for a withdrawal).
- The previous CURRENT revision becomes SUPERSEDED only in the approval transaction.
- Rejected/revision-requested candidates do not become current.
- At most one pending proposal and one CURRENT version per Memory are intended/enforced.

This already matches the confirmed option C lifecycle in substance.

However, current implementation does not yet match the clarified meaning of Memory as a current-development working-context snapshot:
- The current allowed memory_type values are discussion, decision_background, rejected_option, open_question, business_constraint and controversy. There is no current_state_context type.
- Memory is currently project_id scoped, not Team/Tenant-owned as the confirmed target asset model requires.
- Memory content fields (title/summary/body) are stored in PostgreSQL, not canonical Markdown + Git.
- Existing reference vocabulary and resolver paths need reconciliation before claiming uniform Task/Requirement/PC/ProjC/KB evidence support.
- A previous 2026-11-15 database inventory recorded zero production Memory rows; this audit did not query a live database and does not assert current row counts.

Do not implement a new memory_type or change ownership/schema as part of this audit. These are explicit implementation gaps to plan separately.

### 3.6 Design / ADR / Baseline

The inspected Outbox runtime catalog has five Design/ADR/Baseline event families, all disabled and without handlers. The current source review did not establish one uniform, stable current-revision pointer contract across Design, ADR and Implementation Baseline.

A frozen Implementation Baseline ID/status can be used as an exact identity where a Task explicitly references it. It does not provide a generic freshness token for all Design/ADR knowledge. Until the owning domain's read model and version semantics are verified, Context Assembly must label these references Unknown rather than infer currentness from timestamps or event names.

## 4. Reference resolution and authorization caveats

The shared DomainRef has four fields: target_domain, target_type, target_id and optional target_revision_id. The registry currently recognizes domains including requirement, project_goal, knowledge_base, project_cognition (read-only migration channel), pc, design and adr; product_reality is not yet open and product_plan is excluded.

The code audit baseline records multiple resolver paths (Platform reference resolver, KB Memory validation, ProjC relationship endpoint resolver) and labels the complete cross-schema resolver Partial. Therefore:
- DomainRef shape validation is not equivalent to existence, ownership, revision or permission validation.
- A stored reference does not prove that the target is still readable.
- The target revision must be validated by its owning domain.
- Permission must be checked at read time, not inherited from a Memory reference or Project association.
- The old project_cognition channel name is a migration-era alias; new conceptual docs should call the domain ProjC, but do not rewrite persisted domain values without a migration decision.

## 5. Freshness contract recommendations

For V1 Context Assembly, adopt the following conservative contract:

1. **Direct read is the correctness path.** For current mode, read the owning domain's current token and compare it to the token captured in the Memory evidence reference.
2. **Events are hints, not truth.** An event may mark a dependency stale earlier, but a missed/late/duplicate event must not cause stale data to be declared Fresh.
3. **No token means Unknown.** If the owning domain has no verified current pointer/version token, do not manufacture one from updated_at or max(id).
4. **Separate mutable state from immutable content.** Task status uses Task revision; execution contract uses Task Revision ID; Requirement uses current pointer + row_revision; PC/ProjC use aggregate version + member pins.
5. **Claim-level dependency.** Where possible, attach evidence to individual claims. A change to one PC/ProjC object should not invalidate unrelated claims merely because they share an aggregate version; aggregate version can trigger revalidation, while member-level pins identify affected claims.
6. **No implicit re-baseline.** Requirement/ADR changes do not rewrite Task or WorkPackage execution-basis pins.
7. **Authorization before lookup.** Resolve and authorize every referenced source at read time. Do not leak inaccessible target existence through stale status.
8. **Freshness does not publish.** Revalidation can mark Fresh/Stale/Unknown or prepare a candidate. It cannot approve or publish Memory.
9. **No automatic Memory creation for every change.** A Context Package may use current sources without persisting a Memory.
10. **No global TTL yet.** Use source tokens first; define time fallback only for domains that lack reliable version tokens, after observing actual reuse cadence.

## 6. Gaps to close before implementation

| ID | Gap | Required follow-up |
|---|---|---|
| KBF-01 | Memory semantics mismatch: six existing types, no current_state_context | Reconcile taxonomy and migration impact with owner-confirmed working-memory semantics |
| KBF-02 | Memory remains Project-scoped while target ownership is Team/Tenant-level | Design Team-owned Memory and Project applicability without treating association as ACL |
| KBF-03 | Memory body remains PostgreSQL-backed | Align Memory with Markdown + Git authority and projection/recovery protocol |
| KBF-04 | No uniform cross-domain resolver | Define owning-domain resolution contract and authorization-first behavior |
| KBF-05 | Design/ADR current-version token not established | Audit actual Design/ADR read/write models and exact revision pins |
| KBF-06 | Product Cognition remains project-scoped in inspected implementation | Design explicit Product aggregate and Product–Project relations; do not assume current PC version is Product-global |
| KBF-07 | Task revision coverage across every writer not yet exhaustively proven | Complete writer-path inventory and prove every material mutation increments revision |
| KBF-08 | No runtime integration test for cross-domain Memory freshness | Add tests for changed, missing, superseded, withdrawn and unauthorized references when implementation is authorized |

## 7. Acceptance tests for a future implementation

1. A Task status-only transition increments Task revision but does not create a new Task execution-contract snapshot; freshness detects the status change.
2. A substantive Task execution-contract change creates a new Task Revision and moves current_task_revision_id atomically.
3. A Requirement draft does not change current_revision_id; approving a new revision advances current_revision_id and row_revision; old Task basis remains pinned until explicit re-baseline.
4. A PC or ProjC publish advances the aggregate version and exact member pins; only dependent claims are revalidated.
5. A KB Document draft does not become current; publishing it makes it eligible as current published revision; an old publish event cannot overwrite a newer published index.
6. A Memory candidate does not supersede CURRENT; human approval does; rejected candidates do not.
7. A current Memory whose evidence source changed is marked Stale even if no event was delivered.
8. A missing/unresolvable/unreadable source yields Unknown or unavailable, never Fresh.
9. A cross-Product Project request cannot infer or merge Product facts from Project associations.
10. A source permission revocation prevents Memory references and cached Context Packages from exposing the source content.

## 8. Inspected AI-PM source files

The following are Git blob SHAs returned by the repository file API during this audit (not commit SHAs):

| File | Blob SHA | Audit use |
|---|---|---|
| crates/pm-application/src/pm_write/task.rs | d5b973eac73fdccfbd0e2bb01cbf629f5b714c8a | Task update increments revision and updated_at |
| crates/pm-application/src/command_executor/transition.rs | 23c30d5104a73d65ee3c8f3e6165559b25cd15e7 | Shared status transition increments revision and updated_at |
| crates/pm-application/src/pm_write/task_revision.rs | ed9bf8c427a3924c7df5e9f5c4b1f7464fc7276f | Immutable Task execution-contract snapshot and pointer |
| crates/pm-application/src/requirement.rs | dc8d61290aae7e9907bda9cbd902b0de4cedc9df | Requirement current pointer, row_revision and revision content |
| crates/pm-application/src/pc/publish.rs | f82d3f8f773a6b973d7c620478e2f4344bf01359 | PC aggregate version publication and member pins |
| crates/pm-application/src/projc/publish.rs | 346a2a1ca659ddd5ae4eb838fc66bab82944a114 | ProjC aggregate version publication and member pins |
| crates/pm-application/src/kb_service/document.rs | 84ede9d19c370699dc0e0dce7c4e6577cf1468a7 | Human publication gate and transactional event |
| crates/pm-application/src/kb_service/indexer.rs | b77e92314ea5e83a76a348458ed3d94e7d32f306 | Latest-published selection and stale-event protection |
| crates/pm-application/src/kb_service/memory.rs | 6117583c78467ef800272d21ca30159bda3a1e02 | Memory candidate, human review, CURRENT/SUPERSEDED lifecycle |
| crates/pm-application/src/outbox.rs | e00ef3caebfccb54dc6f8d00ebbd0e5413270a2e | Runtime event catalog and enabled/handler flags |
| crates/kb-pc-contracts/src/registry.rs | inspected via code search; exact blob SHA not captured in this audit | DomainRef target-domain registry and channel states |

## 9. Authorization boundary

This audit is read-only. It does not change AI-PM source, schema, database, events, migrations, runtime configuration, PRs, Tasks or Authorization. It does not activate DEV-TASK-035. Any implementation work requires a separately authorized Task after the remaining domain contracts are reconciled.
