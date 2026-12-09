# KB Memory Freshness and Context Assembly Design V1

- Status: **Proposed design — owner-confirmed semantic direction; implementation not authorized**
- Date: 2026-12-09
- Scope: KB working-context Memory freshness, invalidation, refresh and cross-domain context assembly
- Related:
  - [KB cognition baseline](../cognition/kb.md)
  - [KB Markdown + Git Storage Topology and Front Matter Design V1](./KB-MARKDOWN-GIT-STORAGE-TOPOLOGY-V1.md)
  - [Idevance AI Knowledge and Access Baseline V1.1](./IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md)
  - [PC Cognition baseline](../cognition/product-cognition.md)
  - [ProjC Cognition baseline](../cognition/project-cognition.md)
  - [Outbox Contract and Delivery Readiness Audit](../capabilities/audits/IDEVANCE-OUTBOX-CONTRACT-AND-DELIVERY-READINESS-2026-12-08.md)
  - [KB Memory Freshness Source Contract Audit — 2026-12-09](../capabilities/audits/KB-MEMORY-FRESHNESS-SOURCE-CONTRACT-AUDIT-2026-12-09.md)
  - [DEV-TASK-027 domain object / Outbox audit](../dev/tasks/DEV-TASK-027-domain-object-audit.md)
  - [DEV-TASK-035](../dev/tasks/DEV-TASK-035-knowledge-base-authority-and-team-sharing-design.md)

## 1. Purpose

Define how AI-PM can use a compact KB Memory to recover the current working situation, determine whether that Memory is still trustworthy, and assemble a fresh context from authoritative domains without copying their authority.

The design starts from the Owner-confirmed meaning:

> Memory is primarily shallow, short-horizon working memory aligned with the current development situation. It helps an AI resume or coordinate ongoing work without re-reading a large corpus.

Memory is not a second Task board, a replacement for ProjC/PC, or a generic long-term knowledge bucket.

This is a design artifact only. It does not activate DEV-TASK-035, authorize code/schema changes, or claim that the complete context-assembly pipeline already exists.

## 2. Governing invariants

1. **Source domains remain authoritative.** Task/WorkPackage/Delivery own execution state; ProjC owns Project technical cognition; PC owns Product Cognition; Requirements/Design/ADR own their respective decisions and baselines; KB Documents own durable knowledge documents.
2. **Memory is a summary, not a replica.** Every material claim should link to an authoritative source and identify the source version or observation token.
3. **Freshness and publication are separate axes.** A Memory Revision can remain the current published revision while its contents have become stale relative to source changes.
4. **A stale Memory is never silently presented as current.** It may be shown with a stale/unknown label when useful, but current source data takes precedence.
5. **Every formal Memory content change creates a new immutable Revision.** A candidate does not replace the current published revision.
6. **Human confirmation remains mandatory for formal publication.** AI may detect staleness, assemble context and prepare a candidate; it cannot confirm or publish it.
7. **Only successful publication supersedes the previous current revision.** Rejected, abandoned or failed candidates leave the current published revision unchanged.
8. **Authorization precedes discovery and content reads.** Memory references, Project associations and Front Matter are not permission grants.
9. **A context package is not automatically a Memory.** Most per-turn context assembly should be ephemeral and need not create a persistent KB asset.
10. **No universal TTL is selected here.** Event-driven change detection is preferred; time-based freshness is a fallback and policy input.

## 3. Two distinct outputs: Context Package and KB Memory

Do not conflate the context assembled for one AI operation with a published Memory asset.

| Output | Lifetime | Authority | Human gate |
|---|---|---|---|
| **Context Package** | One conversation turn, task dispatch or bounded session; may be cached briefly | Ephemeral derived assembly of authorized live sources and KB evidence | No publication gate because it is not a canonical knowledge asset |
| **KB Memory** | Reusable short-horizon snapshot across related work sessions | Canonical Markdown + Git Memory Revision, subject to human-governed publication | Required before a candidate becomes current published Memory |

A Context Package can be rebuilt whenever needed. A Memory is worth retaining only when a concise snapshot materially reduces repeated context reconstruction.

Do not persist every chat transcript, every tool result or every task status change as a new Memory.

## 4. Authority and source map

