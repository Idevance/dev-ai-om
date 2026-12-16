# result/WP-8-PROJC-IMPLEMENTS-PRODUCTION-CORRECTION

Task: WP-8 — ProjC `implements` production correction (Owner dispatch 2026-12-16).

| Artifact | Purpose | Created | Source / provenance | Verification status |
|---|---|---|---|---|
| [WP8-IMPLEMENTATION-REPORT.md](WP8-IMPLEMENTATION-REPORT.md) | WP-8 execution report: baseline audit, dependency-gate decision, PUB-12 correction, WP-8.4 two-view defect accounting, test/CI evidence, remaining dependencies | 2026-12-16 | `Idevance/ai-pm` branch `wp8-production-correction-2026-12-16` @ `743364d9` on baseline `f040e941`; Draft PR [Idevance/ai-pm#63](https://github.com/Idevance/ai-pm/pull/63); CI run [49723945012](https://github.com/Idevance/ai-pm/actions/runs/49723945012) | Local PostgreSQL 16.16 evidence retained; CI tier-2 completed `failure` exactly by design (2,109 run, 2,104 passed, 5 failed = the gate-blocked five; `pub12…` PASS in CI); **5 of 6 WP-6 failing tests remain FAIL by design (WP-3 dependency gate)**; no completion claim |
| [WP8-LOCK-PATH-INVENTORY.md](WP8-LOCK-PATH-INVENTORY.md) | Complete mixed-transaction lock-path inventory (WP-8.0 steps 5–8): call graph, transaction boundaries, current vs required order, reverse-order analysis, root-cause groups | 2026-12-16 | Direct source inspection at `ai-pm@f040e941` (blob SHAs per file) | Static source audit; verified file/line references |
| (linked) [WP-3 Physical Migration Proposal V1 — PROPOSED](../../docs/designs/PROJC-IMPLEMENTS-WP3-PHYSICAL-MIGRATION-PROPOSAL-V1-PROPOSED-2026-12-16.md) | Separate migration proposal required by the WP-8 critical dependency gate (exact DDL, order, source changes, rollback limits, test requirements, impact, Owner decisions D1–D5) | 2026-12-16 | Produced from verified schema facts at `ai-pm@f040e941` | **PROPOSED** — awaiting explicit Owner approval; no DDL executed |

Governing status: WP-7 implementation readiness remains **BLOCKED**. No PR merged, nothing deployed. WP-6 acceptance suite preserved unweakened (PR #62 unchanged; test commits included byte-identical in PR #63).
