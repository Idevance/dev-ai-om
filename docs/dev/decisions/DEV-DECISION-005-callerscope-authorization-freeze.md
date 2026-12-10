# DEV-DECISION-005 — CallerScope / TrustedHuman-ExplicitGrant Authorization Boundary Freeze

- Status: **Owner-confirmed and frozen** (2026-12-10); development-governance freeze of an already-approved design, not a new architecture proposal
- Date: 2026-12-10
- Goal: DEV-GOAL-001
- Design basis: [DEV-TASK-044 Design Proposal V1](../tasks/DEV-TASK-044-machine-credential-team-authority.md) (Owner-approved 2026-12-09)
- Source finding: [DEV-TASK-043 Final Independent Review](../tasks/DEV-TASK-043-pr55-independent-final-review.md) F-1 (2026-12-10, exact HEAD `611964426b494ec9d560cc19372320f8df14d3ab`)
- Remediation Task: [DEV-TASK-051](../tasks/DEV-TASK-051-run-execution-authorization-channel-fix.md)

## Decision

The Owner confirmed on 2026-12-10 that the existing CallerScope authorization design is approved and frozen. The F-1 remediation (DEV-TASK-051) repairs existing endpoints that do not honor this boundary; it must not reopen the design. The frozen decisions are:

### 1. User system

- No Bot user type is added.
- No bot-user lifecycle, membership model or independent RBAC is introduced.
- AI Agents, MCP clients and automation programs continue to use the existing credential mechanisms.

### 2. JWT / calling channel

- The existing trusted calling-channel declaration (`purpose` claim → server-derived `auth_mode`) is retained.
- The calling channel must be determined by the trusted authentication service (signed claim) or derived server-side from verified credentials; clients may never self-declare or modify the channel.
- Legacy tokens, missing channel claims and unknown channel values fail closed: they never gain TrustedHuman authority.

### 3. CallerScope

- `CallerScope` (server-derived from `auth_mode`; `interactive`/`off` → TrustedHuman, everything else → ExplicitGrant) remains the unified caller-identity and authorization context.
- Business handlers must not derive whether a caller is TrustedHuman from role fields or principal attributes.
- Tenant Owner, Tenant Admin or any other role field must never be used to bypass CallerScope.

### 4. Authorization policy

- **TrustedHuman** requires a trusted human interaction channel **and** verified valid human membership (DB-verified active human principal and membership; token claims alone are insufficient).
- **ExplicitGrant** requires a machine caller to hold an explicit authorization within the target resource scope.
- Machine credentials never inherit the interaction permissions of the human account their principal belongs to.
- Protected human decisions still go through the mandated human approval flow (e.g. `require_human_decision_context` semantics); a machine channel can never substitute for them.

### 5. Layer constraints

- Handlers must correctly resolve and pass the server-derived `CallerScope`.
- Application / Service layers must perform the necessary authorization checks on that scope.
- Repository layers must not by themselves interpret a Tenant Owner role as business authorization.
- It is not acceptable to add only Handler-level checks while leaving Service-layer bypass paths.

## Consequences

- DEV-TASK-051 remediates the confirmed F-1 instance (`POST/DELETE /v1/pm/task-runs/{run_id}/execution-authorization`) and completes the full-chain sweep of the same family; it must reuse `CallerScope` and preserve the existing API contract unless a required change is proven.
- No new authorization taxonomy, no Bot user type, no user/RBAC redesign, and no redesign of the frozen CallerScope model is permitted under the remediation.
- Existing approved behaviors (DEV-TASK-046/047/049/050 remediations) are retained; DEV-TASK-050's passing test behavior must not be weakened.

## Non-goals

- No migration of formal product/architecture authority: the canonical product/architecture decision process remains in the implementation repository; this record freezes the development-execution boundary only.
- No change to MCP transport restrictions or protected knowledge-confirmation semantics.

## Change history

- 2026-12-10 — Recorded the Owner-confirmed freeze (design direction confirmed with the DEV-TASK-051 authorization: "现有 CallerScope 设计通过，可以冻结"). Formal product/architecture approval path remains unchanged.
