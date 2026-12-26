# DEV-TASK-169 — Result Archive

**Status:** In Progress / Authorized — architecture design remediation and governance documentation only  
**Governance:** [DEV-TASK-169](../../docs/开发/任务/DEV-TASK-169-React前端架构独立评审整改.md) · [Issue #58](https://github.com/Idevance/dev-ai-om/issues/58)  
**Parent:** [DEV-TASK-165 / Issue #54](https://github.com/Idevance/dev-ai-om/issues/54)

## Scope

This Task addresses the independent architecture review findings for DEV-TASK-165 within a bounded design-only authorization:
- R-01: Goal-chat structured response contract.
- R-03: Product / Project routing and context model.
- R-06: i18n and light/dark theme architecture.
- R-07…R-20: disposition and evidence tracking.

**OD-01 is DECIDED — A (2026-12-26); OD-02…OD-04 remain PENDING** (R-04, R-05, R-15). No implementation repository changes, implementation branches/PRs, merge, release, deployment, or Vue retirement are authorized.

## Deliverables

First-pass design remediation artifacts have been delivered. They are candidates pending independent review; no Owner acceptance or implementation authority is implied.

| Artifact | Purpose | Status |
|---|---|---|
| Task contract | Scope, authorization, acceptance and verification baseline | Created |
| Source baseline & finding reconciliation | Pinned repository/decision/source evidence and dispositions | Delivered — V0.1 |
| React Frontend Architecture | Integrated architecture remediation | Delivered — V0.2 candidate |
| Goal-chat structured response contract | R-01 source-derived payload, validation and action mapping | Delivered — V0.2 candidate |
| Product / Project routing architecture | R-03 URL context, D25/D26, route migration | Delivered — V0.2 candidate |
| i18n / theme architecture | R-06 localization and theme proposal | Delivered — V0.1 candidate |
| AI Interaction Runtime | R-01/R-14 correction; R-02 aligned to Owner decision OD-01=A | Delivered — V0.2 candidate |
| R-07…R-20 remediation matrix | Dispositions, evidence, risks and Owner dependencies | Delivered — V0.1 candidate |
| Independent targeted re-review brief | Independent reviewer scope and acceptance firewall | Delivered — V0.1; review not yet run |

## Evidence

- Owner authorization: current conversation, 2026-12-26.
- Parent independent review: [Report V0.1](../DEV-TASK-165/INDEPENDENT-ARCHITECTURE-REVIEW-REPORT-V0.1.md).
- Owner decisions: [Owner Decision Record V0.1](../DEV-TASK-165/OWNER-DECISION-RECORD-V0.1.md).
- Governance issue: [#58](https://github.com/Idevance/dev-ai-om/issues/58).

No source implementation or runtime test evidence is claimed.


## Exact candidate commits

| Artifact | Commit |
|---|---|
| Source Baseline & Finding Reconciliation V0.1 | b0b3e4acc7176c2f7590b2339ee996883901284b |
| Goal-chat Structured Response Contract V0.2 | 84c3c2734886bd0d15543d00e2eeb49d1812a0e4 |
| Product / Project Routing Architecture V0.2 | c3e666c526ee4b5f1b3efd12befee40c54a0a203 |
| i18n & Theme Architecture Decision V0.1 | 917c5016cff6480377346ec326f7d23fb40a575b |
| R-07…R-20 Remediation Matrix V0.1 | ef8df5047e0943f1d5f550e512c2409648704244 |
| AI Interaction Runtime Design V0.2 | 9c0fdf6b0814358b96c83e4b0bc1573ea9f10857 |
| React Frontend Architecture Design V0.2 | daf5d106b6e7b17c44872fe3f88f6ececc86f8a3 |
| Independent Targeted Review Brief V0.1 | f3884c7878aa9f2941d2134042a5351f7a680650 |

## Current gate

**In Progress / Authorized.** First-pass candidate delivered; independent review not yet run. OD-01=A (Owner decision, 2026-12-26); OD-02…OD-04 remain PENDING. No source implementation, runtime test, build, merge or deployment evidence is claimed.


## Independent review target pin

- Repository: `Idevance/dev-ai-om`
- Branch: `main`
- Exact review target commit: `ad25e501e3e1f44c4c2b486c92f357fb468abe90`
- Current source refs rechecked at handoff:
  - `Idevance/ai-pm/master@a226774d64a5c0af5de09beeec98c89343aa85c7`
  - `Idevance/ai-pm-frontend/main@0d314bfbf97491f30b6f740fa915785c638d4109`
  - `Idevance/frontend/main@1943af3de255cc8d052484d6cfa2ec4a38880a7e`
- Exact candidate blob SHAs at the review target:

| Artifact | Blob SHA |
|---|---|
| REACT-FRONTEND-ARCHITECTURE-DESIGN-V0.2.md | 41b12846e977e3d160b5e81d7a7c99adfb6e33d7 |
| AI-INTERACTION-RUNTIME-DESIGN-V0.2.md | 83e6f69a8be7e15d71ad567292d1eb7b1a2752ae |
| GOAL-CHAT-STRUCTURED-RESPONSE-CONTRACT-V0.2.md | bc2dffdfc1b6c4b7984579096ab0f0aea36aed09 |
| PRODUCT-PROJECT-ROUTING-ARCHITECTURE-V0.2.md | 53848156b57280aa60e0a8eee743416fd68f91c7 |
| I18N-THEME-ARCHITECTURE-DECISION-V0.1.md | 41be9bd788028c24d8b11aee5ff9b482827f092f |
| R-07-R-20-REMEDIATION-MATRIX-V0.1.md | 496e9edec8e6e9253eab3a10c2b75aded5ad3ed4 |
| SOURCE-BASELINE-AND-FINDING-RECONCILIATION-V0.1.md | 7fc4a263812ce292f26a8f88c3f86c2b12218561 |
| INDEPENDENT-TARGETED-REVIEW-BRIEF-V0.1.md | 31117fc9eaee445994c74a45ae8ed3a346adede6 |

Review brief: [Independent Targeted Re-Review V0.1](INDEPENDENT-TARGETED-REVIEW-BRIEF-V0.1.md)

## Current status

**In Review / Authorized (design and governance documentation only).** Waiting for an independent reviewer. No implementation repository has been modified; no build/test result is claimed.


## Owner decision update — OD-01

Owner formally decided **Option A** on 2026-12-26: accept REST-first Alpha degradation and use conditional polling of the existing message read endpoint. The Owner Decision Record is authoritative. OD-02, OD-03 and OD-04 remain PENDING.

The architecture V0.2, runtime V0.2 and independent review brief were aligned to this decision. This does not authorize implementation, backend changes, deployment or Connected Alpha release.

## Updated review target

The original review target was superseded by this decision-alignment update. Reviewer must use the final commit and exact blobs recorded below, not the earlier `ad25e501...` target.
