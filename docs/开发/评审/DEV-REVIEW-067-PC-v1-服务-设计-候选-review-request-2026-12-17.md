# DEV-REVIEW-067 — PC V1 Service Design Candidate Review Request

- Review ID: `DEV-REVIEW-067`
- Type: **Independent architecture/design review**
- Status: **REQUEST PACKAGE READY — review not yet performed**
- Parent Task: [DEV-TASK-067](../tasks/DEV-TASK-067-product-cognition-v1-service-design.md)
- Exact review target: [PC V1 Service Design Candidate](../../cognition/PC-V1-SERVICE-DESIGN-CANDIDATE-2026-12-17.md), commit `e7aa14b295e3f70615fc99a2dabf29344ae0d6bb`
- Governing architecture: [IV-COG-REWRITE-001](../../cognition/KB-PC-PROJC-INDEPENDENT-REWRITE-ARCHITECTURE-BASELINE-V1.md)
- Reconciliation decision: [IV-COG-REWRITE-002](../decisions/IV-COG-REWRITE-002-DEV-TASK-066-PR64-RECONCILIATION-2026-12-17.md)
- Implementation source baseline: `Idevance/congition/main@fe8f7001337ae21cdddd2f89ca8a82a86fb49002`
- Requested reviewer: **Genuinely independent reviewer; not the candidate author**

## 1. Review objective

Determine whether the PC V1 service-design candidate is internally coherent, consistent with the governing Owner-confirmed architecture and sufficiently precise to proceed to Owner decision closure. This is a design review only.

Do not implement, modify the candidate, change code, create schema/API/migrations, select a database or modify any repository other than the review record under the reviewer's separate authorization.

## 2. Mandatory governing inputs

Read and review these exact central documents:

1. [IV-COG-REWRITE-001 — KB / PC / ProjC Independent Rewrite Architecture Baseline V1](../../cognition/KB-PC-PROJC-INDEPENDENT-REWRITE-ARCHITECTURE-BASELINE-V1.md)
2. [IV-COG-REWRITE-002 — DEV-TASK-066 / PR #64 Reconciliation](../decisions/IV-COG-REWRITE-002-DEV-TASK-066-PR64-RECONCILIATION-2026-12-17.md)
3. [Product PC Logical Model and DomainRef Contract V1 — WP-0](../../designs/PRODUCT-PC-LOGICAL-MODEL-AND-DOMAINREF-CONTRACT-V1-2026-12-16.md)
4. [Product Cognition domain record](../../cognition/product-cognition.md)
5. [Product-scoped PC Data Model V1](../../designs/PRODUCT-SCOPED-PC-DATA-MODEL-V1.md) — historical/candidate input only
6. [Product-scoped PC Governance and Approval V1](../../designs/PC-PROD-GOVERNANCE-AND-APPROVAL-V1.md)
7. [PC-PROD Context and Reference Contract V1](../../designs/PC-PROD-CONTEXT-AND-REFERENCE-CONTRACT-V1.md)
8. [CUT Protocol Baseline V1](../../protocol/CUT-PROTOCOL-BASELINE-V1.md)
9. `Idevance/congition/README.md` and `AGENTS.md` at the pinned source baseline.

PR #64 / Migration 0068 may be consulted only as historical evidence. Do not treat `pcprod.*`, PostgreSQL, SQLx, or its 19-table inventory as a required design.

## 3. Review questions

### A. Authority and scope

- Does the candidate preserve PC as Product Cognition and ProjC as Project/repository technical cognition?
- Does it preserve Product scope `(tenant_id, product_id)`, avoid an anchor Project and avoid per-Project PC overlays?
- Are Requirements, Design/ADR, Task/Delivery, KB and ProjC boundaries correctly separated?
- Does it preserve the ProjC-owned `implements` assertion and avoid making PC a second owner of implementation facts?

### B. Canonical content and Git

- Is Markdown + Git consistently the sole canonical PC content/history authority?
- Does the candidate avoid database/Git dual-primary writes?
- Are object identity, revision identity, exact commit provenance, renames/moves and historical references sufficiently addressed?
- Is the candidate file layout viable for multiple Products, stable identity, human navigation and future growth?
- Does the complete Product version manifest provide a credible proof of exact publication membership?

### C. Proposal and governance

- Does the proposal → immutable human decision → publication sequence preserve the WP-0 logical invariants?
- Is the expected Product version/hash anchor sufficient to prevent stale or mutated proposal publication?
- Does the candidate correctly apply owning-Team human authority, one-human confirmation and author self-confirmation?
- Are AI/service identities denied protected approve/reject/publish authority without relying on caller-supplied actor fields?
- Does it keep approval distinct from publication?

### D. Persistence and retrieval

- Are the Git-only and Git-plus-rebuildable-projection options compared fairly?
- Does the database option remain supporting/rebuildable and never authoritative for content or publication?
- Is the candidate appropriately cautious about selecting a database or search engine?
- Are index freshness, rebuild, stale projection behavior and exact-revision retrieval adequately covered?

### E. CUT and operational recovery

- Is PC's independent CUT decision consistent with CUT V1?
- Does `accepted` require a canonical Git commit before callback?
- Are idempotency, writer serialization, commit failure, push failure and remote divergence addressed without adding a global cognition authority?
- Does the candidate avoid changing or expanding the shared cognition-fs component's authority?

### F. Legacy evidence and implementation boundary

- Are PR #64 / WP1-A findings reused only as candidate semantic evidence?
- Is the `canonical_path` duplication treated as a historical defect rather than a required field?
- Does the candidate avoid direct DDL/schema/API/runtime porting?
- Are all genuinely open choices clearly marked rather than silently frozen?

## 4. Required review method

- Pin the exact review target commit and all governing source revisions.
- Distinguish a direct contradiction with a fixed Owner decision from a design weakness, missing detail or optional improvement.
- Cite the exact candidate section and exact governing source section for every material finding.
- Do not introduce new requirements mid-review. If a new requirement is discovered, label it as a proposed baseline change for Owner disposition.
- Review the whole candidate, not only the persistence section.
- Do not modify the candidate or implementation repository.

## 5. Required report format

1. Exact review target and source revisions.
2. Verdict: **PASS**, **PASS WITH FOLLOW-UP**, or **CHANGES REQUIRED**.
3. Findings table with severity, exact section, evidence, rationale and required disposition.
4. Fixed-decision consistency matrix.
5. Open decisions that must remain Owner-controlled.
6. Any residual risk or unresolved question.
7. Explicit statement that no code/schema/API/database/deployment operation was performed.

A PASS does not authorize implementation, database selection, schema creation, API work, migration, deployment or merge. Those require separate Owner decisions and a separate implementation Task.
