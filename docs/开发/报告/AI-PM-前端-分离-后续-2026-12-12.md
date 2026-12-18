# AI-PM Frontend Separation Follow-up — 2026-12-12

## Current repository boundary

The frontend extraction in DEV-TASK-053 is complete. The source repository cleanup was then completed separately through [Idevance/ai-pm PR #60](https://github.com/Idevance/ai-pm/pull/60).

| Repository | Responsibility | Branch / verified HEAD |
|---|---|---|
| [Idevance/ai-pm](https://github.com/Idevance/ai-pm) | Backend/API, business logic, database/migrations, server runtime | `master` / `515e2d1c30dd61e7642d45058529b6fb6e503d34` |
| [Idevance/ai-pm-frontend](https://github.com/Idevance/ai-pm-frontend) | Independent Vue frontend, frontend build/test tooling and frontend-local assets | `main` / `ea4939730d84f3423b9d9652210f0b8ba1698d73` |

## Source cleanup delivered

PR #60, merged on 2026-12-12:

- Removed the migrated `ai-frontend/` source tree from `Idevance/ai-pm`.
- Removed frontend-only helper scripts/configuration:
  - `scripts/sync-vditor-assets.js`
  - `scripts/check-prism-tokens.js`
  - `scripts/check-i18n-namespace.js`
  - `scripts/check-i18n-hardcode.js`
  - `scripts/i18n-hardcode-baseline.json`
- Removed the obsolete backend-repository frontend workflow `.github/workflows/frontend-ci.yml`.
- Change size: 1,236 files deleted; 214,557 lines removed.
- Merge commit: `515e2d1c30dd61e7642d45058529b6fb6e503d34`.

Post-merge GitHub tree verification confirmed the old frontend directory, workflow and frontend-only scripts/configuration are absent, while backend assets remain (`Cargo.toml`, `Dockerfile`, `docker-compose.dev.yml`, `scripts/check-viz.sh`, `apps/`, `crates/`, `migrations/`, `policies/`).

## Historical evidence policy

DEV-TASK-053 migration reports, review records, commit maps and dated capability audits intentionally retain references to `ai-pm/ai-frontend/...` where those references identify the historical source tree or the exact commit inspected at the time. Those references are provenance, not current source locations. Do not rewrite archived execution evidence or historical commit-pinned URLs merely to remove the old path.

For future implementation links:
- Frontend code and frontend-local tests/configuration: use `Idevance/ai-pm-frontend`.
- Backend/API, migrations and server tests: use `Idevance/ai-pm`.
- Do not assume a frontend CI workflow is active. The independent frontend repository's workflow remains parked/paused.
- Do not infer release, package publication, deployment, production routing, secrets or permission changes from this repository cleanup; each remains separately gated.

## Audit disposition

The active project registry has been refreshed. Dated audits and migration archives are retained as historical evidence. No attempt was made to bulk-rewrite historical links, enable CI, publish artifacts or deploy either repository.
