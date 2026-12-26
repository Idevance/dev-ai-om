# i18n & Theme Architecture Decision V0.1

- Task: DEV-TASK-169
- Date: 2026-12-26
- Status: **DESIGN CANDIDATE / R-06 remediation; independent review pending**
- Scope: React architecture proposal only; no source or dependency changes authorized
- Legacy source: `Idevance/ai-pm-frontend@0d314bfbf97491f30b6f740fa915785c638d4109`

## 1. Decision summary

Recommend a single application-level i18n service and a semantic-token theme system for the React application:

- **i18n:** `i18next` + `react-i18next`, with feature/domain translation namespaces and explicit locale resources. Use `Intl.DateTimeFormat`, `Intl.NumberFormat` and `Intl.RelativeTimeFormat` for locale-sensitive formatting.
- **Locale baseline:** `en` and `zh-CN` initially, matching the existing Vue locale asset set. Preserve source wording and meaning, not Vue YAML import/runtime assumptions.
- **Theme:** CSS custom properties as semantic design tokens, with theme values supplied by `data-theme="light|dark"`. Components consume semantic roles, never hard-coded hex values or Tailwind palette values.
- **Preference:** support `system`, `light`, and `dark`; default to system when no user preference exists. An explicit user choice overrides system. Store only this non-sensitive presentation preference in local browser storage; it is not an authentication/session credential.
- **No new design-system framework:** keep the theme layer framework-independent and compatible with React Aria primitives. Do not copy the Vue layout widths or legacy shell composition.

This is a recommended architecture decision for review, not a package installation or implementation instruction. Package versions must be verified at the implementation task's pinned baseline.

## 2. i18n structure

### 2.1 Resource organization

Proposed structure:

```text
src/i18n/
  index.ts
  locales/
    en/
      common.json
      navigation.json
      goal-chat.json
      inbox.json
      execution.json
      resources.json
      settings.json
      errors.json
    zh-CN/
      common.json
      navigation.json
      goal-chat.json
      inbox.json
      execution.json
      resources.json
      settings.json
      errors.json
```

Feature namespaces are lazy-loadable. Common controls, accessibility labels, validation messages and error explanations live in shared namespaces. Domain-specific text remains with the owning feature. Avoid one monolithic translation file and avoid duplicating the same key across namespaces.

The existing Vue source has YAML locale assets under `locales/{en,zh-CN}/`, organized by shell and domain/feature. Migrate wording and semantic key groupings selectively; do not import Vue-specific namespace wrappers or duplicate obsolete route labels.

### 2.2 String rules

- All user-visible application copy is externalized; no inline hardcoded UI strings in components.
- Translation keys are stable semantic identifiers, not English source sentences.
- Dynamic user content, Markdown, resource names and model-generated prose are not translation keys; preserve their content and render safely.
- Interpolation uses named parameters and escaping appropriate to the rendering context.
- Dates, times, numbers, percentages, currency and relative durations use Intl APIs with the active locale and an explicit time zone policy.
- Protocol enum values, backend reason classes and error identifiers are mapped through a finite presentation dictionary. Unknown values render a safe generic label plus a diagnostic marker; never expose raw internal codes as the primary user-facing text.
- HTML document `lang` follows the active locale (`en` or `zh-CN`).
- Language preference is `system` or an explicit supported locale. Resolve `system` from browser preference; do not persist a guessed locale as an explicit user choice.
- Language changes update the document `lang`, rerender visible strings and preserve the current route/context.

### 2.3 Translation quality

- Keep en / zh-CN key parity as a CI gate.
- Add a hardcoded-string check for JSX/TSX user-visible text, with explicit allowlist for test fixtures, logs and non-UI constants.
- Add checks for missing keys and unresolved interpolation variables.
- Protocol enums must be tested for complete mapping; unknown enum tests verify safe fallback.
- Review terminology against approved product vocabulary (Goal-chat, Subject, Output, Product, Project, Interventions, Harness Inbox) and avoid translating internal IDs or raw error codes as user-facing concepts.

## 3. Theme model

### 3.1 Token layers

1. **Primitive palette:** raw color values used only by theme definitions.
2. **Semantic tokens:** roles such as canvas, surface, elevated surface, primary/secondary text, border, focus, accent, success, warning, danger, info, selected state, overlay and disabled state.
3. **Component tokens (optional):** component-specific roles only where semantic roles are insufficient; never make each component own an unrelated palette.

Example semantic names (illustrative, not a frozen token list):

