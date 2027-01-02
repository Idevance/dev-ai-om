## DEV-TASK-178 — Shared UI on shadcn/ui + Base UI + Tailwind CSS v4

Implements the Owner-approved technical direction (Issue Idevance/dev-ai-om#68, task doc §13): adopt shadcn/ui with Base UI primitives and Tailwind CSS v4, keep Idevance design tokens and component contracts canonical, and minimize bespoke implementation. Supersedes PR #10 (closed as HOLD / superseded approach).

### What

- **Phase A** — `shadcn init -b base` (Base UI primitives, `base-nova` style registry), Tailwind CSS v4 via `@tailwindcss/vite`, `@/` path aliases (TS7 removed `baseUrl`; `paths` resolve against the tsconfig location). Granular Tailwind import **without Preflight** so the Idevance baseline stylesheet stays the single visual authority.
- **Phase B** — Idevance design tokens mapped 1:1 into the shadcn semantic layer; stock nova palette and Geist typography removed; chart/sidebar tokens dropped (no call sites); `.dark` mechanism wired with no dark values shipped. Token renames required by name collisions: `--accent`→`--brand`, `--radius-sm`→`--radius-control` (values unchanged).
- **Phase C/D** — Generated upstream primitives in `src/components/ui/` (button, input, card, badge, tabs, alert, dropdown-menu) + thin Idevance wrappers exported from `src/components/index.ts` (`Input`, `Card`, `Badge`, `Alert`, `Tabs`, `DropdownMenu`). `Button` rebased on the generated Base UI button while preserving the accepted DEV-TASK-175 public contract (variants, `fullWidth`, `loading`, `type="button"` default, `ref`, `bare`); `IconButton` unchanged (its type-level accessible-name contract is its own value).
- **Phase E** — Migrated: all auth pages, account forms, ProfileSummary, SettingsPage, ContextPanel (Tabs), AccountMenu (DropdownMenu), StatusNotice import surface. No auth/session/API/route/permission/business changes.
- **Phase F** — AGENTS.md: shared-components governance + sourcing policy (prefer shadcn/Base UI; pages never import `ui/*`; no second UI library; tokens stay canonical).

### Keys

- Styling: the `.app-*` skins are **unlayered** in `src/styles.css` so they outrank the Tailwind utility layer — generated stock skins can never bleed into the product baseline. Zero-specificity `:where()` on open wrappers (Card/Badge/Alert) so composed layouts compose.
- Tabs wrapper pins `activateOnFocus=true` to keep the previous automatic-activation baseline; Base UI additionally supports Home/End/looping (previously hand-written).
- AccountMenu: Base UI menu removes the hand-rolled outside-click/Escape/location-close effects and fixes the pre-existing `biome useExhaustiveDependencies` lint failure on `main` (main CI was red at the base commit — this PR's branch runs must be green).
- Badge ships a single evidence-derived variant (`chip`): call-site discipline per §13.2.

### Verification (local, exact HEAD 40ceaa1)

- `npm run lint` — clean (100 files, 0 errors)
- `npm run typecheck` — clean (tsc -b)
- `npm test` — 198 passed / 198 (20 files)
- `npm run build` — success; bundle 325.7 kB → 511.3 kB (gzip 99.2 → 152.9 est. kB) — Base UI menu/tabs/card primitives + lucide icons; no code splitting yet (tracked as known limitation)

### Known limitations

- Bundle impact above; chunk-size warning emitted by build (no code-splitting in place).
- Pill-like patterns (top-bar scope, preview pill) intentionally remain page-owned (no shared variant without a design decision).
- `.dark` tokens are a documented extension point only.

Refs: DEV-TASK-178 §13 amendment · [Issue #68](https://github.com/Idevance/dev-ai-om/issues/68) · superseded [PR #10](https://github.com/Idevance/frontend/pull/10)