| Information needed | Authoritative source | What Memory may contain |
|---|---|---|
| Active work, Task status, blockers, assignments, delivery/run progress | AI-PM Task / WorkPackage / Delivery / Run domains | Concise summary plus stable object IDs and observed source version/time |
| Repository structure, technology stack, modules, technical facts | ProjC | Relevant summary plus exact ProjC object/revision references |
| Product capabilities, behavior, business rules and product decisions | PC | Relevant summary plus exact Product/object/version references |
| Requirement scope and acceptance basis | Requirement domain | Short reminder plus exact Requirement and pinned approved revision |
| Approved design and architecture rationale | Design / ADR domain | Short rationale pointer plus exact approved revision |
| Reusable guides, specifications, historical evidence | KB Document / Document Revision | Exact KB asset and revision/evidence reference |
| Original files and external evidence | Source / Artifact owner | Stable source/artifact ID, checksum/version and locator |

A Memory must not infer Product identity from a Project's Product associations. When multiple Products are relevant, context assembly must carry explicit Product identities; if the requested scope is ambiguous, ask or clearly state the selected scope rather than silently merging unrelated Product facts.

Project technical facts stay in ProjC even if they are useful to an AI. Product meaning stays in PC. KB Document is the durable document/evidence layer. Memory is the compact working-context layer over those authorities.

## 5. Evidence reference contract

Each Memory claim should be supported by one or more typed evidence references. The exact wire schema is open, but each reference should carry the applicable fields below:

- `domain`: `task`, `delivery`, `work_package`, `projc`, `pc`, `requirement`, `design`, `adr`, `kb_document`, `source` or another registered owner domain.
- `object_id`: stable identity in the owning domain.
- `revision_id` / `version_id`: exact immutable revision when the source domain provides one.
- `observed_version`: source aggregate revision, ETag, event sequence or other monotonic change token for mutable operational records that do not use immutable content revisions.
- `observed_at`: when the source was read and summarized.
- `locator`: section, heading, field, evidence ID or other bounded locator.
- `authority_state`: current published, historical published, superseded, withdrawn, draft candidate, live operational state or unknown, as applicable.
- `claim_ids`: which Memory statements depend on this evidence.
- `content_hash`: optional hash of the exact evidence fragment when stable content bytes are available.

Do not use only a URL, filename, Project ID or mutable "latest" pointer as evidence. A reference must resolve through the owning domain and be permission-checked at read time.

## 6. Freshness model

### 6.1 Two independent states

Track these independently:

**Memory revision lifecycle**
- Candidate
- Current Published
- Superseded
- Withdrawn (through an explicit governed action)

**Memory freshness assessment**
- **Fresh:** all required evidence references were successfully checked and remain compatible with the claims in the Memory.
- **Stale:** at least one material source has changed, been superseded/withdrawn, or no longer supports the corresponding claim.
- **Unknown:** freshness cannot be established (for example, source unavailable, unsupported version token or incomplete evidence coverage).
- **Expired:** an explicit freshness policy or validity boundary has elapsed. Expiry is not deletion and does not itself supersede a revision.

A revision can therefore be Current Published + Stale, or Current Published + Unknown. "Current" answers which Memory revision is formally published; "Fresh" answers whether its claims still match the sources.

### 6.2 Freshness decision

A Memory is Fresh only when:
1. Every material claim has sufficient evidence coverage.
2. Every evidence reference resolves within the caller's authorized scope.
3. The current source revision/version token matches the recorded evidence, or a domain-specific validator confirms the claim remains valid.
4. No known withdrawal, supersession, deletion, revocation or material scope change invalidates the claim.
5. Any time-based freshness policy applicable to that source class has not elapsed.

If one source cannot be checked, do not assume it is unchanged. Mark the dependent claim/Memory Unknown, or Stale when a known change has occurred.

### 6.3 Direct-read correctness, event-assisted detection, time fallback

Direct reads and source-owned version tokens are the correctness path. Events may detect staleness earlier or reduce repeated polling only when the exact producer, payload, consumer and replay semantics are verified. The current source contract and gaps are recorded in [KB Memory Freshness Source Contract Audit — 2026-12-09](../capabilities/audits/KB-MEMORY-FRESHNESS-SOURCE-CONTRACT-AUDIT-2026-12-09.md).

Use source change events as an optimization where coverage is proven:
- Task/Delivery state changes can invalidate summaries of execution progress.
- ProjC publication can invalidate repository/technology summaries.
- PC publication can invalidate product behavior/capability summaries.
- Requirement/Design/ADR revision approval or supersession can invalidate the recorded basis/rationale.
- KB Document/Memory publication, withdrawal or supersession can invalidate linked evidence.

