# DEV-PLAN-008 — Design Batch 001 Task Graph and Dispatch Boundaries

- Status: **Proposed execution schedule**
- Parent: DEV-PLAN-007
- Created: 2026-12-09
- Scope: DEV-TASK-027, 030–038
- Authority: Owner direction to prepare a large, dependency-checked Task portfolio before the next implementation batch
- This plan registers and sequences design work. It does not activate Proposed Tasks or authorize implementation/merge/release.

## 1. Purpose

Translate the design-first operating plan into a concrete task graph. Existing approved documents remain inputs; Tasks close gaps and reconcile them rather than duplicate them.

## 2. Task graph

```mermaid
flowchart TD
  T038[DEV-TASK-038 Team-wide collaboration parent implementation]
  T030[DEV-TASK-030 Team collaboration security follow-up]
  T027[DEV-TASK-027 Domain and Outbox audit closure]
  T031[DEV-TASK-031 Domain Object target model]
  T032[DEV-TASK-032 WorkPackage readiness]
  T033[DEV-TASK-033 Product Cognition design]
  T034[DEV-TASK-034 Project Cognition design]
  T035[DEV-TASK-035 KB authority and sharing design]
  T036[DEV-TASK-036 Cross-repository contracts]
  T037[DEV-TASK-037 AI Collaboration workflow]
  T038 --> T030
  T030 --> T031
  T027 --> T031
  T031 --> T032
  T031 --> T033
  T031 --> T034
  T031 --> T035
  T027 --> T032
  T027 --> T034
  T027 --> T035
  T031 --> T037
  T032 --> T037
  T036 --> T037
```

## 3. Dispatch batches

### Batch A — Existing evidence closure

| Task | Mode | Write scope | Exit gate |
|---|---|---|---|
| DEV-TASK-038 | In Progress / authorized parent implementation | ai-pm PR #55 on `feat/team-wide-collaboration-greenfield`; preserve its existing history | Exact-head implementation evidence and independent review; security follow-up must be accepted before merge recommendation |
| DEV-TASK-030 | In Review / Authorized | ai-pm PR #57 `fix/team-collab-security-boundary-closure`, exact HEAD `55bc74783afd0b83216860ce86623d8f46313900`, based on PR #55 HEAD `f4c566b58ae984db8127e08d4e3b7b60a6552f1a` | Independent exact-head review; no unresolved P0/P1; Owner acceptance and separate merge authorization |
| DEV-TASK-027 | In Progress / Authorized audit; read-only in implementation repos | dev-ai-om audit documents only; source repositories pinned/read-only | schema/type/write-path/authority reconciliation; REST/MCP/event DTO matrix; Outbox runtime replay/unknown-version evidence; independent inventory review |

DEV-TASK-038's parent implementation record and DEV-TASK-027's pinned read-only audit are the current Batch A work. DEV-TASK-030 implementation and local validation have been submitted on the isolated follow-up branch and are now In Review / Authorized. Its source edits remain isolated from PR #55 history; the next gate is independent exact-head review, and it must not edit DEV-TASK-027's audit files. DEV-TASK-027 must pin the source SHA it audits and disclose drift from the Team security branch.

### Batch B — Canonical domain model

| Task | Mode | Dependencies | Write scope |
|---|---|---|---|
| DEV-TASK-031 | Proposed / inactive | Batch A accepted | One canonical Domain Object model, glossary, authority and relationship matrices |

DEV-TASK-031 is the integration owner for shared domain semantics. It reconciles, but does not silently override, Owner-approved decisions. Downstream design Tasks submit semantic changes as explicit proposals.

### Batch C — Parallel domain design packages

These may run in parallel after DEV-TASK-031 is accepted. Each owns its own design artifacts and must not edit another Task's canonical documents.

