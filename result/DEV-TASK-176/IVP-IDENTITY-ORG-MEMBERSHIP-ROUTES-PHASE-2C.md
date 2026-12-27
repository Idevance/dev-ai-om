# DEV-TASK-176 — Identity, organization and membership route extraction (Phase 2C)

- Date: 2026-12-27
- Status: **PARTIAL — SIX MODULES EXTRACTED AT HANDLER LEVEL**
- Provider source HEAD: 05cbe10f7d5f5ba563361345653bb682d8cdc5db
- Source tree: d921bcd3d26a71cc758bd1e843af254c222acc13

## 1. Scope

This batch extracts route registration, handler request shape, response/status behavior and primary authorization for:
- apps/pm-api/src/principals.rs — blob 6ece325f661c2f5dcd67bf4346d64dcfb3a4dcd1
- apps/pm-api/src/team_members.rs — blob 7612507b72785d6ea59fe803083d9d8f2714a136
- apps/pm-api/src/products.rs — blob 8843abdf731c587807d7ed54aa0f20555ef05a33
- apps/pm-api/src/project_members.rs — blob 53d6a60759d62e6d0152d96ae52966e1b0ec722c
- apps/pm-api/src/team_onboarding.rs — blob 5ac26d4cf5dc7a5a60ad0d2a49dcd2c4b0d66f2a
- apps/pm-api/src/customers.rs — blob da1651cea6976648a677500288e1ac7c9cf8d757

## 2. Route inventory

| Method | Path | Handler | Request / response notes |
|---|---|---|---|
| GET | /v1/pm/me | me_handler | No request body; returns authenticated principal identity, team profile, onboarding_required and memberships |
| PATCH | /v1/pm/principals/{principal_id} | update_handler | Body {is_active:boolean}; 200 {id,is_active} |
| GET, POST | /v1/pm/teams/{team_id}/members | list_handler, add_handler | POST body {principal_id,role}; list returns {items}; add returns operation outcome |
| GET, DELETE | /v1/pm/teams/{team_id}/members/{principal_id} | detail_handler, remove_handler | Detail returns member projection; delete returns operation outcome |
| PATCH | /v1/pm/teams/{team_id}/members/{principal_id}/role | set_role_handler | Body {role}; returns {principal_id,role} |
| POST | /v1/pm/teams/{team_id}/leave | leave_handler | No body; caller leaves own Team membership |
| GET, POST | /v1/pm/teams/{team_id}/products | list_products_handler, create_product_handler | POST {name,description?}; create 201 Product; list {items} |
| GET | /v1/pm/products/{product_id} | product_profile_handler | Product profile projection |
| GET, POST | /v1/pm/products/{product_id}/members | list_members_handler, add_member_handler | Member listing/add; request DTO extraction remains in handler continuation |
| DELETE | /v1/pm/products/{product_id}/members/{principal_id} | remove_member_handler | Remove Product member |
| POST | /v1/pm/products/{product_id}/members/{principal_id}/appoint-owner | appoint_owner_handler | Appoint Product Owner |
| POST | /v1/pm/products/{product_id}/members/{principal_id}/demote-owner | demote_owner_handler | Demote Product Owner |
| POST | /v1/pm/products/{product_id}/lifecycle | lifecycle_handler | Product lifecycle command |
| GET, POST | /v1/pm/products/{product_id}/links | list_links_handler, create_link_handler | Product–Project link read/create |
| POST | /v1/pm/product-links/{link_id}/end | end_link_handler | End Product–Project link |
| GET | /v1/pm/projects/{project_id}/products | project_products_handler | Project-linked product projection |
| GET, POST | /v1/pm/products/{product_id}/tasks | product_tasks_handler, create_product_task_handler | Product-owned Task list/create (DEV-TASK-140) |
| POST | /v1/pm/products/{product_id}/tasks/{task_id}/execution-binding | bind_execution_handler | Bind Product Task to execution Project |
| GET, POST | /v1/pm/products/{product_id}/work-packages | list_work_packages_handler, create_work_package_handler | Product-owned WorkPackage list/create |
| GET, POST | /v1/pm/projects/{project_id}/members | list_handler, grant_handler | POST body {principal_id}; list {items} |
| DELETE | /v1/pm/projects/{project_id}/members/{principal_id} | revoke_handler | Revoke explicit Project membership |
| POST | /v1/pm/projects/{project_id}/owner-transfer | transfer_handler | Body {new_owner_principal_id}; owner transfer outcome |
| POST | /v1/pm/teams | create_team_handler | svc::CreateTeamRequest; 201 Team |
| GET, PATCH | /v1/pm/teams/{team_id} | team_profile_handler, update_team_handler | Team profile read/update |
| GET, POST | /v1/pm/teams/{team_id}/invitations | list_invitations_handler, create_invitation_handler | Invitation list/create; create 201 |
| POST | /v1/pm/teams/{team_id}/invitations/{invitation_id}/revoke | revoke_invitation_handler | 200 {id,status:"REVOKED"} |
| GET, POST | /v1/pm/teams/{team_id}/invitation-links | list_links_handler, create_link_handler | Invitation-link list/create |
| POST | /v1/pm/teams/{team_id}/invitation-links/{link_id}/revoke | revoke_link_handler | Revoke invitation link |
| GET | /v1/pm/invitations/preview | preview_invitation_handler | Invitation preview |
| POST | /v1/pm/invitations/accept | accept_invitation_handler | Accept email invitation |
| GET | /v1/pm/invitation-links/preview | preview_link_handler | Invitation-link preview |
| POST | /v1/pm/invitation-links/accept | accept_link_handler | Accept invitation link |
| POST | /v1/pm/teams/apply | apply_handler | Self-apply; team derived from caller tenant, no team_id input |
| GET | /v1/pm/teams/{team_id}/applications | list_applications_handler | Team application list |
| POST | /v1/pm/teams/{team_id}/applications/{application_id}/approve | approve_application_handler | Owner decision |
| POST | /v1/pm/teams/{team_id}/applications/{application_id}/reject | reject_application_handler | Owner decision |
| POST | /v1/pm/applications/{application_id}/withdraw | withdraw_application_handler | Applicant withdrawal |
| GET | /v1/pm/applications/mine | my_applications_handler | Caller application list |
| GET, POST | /v1/pm/customers | list_customers, create_customer | GET query q/status + paging; POST {code,name,short_name?,industry?,notes?,parent_id?}; create 201 |
| GET, PATCH | /v1/pm/customers/{customer_id} | get_customer, update_customer | PATCH optional code/name/short_name/industry/notes/status/parent_id; omitted fields unchanged |

