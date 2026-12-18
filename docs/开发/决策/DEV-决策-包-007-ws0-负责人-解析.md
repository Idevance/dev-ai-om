# DEV-DECISION-PACKAGE-007 — WS-0 Cross-Repository Cleanup Owner Resolutions

- Decision date: 2026-12-12
- Decision authority: Idevance Owner
- Source: [DEV-PLAN-007 WS-0 Owner Resolution Package](../plans/DEV-PLAN-007-WS0-owner-resolution-package.md)
- Related baseline: [DEV-PLAN-007 WS-0 Cross-Repository Contract and Evidence Baseline](../plans/DEV-PLAN-007-WS0-cross-repository-contract-evidence-baseline.md)
- Related governing decision: [DEV-DECISION-PACKAGE-006](DEV-DECISION-PACKAGE-006-workspace-lifecycle-and-cleanup.md)
- Status: **Owner-approved OR-01…OR-09 baseline; unified cross-repository logical contract confirmed 2026-12-13 — exact blob `e16dd37631edfba260c337c097b78c73672a7025` (V0.2 with conditions C-1…C-5 as implemented by the V0.3 bounded textual revision; see §6 and §7)**
- Protocol status: **Not frozen**

## 1. Owner decision

On 2026-12-12, the Owner explicitly approved the recommended dispositions OR-01 through OR-09 in the WS-0 Owner Resolution Package.

The approval adopts the recommendations as the Owner decision baseline. The five component boundaries are technical evidence responsibilities, not separate human approval roles. This approval does not constitute unified confirmation of a later cross-repository logical contract revision, independent security acceptance, protocol freeze, or implementation authorization.

## 2. Accepted resolutions

### OR-01 — Canonical resource identity and generation

Accepted. AI-PM allocates immutable canonical `resource_id` and monotonic `resource_generation`. Runner attests the local materialization and its filesystem/root identity. Git/Repository capability remains authoritative for `worktree_id`, branch and Git content lineage. Paths are locators, not identities. A replacement root/object identity requires a new generation; uncertain continuity is reconciled conservatively.

### OR-02 — Separate ownership and fencing epochs

Accepted. Keep distinct typed values and issuer/scope:
- `owner_generation`: AI-PM ownership assignment epoch;
- `cleanup_fencing_token`: AI-PM cleanup reservation/claim fencing;
- `binding_epoch`: SEM execution-to-Runner binding epoch;
- Runner journal sequence: local ordering within one durable journal.

No cross-domain token substitution or comparison is permitted.

### OR-03 — SEM release completion evidence

Accepted. Preserve legacy `sem_released_at` semantics as Platform release-request disposition. Introduce a separate authoritative SEM release-completion evidence projection tied to exact `release_id`, and `binding_epoch` for bound release or `dispatch_fence_id` for unbound release. Bound success requires authenticated SEM terminal-success evidence plus exact Runner process/containment-empty proof. Unbound success requires exact authenticated `unbound_release_applied` evidence. API Ok, NotFound, transport ACK, request acceptance, uncertain/stale/failed outcomes are not completion proof.

### OR-04 — Positive process/containment-empty evidence

Accepted. Runner is the source of platform process/containment facts; SEM authenticates/routes and preserves the evidence; AI-PM consumes it. Windows proof is based on the exact Job Object containment and positive zero-active-process observation. Linux proof is based on the exact cgroup v2 scope/identity and positive populated-zero observation after admission fencing. PID absence is insufficient. Process-empty does not prove handle/descriptor non-escape; that remains a separate requirement.

### OR-05 — Cleanup message/event family

Accepted. Adopt the transport-neutral logical cleanup event family: candidate_reported, authorization_issued, claim_acquired, prepared, authorization_consumed, refused, progress, receipt, and reconciliation_requested/resolved. SEM is the normal opaque relay and cannot mint, widen, or decide cleanup authority. AI-PM remains the sole online authorization issuer and consume authority. A direct AI-PM↔Runner fallback, if later supported, must preserve equivalent identity, authority, replay, audit and receipt semantics.

### OR-06 — Identifier ownership and uniqueness

Accepted. Adopt the identifier issuer and uniqueness scopes in OR-06 of the source package: AI-PM issues reservation/authorization/cleanup-attempt identifiers and cleanup fencing; Runner issues local cleanup claim/journal/sequence/receipt identifiers; event/message identifiers are issued by their producer. Identifiers are not interchangeable across domains; idempotency and conflict behavior are explicit.

### OR-07 — Event ordering, deduplication and ACK

