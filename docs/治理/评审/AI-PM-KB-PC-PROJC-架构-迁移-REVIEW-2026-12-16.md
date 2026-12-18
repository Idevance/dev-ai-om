# AI-PM KB / PC / ProjC Architecture Family — Migration Review

- Date: 2026-12-16
- Status: **Reviewed; existing central cognition baselines retained; detailed source migration remains in progress**
- Source repository: `Idevance/ai-pm`
- Source baseline: `master@f040e94126f29132b48e8d1fde293a328c12ec42`
- Central baseline: [AI-PM Cognition System](../../cognition/README.md), [KB](../../cognition/kb.md), [Product Cognition](../../cognition/product-cognition.md), [Project Cognition](../../cognition/project-cognition.md), [Product Cognition Architecture V1](../../designs/IDEVANCE-PRODUCT-COGNITION-ARCHITECTURE-V1.md)
- Related policy: [Documentation Authority and Migration Policy](../DOCUMENTATION-AUTHORITY-AND-MIGRATION-POLICY.md)

## 1. Executive conclusion

The central repository already contains a curated KB / Product Cognition (PC) / Project Cognition (ProjC) domain baseline. Therefore the correct migration is **not** to copy the AI-PM KB/PC architecture family into a second central architecture document. Instead:

- Use central `docs/cognition/` and its linked designs as the normative product/domain architecture entry point.
- Migrate only unique, still-valid decisions from legacy AI-PM architecture documents after section-by-section review.
- Keep source audit matrices, schema-to-code evidence, test outputs and migration details as implementation evidence in AI-PM, linked from central review records where useful.
- Preserve the current terminology: PC = Product Cognition; ProjC = Project Cognition. Older documents that used PC for Project Cognition remain historical source material and must not be mechanically renamed.

## 2. Source documents reviewed

| Source | Blob SHA | Original status / type | Review result |
|---|---|---|---|
| `architecture/knowledge-services/kb-pc-independent-services-architecture-v1.1.md` | `10eece3bad57a1a323a7ce9bf357cbf6b0cdf9c3` | V1.1 revised architecture; 13/13 ADR approved per source; Phase 1–3 reported implemented; Phase 4–7 unauthorized | Key decisions reviewed. Logical domain separation is valid; physical deployment is not equivalent to separate processes. Its 2026-11-08 service-form decision retained co-location in one process while preserving separate domains. Do not copy its old service topology without this distinction. |
| `architecture/four-domain/authority-matrix-v1.md` | `53d9a48a71c02846bf42c51be45722329cec708b` | 2026-11-15 read-only write/authority audit | Retain as source implementation evidence; do not treat the matrix as a new product decision. Revalidate P0 findings against current source before asserting they remain open. |
| `architecture/four-domain/decision-register-v1.md` | `582a039b5f5b55ffb8267cfb91e6f2d57b73186c` | 2026-11-15 audit finding/decision register | Historical P0/P1 findings require current source revalidation and central decision mapping; not all audit recommendations are Owner-approved decisions. |
| `architecture/four-domain/object-registry-v1.1-projc-addendum.md` | `d36fdf4c58c1df225a21d853c5381bc39249e1fd` | P3-11 registry addendum; source says engineering acceptance and bounded architecture freeze | Useful ProjC object lifecycle and implementation status evidence. Reconcile its object/relationship taxonomy against the central cognition vocabulary before migration. |
| `architecture/knowledge-services/pc-kb-retrieval-technical-design-baseline-v1.md` | `395d211efc300512b6270713d0cffc645bc2118e` | Retrieval technical design baseline V1.1 / V1.1a | Unique retrieval design is not yet represented as a dedicated central retrieval baseline. Migrate after reconciling with current central KB/PC/ProjC ownership, retrieval decisions and current implementation evidence. |
| `architecture/product-cognition/pc-01b/pc-01b-00-overview-and-decisions-v1.1.md` | `a44222b2142e4818b60c809ecd5de7f022ce3705` | PC-01B V1.2 data-model design; service compatibility conditions closed, final approval conditions remain stated | Detailed data model and governance are not yet fully represented centrally. Migrate the stable logical decisions; keep DDL/schema implementation details tied to current migrations. |
| `architecture/knowledge-services/ai-pm-markdown-knowledge-space.md` | `ca32a5ef3d2b0e98c6b73505303da831fd73a420` | V2 AI-led Markdown/PageIndex design | Contains automatic formal knowledge finalization claims that conflict with DR-C2 human confirmation for formal Knowledge. Do not migrate wholesale. |
| `product/pc-kb-operation-v1.md` | `67ee75e7d10244dad85a8f376051b0ea4f69e387` | 2026-11-08 terminal workflow/evidence summary | Reports a specific Checkpoint-1 end-to-end PASS, while also stating formal PC confirmation entry was not yet built and later slices were pending. Preserve the exact scope; do not generalize to full PC/KB completion. |
| `architecture/product-cognition/pc-phase1-domain-model-baseline-v1.md` | `92ecf833bf592737b2b9483669b2d4e9497dac2f` | Draft domain model awaiting product-owner confirmation | Not an approved baseline. Keep as a proposal until its current successor/status is verified. |