## 3. Authorization and state rules established from handlers

### Principal
- GET /me derives all identity fields from AuthedPrincipal; caller cannot submit identity.
- PATCH principal active state requires TrustedHuman and tenant admin. Update is tenant-scoped; cross-tenant or absent principal returns 404.

### Team membership
- All handlers require authenticated principal. Member list/detail require active Team membership and TrustedHuman. Detail is Team Owner-only.
- Mutations pass through a transactional repository change pipeline and locked authorization snapshot. Add is Owner-only and only permits role=member; Owner assignment is via role change. Role change is Owner-only; last Owner cannot be demoted. Remove is Owner-gated by the authorization function. Self-leave is available to member/Owner, but last Owner cannot leave. Project-owner dependency blocks removal with 409.
- Observed error mapping: permission errors 403; member missing 404; invalid role 400; rule conflicts/last-owner/project-owner dependency 409; DB errors 500.

### Product and Product–Project
- Team-scoped create/list uses Team guard. Product profile and Product operations use server-derived CallerScope and Product membership checks; caller-supplied IDs are selectors, not proof of visibility.
- Product errors map NotFound 404, Validation 400, Conflict 409, Forbidden 403, DB 500; RuleRejected maps selected membership/owner/human gates to 403, missing member to 404, other rules to 409.
- Product-owned Task list is Product-member gated and paginated. Product-owned Task and WorkPackage routes are current implementation, consistent in route family with DEV-TASK-140 §7 history; exact per-handler request/response/status extraction for every Product endpoint remains incomplete in this batch.

### Project membership
- Project visibility is rechecked server-side. Invisible Project is 404 (not existence-revealing).
- Grant/revoke/owner-transfer require TrustedHuman and Project visibility. Mutations are applied through the project member service/repository; conflict responses include machine code + message. Project OwnerScope is not granted by Product membership.

### Team onboarding
- Team create and invitation preview/accept paths support onboarding principals under explicit service rules; they still require bearer authentication.
- Team profile reads require active Team member + TrustedHuman; profile/invitation administration is Team Owner-only.
- Application route separates applicant self-service from Team Owner approval/rejection. Team ID for /teams/apply is resolved from caller tenant, not accepted from the request.
- TeamOnboardingError maps NotFound 404, Validation 400, Conflict/Expired/Revoked/AlreadyAccepted/Exhausted 409, Forbidden 403, DB 500.

### Customer
- Visibility is derived from tenant, caller principal and server CallerScope. List supports q/status and shared paging helper; no fixed pagination limit was inferred here beyond that helper.
- Create requires non-empty trimmed code/name; parent must be visible; duplicate code is 409; successful create 201.
- PATCH is partial: omitted fields preserve current value; empty string clears optional text fields; empty required code/name is rejected. Full tail behavior and exact response status require follow-up extraction.

## 4. IVP reconciliation observations

- Central IVP §2 does not currently enumerate principal, Team, Product, Project membership, onboarding or Customer families, despite these being mounted provider routes.
- Central IVP §7 DEV-TASK-140 records Product Task/WorkPackage and execution-binding route deltas. The pinned current source has matching route families. The exact current request/response/auth/state details should be appended as current implementation inventory only after remaining handlers are extracted and the historical rows are checked for superseded semantics.
- Project and Product membership are distinct authorization surfaces. Product membership must not be represented as Project membership or Project execution authority.
- Onboarding/self-service endpoints must not be collapsed into Owner-only administration routes; their auth/state distinctions are observable contract behavior.
- This batch does not propose central IVP edits. It provides source evidence for the later consolidated delta.

## 5. Remaining work

- Finish complete request/response DTOs, success status and error branches for every route in these six modules (notably Product member/lifecycle/link/task/WorkPackage handlers and Team onboarding invitation/application handlers).
- Extract transactional/idempotency/locking semantics from Product, Team and Project application/repository services.
- Continue remaining modules in bounded batches.
- Map frontend generated contract and API client usage.
- Independently reconcile complete route inventory with central IVP §§2/7/8 before any proposal is finalized.

## 6. Verification and boundaries

- Source files were fetched at the pinned commit and blob SHAs listed above.
- No source code, schema, migration, database, central protocol, PR, deployment or release was modified.
- No tests, runtime probes or CI were run.
