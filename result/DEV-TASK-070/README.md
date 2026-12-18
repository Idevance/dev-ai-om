# result/DEV-TASK-070 — SJA-03 HTTP 401 One-Time Service JWT Recovery

Task record: [DEV-TASK-070](../../docs/dev/tasks/DEV-TASK-070-sja-03-service-jwt-401-one-time-recovery.md).

| Artifact | Purpose | Created | Provenance | Verification status |
|---|---|---|---|---|
| [SJA03-PHASE-A-AUDIT-2026-12-18.md](SJA03-PHASE-A-AUDIT-2026-12-18.md) | Read-only source audit of ServiceJwtCache recovery semantics, IAM / Token Service 401-vs-403 middleware behavior, five directly identified call paths, POST replay constraints, SJA-01/02 interactions and audit limitations | 2026-12-18 | Project Control Session; infra `main@879a267c781fff4a4c4678f64ff36c8047c5b8f1` | Source blobs pinned; design candidate submitted in infra Draft PR #77 |
| [infra SJA-03 design candidate](https://github.com/Idevance/infra/blob/fb8004af89116a79dbb08d366837b92448b1b012/docs/superpowers/specs/2026-12-18-service-jwt-401-one-time-recovery-design.md) | Conditional cache invalidation, exact 401-only single replay, POST constraints, alternatives, OD-1…OD-8 and acceptance matrix | 2026-12-18 | infra branch `docs/sja-03-service-jwt-401-recovery-design`, commit `fb8004af89116a79dbb08d366837b92448b1b012`, Draft PR #77 | Proposed; Owner decisions / review pending |