| Task | Design domain | Main predecessor |
|---|---|---|
| DEV-TASK-032 | WorkPackage physical/service implementation readiness | DEV-TASK-031 + DEV-TASK-027 |
| DEV-TASK-033 | Product Cognition Product-scope model | DEV-TASK-031 |
| DEV-TASK-034 | Project Cognition model and bootstrap/read-model/recovery design | DEV-TASK-031 + DEV-TASK-027 |
| DEV-TASK-035 | KB content authority, publication, Team sharing and retrieval | DEV-TASK-031 + DEV-TASK-030 + DEV-TASK-027 |
| DEV-TASK-036 | ai-pm / SEM / Runner / Artifact / MCP contracts | refreshed DEV-TASK-002/003/004/006 and accepted Domain Object boundaries |

DEV-TASK-036 is read-only across implementation repositories. SEM PR #28 stacked-base semantics and Runner PR #35 acceptance gates must be preserved. No protocol freeze, SDK publication or PR merge is included.

### Batch D — Unified AI collaboration workflow

| Task | Mode | Dependencies |
|---|---|---|
| DEV-TASK-037 | Proposed / inactive | DEV-TASK-031 + DEV-TASK-032 + DEV-TASK-036 |

This Task consumes frozen domain and protocol contracts. It must not create a duplicate Task, TaskExecution or execution DAG model.

## 4. Conflict and write-scope ledger

| Conflict domain | Single owner | Other Tasks |
|---|---|---|
| Team-wide collaboration parent implementation | DEV-TASK-038 | Preserve PR #55 history; follow-up changes stay isolated |
| Team security follow-up (F1–F3, V1–V2) | DEV-TASK-030 | Separate authorized branch; no edits to PR #55 history |
| Domain Object semantic baseline | DEV-TASK-031 | Submit change proposals; no concurrent canonical edits |
| WorkPackage physical model and migration plan | DEV-TASK-032 | Consume frozen design; no independent migration allocation |
| PC canonical design | DEV-TASK-033 | ProjC/KB may reference typed contracts only |
| ProjC canonical design | DEV-TASK-034 | PC/KB may reference typed contracts only |
| KB canonical design | DEV-TASK-035 | PC/ProjC may reference typed contracts only |
| Cross-repository contract matrix | DEV-TASK-036 | Domain owners review their own contract rows |
| AI Collaboration workflow | DEV-TASK-037 | Consume upstream contracts; no upstream document rewrites |

All implementation migrations across Team, WorkPackage, PC, ProjC and KB remain under one integration owner and a single reconciled migration sequence. The design Tasks may propose ownership and order but may not allocate live migration numbers independently.

## 5. Reuse and no-duplication rules

- DEV-PLAN-002–006 remain the WorkPackage design inputs; DEV-TASK-032 reconciles them, it does not replace them with a second competing model.
- DEV-TASK-028 remains Proposed/inactive. DEV-TASK-034 produces a readiness design only; it does not reactivate implementation.
- PC, ProjC and KB remain separate bounded contexts. Similar draft/revision mechanics do not imply shared business objects or approval authority.
- Existing eight Response Envelope types remain the AI Collaboration contract baseline.
- MCP remains a communication interface, not an execution runtime.
- Existing PRs and stacked branches are execution evidence, not automatic authorization to merge.

## 6. Batch completion criteria

1. Batch A tasks have accepted evidence and independent review.
2. DEV-TASK-031 has an approved semantic baseline and explicit unresolved-decision register.
3. Batch C packages are internally consistent and independently reviewed.
4. DEV-TASK-037 is aligned with the accepted domain and protocol contracts.
5. A final implementation Task graph identifies disjoint write scopes, migration integration ownership, exact acceptance criteria and required Owner activations.
6. No implementation Task is activated merely because its design Task is complete.

## 7. Current dispatch recommendation

Continue reconciling DEV-TASK-038's submitted PR #55 and DEV-TASK-027's pinned read-only audit. DEV-TASK-030 is In Review / Authorized on PR #57; proceed with independent exact-head review before any merge recommendation. Prepare DEV-TASK-036 as a read-only baseline refresh only if it does not overlap DEV-TASK-027's audit files. Keep DEV-TASK-031–037 Proposed / Not Authorized until their predecessors are accepted and the Owner activates the relevant design batch.

The immediate objective is a high-quality, conflict-free Task portfolio—not maximum simultaneous coding activity.
