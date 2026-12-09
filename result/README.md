# Task Result Archive

This directory stores durable execution outputs and evidence for Tasks defined in `docs/dev/tasks/`.

## Layout

Create one directory per Task ID:

```text
result/
└── DEV-TASK-NNN/
    ├── README.md
    ├── implementation-report.md
    ├── security-review.md
    ├── test-report.md
    └── evidence/
```

Use only the artifacts that are relevant; do not create empty placeholder files. The per-Task `README.md` is the index and must describe each artifact's purpose, creation date, provenance, exact source commit/run/review identifiers, verification status and links.

## Archive rules

- Keep Task contracts, lifecycle status and authorization records in `docs/dev/tasks/`; this directory is for results and evidence, not Task definitions.
- Store substantial implementation reports, independent reviews/audits, test reports, validation evidence and investigation deliverables here. Task files should link to them and retain only concise conclusions and acceptance mapping.
- Executor writes require explicit path-specific authorization in the Task handoff. Otherwise the Project Control Session / designated documentation maintainer reviews and archives submissions.
- Never commit secrets, credentials, personal data, unredacted sensitive logs, caches, build output or unrelated temporary files.
- Large logs or binary artifacts may remain in approved durable external storage; record the exact link, provenance and checksum here.
- This convention applies only to `Idevance/dev-ai-om`, not implementation repositories.
