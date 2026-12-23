# DEV-REVIEW-082 — ProjC V1 服务读取契约独立评审请求

- Review ID: DEV-REVIEW-082
- 日期：2026-12-23
- 状态：**READY FOR INDEPENDENT REVIEW — reviewer assignment pending**
- Type: Independent domain/service read-contract review
- Parent Task: DEV-TASK-122
- Exact target: [ProjC V1 服务读取契约候选 V0.1](../../认知/ProjC-V1-服务读取契约候选-V0.1.md), blob 4689b52ad2c64f1b94ac1f7181b629c19a1c87c7
- Governing Owner decision: DEV-DECISION-015 @ blob 8122b405b130209963586a1a7892871b0fad9989
- Relationship sub-contract: ProjC 技术关系逻辑与读取契约 V0.1 @ blob aad3865cf686e16ce208663f872fccb8dbf9b1e5
- Explorer consumer baseline: Cognition Explorer D1 V0.2 @ blob 3ed4e5713b4060f16e76492e1b73c813d90eddd1 (Owner accepted logical boundary)
- Source baseline: Idevance/congition/main@4cfb019dc68e16a24d22d857da4e26b599bd5d46
- Requested reviewer: genuinely independent reviewer, not the candidate author and not a participant in its design authorship

## 1. Objective

Determine whether the ProjC V1 logical read contract preserves ProjC authority, the Owner-confirmed DomainObject boundary, provider-side authorization and exact provenance, and whether it correctly keeps unresolved ProjC service-design decisions open.

This is not the full ProjC V1 service design. The Owner has not yet separately established/activated that full service-design Task. This review must not turn this read-contract candidate into a substitute for that Task.

## 2. Mandatory inputs

1. IV-COG-REWRITE-001 Owner-confirmed architecture baseline.
2. DEV-DECISION-015 D15-1…D15-8 @ blob 8122b405b130209963586a1a7892871b0fad9989.
3. ProjC V1 service design input candidate @ blob 53e3b089b14c35b40f95451da0e50a7e87fe304a (DRAFT).
4. ProjC data model/governance baseline V1 @ blob 1a58e5bf2bdf75b5549b431b80f02c54817da1b8 (historical evidence only; not a migration template).
5. ProjC relationship logical read contract @ blob aad3865cf686e16ce208663f872fccb8dbf9b1e5 (DRAFT; R-01…R-11 remain open).
6. Cognition Explorer D1 V0.2 @ blob 3ed4e5713b4060f16e76492e1b73c813d90eddd1 and Owner acceptance record @ blob e43bd044feba7272a75f963424089730a3199de7.
7. DEV-TASK-122 exact current task.
8. Idevance/congition current README/AGENTS and main @ 4cfb019dc68e16a24d22d857da4e26b599bd5d46. Inspect pc-catalog and cognition-fs boundaries; neither is a ProjC service or provider API.

## 3. Review questions

### A. Domain authority and identity
- Is technical DomainObject identity/definition/revision uniquely owned by ProjC?
- Is PC limited to typed references and product-use semantics, with no copied ProjC definitions?
- Are Project/Repository scope and canonical identity distinct from display names, paths and database row IDs?
- Is cross-Project deduplication prevented unless ProjC proves stable identity?

### B. Read capabilities
- Are Project/Repository discovery, technical object discovery, object detail, relationship read and Git provenance logically defined without freezing physical DTOs?
- Is provider inventory clearly separated from Explorer/Goal-chat membership?
- Does the contract avoid treating inventory, Subject activation, CUT or Product–Project association as automatic membership?
- Are current/historical revisions and unknown/not-supplied semantics accurate?

### C. Relationships and endpoint security
- Does the provider contract align with P1-02's relation identity, kind-definition revision, direction, multiplicity and aggregation/composition semantics?
- Are provider endpoint visibility and consumer membership separate gates?
- Does the default whole-relationship hiding rule prevent leakage through counts, search, filters, pagination, cache and error differences?
- Are PC endpoints independently resolved/authorized by PC, with no copied PC content?
- Are O-01/O-02/O-07/O-09 and R-01…R-11 accurately preserved as open or partially decided, without claiming closure?

### D. Access control
- Does ProjC enforce Project/Repository scope at the provider boundary?
- Does the contract correctly apply IV-ACCESS-001 in Product-scoped contexts: Product membership + valid Product–Project association is sufficient, with no extra Project membership gate?
- Does it avoid granting access to Projects not associated with the active Product?
- Does it avoid broad machine identity / Team credential relaxation?

### E. Source and implementation boundaries
- Are legacy ProjC tables/API treated only as historical evidence?
- Is pc-catalog correctly identified as a PC content-model library, not ProjC/PC service implementation?
- Does the candidate avoid freezing protocol, route, DTO, schema, database, deployment or migration details?
- Does it avoid creating a fourth cognition authority or shared domain model?

## 4. Required output

1. Exact target and all governing source revisions.
2. Verdict: PASS / PASS WITH CONDITIONS / CHANGES REQUIRED.
3. Independence declaration; author/participant review must be marked NOT INDEPENDENT.
4. Findings with severity, exact section, evidence and disposition.
5. Decision/open-item matrix for D15 and R-01…R-11.
6. Explicit confirmation that the review does not authorize service implementation, API/schema freeze, migration or deployment.

## 5. Review boundary

- Do not modify the target or implementation repositories.
- Do not create ProjC object types/kinds or settle O-01…O-09 on behalf of the Owner.
- Do not treat the candidate as the full ProjC V1 service design.
- No implementation, protocol freeze, database, schema, migration, CUT or deployment is authorized.

