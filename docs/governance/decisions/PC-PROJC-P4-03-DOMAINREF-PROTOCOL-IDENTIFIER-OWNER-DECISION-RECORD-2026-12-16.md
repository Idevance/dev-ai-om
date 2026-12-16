# P4-03 DR-02 §2.4 — DomainRef Protocol Identifier Owner Decision

- Date: 2026-12-16
- Status: **SUPERSEDED — historical approval retained; canonical naming replaced by PC / ProjC Domain Naming Owner Decision Record**
- Governing documentation repository: `Idevance/dev-ai-om`
- Source design: `Idevance/ai-pm`, P4-03 Cognition Ownership Boundary Design V1.1, §2.4
- Related decisions:
  - [PC↔ProjC Endpoint Closure Owner Decision Record](PC-PROJC-IMPLEMENTS-ENDPOINT-CLOSURE-OWNER-DECISION-RECORD-2026-12-16.md)
  - [PC↔ProjC Physical/API Owner Decision Record](PC-PROJC-PHYSICAL-API-OWNER-DECISION-RECORD-2026-12-16.md)
  - [Implementation Readiness and Work Packages](../../designs/PC-PROJC-IMPLEMENTS-IMPLEMENTATION-READINESS-AND-WORK-PACKAGES-V1-2026-12-16.md)

> The Owner's “go” on 2026-12-16 approves the immediately preceding recommendation to select P4-03 §2.4 option α. This is a deliberately narrow decision: it closes the L2 DomainRef protocol identifier choice only. It does not approve all other subjects grouped under the broader P4-03 DR-02 row.

## Decision

**Select option α — distinct protocol-domain values for Product-scoped PC-P and Project-scoped PC-J.**

| Cognition family / scope | L2 DomainRef `target_domain` value | Meaning |
|---|---|---|
| PC-P | `pc_product` | Product-scoped Product Cognition; canonical owner anchor is `(tenant_id, product_id)` |
| PC-J | `pc` | Project-scoped Product Cognition; canonical owner anchor is `(tenant_id, project_id)` |

The literal `pc_product` is adopted as the protocol identifier for PC-P. Existing `pc` is retained for PC-J and must not silently resolve to Product PC.

## Required contract consequences

1. DomainRef's existing four-field shape remains unchanged: `target_domain`, `target_type`, `target_id`, `revision_context`. This decision adds one registered enum/value; it does not add a scope field or overload another field.
2. The domain registry must register `pc_product` as Product-scoped and `pc` as Project-scoped, with distinct resolver/read-port routing.
3. Resolver authorization must derive the required owner scope from the registered domain identity. A caller cannot reinterpret `pc` as `pc_product`, or vice versa.
4. Global reference identity and uniqueness must include the protocol domain value so a PC-P object and PC-J object with coincident local IDs cannot collide.
5. Pinned revision lookup, missing-reference behavior, visibility checks and historical traceability must be defined independently for each domain value.
6. Existing references with `target_domain='pc'` retain PC-J semantics. No automatic rewriting, inference, promotion or reinterpretation of legacy references is authorized.
7. Cross-domain references such as PC-J → PC-P use `target_domain='pc_product'`; a DomainRef identifies the referenced object family and does not transfer ownership or read permission.

## Scope boundary — not approved by this decision

This decision does **not** approve the remaining subjects in the broader P4-03 DR-02, including:
- the complete three-family object taxonomy and identity-anchor model;
- all `allowed_scopes` / `default_scope` dictionary assignments;
- all identity-creation routing and lifecycle changes in §7.5;
- final physical table design, exact schema/table names or migrations;
- the complete Product PC detailed logical model;
- consumer cutover, historical data migration, backfill or dual-write;
- implementation, tests, deployment or PR merge.

P-1's separate Product PC physical namespace direction remains approved independently; its exact physical schema and DDL remain design work.

## Required follow-up

The next design work must:
1. update the central DomainRef/registry contract to recognize `pc_product` and preserve `pc` as PC-J;
2. complete the Product PC detailed logical model and map every aggregate, revision, version, proposal, approval, authorization and event to Product ownership;
3. verify global identity uniqueness, resolver routing, authorization scope recoverability, registry registration and pinned-reference non-confusion;
4. reconcile all remaining P4-03 DR-02 topics without treating this narrow approval as approval of the entire DR-02.

## Approval and verification

**OWNER APPROVAL RECORDED — 2026-12-16.** The Owner replied “go” to the explicit recommendation to select option α in P4-03 §2.4. No changes or exceptions were specified.

This approval is for the L2 DomainRef identifier decision and design finalization only. It is not implementation authorization. No source code, schema, migration, runtime data or tests were changed or executed for this decision record.

## Supersession notice — 2026-12-16

This record is retained as historical decision evidence and is superseded where its PC-P / PC-J split and `pc_product` / `pc` protocol mapping conflict with the [PC / ProjC Cognition Domain Naming Owner Decision Record](PC-PROJC-DOMAIN-NAMING-OWNER-DECISION-RECORD-2026-12-16.md).

The canonical mapping is now `pc` = Product Cognition and `projc` = Project Cognition. The former PC-J family label is retired. The current project-scoped physical `pc.*` implementation must be treated as Project Cognition and must not be reinterpreted as Product Cognition. No permanent compatibility alias is required solely for this superseded pre-release decision.

The original approval text above is preserved to accurately record what was approved at the time. This supersession changes the active design direction only; it does not authorize implementation, DDL, migrations, tests or deployment.