- `--color-canvas`, `--color-surface`, `--color-surface-raised`
- `--color-text-primary`, `--color-text-secondary`, `--color-text-disabled`
- `--color-border`, `--color-border-strong`, `--color-focus-ring`
- `--color-accent`, `--color-accent-contrast`
- `--color-success`, `--color-warning`, `--color-danger`, `--color-info`
- `--color-selection`, `--color-overlay`

The exact names and values are to be aligned with the React design tokens and DEV-TASK-166 UX acceptance. The old `--ws-*` token file is a source for semantic roles and contrast discipline, not an obligation to copy the file or its old four-column shell widths.

### 3.2 Theme selection and first paint

- `system`: use `prefers-color-scheme`; listen for system changes while this mode is active.
- `light` / `dark`: explicit user override; ignore system changes until preference returns to `system`.
- If no preference exists, default to `system` (subject to the final visual baseline).
- Apply the resolved `data-theme` before first paint using a small, auditable bootstrap in `index.html` to avoid theme flash.
- Set CSS `color-scheme` to match the resolved theme so native controls use the correct palette.
- Store only `themePreference` (system/light/dark), never credentials or authorization state.
- A future account-level synced preference requires an authoritative user-preferences API; do not invent one in this Task.

### 3.3 Contrast and accessibility

- Normal text target: WCAG 2.2 AA contrast ratio at least 4.5:1.
- Large text and meaningful non-text UI components: at least 3:1 where WCAG criteria apply.
- Focus indicators must remain visible in both themes and not rely on color alone.
- Status must combine text/icon/shape with color; success/warning/danger/info colors are semantic, not decorative.
- Disabled controls remain distinguishable without reducing adjacent explanatory text below contrast requirements.
- Verify both themes across normal, hover, focus, selected, disabled, error, empty and overlay states.
- Include automated contrast/token tests where feasible plus human visual review; automated checks do not replace UX review.

## 4. React ecosystem selection matrix additions

| Concern | Candidate | Recommendation | Alternative / trade-off |
|---|---|---|---|
| i18n | i18next + react-i18next | **Recommend**: React integration, namespaces, lazy loading, interpolation/plural support; mature ecosystem | FormatJS / react-intl offers strong ICU formatting but more message-centric setup; custom context is too small initially and risks ad-hoc plural/date handling |
| Locale formatting | ECMAScript Intl APIs | **Recommend**: no additional date/number library for locale formatting | date-fns/dayjs may be added only for non-locale domain date arithmetic, not as a replacement for Intl |
| Theme | CSS custom properties + data-theme | **Recommend**: framework-independent, works with React Aria and CSS; semantic tokens can be tested | Utility-class-only palette encourages raw color coupling; CSS-in-JS adds runtime complexity without a need |
| Preference storage | localStorage for non-sensitive presentation preference | **Recommend** for local theme/language preference only | Account sync requires a verified backend preference API; none assumed here |

## 5. Existing asset migration

| Legacy asset | React treatment |
|---|---|
| `locales/en/*.yaml` | Extract reviewed English wording into React namespaces; remove Vue-only route labels and obsolete copy |
| `locales/zh-CN/*.yaml` | Extract reviewed Chinese wording; maintain parity and terminology |
| `check:i18n` scripts | Reimplement equivalent key parity, hardcoded UI text and missing-key checks in React tooling |
| `src/styles/tokens.css` `--ws-*` semantics | Map semantic roles and contrast requirements into React tokens; do not copy layout-specific dimensions or Vue compatibility aliases wholesale |
| Existing dark default / light override | Re-evaluate against DEV-TASK-166 visual direction; proposed React default is system preference, not an automatic inheritance of Vue's dark default |

## 6. Phase gates

Before the first real Product/Goal-chat feature slice:
1. i18n initialization, locale loading and document `lang`;
2. en / zh-CN parity and hardcoded-string checks;
3. protocol enum/error presentation maps with unknown fallback;
4. semantic theme tokens and light/dark/system preference;
5. contrast tests for core shell and interactive states.

PR #7 currently contains hardcoded English navigation labels and `lang="en"`. This Task does not modify PR #7. The recommendation is to track this as an alignment requirement for the next authorized implementation increment; it must not be accepted as the final multi-language baseline.

## 7. Decision status and limits

- This is a recommended technical direction, not a dependency install authorization.
- Package versions and license/maintenance posture must be rechecked at implementation dispatch.
- No account preference API, locale persistence API or theme synchronization endpoint is assumed.
- The exact visual token values, including whether dark or light is the first-run default, remain subject to DEV-TASK-166 independent UX review and Owner acceptance where it changes the approved visual baseline.
- OD-03=A retains the Owner-confirmed V1 Shell, including persistent Project-bound AI Chat; DEV-TASK-166 V0.2 must be revised and independently UX-reviewed. This document does not alter that Shell baseline.