The event consumer should use a reverse evidence index from source identity/revision to dependent Memory identities/claims. It marks affected Memory freshness as Stale or schedules revalidation; it does **not** edit the Markdown body, create a published revision or supersede a Memory.

Event delivery is not assumed to be complete or exactly once. Consumers must be idempotent. Where event coverage is missing, disabled or not yet implemented, on-demand source-version comparison remains mandatory; periodic reconciliation is a secondary drift-detection fallback. Do not claim full invalidation coverage merely because an event type is registered.

Time-based freshness is a fallback for sources with no reliable change event or monotonic version token. Freshness policy may vary by source class and Memory purpose; no global TTL or numeric threshold is selected in V1.


### 6.4 Current event-coverage qualification (static audit baseline)

The current AI-PM Outbox must **not** be treated as a complete freshness invalidation bus. The 2026-12-08 source audit found 36 runtime event types (21 handler-backed, 15 intentionally unhandled/disabled) and 16 KB/PC/ProjC wire contracts. The 2026-12-09 follow-up source inspection refreshed selected paths and found the KB Document published-revision index consumer wired in the current default branch. These audits are dated source snapshots; handler registration and indexing do not prove complete Memory dependency invalidation.

| Source domain / event family | Audited evidence | Freshness consequence for this design |
|---|---|---|
| Task / Delivery / Run | TaskReady, DeliverySubmitted and RunCompleted producer paths exist, but this does not establish complete coverage of every Task status/field change | Do not rely on events alone for current execution summaries. Re-read live Task/Delivery state and compare source version tokens on assembly; use events as an optimization only where the exact mutation path is proven |
| ProjC | Proposal/publication event paths and handlers exist; event payload/contract gaps remain in the audit | Treat events as hints until payload contract and producer/consumer coverage are validated. Verify the current ProjC revision directly before declaring a dependent Memory Fresh |
| PC | Product version publication event has a real producer/consumer; other registered event families include stubs or no first-party producer | Use exact current PC version reads as the freshness check. Do not interpret a registered handler or proposal event as proof of a published Product change |
| KB Memory | `kb.memory.approved` has a human approval producer and notification/state consumer | It can signal a Memory lifecycle change, but it is not a general source-change invalidation mechanism |
| KB Document | The 2026-12-09 source inspection includes `kb_service/indexer.rs` and a published-revision index consumer. It selects the latest published revision from the owning Document family and protects against stale/out-of-order publish events | Document indexing has a current consumer path, but that does not invalidate every Memory depending on the Document. Revalidate exact Document Revision references for Memory freshness |
| Requirement | Eight Requirement event types are registered but unhandled/disabled | Use direct approved-revision reads and pinned-basis comparisons; no event-driven invalidation guarantee |
| Design / ADR / Baseline | Five event types are registered but unhandled/disabled | Use direct revision/status reads and reconciliation; no event-driven invalidation guarantee |

The same audit records wire payload declaration mismatches (including missing `task_ref` and undeclared producer fields) and a source-proven Outbox version-enforcement gap: dispatch routes by event type without checking persisted `schema_version` against the supported event version. These defects further prohibit treating the Outbox as a universally reliable freshness oracle.

Evidence: [Outbox Contract and Delivery Readiness Audit](../capabilities/audits/IDEVANCE-OUTBOX-CONTRACT-AND-DELIVERY-READINESS-2026-12-08.md), [KB Memory Freshness Source Contract Audit — 2026-12-09](../capabilities/audits/KB-MEMORY-FRESHNESS-SOURCE-CONTRACT-AUDIT-2026-12-09.md) and [DEV-TASK-027](../dev/tasks/DEV-TASK-027-domain-object-audit.md). This is static source-audit evidence, not a claim of runtime integration tests passing.

**V1 design consequence:** on-demand source revalidation is the correctness path. Events may mark dependencies stale earlier or reduce work only for source paths whose producer, payload, consumer and replay semantics have been independently verified. Periodic reconciliation remains necessary. Do not introduce new event producers or repair Outbox contracts as part of this design-only document.

## 7. Refresh and publication lifecycle

1. **Detect:** a source event, on-demand check or freshness policy identifies a stale/unknown Memory or claim.
2. **Re-read:** retrieve the authoritative source through its owning domain, after authorization. Do not trust an event payload as a complete source snapshot.
3. **Compare:** determine which claims remain valid, changed, removed or unresolved. Preserve exact source revisions/tokens.
4. **Prepare:** generate a new candidate Memory Revision only when a materially useful context snapshot changed. Do not create a revision for a no-op refresh.
5. **Review:** present changed claims, removed claims, evidence changes and unresolved items to the human reviewer.
6. **Confirm and publish:** an authorized human confirms through the formal KB governance gate. AI/Agent/Service cannot confirm or publish.
7. **Supersede:** only after successful publication does the new revision become Current Published and the previous current revision become Superseded.
8. **Reconcile:** update derived freshness projections and evidence dependency indexes idempotently.

