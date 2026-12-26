# Product / Project Routing Architecture V0.2

- Task: DEV-TASK-169
- Date: 2026-12-26
- Status: **DESIGN CANDIDATE / aligns with accepted DEV-020, DEV-025, DEV-026; independent review pending**
- Sources: `ai-pm-frontend@0d314bfbf97491f30b6f740fa915785c638d4109`; DEV-决策-020; DEV-决策-025 blob `4b94868a00120ff8fa1204e2d336373e77425c99`; DEV-决策-026 blob `1907517e9dc9f98d5bde51dfeb8f74754272ec51`
- UX dependency: **OD-03=A is decided**. The Owner-confirmed V1 Shell, including persistent Project-bound AI Chat, remains the accepted baseline. DEV-TASK-166 V0.2 remains a candidate and must be revised to comply, then independently UX-reviewed and Owner-accepted.

## 1. Route hierarchy

The React route model has four layers. Product IA and Shell spatial layout are separate decisions.

1. **Global layer** — user-wide discovery and personal/tenant surfaces.
2. **Product workspace** — the four accepted Product zones and Product settings.
3. **Project workspace** — retained project-scoped work surfaces; Project context is URL-derived.
4. **Administration / account / onboarding** — platform-wide or account lifecycle surfaces, not Product workspace zones.

Suggested route tree (path names are architecture candidates except paths explicitly fixed by existing accepted decisions/as-built links):

```text
/
├── /products
├── /projects
├── /interventions                 (global tenant-level Human Attention; slug is a candidate)
├── /notifications                 (separate notification domain)
├── /personal
├── /goal-chat
│   └── /:goalChatId
│       └── /outputs/:outputId
├── /products/:productId
│   ├── /goal-chat
│   ├── /inbox
│   ├── /execution
│   ├── /resources
│   └── /settings/*
├── /project/*?project_id=:projectId
├── /settings/*
├── /admin/*
└── /onboarding/*
```

The global Intervention route is a proposed React route realization of DEV-决策-026 D26-1. D26-1 fixes the global navigation semantics and backend read source, but does not itself freeze the React URL slug. `/interventions` must be reviewed as a candidate route, not misrepresented as a pre-existing implementation. DEV-TASK-150 (Vue implementation) is Paused; this document does not reactivate it.

## 2. URL context is the authority

### Product context

- Product context is derived from the `:productId` route segment.
- Product-specific data/cache keys include the authenticated tenant scope and `productId`.
- Switching Product is navigation to a different Product URL, not mutation of a hidden global `currentProductId`.
- No auto-select-first Product; no local-storage persisted current Product.
- A direct deep link must resolve the Product by ID through the backend and render a truthful loading / not-found / no-access state. It must not trust a cached label as authorization.

### Project context

- Project context is derived from `?project_id=` on Project workspace URLs, following DEV-决策-025 D25-3.
- Project-internal navigation under `/project/*` carries the source `project_id` when the target does not explicitly provide one.
- An explicit target `project_id` wins.
- Navigation without a Project context does not invent one.
- Leaving `/project/*` releases Project context; `/project/create` is context-free.
- Do not auto-select the first Project or persist a global current Project in local storage.
- Project context is a routing/display/filtering scope, not an authorization grant. Every endpoint still performs server-side authorization.

### Dual context

When navigating from a Product into a Project, both contexts may coexist:
- Product scope comes from `:productId`;
- Project scope comes from `project_id`;
- the UI keeps the accepted group order/flat presentation and disambiguates the Project-scoped group with the current Project name (D26-2);
- do not infer Product membership or authorization from URL composition alone; server response remains authoritative.

## 3. Global collection semantics

### Products

`/products` is a Product list only. It does not serve as a Project discovery list (D25-2).

### Projects

`/projects` displays only:
1. Projects with no Product association; and
2. Projects associated with more than one Product.

Projects associated with exactly one Product do not appear in the global Project list. Their normal entry is the owning Product's Overview / associated Project list / Settings. This is D25-1 and must not be weakened by a generic "show all projects" global listing.

Command-palette or direct-ID discovery is a separate interaction and may search all currently visible Projects if its own contract allows it; it is not the `/projects` listing rule.

## 4. Product zones and global Human Attention are distinct

| Surface | Scope | Read source | Semantics |
|---|---|---|---|
| Product Harness Inbox | selected Product | `GET /v1/pm/products/{product_id}/human-attention` | Product-scoped intervention aggregate |
| Global Interventions | tenant visible set | `GET /v1/pm/human-attention` | Global human-attention items across Products / standalone Projects |
| Notifications | notification domain | Existing notifications API | Not interchangeable with Human Attention |

D26-1 specifies that the global intervention inbox uses the tenant-level endpoint and replies deep-link to the existing Project-scoped intervention UI. Product Harness Inbox must not silently consume the tenant-wide endpoint. A visible item is not proof that the current principal may reply; the server may return 403 for a needs-approval response.

The Human Attention client projection must preserve:
- `generated_at` as the data snapshot time;
- `truncated` and cursor pagination semantics;
- waiting↔interaction card merge rules;
- `deadline_at` derived display relative to `generated_at` where the accepted contract requires it;
- expired/overdue presentation rules;
- 403 handling for visible but non-actionable approval items;
- clear distinction between Product and tenant-level source.
No client-generated deadline may be presented as authoritative. Items without `deadline_at` do not receive an invented countdown. Approval items and waiting rows must not inherit the 120-second interaction deadline.