Accepted. Use producer-scoped monotonic sequences, with SEM execution event sequence scoped to execution and Runner journal sequence scoped to its journal. AI-PM durably commits Inbox events before ACK. Same event ID and same digest is idempotent; same ID with a different digest is a conflict. Sequence gaps require buffering/replay/reconciliation. Timestamps are not ordering authority.

### OR-08 — V1 resource scope

Accepted as reaffirmation of existing DEV-DECISION-PACKAGE-006 D14-7, not a new scope decision. V1 physical cleanup is limited to Run Worktrees and Runner execution directories. Repository caches and mirrors are excluded at candidate selection, authorization and Runner validation layers.

### OR-09 — Existing reclamation ledger

Accepted. Retain the existing `workspace_reclamation` ledger as metadata-only candidate inventory. Do not reinterpret its row IDs as canonical resource IDs, infer generations from Run IDs/paths, or activate its retention/claim fields as destructive authority. Any future logical resource/reservation/evidence/Inbox model and migration requires separate design and implementation authorization. Missing identity evidence means Held/NotEligible, never inferred eligibility.

## 3. Unified Owner confirmation and component evidence

The Idevance organization model is a one-person company. The Idevance Owner is the single final decision authority for the unified cross-repository cleanup contract. No five-person approval structure, separate human appointments or five signatures are required.

The five component boundaries remain distinct technical evidence responsibilities:

- **AI-PM:** canonical resource identity/generation, business eligibility, reservation, authorization, atomic consume, durable Inbox and audit.
- **SEM:** bound/unbound release-completion evidence, binding fence, opaque relay, producer sequence, durable delivery and ACK.
- **Windows Runner:** Job Object/process proof, local materialization identity, mutation exclusion, handle non-escape, filesystem inventory and journal.
- **Linux Runner:** cgroup/process proof, local materialization identity, mutation exclusion, descriptor non-escape, filesystem inventory and journal.
- **Repository/Git:** immutable Worktree identity, Git topology/lineage, content inventory and preservation capability.

For each boundary, the coordinating assistant consolidates exact source revisions, implementation facts, test evidence, capability gaps and contradictions into one evidence matrix. Optional external LLM reviews may provide independent advisory analysis; they do not receive decision authority and their opinions are not formal ratification.

The Owner reviews the consolidated contract once and records ACCEPT / ACCEPT WITH CHANGES / REJECT for the cross-repository baseline. A component's implementation/capability claim still requires concrete evidence; Owner acceptance of a design statement does not make an unimplemented capability true.

WS-0 cannot be marked Contract Baseline Confirmed until:
1. OR-01…OR-09 are mapped to exact component contracts, enforcement points and observable evidence.
2. Cross-component conflicts and unsupported cases are either resolved or explicitly retained as blockers.
3. DEV-REVIEW-023 bounded amendments and the relevant acceptance scenarios are incorporated into the reviewed contract revision.
4. The Owner's unified disposition is recorded against that exact revision.
5. Platform capability sign-off and independent security review are accurately tracked as separate gates; neither is implied by the unified Owner confirmation.

This process does not freeze the protocol or authorize implementation, migrations, destructive tests, host operations or physical cleanup.
 
## 4. Authorization and non-authorization

This decision authorizes recording the Owner-approved design baseline and proceeding with bounded documentation/contract refinement needed for contract-owner review.

It does **not** authorize:
- protocol freeze or declaring WS-0 fully ratified;
- business source-code changes in AI-PM, SEM, Windows Runner or Linux Runner;
- API/DB schema changes or migrations;
- destructive or fault-injection tests against real workspaces;
- host operations or physical cleanup;
- merge, release or deployment.

Any implementation, migration, test execution, host operation or destructive action requires its own explicit authorization and bounded scope.

## 5. Required follow-through

1. Preserve OR-01…OR-09 as the Owner-approved technical decision baseline; do not alter their semantics while reconciling evidence.
2. Maintain one component evidence matrix covering AI-PM, SEM, Windows Runner, Linux Runner and Repository/Git.
3. Submit one unified cross-repository contract revision to the Owner for confirmation.
4. Track Windows/Linux platform capability evidence and independent security review separately from Owner confirmation.
5. Keep protocol freeze, implementation authorization, schema/API migration, destructive testing, host operations, physical cleanup, merge, release and deployment behind their own explicit gates.
6. Consolidate OR-01/02/05/06/07 into one exact logical cross-repository contract candidate for unified Owner confirmation; the confirmed text is [V0.3](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md) (bounded textual revision of [V0.2](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.2.md), itself a bounded revision of [V0.1](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.1.md) per DEV-REVIEW-024 CHANGES_REQUIRED / Owner ACCEPT WITH CHANGES; V0.2 Owner-confirmed 2026-12-13 with conditions, see §6; V0.3 Owner-confirmed 2026-12-13, see §7).