## 3. Existing central destination mapping

| Topic | Central destination | Migration rule |
|---|---|---|
| KB domain semantics and authority | [KB baseline](../../cognition/kb.md) | Add only missing approved domain decisions; do not copy legacy tables blindly |
| Product Cognition semantics | [Product Cognition baseline](../../cognition/product-cognition.md) and [Product Cognition Architecture V1](../../designs/IDEVANCE-PRODUCT-COGNITION-ARCHITECTURE-V1.md) | Central scope/ownership governs; detailed data model and governance require separate review |
| Project Cognition semantics | [ProjC baseline](../../cognition/project-cognition.md) | Use ProjC terminology; retain exact source implementation evidence |
| Three-domain boundaries and terminology | [Cognition System README](../../cognition/README.md) | This is the central index; historical PC naming must remain annotated |
| Team/human/Agent access | [AI Knowledge and Access Baseline V1](../../designs/IDEVANCE-AI-KNOWLEDGE-AND-ACCESS-BASELINE-V1.md) | Central Team-wide human access and explicit Project-bound Agent scope govern |
| Retrieval | No dedicated central retrieval architecture document yet | Create after review of the source V1.1 design and current retrieval decision baseline; do not embed retrieval implementation details into KB/PC/ProjC ownership docs |
| Implementation/write authority facts | AI-PM audit reports and current source/tests | Retain locally as evidence; central documents link to exact revisions and audit reports |

## 4. Reconciliation findings

### 4.1 Logical domains versus deployable services

The V1.1 KB/PC architecture establishes separate logical domain ownership, data models, governance and APIs. Its later service-form review rejects a merged `pc_kb` business domain and also rejects premature separate deployment/internal Web API; co-location in one process is allowed while preserving separate crates, schemas and API boundaries.

**Disposition:** Central documents should describe domain ownership first. Do not infer microservice deployment from the words “KB-Service” or “PC-Service”.

### 4.2 PC versus ProjC terminology

The legacy source corpus contains historical PC = Project Cognition usage. Later materials distinguish PC = Product Cognition and ProjC = Project Cognition. The central cognition baseline already records this transition.

**Disposition:** Keep original historical terms in source files; all new central documents use PC/ProjC unambiguously. Do not mechanically rename legacy schema/object names without code and migration evidence.

### 4.3 Formal knowledge and cognition confirmation

The Markdown knowledge-space V2 design says quality-gate success may automatically finalize many knowledge/decision revisions. That broad automatic-finalization rule conflicts with the current confirmed DR-C2 requirement that Formal Knowledge Confirmation and other protected formal approval/publication operations require an authorized human, with default-deny and no `auto_accept` bypass.

**Disposition:** The central DR-C2-compatible rule governs. AI may draft/propose and may maintain explicitly non-formal material within granted permissions; formal confirmation/publication remains a human action where protected.

### 4.4 KB → Platform → PC routing

The KB/PC V1.1 source records a three-step signal/routing/decision model: KB emits a cognition candidate signal, Platform determines routing/creates the relevant PC work, and PC decides whether a cognition change is valid. KB must not own the decision to trigger formal PC changes.

**Disposition:** This is compatible with separated authority domains and can be migrated into the central cognition architecture after exact event/API status is cross-checked against the central protocol/event registry.

### 4.5 PC-01B and ProjC implementation status

The PC-01B V1.2 document is a detailed data-model design with explicit review conditions. The ProjC addendum reports specific object types and implementation states, while the 2026-11-15 authority matrix reports legacy write paths and P0 authorization gaps.

**Disposition:** Keep these as distinct categories: approved logical product semantics, proposed/detailed schema design, and time-bounded source audit evidence. Revalidate audit findings against current source before converting them into current defects or implementation claims.

### 4.6 Retrieval design is a separate migration target

The V1.1 retrieval technical baseline contains unique design decisions about policy validation, independent ranking dimensions, evidence structures, cross-domain traversal, indexing and acceptance. It should not be collapsed into the cognition ownership model.

**Initial disposition (this review):** Create a separate central Retrieval Architecture Baseline after reviewing its decisions and code-reality corrections. Keep implementation-specific tsvector/index/provider facts tied to exact source/database evidence.

**Follow-up (2026-12-16):** The source technical baseline V1.1/V1.1a, code-reality review V1.0 and unified retrieval taskbook V1.0 were read through their material architecture and work-package sections at `Idevance/ai-pm@f040e94126f29132b48e8d1fde293a328c12ec42`. The reusable architecture has now been rewritten in [Cognition Retrieval Architecture Baseline V1](../../architecture/COGNITION-RETRIEVAL-ARCHITECTURE-BASELINE-V1.md). The rewrite preserves the PC/KB/S02 ownership split, corrects Requirement to the S02 domain, preserves separate relationship confirmation authorities, records the PostgreSQL FTS-not-BM25 correction, and keeps implementation/evaluation evidence source-bound.