## 5. Deep-link model

| Resource | Candidate stable URL | Context reconstruction |
|---|---|---|
| Product Overview | `/products/:productId` | Product by ID |
| Product zone | `/products/:productId/{goal-chat,inbox,execution,resources,settings}` | Product by ID |
| Global Project list | `/projects` | Current principal's visible list with D25 filtering |
| Project workspace | `/project/<existing-leaf>?project_id=:projectId` | Project by query ID; carry query inside Project route family |
| Goal-chat workbench | `/goal-chat/:goalChatId` | Goal-chat by ID; server resolves OwnerScope and permissions |
| Goal-chat Output detail | `/goal-chat/:goalChatId/outputs/:outputId` | Goal-chat + Output IDs; server verifies lineage/visibility |
| Task detail | Existing/new stable Task-ID route under Project or Product context | Task by ID; display returned owner Product / execution Project; do not infer ownership |
| Run detail | Existing/new stable Run-ID route under Task / Project context | Run by ID and server-returned parent references |
| Global Intervention item | Candidate `/interventions/:itemId` or list + detail route | Tenant-level item read; reply link to existing Vue Project intervention until React reply is separately delivered |
| Notification detail | Preserve existing notification deep link | Notification ID |
| Settings / Admin | Existing stable resource IDs and subroutes | Scope from URL + server permission |

Exact Task/Run route shape should be reconciled with DEV-TASK-167's current route file before final architecture acceptance. This design requires stable addressability, not a premature duplicate route scheme.

## 6. Legacy route preservation / migration map

| Existing Vue route family | React architecture treatment |
|---|---|
| `/products`, `/products/:productId/*` | Native Product list/workspace route family; preserve Product ID segment |
| `/projects` | Native global Project list, but apply D25 filtering semantics |
| `/project/*` | Preserve deep-link family and `project_id` query context during migration; route leaf-by-leaf to React when equivalent capability is accepted; until then keep Vue reachable |
| `/goal-chat/:goalChatId` | Native Goal-chat deep link; stable IDs only |
| `/goal-chat/:goalChatId/outputs/:outputId` | Native Output detail deep link |
| `/settings/*` | Preserve account/user settings and map Product settings separately under Product route |
| `/admin/*` | Preserve platform administration as a distinct scope; do not fold into Product zones |
| `/onboarding/*` | Preserve onboarding/auth lifecycle paths and callback semantics |
| `/feeds/*` | Preserve or explicitly redirect each work-item/activity deep link; do not silently drop historical URLs |
| Legacy aliases / retired pages | Add explicit redirect with tested destination; no wildcard redirect that hides lost semantics |

The existing Vue router includes many Project leaf routes (tasks, execution, collaboration, design, settings, repository, intervention, etc.). The migration inventory must be generated from the exact router at each migration wave. A route family is not retired merely because its top-level navigation item disappears.

## 7. Cache and navigation invariants

- Query/cache keys include tenant identity, domain resource ID, and applicable Product / Project / Goal-chat / Subject scope.
- Product switch invalidates or isolates Product-scoped caches; it does not mutate the server state of an in-flight Goal-chat execution.
- Project switch changes only URL context; it must not reassign Task/Run/Goal-chat ownership.
- Goal-chat Subject is part of the runtime/cache key. Late replies update their original Subject cache, not the currently selected Subject view.
- No route param, query parameter, label, local cache, or client navigation guard grants permission.
- Direct load, refresh, browser back/forward and copied links must reconstruct the same authorized context or show a truthful no-access/not-found state.

## 8. DEV-TASK-166 and DEV-TASK-167 compatibility

- DEV-TASK-166 React-native V0.2 is the current UX candidate and replaces V0.1's layout suggestions, but is not yet independently reviewed or Owner-accepted.
- **OD-03=A confirms the V1 Shell baseline**, including the persistent Project-bound AI Chat region. Route identity and spatial composition remain separate design concerns, but this routing document must not be read as removing, making optional, or conditionally retaining the accepted Chat region. DEV-TASK-166 V0.2 must be revised around this baseline and independently UX-reviewed before Owner acceptance.
- DEV-TASK-167 PR #7 is an unmerged implementation candidate whose current flat route table lacks Product route segments. The target architecture requires Product URL context. This is a known alignment item for a later implementation change, not permission for DEV-TASK-169 to modify PR #7.
- D25/D26 semantics are accepted product decisions; their Vue-only implementation authorizations do not automatically authorize React implementation.

## 9. Review checklist

- [ ] Product ID is in Product URLs; Project ID is URL-derived via query.
- [ ] No global current Project / auto-select-first / local persistence.
- [ ] D25 global Project filtering is explicit.
- [ ] Product list does not become a Project list.
- [ ] D26 tenant-level Interventions is distinct from Product Harness Inbox and Notifications.
- [ ] Project deep links and legacy route families are preserved or explicitly redirected.
- [ ] Task / Run / Goal-chat / Output / Inbox deep links reconstruct from stable IDs.
- [x] OD-03=A is reflected: V1 Shell and persistent Project-bound AI Chat remain accepted; DEV-TASK-166 V0.2 remains a candidate requiring revision and independent UX review.
- [ ] No implementation authorization is inferred.
