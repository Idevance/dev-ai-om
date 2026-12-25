# DEV-DECISION-140 — V0.15 Alpha 设计基线 Owner Acceptance

- Decision date: 2026-12-25
- Decision owner: Product Owner (explicit instruction in ChatGPT conversation on 2026-12-25: “go” in response to the explicit request to accept V0.15 as the Alpha design baseline and proceed to implementation planning).
- Decision type: Product / domain design baseline acceptance.
- Accepted candidate: [Product-owned WorkPackage — Alpha 收敛设计候选 V0.15](../设计/Product-owned-WorkPackage领域与持久化修订候选-V0.15-Alpha.md)
- Exact accepted candidate blob: `d4489ad061da89bac3bccd18d1827322f0705107`
- Review evidence: [V0.15 Alpha bounded review](../开发/评审/DEV-REVIEW-140-V0.15-Alpha有界复审报告-2026-12-25.md) — PASS WITH CONDITIONS (0 Critical / 0 Major / 2 Minor / 2 Observation).

## 1. Decision

**ACCEPTED AS THE DEV-TASK-140 ALPHA DESIGN BASELINE — WITH CONDITIONS.**

The Product Owner accepts the exact V0.15 candidate blob above as the governing Alpha domain/design baseline for subsequent implementation planning. V0.14 is superseded as the proposed Alpha baseline; earlier versions remain historical governance evidence.

This acceptance confirms the product direction and domain rules, including:
- Product-owned WorkPackage and the separation between Task business Owner and optional Project execution context;
- Product–Project N:M association and link-withdrawal semantics (future bindings blocked; existing Task bindings retained; Project authorization independently enforced);
- exact-Task-Revision Product Acceptance by an authenticated human Product Member;
- no requirement to retain historical application business data while the product has no users and remains under development; controlled destructive reset or fresh bootstrap is allowed;
- no legacy business-data compatibility, historical backfill, dual-read or dual-write requirement.

## 2. Conditions carried into implementation planning

The following are conditions on the implementation design and its evidence, not reasons to retain historical business data or reopen the accepted domain direction:

1. Add an explicit four-part Product–Project link-withdrawal test: new binding rejected; existing Task keeps its Project; withdrawal alone does not unbind/suspend it; every subsequent Project operation independently enforces Project authorization.
2. Clarify that excluding a platform-wide/generalized “full cutover program” does not waive the bounded Alpha reset/cutover plan.
3. Resolve V0.15 §11 deliverables in the focused implementation design against a refreshed ai-pm source HEAD: touched-surface table/API/consumer matrix; stable Product/WorkPackage projection identity; minimum Evidence fields and source authorization; fresh-bootstrap vs destructive-reset selection and exact reset/recovery/validation procedure; IV-ACCESS-001 role/action mapping; proof that all Alpha execution entry points reject unbound Product-owned Tasks.
4. Preserve the bounded scope. Do not restart the 425-file full-repository census unless a concrete affected surface requires it.

The review was a same-assistant consistency review, not an independent external review. This limitation is recorded transparently; it is not silently relabeled as independent evidence. Any separately required external review remains a distinct quality gate and must be completed before implementation authorization if the governance process requires it.

## 3. Authorization boundary

This decision authorizes:
- treating the exact V0.15 candidate blob as the accepted Alpha design baseline;
- preparing the focused implementation design, change-surface matrix, migration/reset plan, test plan and implementation authorization proposal.

This decision does **not** authorize:
- changing `Idevance/ai-pm` source code, SQL/DDL, Schema, migrations, API, tests or runtime data;
- executing destructive reset, database bootstrap, backfill, deployment or release;
- creating implementation PRs or merging implementation;
- treating unresolved §11 implementation-design deliverables as already satisfied.

Implementation requires a separate explicit Owner authorization after the focused implementation plan and required review gates are ready.

## 4. No-history-retention rule reaffirmed

The Owner's development-stage constraint remains controlling: there are no real users and the product is still under development. No historical application business data needs to be retained. Fresh initialization or controlled destructive reset is acceptable. This does not permit rewriting already-applied migration history or deleting governance decisions, review reports, Git history or required deployment/audit evidence.

## 5. Status

- V0.15 exact candidate blob: **OWNER-ACCEPTED AS ALPHA DESIGN BASELINE WITH CONDITIONS**.
- Implementation planning: **AUTHORIZED**.
- Implementation / schema / migration / API / test changes: **NOT AUTHORIZED**.
- Destructive reset / bootstrap execution / deployment / release: **NOT AUTHORIZED**.