## 6. Unified cross-repository contract confirmation — 2026-12-13

On 2026-12-13 the Idevance Owner recorded **ACCEPT** for [WS-0 Unified Cross-Repository Logical Contract V0.2](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.2.md), exact blob `b355709406893c0fbb660725bf14de9729b74c3f` at commit `98b048ed3e8aae65519f4a7b5e0375c2340dceef`, as the unified WS-0 cross-repository logical contract baseline, with conditions C-1…C-5 recorded in [DEV-REVIEW-025](../reviews/DEV-REVIEW-025-ws0-unified-contract-v0-2-follow-up-review.md) §6 and in the [WS-0 confirmation material](../plans/DEV-PLAN-007-WS0-contract-owner-ratification-response-pack.md) §10.

Review chain: V0.1 (blob `abb8e00d81f37f1bb9d2e69efb447532514f082e`) → DEV-REVIEW-024 CHANGES_REQUIRED / Owner ACCEPT WITH CHANGES → V0.2 → DEV-REVIEW-025 PASS WITH FOLLOW-UP → Owner ACCEPT with conditions.

§3 conditions at confirmation:

1. OR-01…OR-09 are mapped to authority, enforcement and evidence in V0.2 §§2–9 and the component evidence matrix; uninspected paths remain UNKNOWN under the V0.2 §12 evidence limits.
2. Cross-component conflicts and unsupported cases are retained as explicit blockers in V0.2 §10.
3. The DEV-REVIEW-023 bounded amendments and acceptance scenarios are carried by the Owner-approved V1.3.1 and traced in V0.2.
4. The unified disposition is recorded against the exact V0.2 blob.
5. Platform capability sign-off and independent security review remain separate gates and are not implied by this confirmation.

OR-01…OR-09 technical semantics are unchanged. Two clarifications form part of this confirmation and are to be reflected in the source wording at the next bounded revision: the OR-06 reservation row is read per V1.3.1 §O.2 (at most one non-terminal reservation per resource generation; terminal reservations are never reopened; a replacement is a new record with a new `reservation_id`), and the OR-05 message family comprises the names confirmed in V0.2 §3.4/§5.1, including `cleanup.hold_or_revoke`.

This confirmation does not freeze the protocol and does not authorize implementation, migrations, tests, host operations, physical cleanup, merge, release or deployment. Protocol freeze, platform capability sign-off, independent security review and each implementation workstream remain behind their own explicit gates.

## 7. Unified cross-repository logical contract — V0.3 bounded textual revision confirmation — 2026-12-13

On 2026-12-13 the Idevance Owner recorded **ACCEPT** for [WS-0 Unified Cross-Repository Logical Contract V0.3](../plans/DEV-PLAN-007-WS0-unified-cross-repository-contract-candidate-v0.3.md), exact blob `e16dd37631edfba260c337c097b78c73672a7025` at commit `7277c32e0929e5cc3be1164f1cabce6d3377cbff`, following [DEV-REVIEW-026](../reviews/DEV-REVIEW-026-ws0-unified-contract-v0-3-follow-up-review.md) (independent follow-up review, PASS).

Review chain: V0.2 (blob `b355709406893c0fbb660725bf14de9729b74c3f`) → Owner ACCEPT with conditions C-1…C-5 → V0.3 → DEV-REVIEW-026 PASS → Owner ACCEPT.

V0.3 is the bounded textual revision that implements the conditions attached to the V0.2 confirmation. With this confirmation the unified WS-0 cross-repository logical contract baseline reads as **V0.2 with conditions C-1…C-5 as implemented by V0.3 exact blob `e16dd37631edfba260c337c097b78c73672a7025`**:

- C-1 (the atomic-consume same-generation reading), C-2 (`cleanup.hold_or_revoke` disclosure) and C-3 (new-resource vs new-generation criterion) are now part of the contract text.
- C-4: the FU-3…FU-6 textual corrections are incorporated.
- C-5: the FU-1…FU-5 textual revision is complete and has been re-reviewed (DEV-REVIEW-026 PASS). This satisfies the precondition that was placed before any WS-1/WS-2 implementation authorization; it is not such an authorization.

The two clarifications recorded in §6 — the OR-06 reservation row read per V1.3.1 §O.2, and the OR-05 message family including `cleanup.hold_or_revoke` — are now reflected in the contract text (V0.3 §4.2 and §5.1). The OR-01…OR-09 wording in §2 of this package is unchanged.

