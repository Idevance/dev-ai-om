# DEV-REVIEW-083 — Cognition Explorer 读取聚合与身份传播独立评审请求

- Review ID: DEV-REVIEW-083
- 日期：2026-12-23
- 状态：**READY FOR INDEPENDENT REVIEW — reviewer assignment pending**
- Type: Independent architecture / security / integration-boundary review
- Parent Task: DEV-TASK-122
- Exact target: [Cognition Explorer V1 读取聚合与身份传播候选 V0.1](../../设计/Cognition-Explorer-V1-读取聚合与身份传播候选-V0.1.md), blob 58dc2058dbf3314c4c6404eb29fb8b915430fef3
- Consumer baseline: Cognition Explorer D1 V0.2 @ blob 3ed4e5713b4060f16e76492e1b73c813d90eddd1 (Owner accepted logical boundary)
- Access decision: IV-ACCESS-001 (Owner decision; Product membership + associated Project access rule)
- Requested reviewer: genuinely independent reviewer with architecture/security integration expertise; not the candidate author or a participant in its design authorship

## 1. Objective

Independently assess the proposed AI-PM backend read-composition/BFF placement, provider-owned authorization and identity propagation, partial availability, provenance retention, caching boundaries and source-code audit conclusions.

The target is a DRAFT recommendation. The reviewer must distinguish facts proven by current source from proposed architecture and Owner-controlled decisions. Do not treat the recommendation as accepted or implementation-authorized.

## 2. Mandatory inputs and source baselines

1. IV-COG-REWRITE-001 and Cognition Explorer D1 V0.2 @ blob 3ed4e5713b4060f16e76492e1b73c813d90eddd1.
2. KB V1 read contract candidate @ blob d440e3e09c43737ccb30e6ba302ec8f584458226.
3. ProjC V1 read contract candidate @ blob 4689b52ad2c64f1b94ac1f7181b629c19a1c87c7.
4. DEV-DECISION-015 @ blob 8122b405b130209963586a1a7892871b0fad9989.
5. IV-ACCESS-001 Owner decision and current ai-pm AGENTS/source.
6. Idevance/congition main @ 4cfb019dc68e16a24d22d857da4e26b599bd5d46.
7. Idevance/ai-pm master @ 277ff0b1922eb575d683e40dbe50e9477ebc1f26.
8. Idevance/ai-pm-frontend main @ 2d0967860f4d5982a134b0fac0f8cae438e243ff.
9. Exact source evidence referenced in the candidate: pm_cognition.rs @ 5cb53c95e0fa69f2ec2549afd4117f1cf4a7b81d; support.rs @ e37d4d83c0b9f748cf3c786456dca9daddf931e0; frontend cognition client @ 7be5aae6dd492184e3cf2287966845d15c26f768; legacy CognitionPage @ 940fefeeb23873b200ce689d8f000dad42c073e0; congition pc-catalog lib.rs @ a31989134f456b294a13bca7e4d959927579dde0.

10. DEV-TASK-126 authorization update: the Task is **Activated** (Owner 2026-12-23), but its implementation PRs #81 and #83 remain OPEN / not merged. Current observed heads are #81 `37fbe0f0f4af53e95cd8559c92e7c91979fea28e` and #83 `2a9ea04336b320e1384ebc6ac2ea410faf246a04`; the target main baseline is `277ff0b1922eb575d683e40dbe50e9477ebc1f26`. Review the candidate's corrected distinction between policy acceptance, active implementation work and verified mainline runtime behavior. This Goal-chat task does not authorize Explorer BFF/provider implementation.

If current heads have moved, disclose the delta and determine whether the source facts remain valid. Do not silently change the exact target blob.

## 3. Review questions

### A. Aggregation placement
- Does AI-PM backend composition preserve the three provider authorities and avoid a fourth authority?
- Is the proposed pm-api / pm-application / pm-infrastructure split consistent with actual repository architecture?
- Are alternatives (frontend fan-out and shared congition aggregator) fairly evaluated?
- Is the recommendation properly marked as an Owner decision rather than an accepted design?

### B. Identity and authorization
- Does the proposed flow use authenticated server-derived principal context rather than caller-supplied actor/scope fields?
- Does every provider independently validate Tenant and its own Product/Project/KB scope?
- Is IV-ACCESS-001 correctly represented for Product-scoped associated Project access, without an extra Project membership requirement?
- Does the candidate distinguish policy documentation from runtime implementation, including the current support.rs project visibility gap?
- Does it preserve DEV-TASK-120 P3-04 deferral for machine identity / Team-level credentials?

### C. Partial availability and provenance
- Are complete / partial / unavailable / unknown states safely defined?
- Does one provider failure preserve other successful provider results without falsely declaring global success?
- Are exact source identity/revision and provider update time kept separate from aggregation refresh time?
- Are unauthorized/missing endpoints protected from leakage through relationship metadata, counts, filters, pagination, cache or error differences?

### D. Caching and Protocol
- Is the no-shared-cache V1 recommendation proportionate?
- Are cache keys and invalidation requirements sufficient if caching is later introduced?
- Are cross-service calls correctly gated on provider-owned Protocol definitions?
- Does the candidate avoid inventing token, DTO, route, error, retry or pagination fields?

### E. Source audit accuracy
- Is pc-catalog correctly described as a PC content-model library, not a PC service/API?
- Are legacy pm_cognition routes and the current frontend CognitionPage correctly excluded as a mutable, older Project Cognition flow?
- Does the source audit accurately distinguish current code from policy documents and future service contracts?

## 4. Required output

1. Exact target blob and source revisions.
2. Verdict: PASS / PASS WITH CONDITIONS / CHANGES REQUIRED.
3. Independence declaration; author/participant review must be marked NOT INDEPENDENT.
4. Findings with severity, exact section and evidence.
5. Fixed architecture/access consistency matrix.
6. Owner decisions and protocol details that must remain open.
7. Explicit statement that no code/API/schema/protocol/deployment operation was performed.

## 5. Review boundary

- Do not modify the candidate or implementation repositories.
- Do not implement BFF, provider clients, identity tokens, routes or DTOs.
- Do not claim IV-ACCESS-001 runtime enforcement is complete.
- Do not approve machine-credential expansion.
- No implementation, protocol freeze, merge, release or deployment is authorized.