If refresh fails, the prior Memory revision remains historically available but must remain Stale/Unknown as assessed. The context assembler should prefer fresh live sources and must not silently fall back to the stale summary as if it were current.

A refresh may conclude that no new Memory is needed: the context package can simply use current source records. Memory should be persisted only when it provides durable short-term context value.

## 8. Context assembly pipeline

Target flow for a task, conversation turn or project-scoped AI operation:

1. **Establish intent and scope.** Determine the operation, bound Project, relevant WorkPackage/Task, explicit Product context (if any), and requested temporal mode (current or historical).
2. **Authenticate and authorize first.** Resolve the human caller's Team/Tenant visibility. For Agent/Runner, enforce the explicit Project binding and granted capabilities; never inherit Team-wide human visibility through a service identity.
3. **Load a Memory candidate.** Use Front Matter / DB projection to find a small number of relevant Memory identities and current published revisions. Drafts are excluded unless an explicit authorized draft-inspection mode applies.
4. **Check freshness.** Validate Memory evidence tokens against current source state, event-derived stale markers and applicable freshness policy. A DB projection is a candidate locator, not proof that the canonical Markdown revision or source is current.
5. **Fetch authoritative sources.** Read the relevant live Task/Delivery records, exact ProjC/PC revisions, pinned Requirement/ADR revisions and bounded KB evidence through their owning domains. Apply each domain's own authority and temporal rules.
6. **Resolve conflicts by ownership.** A current authoritative source beats a Memory summary. Product semantics come from PC; project technical facts from ProjC; execution status from Task/Delivery; durable documents from KB. Do not merge conflicting facts into an invented compromise.
7. **Rank and bound.** Prefer directly relevant, current, authorized and evidence-backed items. Respect context budget; include only information needed for the current operation.
8. **Assemble the Context Package.** Preserve source domain, object ID, exact revision/version token, authority state, observed time and citation locator for every material claim.
9. **Audit and return.** Record retrieval decisions and freshness outcomes without copying source bodies into a new authority store. If a source is unavailable or freshness is Unknown, disclose that limitation in the context metadata/output.

### 8.1 Suggested context package sections

- **Current work:** Task/WorkPackage objective, status, blocker, next action and exact source token.
- **Project technical context:** relevant ProjC objects/revisions, repositories/modules and observed commit evidence.
- **Product context:** only explicitly relevant PC objects/versions.
- **Execution basis:** pinned Requirement/Design/ADR revisions.
- **Knowledge evidence:** selected KB Document/Memory revisions and bounded anchors.
- **Unresolved / stale / unknown:** facts that cannot safely be treated as current.

These are assembly labels, not a new persisted domain taxonomy.

### 8.2 Historical mode

For a question such as "why was this decision made then?" or "what did the project look like at release X?", do not force current-state sources over the historical question. Pin the relevant historical Task/Delivery snapshot, PC/ProjC revision, Requirement/ADR revision and KB revision as-of the requested point. Label each as historical and preserve the exact version.

Current mode is the default for ongoing development. Historical mode must be explicit or clearly implied by the question.

## 9. Authorization and privacy boundaries

- Team-wide ordinary human access follows the owning Team baseline; Tenant and Team isolation remain mandatory.
- Agent/Runner access is explicit Project-bound and capability-limited. It does not inherit the human's full Team visibility.
- Product context is separately addressed; a Project–Product association is not an authorization grant or proof that all associated Products are relevant.
- Permission is checked when resolving each source, including a KB reference embedded in a Memory. A Memory cannot launder access to a source the caller may not read.
- Unauthorized source existence, metadata and change details must not leak through stale markers, dependency indexes or error messages.
- If access is revoked, treat the source as unavailable to that caller; do not expose cached body text from a previously authorized context package beyond its permitted lifetime.

## 10. Failure and degradation behavior