**Remaining disposition:** `PARTIAL_MIGRATION`. Detailed RT/FUSION/ASSEMBLY mappings, SQL/Rust implementation specifics, current schema and migration verification, and current CI/test status remain source-local. The source taskbook's WP-5 completion and D-8 GATED statements are recorded as source claims, not freshly re-run evidence.

### 4.7 PC-01B and ProjC detailed-model follow-up

The seven PC-01B V1.2 split documents and the ProjC Object Registry Addendum V1.3 have now been reconciled against the current central Product-scoped PC boundary and later ProjC implementation evidence. See [PC-01B and ProjC Detailed Model Migration Review](AI-PM-PC-01B-PROJC-DETAILED-MODEL-MIGRATION-REVIEW-2026-12-16.md).

- PC-01B's Project-scoped `project_id` model is superseded for PC target ownership by Owner decision PC-PROD-01. Compatible aggregate principles are retained in the central Product-scoped PC Data Model V1; PC-01B's physical DDL/table/FK plan is not adopted as a Product-scoped implementation design.
- ProjC's Project-scoped taxonomy and authority model are rewritten in [ProjC Data Model and Governance Baseline V1](../../cognition/PROJC-DATA-MODEL-AND-GOVERNANCE-BASELINE-V1.md).
- The older ProjC audit claim of zero foreign keys and missing cognition-revision immutable protection is superseded by later migrations 0030/0035/0036/0037 and their dated implementation reports. This migration did not rerun tests or inspect production runtime.
- PC↔ProjC `implements` endpoint reconciliation remains open because PC has an Owner-approved Product scope while the ProjC source registry predates that scope transition.

## 4.8 CUT supersedes the legacy KB → Platform → PC routing assumption (2026-12-16)

The Owner-confirmed [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md) is newer than the 2026-11-08 KB/PC operation record and supersedes its cognition-routing assumption.

- The legacy record describes a repository-ingestion path: KB emits a cognition signal, Platform routes it, and PC evaluates the candidate. That path is not itself a CUT and may remain a separate ingestion workflow subject to its own current design review. It cannot be reused as the routing contract for a user-confirmed CUT. The record also uses the historical wording “PC (Product Cognition) = project cognition layer”; preserve that wording only as dated source evidence.
- Under CUT, AI-PM does not classify a cognition candidate into one target service. Every user-confirmed CUT is dispatched to KB, PC and ProjC. Each service independently decides whether the candidate belongs to its domain and whether to accept or discard it.
- AI-PM does not perform global cognition value classification, deduplication, merging or conflict resolution. Each cognition authority maintains its own Markdown/Git facts and governance.
- Existing repository-intake, KB analysis and cognition-signal behavior may remain a separate workflow and useful implementation evidence. Its current status and future relationship to CUT remain to be reviewed; it must not narrow or replace the three-service fan-out required for confirmed CUTs.
- CUT remains a Proposed protocol baseline with wire-level bindings TBD. This supersession is an architecture/documentation correction, not implementation authorization.

Current terminology is PC = Product Cognition and ProjC = Project Cognition. Historical source terminology is retained verbatim where needed for provenance.

## 5. Migration disposition

- **RETAIN_CENTRAL_BASELINE:** Existing central KB/PC/ProjC documents remain the canonical domain architecture destinations.
- **PARTIAL_MIGRATION:** KB/PC service architecture's logical ownership is reviewed. Its legacy KB→Platform→PC path is not the CUT routing contract: every confirmed CUT is broadcast to KB, PC and ProjC for independent decisions. The separate repository-ingestion path remains a distinct migration/review item; older event/API and implementation details remain historical evidence and require reconciliation before reuse.
- **CONFLICT_BLOCKED:** Markdown Knowledge Space V2 automatic formal finalization; reconcile with DR-C2 before any central rewrite.
- **PARTIAL_MIGRATION:** Retrieval technical design, code-reality review and taskbook; core architecture is centralized, detailed implementation/evaluation evidence remains local.
- **PARTIAL_MIGRATION:** PC-01B V1.2 (compatible logical principles centralized; Project-scoped PC schema assumptions superseded by PC-PROD-01) and ProjC registry/model (core domain baseline centralized; detailed DDL, test evidence and O-01…O-09 ledger remain local). See [detailed-model migration review](AI-PM-PC-01B-PROJC-DETAILED-MODEL-MIGRATION-REVIEW-2026-12-16.md).
- **RETAIN_LOCAL_IMPLEMENTATION:** authority matrices, schema inventories, migrations, test results and code call-site evidence remain in AI-PM as implementation evidence.
- **NOT_REVIEWED:** remaining knowledge-services and product-cognition documents, all PC-01A implementation packages and the remaining audit/scenario families.

No source code, schema, migration, tests, CI, service deployment or PR was changed or executed by this review.