Seven P3 notes (DEV-REVIEW-026 N-1…N-7) are registered as non-blocking follow-ups. The unresolved gates retained in V0.3 §10 (OR-03, R-1, R-2, R-9, R-13, R-14, R-16, SEM-relay producer authentication, independent security review, protocol serialization) remain explicit blockers and are not waived.

This confirmation does not freeze the protocol and does not authorize implementation, migrations, tests, host operations, physical cleanup, merge, release or deployment. Protocol freeze, platform capability sign-off, independent security review and each implementation workstream remain behind their own explicit gates.


## 8. WS-2 / WS-5 有界准备审查处置 — 2026-12-13

Owner reviewed the WS-2 / WS-5 bounded-preparation submissions delivered at `dev-ai-om` `a646fb0a0eb9` and records the following dispositions. These decisions are limited to design/documentation work and do not alter the V0.2/V0.3 unified logical contract, V1.3.1 approved baseline, or OR-01…OR-09 semantics.

### 8.1 WS-2 / OR-03

1. **Accept Phase A / Phase B separation.** Phase A is the unbound release-completion path end-to-end (SEM terminal event → authenticated delivery → AI-PM durable Inbox → immutable evidence projection → eligibility-gate consumption), independent of SEM 2.0. Phase B is the bound release-completion path with Runner process/containment-empty evidence and is blocked on SEM 2.0 dispatch/binding plus Runner integration. Phase A acceptance is not OR-03 full completion.
2. **Accept `dispatch_fence_id` as a required Phase A design input.** SEM must atomically persist it with exact `release_id`, `execution_id` and dispatch-fence/request disposition; idempotent retries and replay must preserve the same value. This is a design requirement only. Schema/API/migration/runtime implementation remains unauthorized.
3. **SEM protocol draft remains non-normative.** Draft `f7b96d5d` §7, §13.8, §13.9 and §13.10 may be used as bounded design references for release branching, event delivery/ACK, sequencing/gap handling and unbound-applied semantics. They do not become normative protocol text. OR-03 and confirmed V0.3 prevail on conflict. The JSON Schema draft `83664b08` is not a frozen wire schema.
4. **D-05 / bound process proof is deferred.** D-05 remains DRAFT / CHALLENGE and is not selected or ratified. Phase B must return with WS-3/WS-4 platform capability evidence and a separate Owner decision. R-2 Windows/Linux probes remain unauthorized.
5. **Authorize logical AI-PM callback/Inbox design only.** WS-1/WS-2 may document responsibilities, durable Inbox semantics, deduplication, conflict handling, producer stream ordering, gap/replay and ACK rules. Endpoint path, HTTP wire shape, DB tables/indexes, migrations and implementation are not authorized.

The bounded design reconciliation is recorded in [OR-03 release-completion evidence projection design V0.2](../plans/DEV-PLAN-007-WS2-or03-release-completion-evidence-design-v0.2.md). V0.1 remains unchanged as historical submission. V0.2 is Proposed and requires independent follow-up review; this Owner disposition does not freeze the protocol.

### 8.2 WS-5 / R-1 Git preservation

1. Accept the WS-5 R-1 evidence investigation report as the current bounded source finding for the inspected AI-PM Runner Git adapter baseline `master@3414acda66cee07e8936aaa8734e7ac4ebc5ebf9`. The finding is limited to inspected paths and scan scope; it does not claim a complete repository-wide absence beyond that evidence.
2. Authorize the next bounded **specification-only** stage: Git preservation capability specification, S1–S7 coverage matrix, capability declaration template, fail-closed mapping and acceptance-scenario mapping. Require explicit treatment of linked-worktree per-worktree admin metadata, common Git directory, shared object database, refs/reflogs, alternates and physical deletion-boundary overlap.
3. [WS-5 Git preservation capability specification V0.1](../plans/DEV-PLAN-007-WS5-git-preservation-capability-specification-v0.1.md) is a Proposed draft for independent review, not an approved implementation baseline. Its creation does not authorize code, API/Schema, migration, tests, host operations or physical cleanup.
4. Keep R-2 platform probes unauthorized. Keep Repository caches/mirrors outside V1 scope.

### 8.3 Task lifecycle and continuing gates

- DEV-TASK-058 and DEV-TASK-061 may proceed only within their bounded documentation/specification scope. Neither Task may be marked Completed from preparation or specification delivery alone.
- Any implementation, API/Schema/migration, test execution that mutates a real filesystem, platform probe, host operation, physical cleanup, protocol freeze, merge, release or deployment requires separate explicit Owner authorization.
- DEV-TASK-056 remains In Review until all outstanding Owner items, including N-4 and the OR-06 source-package disposition, are explicitly resolved and the WS-0 exit decision is recorded.