| Condition | Required behavior |
|---|---|
| Memory is Fresh and sources are available | Use it as a compact navigation aid, then fetch authoritative details needed for the task |
| Memory is Stale | Do not present stale claims as current; refresh from authoritative sources or label the summary stale |
| Memory freshness is Unknown | Prefer direct source reads; mark unresolved claims unknown |
| One source is unavailable | Continue with other authorized sources; disclose the missing evidence and do not infer it |
| Event consumer lag/failure | On-demand source-version checks and reconciliation must detect drift; projection lag cannot redefine canonical state |
| DB projection/index is stale | Rebuild/reconcile from Markdown + Git and classified source events; do not treat stale projection as current authority |
| Git canonical Memory revision cannot be fetched | Do not substitute a DB body as if it were canonical under the target architecture; report unavailable/degraded state |
| Authorization check fails | Fail closed for that source; do not reveal its content or existence |
| Candidate refresh is rejected or fails | Keep prior published revision unchanged; keep its freshness assessment accurate |

## 11. Operational observability

The future implementation should be able to measure:
- Number and proportion of Current Published Memories assessed Fresh/Stale/Unknown/Expired.
- Age since last successful freshness check by source class.
- Source-event lag and failed/retried invalidation counts.
- Number of stale dependencies per Memory and per source object.
- Refresh candidate rate, no-op refresh rate, human approval/rejection rate and time-to-publication.
- Context assembly latency, token/byte budget, cache hit rate and source fetch failures.
- Citation coverage: proportion of material Memory claims with resolvable evidence references.

These are observability requirements, not a mandate to store every metric in Markdown Front Matter.

## 12. Open decisions

| ID | Question | Why it remains open |
|---|---|---|
| MEM-FRESH-01 | Which source domains expose reliable monotonic version tokens and which expose usable change events? | Initial source-level findings are recorded in the 2026-12-09 Source Contract Audit; remaining Design/ADR and exhaustive writer-path coverage require follow-up |
| MEM-FRESH-02 | What source-class freshness policies or TTL fallbacks should apply? | Needs real task cadence, context reuse patterns and stale-context risk evidence |
| MEM-FRESH-03 | Should dependency invalidation be implemented in KB, a shared context service or a retrieval orchestration layer? | Must align with current service boundaries and event ownership |
| MEM-FRESH-04 | Which transient Agent/Session context belongs in runtime cache rather than published KB Memory? | Requires context UX/runtime requirements and retention/privacy analysis |
| MEM-FRESH-05 | What exact evidence-reference schema supports mutable Task state and immutable PC/ProjC/KB revisions uniformly? | Candidate fields are defined here; source token semantics and resolver gaps are recorded in the 2026-12-09 Source Contract Audit; a shared wire contract is still open |
| MEM-FRESH-06 | Which Memory types beyond current-state-context are justified? | Do not broaden Memory taxonomy without demonstrated use cases |
| MEM-FRESH-07 | What are cache lifetimes and revocation semantics for assembled Context Packages? | Must be designed with authorization and data freshness guarantees |

## 13. Acceptance scenarios for later implementation

1. A Task status changes after a Memory was published: the dependent Memory becomes Stale; Task remains authoritative; no automatic Memory publication occurs.
2. A ProjC revision is published: only Memories depending on the affected ProjC objects are marked Stale; unrelated Team Memories remain unaffected.
3. A PC version changes: a Project Memory that summarized that Product feature is revalidated against the exact Product PC version; Product scope is not inferred from Project association.
4. A Requirement is revised: a WorkPackage/Task execution basis remains pinned to the prior approved revision until an explicit re-baseline; Memory must not silently change that pin.
5. A new Memory candidate is rejected: the old published revision remains the current revision, even if stale.
6. A new Memory candidate is published: it becomes current and only then the prior current revision becomes Superseded.
7. A source is withdrawn or access revoked: dependent claims become stale/unavailable; no cached text may bypass current authorization.
8. Event delivery is duplicated or delayed: idempotent invalidation plus on-demand/periodic reconciliation yields the same freshness result.
9. A cross-Product Project requests context with ambiguous Product scope: the assembler does not silently combine Product facts.
10. A Harness is assigned to one Project: context assembly cannot use Team-wide human visibility to read unrelated Project/PC/KB data.

## 14. Explicit non-decisions

This design does not:
- Set a universal Memory TTL or automatic expiry duration.
- Approve automatic publication or AI self-confirmation.
- Make Task, Delivery, PC, ProjC, Requirement or ADR state subordinate to KB Memory.
- Require every context assembly to create a persistent Memory.
- Decide final database tables, event schemas, API routes, cache technology or service ownership.
- Authorize source/schema changes, migrations, backfills, deployment or data movement.
- Activate DEV-TASK-035 or change any Task/Authorization state.
