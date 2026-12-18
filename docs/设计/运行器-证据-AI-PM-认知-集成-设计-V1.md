# Runner Evidence → AI-PM Cognition Integration Design V1

- Design ID: `DESIGN-RUNNER-COGNITION-01`
- Related task: [DEV-TASK-022](../dev/tasks/DEV-TASK-022-runner-evidence-ai-pm-cognition-integration-design.md)
- Status: **Draft — architecture proposal, not implementation authorization**
- Date: 2026-12-07
- Scope: AI-PM, SEM, Linux Runner, Windows Runner; ProjC and PC integration

## 1. Executive decision

Linux and Windows Runners should become **authenticated evidence producers**, not cognition writers.

The proposed architecture has two distinct evidence paths:

1. **Technical-state path**: Runner host and repository observations → SEM-authenticated collection/transport → AI-PM evidence intake → ProjC candidate source/evidence/proposal → human decision and publication.
2. **Execution-validation path**: Run/Task/Requirement/Design/ADR pins → SEM dispatch and Runner execution → signed execution/test evidence → AI-PM Run/Delivery/Review records → optional typed evidence association to PC Feature/Scenario → human acceptance under the owning domain.

The paths may share a common evidence envelope and identity framework, but they must not collapse into one generic “Runner updates cognition” operation.

**No direct Runner write to PC or ProjC is allowed. No automated publication is proposed.**

## 2. Current-state baseline

The 2026-12-07 audit recorded the following heads:
| Repository | Audited head | Observed state and qualification |
|---|---|---|
| ai-pm | `c966f7ca421691e0676ccd965f38b81b46a35fa5` | SEM SDK adapter dispatch/sync/release wiring; ProjC repo-analysis proposal pipeline; no verified complete real Runner → Delivery → Acceptance loop |
| smark-sem | `4c4bce7038d1d67b49fdea13e74bf94ce85810a9` | Signed Platform APIs and Runner identity service; Runner Data Channel V1 still review-gated at audit time |
| smark-linux-runner | `0e135683adf4744a845b8d80a33857c07287e264` | Local process/cgroup supervisor; SEM enrollment/data channel gated |
| smark-window-runner | `1203a07472177485f56e3d086225e2fc8f06b460` | .NET 10/WPF supervisor, Job Object containment; SEM enrollment/WSS and delegated-grant integration gated |

These are audit anchors only. Implementation planning must refresh exact HEADs, open PRs, contracts and CI before committing to any repository-level change.

### 2.1 Existing domain boundaries

- **SEM** coordinates execution, Runner identity/protocol and execution-facing data exchange.
- **AI-PM Run** owns project execution intent, task/revision binding, dispatch control-plane records, fencing and lifecycle aggregation.
- **Runner** supervises local processes and reports observations/results; it does not decide project truth.
- **ProjC** owns technical project cognition: `repository`, `tech_stack`, `repository_module`.
- **PC** owns product cognition: feature, scenario, actor, capability, process and product semantics.
- **Delivery / Review / Human Acceptance** are separate from process completion and from cognition publication.

### 2.2 Existing ProjC path is not Runner ingestion

AI-PM currently has a repository-analysis route through `derive_projc_cognition` and `projc::propose_from_analysis`. This proves a governed repository-analysis → ProjC proposal path exists at the audited baseline. It does not prove SEM or either Runner is currently a ProjC evidence producer.

The design may reuse ProjC's source/evidence/proposal governance only after a source-kind and intake contract is explicitly designed. At the audited source baseline, `projc::proposal.rs` has a closed `ORIGIN_KINDS` allowlist (`ai_agent`, `kb_memory`, `manual_input`, `requirement_change`, `conflict_resolution`, `repo_analysis`); `projc.source.source_kind` has its own broader CHECK allowlist (including `product_cognition` and `repo_analysis`, alongside KB/requirement/manual/external source kinds). The analysis handler creates `repo_analysis` proposals. There is no `runner_observation` origin in that baseline. Runner observations have different issuer, freshness, host scope and trust properties. Adding a Runner-origin path therefore requires an explicit ProjC domain/API/schema/audit/authorization change proposal, not merely calling `propose_from_analysis`.

## 3. Responsibility and trust boundaries

| Component | Owns | Must not own |
|---|---|---|
| Linux / Windows Runner | Local host facts, supervisor state, process observations, execution/test outputs, local evidence packaging | Project truth, cognition approval, cross-project authorization, PC/ProjC publication |
| SEM | Runner enrollment/identity, authenticated transport, dispatch protocol, execution-side event/receipt integrity, delivery of evidence to AI-PM | Product semantics, ProjC/PC object lifecycle, human acceptance |
| AI-PM Run/Delivery | Project/task/revision binding, run lifecycle, dispatch fencing, delivery/review/acceptance records | Unverified host inventory authority; Runner identity issuance if owned by SEM |
| AI-PM evidence intake | Validate issuer, binding, schema, signature, replay, scope, size, freshness and policy; preserve raw/normalized provenance | Rewriting source facts as if observed by AI-PM |
| ProjC | Technical objects, evidence, proposals, decisions and published technical cognition | Product feature/scenario truth |
| PC | Product objects, product semantics, typed validation/evidence associations and governed publication | Host inventory or repository module ownership |
| Human reviewer/Owner | Decide formal cognition publication and acceptance where required | Bypassing audit trail |

**Trust rule:** a payload field such as `project_id`, `repository_id`, `task_id` or `feature_id` is not trusted merely because the Runner supplied it. AI-PM must derive or verify scope from authenticated enrollment, SEM dispatch grants and server-owned Run/Task bindings.

## 4. Evidence taxonomy

Do not use one undifferentiated “runner telemetry” object. At minimum distinguish:

| Evidence class | Example | Primary domain | Typical lifetime |
|---|---|---|---|
| Runner identity/attestation | enrolled Runner ID, platform, key epoch, supervisor version | SEM identity/audit | identity lifecycle |
| Host inventory | OS build, architecture, CPU/RAM class, installed tool versions | **SEM operational Runner/host inventory by default; not a ProjC object** | short-lived; refresh/expiry |
| Runner capability | supported isolation, process supervision, network/data-channel features | **SEM/Runner capability registry by default; promote only a repository/project technical claim with independent scope evidence** | versioned by Runner release |
| Repository observation | checkout URL/identity, observed commit, module/build manifest facts | ProjC candidate evidence | commit-anchored |
| Run environment snapshot | selected toolchain versions, environment profile, container/image digest, resource limits | Run evidence; selected facts may inform ProjC | immutable per Run |
| Process outcome | started/exited/timeout/cancelled/exit status | Run lifecycle | immutable per attempt |
| Test/quality result | test suite identity, command digest, test counts, report/artifact digest | Delivery/Review evidence | immutable per attempt |
| Product validation claim | Feature/Scenario + Requirement revision + test evidence + result | PC-linked validation evidence | governed, scope-limited |
| Human acceptance | reviewer, decision, scope, rationale | Acceptance domain | immutable decision record |

Important distinction:
- A Runner host having .NET installed is a host observation, not proof a repository targets .NET.
- A repository manifest declaring Rust is repository evidence, not proof a specific Runner used a particular Rust toolchain.
- A Run snapshot saying Rust 1.x was used is execution evidence, not proof all project builds use that version.
- A green process exit is not a test pass; a test pass is not automatically Feature acceptance.

## 5. Evidence envelope proposal

Define a versioned, canonical, size-bounded envelope. This is a contract proposal, not an existing API claim.

Required logical fields:

| Field | Meaning |
|---|---|
| `envelope_version` | Schema version and compatibility contract |
| `evidence_id` | Globally unique stable evidence identifier |
| `issuer` | Authenticated Runner identity and key/credential epoch; resolved server-side |
| `producer_component` | Supervisor/collector/test adapter and version |
| `evidence_class` | Enumerated taxonomy value |
| `subject` | Host, repository, module, Run, Task, Delivery or validation claim |
| `scope_binding` | Server-verifiable project/repository/run binding; never accepted from an untrusted claim alone |
| `source_anchor` | Observed repository URL identity and commit SHA, or Run/Task/Requirement/Design revision pins |
| `observed_at` | Producer observation timestamp |
| `received_at` | Server receipt timestamp |
| `sequence` | Issuer-scoped monotonic sequence or equivalent anti-replay token |
| `payload_digest` | Digest of canonical payload or referenced artifact |
| `integrity` | Signature/MAC reference and key epoch, verified by SEM/AI-PM trust chain |
| `freshness` | Valid-from/expiry or policy-defined freshness class |
| `provenance` | Collector, command/test definition digest, source path/manifest and transformation chain |
| `redaction_profile` | Applied redaction policy/version and redaction outcome |
| `artifact_refs` | Opaque, authorization-checked references with digest/size/media type |
| `correlation` | SEM dispatch ID, Run ID, attempt/generation and trace/correlation IDs |

Requirements:
- Canonical serialization and signature coverage must be specified; signatures cover all security-relevant fields and payload digest.
- Distinguish Runner-to-SEM transport authentication, Runner-origin evidence attestation, and SEM receipt signature. A SEM receipt proves SEM accepted a particular payload; it does not independently prove the payload's host-side truth.
- Align with the actual SEM Data Channel V1 contract before inventing a new signature layer: the draft reuses enrolled Runner identity plus key-version-bound PoP data sessions and SEM Service Identity signing, but does not define a separate Runner-signed evidence envelope. It also explicitly remains internal HTTP (not transport security) and excludes evidence-fetch endpoints. Distinguish authenticated channel/session, SEM durable receipt, and truth of the host observation. A SEM receipt proves acceptance of a payload, not correctness of the observation. Any additional Runner-signed evidence envelope, hardware attestation, or artifact-fetch channel is a new protocol extension requiring separate design and approval; do not silently add a parallel crypto stack.
- Large logs/reports travel as bounded, content-addressed artifacts, not unbounded inline JSON.
- The server assigns `received_at`; the Runner cannot backdate receipt.
- Clock skew is recorded and handled; `observed_at` is not sufficient anti-replay protection.
- Duplicate evidence IDs with identical digest are idempotent; same ID with different digest is a security conflict.
- Sequence windows, nonce consumption or equivalent replay protection must survive service restart.
- Unknown schema versions fail closed or enter a quarantined compatibility path; never silently reinterpret fields.

## 6. Identity, binding and authorization

### 6.1 Identity chain

Proposed trust chain:

1. Runner is enrolled and has a SEM-recognized identity.
2. Runner authenticates to SEM using the approved credential/key lifecycle.
3. SEM validates enrollment status, key epoch, revocation and platform identity.
4. Dispatch grants bind an execution to an AI-PM Run/attempt/generation and constrain what the Runner may report.
5. SEM returns authenticated evidence with the Runner issuer preserved.
6. AI-PM verifies SEM authenticity and resolves the Run/Task/project/repository scope from its own records.

Runner self-asserted project/repository IDs are hints only. The authoritative binding is the server-side dispatch/enrollment record.

### 6.2 Authorization invariants

- A Runner cannot choose or expand its project scope.
- A Runner cannot submit evidence for a Run not assigned to its authenticated identity/dispatch grant.
- A Runner cannot mutate Task, Requirement, Design, ADR, PC or ProjC lifecycle state.
- A revoked Runner/key epoch cannot submit new accepted evidence; late evidence is quarantined or rejected by policy.
- A Runner reassigned to another project receives a new binding; old evidence remains under its original project/run scope.
- Delegated grants are least-privilege, short-lived, audience-bound and revocable; avoid long-lived broad project tokens.
- Human approval remains a separate interactive authorization path.

## 7. Data flow A — technical observations to ProjC

1. SEM enrollment/health establishes authenticated Runner identity and capability version.
2. A project-authorized collection request is issued with a bounded scope and policy; collection does not grant repository write access.
3. Runner collects allowed host facts and repository observations. It records source anchor (repository identity + observed commit) and collector/tool versions.
4. Runner packages evidence using the versioned envelope and uploads through SEM.
5. SEM authenticates issuer, validates enrollment/key epoch, sequence/replay, payload integrity, size and schema, then forwards a signed/verified receipt.
6. AI-PM evidence intake resolves project/repository binding from authorized records; validates repository identity and observed commit against project configuration and policy.
7. AI-PM stores immutable raw evidence/receipt metadata separately from normalized claims. Normalization records parser/version and retains a link to original digest.
8. ProjC adapter maps only eligible technical claims to `repository`, `tech_stack` or `repository_module` candidates. Unsupported claims remain evidence, not invented objects.
9. Existing ProjC source/evidence/proposal lifecycle creates a candidate proposal. The source kind/origin must distinguish Runner observation from `repo_analysis`; do not mislabel it as repository analysis.
10. A human reviews source, commit, age, conflicts and claim confidence. Publication uses existing ProjC decision/publication controls.
11. New observations after publication create a new evidence/revision/proposal or mark prior facts stale; they never silently rewrite a published snapshot.

### 7.1 Host facts vs repository facts

Keep host-scoped and repository-scoped subjects distinct. A Runner host may execute many projects; one project may use many Runners. Do not copy host inventory into a repository-level `tech_stack` claim without repository evidence or an explicit inference record.

A technical claim should include:
- subject and scope;
- observed value and normalized value;
- evidence digest and producer;
- repository commit if relevant;
- observed time and freshness;
- confidence and method (direct observation, manifest parse, command output, inference);
- conflicts and supersession links.

## 8. Data flow B — execution evidence to Run/Delivery and PC links

1. AI-PM creates/authorizes a Run against an exact Task revision and approved execution context.
2. SEM dispatch is bound to Run ID, attempt/generation, Task revision and authorized repository/commit.
3. Runner executes under platform-specific containment and captures the environment snapshot, command/test definition digest, process events and outputs.
4. SEM verifies Runner identity, dispatch binding, event ordering, integrity and terminal receipt.
5. AI-PM reconciles evidence to its Run control-plane state. A process exit is one lifecycle fact; it does not imply Delivery or acceptance.
6. Delivery submission packages declared outputs and test evidence under the existing Delivery contract.
7. Review evaluates the submitted evidence; human Acceptance remains a separate decision.
8. A test or validation may be associated with a PC Feature/Scenario only after a PC-owned relationship/evidence contract is verified. The audited `ProjC implements` relation between `repository_module` and PC `feature_module` is an implementation mapping, **not** a test-validation relation. However, PC already has a typed `pc.evidence` mechanism: `register_evidence` can attach `test_result` evidence to a specific PC object revision (including a Feature object revision) with commit/file locator and immutable evidence hash. What is not established is a first-class, strongly pinned Feature/Scenario-to-Run/Delivery association: the current evidence contract has no dedicated Run ID, delivery/attempt ID, verifier-definition revision, or environment snapshot fields. Therefore preserve Run/Delivery as the execution record and treat PC `test_result` as a governed evidence attachment, not proof that a complete Run-to-Scenario traceability contract exists.
9. PC evidence association must not automatically create a new Feature/Scenario, mark a Feature complete, or publish a PC version. Any formal product cognition mutation uses the PC domain's own proposal/approval/publication lifecycle.

### 8.1 Validation strength vocabulary

Do not model these as one linear confidence ladder. Separate at least four orthogonal dimensions: (a) execution outcome, (b) verification result, (c) review decision, and (d) human acceptance. Example values are:

- Execution outcome: `started`, `completed`, `failed`, `timed_out`, `cancelled` (Run lifecycle facts).
- Verification result: `not_run`, `passed`, `failed`, `inconclusive`, each tied to a named test/acceptance-criterion verifier and exact source/environment pins.
- Scenario coverage: `not_mapped`, `exercised`, `partially_exercised`; this means the scenario path was exercised, not that the product behavior is correct.
- Review decision: `not_reviewed`, `approved`, `rejected`, `needs_changes`, owned by the Review domain.
- Human Acceptance: `not_decided`, `accepted`, `rejected`, owned by the Acceptance domain and scoped to a delivery/revision.

These dimensions are not a single ordered ladder: a Scenario may be exercised while its test fails; a delivery may be reviewed but not accepted. No dimension may be inferred solely from process exit code or Runner self-description.

## 9. Linux / Windows parity

| Concern | Linux Runner | Windows Runner | Shared contract |
|---|---|---|---|
| Process containment | cgroup/process supervisor evidence | Job Object/process supervisor evidence | normalized resource/containment claims plus platform-native details |
| OS identity | distro/kernel/architecture | Windows edition/build/architecture | host-scoped versioned inventory |
| User/session | service/user namespace details, redacted | service vs interactive session, logon/session constraints | explicit execution identity/session class |
| Toolchains | installed and selected tool versions | installed and selected tool versions | tool name/version/path digest, not raw secret-bearing env |
| Resource controls | cgroup CPU/memory/io limits where supported | Job Object CPU/memory/process limits where supported | normalized limits + native mechanism |
| Network/data channel | transport and policy result | WSS/network/session constraints | authenticated channel status |
| Artifacts | filesystem paths/content digests | filesystem paths/content digests | opaque artifact refs and redaction |
| Supervisor health | service/process/cgroup state | Windows service/WPF supervisor state | heartbeat, version, health and failure reason |

Parity means equivalent semantics and evidence quality, not identical OS fields or implementation. Platform-specific evidence must remain queryable.

## 10. Security, privacy and integrity

Threats to address:
- stolen Runner credential or compromised host;
- forged project/repository/run identifiers;
- replayed, reordered or duplicated events;
- cross-project evidence injection;
- stale host reassignment and revoked keys;
- maliciously large or malformed payloads/artifacts;
- secret exfiltration through environment dumps, logs, paths or test output;
- artifact substitution after upload;
- compromised collector/parser or false test report;
- clock manipulation and false freshness;
- confused-deputy behavior across SEM and AI-PM.

Required controls:
- authenticate issuer and bind evidence to a specific dispatch/enrollment context;
- sign canonical payload digests and verify key epoch/revocation;
- durable replay/idempotency ledger and generation fencing;
- server-side project/repository/Run binding;
- strict schema, payload, artifact count and size limits;
- secret-pattern and policy-based redaction before upload, plus server-side scanning;
- never collect full environment variables by default; use allowlists;
- avoid raw usernames, home paths, IPs and machine identifiers unless necessary and approved;
- content-addressed artifacts, immutable digest references and access-controlled retrieval;
- audit every accept/reject/quarantine/normalize/propose/publish action;
- least-privilege grants and independent human approval.

A compromised Runner can still lie about facts it observes locally. Signature proves issuer and integrity, not truth. High-impact claims require corroboration, reproducible collection or independent evidence.

## 11. Freshness, drift, revocation and reconciliation

- Host inventory is ephemeral and must expire according to evidence class.
- Repository observations are anchored to an exact commit; branch movement does not rewrite the old observation.
- Run environment snapshots are immutable for that attempt.
- Toolchain drift creates a new observation; it does not overwrite the prior snapshot.
- Revocation blocks new evidence acceptance from the revoked identity/key epoch. Historical evidence remains attributable but may be marked trust-compromised.
- Duplicate delivery is idempotent by stable evidence identity and digest.
- Same identity with different digest is quarantined as integrity conflict.
- Out-of-order events are reconciled using sequence/generation and authoritative Run state; do not regress terminal states.
- Partial uploads remain incomplete and cannot become eligible evidence until digest/length/receipt verification succeeds.
- Repository reassignment requires explicit server-side binding update and does not migrate historical evidence.
- Conflicting observations remain visible with source/time/scope; do not silently pick the newest value if issuers or scopes differ.
- Failed normalization must preserve raw evidence and permit deterministic reprocessing with a new parser version.

## 12. Storage and domain placement proposal

This is a logical placement proposal; exact table/service boundaries require source-level design after current-head re-audit.

| Record | Suggested authority | Notes |
|---|---|---|
| Runner identity/enrollment/key epoch | SEM | SEM-owned identity and revocation lifecycle |
| Dispatch grant and execution assignment | AI-PM + SEM contract | AI-PM Run scope; SEM execution authorization |
| Raw evidence envelope and receipt | Evidence intake / execution evidence store | Immutable, content-addressed, retention-controlled |
| Normalized technical claims | AI-PM evidence layer linked to ProjC | Must preserve raw digest and parser provenance |
| ProjC source/evidence/proposal | ProjC domain | Existing human-governed formalization path |
| Run/process/test results | AI-PM Run/Delivery and SEM event/receipt records | Distinct from cognition |
| PC validation association | **Unverified; requires PC-owned contract** | The current `implements` relation is not validation evidence. Do not claim existing support; keep Run/Delivery evidence authoritative until a PC-owned typed model is approved |
| Human review/acceptance | Review/Acceptance owning domain | Immutable actor and decision provenance |

Do not create duplicate Runner identity registries in AI-PM if SEM owns identity. Do not store unbounded raw logs in relational rows. Keep artifact bytes in the designated artifact service with digest and authorization references.

## 13. Failure and recovery matrix

| Failure | Required behavior |
|---|---|
| Runner offline | No fabricated heartbeat; mark observation stale after policy TTL |
| SEM unavailable | bounded local buffering only if approved; durable sequence; retry with backoff |
| AI-PM intake unavailable | SEM retains authenticated receipt/outbox until acknowledged; no silent drop |
| Invalid signature/revoked key | reject or quarantine; security audit; no cognition proposal |
| Unknown schema | fail closed/quarantine; compatibility alert |
| Cross-project/run binding mismatch | reject; do not reveal other project existence |
| Duplicate same digest | return prior receipt/idempotent result |
| Duplicate ID, different digest | quarantine and security incident |
| Artifact missing/digest mismatch | evidence incomplete; cannot advance to validation |
| Parser failure | preserve raw evidence; retry deterministic normalization |
| ProjC conflict | create reviewable conflict/proposal; never overwrite published fact |
| PC association unsupported | retain execution evidence; do not invent a schema shortcut |
| Review/Acceptance failure | preserve prior Run/Delivery result; no implied acceptance |

## 14. Phased implementation proposal

Implementation is deliberately not authorized by this design.

- **Phase 0 — contract and source re-audit:** refresh default-branch heads, PR states, SEM Data Channel gates, SDK versions, existing event/receipt schemas, AI-PM evidence storage and ProjC/PC write contracts.
- **Phase 1 — identity and evidence contract:** settle envelope, signing, replay, grant binding, schema compatibility and privacy rules across SEM/Linux/Windows.
- **Phase 2 — execution evidence closure:** complete real Runner enrollment/data channel, event ordering, terminal receipt, artifact integrity and AI-PM Run reconciliation before cognition ingestion.
- **Phase 3 — technical evidence intake:** introduce bounded host/repository observation collection and AI-PM evidence intake; initially read-only/quarantined, then ProjC proposal generation after security acceptance.
- **Phase 4 — product validation association:** define PC-owned typed links from exact Feature/Scenario and requirement revision to test/Delivery evidence; human review/acceptance gates remain intact.
- **Phase 5 — operational acceptance:** Linux cgroup-v2 and Windows service/interactive-session acceptance, revocation/replay/cross-project adversarial tests, failure recovery, audit completeness and retention verification.

Each phase requires its own explicit implementation authorization and repository-specific acceptance. Do not start Phase 3 before Phase 2's real execution evidence loop is accepted.

## 15. End-to-end acceptance matrix

1. Enrolled Linux Runner reports host inventory; issuer, key epoch and freshness validate.
2. Enrolled Windows Runner reports equivalent normalized host/toolchain facts with platform-native session details.
3. A Runner cannot spoof another project, repository, Task, Run or Feature binding.
4. Revoked Runner/key epoch cannot submit new accepted evidence.
5. Replayed sequence/evidence ID is idempotently rejected or returns prior receipt.
6. Same evidence ID with altered payload is quarantined.
7. Runner host inventory is not automatically copied into repository `tech_stack`.
8. Repository observation is anchored to the observed commit and cannot mutate after branch movement.
9. Run evidence binds exact Run attempt/generation and Task revision.
10. Process exit success does not produce test-pass, Delivery acceptance or PC validation.
11. Test evidence is bound to test definition digest, commit, environment and artifacts.
12. Missing/altered artifact prevents validation promotion.
13. ProjC candidate preserves source, evidence, confidence, commit and freshness.
14. AI-only principal cannot approve or publish ProjC cognition.
15. PC Feature/Scenario association names exact target/revision and validation scope.
16. A passing test for one Scenario does not mark unrelated Features complete.
17. Human Acceptance remains distinct from Runner process completion and Review.
18. Cross-project reassignment does not move or expose historical evidence.
19. Secret-bearing environment/log output is redacted or rejected.
20. SEM/AI-PM outage recovery has no silent evidence loss or duplicate state transition.

## 16. Open decisions and review gates

The following require Owner or security/architecture review before implementation:
- Whether Runner host inventory remains SEM operational metadata by default; only repository-scoped, independently supported technical claims may be proposed to ProjC.
- Whether ProjC adds a first-class `runner_observation` source/origin path, including allowed actors, audit semantics, evidence linkage and migration strategy.
- Whether PC requires a new typed Feature/Scenario validation-evidence model; existing `implements` links must not be reused as test evidence.
- Exact evidence retention classes and artifact retention policy.
- Which evidence classes may be collected unattended versus only under an explicit project-authorized collection request.
- Whether PC validation association reuses existing typed relationship/evidence tables or requires a new PC-owned model.
- Required corroboration level for high-impact technical claims and product validation.
- Whether offline Runner buffering is allowed, its maximum duration/size and encryption requirements.
- Final schema ownership and cross-repository protocol versioning.

## 17. Authorization boundary

This document is a design proposal only. It does not authorize code, schema, protocol, credential, enrollment, host, CI, PR, merge, deployment or release changes in any repository. A separate explicit Owner authorization is required for each implementation tranche.

## Appendix A — terminology guardrails

- Runner is an evidence producer and process supervisor, not PC/ProjC.
- SEM is the execution coordination and Runner protocol boundary, not the cognition authority.
- ProjC is Project Cognition, not PC.
- PC is Product Cognition, not Project Cognition.
- Run success, test pass, Delivery submission, Review and Human Acceptance are distinct states.
- Evidence can support a cognition proposal; evidence is not itself a published cognition fact.


## 18. V1.1 refinement — ownership, intake contract and integrity gates

This section makes the next design revision more concrete. It is still a proposal and does not describe implemented APIs or approved schema changes.

### 18.1 Source-of-truth ownership matrix

| Fact | Authoritative owner | Project-visible? | Cognition treatment |
|---|---|---|---|
| Runner identity, enrollment, key epoch, supervisor health | SEM | Only authorized operational metadata | Never a PC/ProjC fact by itself |
| Host inventory (OS build, CPU/RAM, installed tools, host identifiers) | SEM/Runner operational registry | No by default; shared-host data is especially restricted | Do not create ProjC objects from host inventory |
| Runner capability (cgroup, Job Object, isolation, transport support) | SEM/Runner release capability contract | Operational capability only | ProjC promotion only if a project architecture decision explicitly adopts that capability and records independent evidence |
| Repository identity and observed commit | AI-PM repository binding + repository source | Yes, within project authorization | ProjC repository source/evidence |
| Repository tech-stack declaration | Repository manifests/build files at exact commit | Yes, within project authorization | ProjC tech_stack candidate, with path/commit/digest and parser provenance |
| Repository module/build graph | Repository source at exact commit | Yes, within project authorization | ProjC repository_module candidate only when discovery evidence supports module boundaries |
| Per-Run environment snapshot | AI-PM Run context, corroborated by Runner/SEM receipt | Run participants under authorization | Immutable Run evidence; never overwrite general project tech_stack |
| Process and test results | Run/Delivery evidence | Run/Delivery authorization | Not cognition truth by default |
| Feature/Scenario validation claim | PC-owned contract plus Run/Delivery evidence | Project-authorized product context | No PC association until the PC-owned model is verified/approved |
| Review and Human Acceptance | Existing Review/Acceptance domains | Authorized project participants | Never inferred from Runner result |

### 18.2 ProjC Runner-origin intake contract proposal

Current-source facts at the audited AI-PM baseline:
- ProjC object types are limited to repository, tech_stack and repository_module.
- `projc.proposal.origin_kind` has a six-value allowlist ending in `repo_analysis`.
- `projc.source.source_kind` is separately constrained; the audited baseline records product_cognition and repo_analysis source kinds.
- The current repository-analysis worker calls `derive_projc_cognition` and `projc::propose_from_analysis`; this is not a generic Runner evidence intake API.

Proposed future contract, subject to schema/API review:
1. Add an explicitly named Runner-origin source kind and proposal origin kind (candidate name: `runner_observation`); do not overload `repo_analysis`.
2. Add a dedicated application entry point that accepts only verified evidence references and a server-resolved project/repository binding. It must not accept arbitrary Runner-supplied project IDs as authority.
3. Preserve the SEM receipt ID, Runner issuer/key epoch, evidence ID/digest, repository identity, commit SHA, collector/parser version and observation time in source/evidence provenance.
4. Use a service principal representing the verified ingestion service for audit attribution. Preserve the Runner issuer as evidence provenance; do not impersonate a human actor or allow the service principal to approve/publish.
5. Map only repository-scoped claims to the existing three ProjC object types. Host inventory remains outside ProjC.
6. Reuse the existing ProjC proposal/decision/publication lifecycle only after a human-governed proposal is created. Formal approval and publication remain human-only.
7. Before implementation, inspect the actual `source_kind` CHECK, `origin_kind` CHECK, source/evidence API signatures, actor authorization and audit requirements at the then-current AI-PM HEAD. A migration must be explicit and backward-compatible with existing rows.

### 18.3 Multi-layer idempotency matrix proposal

Idempotency must be enforced at each persistence boundary; an upstream deduplication key is not sufficient.

| Layer | Candidate stable key | Duplicate behavior | Integrity conflict |
|---|---|---|---|
| Runner event | (runner identity, key epoch, sequence, dispatch generation) | Return prior acknowledgement | Same sequence with changed digest → quarantine |
| SEM receipt | SEM receipt ID + payload digest | Return prior receipt | Same receipt ID with changed payload → reject/security audit |
| AI-PM raw evidence | evidence ID, issuer and digest | Reuse immutable raw evidence | Same evidence ID with changed digest → quarantine |
| Normalized claim | (evidence ID, normalizer version, claim key) | Reuse deterministic normalized claim | Different output for same parser/version → nondeterminism incident |
| ProjC source | (project, repository, source kind, evidence digest, source anchor) | Reuse source only if exact identity and provenance match | Same logical source with changed provenance → new version or conflict, never silent overwrite |
| ProjC evidence | Existing ProjC evidence identity constraints plus raw evidence reference | Reuse matching evidence | Mismatch → conflict/quarantine |
| ProjC proposal | (project, origin, source/evidence set, target version, proposal fingerprint) | Return/reconcile existing pending or terminal proposal | Changed member set or target version → distinct proposal or explicit supersession decision |
| PC validation association | (project, PC object/revision, Run attempt, verifier definition, evidence digest) | Reuse exact association | Changed revision/verifier/evidence → distinct association |

These keys are design candidates, not claims about current indexes. In particular, the historical audit noted ProjC source registration lacks row-level natural-key deduplication; the current schema must be rechecked and a database constraint or transactional ledger designed before relying on retry safety.

### 18.4 Cryptographic trust profile proposal

Keep three separate proofs:
- **Channel authentication**: the peer currently connected to SEM controls an enrolled credential.
- **Runner-origin integrity**: the evidence bytes were produced/endorsed under the Runner's enrolled key epoch.
- **SEM receipt integrity**: SEM accepted a particular payload digest, identity, dispatch binding and receipt time.

V1 trust profile must align with the actual SEM Data Channel V1 contract:
- Use SEM's enrolled per-Runner credential and key-version-bound PoP session as the V1 channel identity; never create a second Runner identity store in AI-PM.
- Treat the SEM receipt as durable acceptance/reconciliation evidence, not as cryptographic proof that the host's report is true.
- The current Data Channel draft does not specify a Runner-signed payload envelope, artifact-fetch endpoint, or hardware attestation. These are explicit V2/extension candidates, not V1 assumptions.
- Internal HTTP mode is plaintext on the controlled network segment and is expressly not transport security. Keep the deployment limitation visible; do not describe the channel as production-secure or mutually encrypted.
- If an evidence-envelope extension is later approved, define key custody, key epoch, rotation/revocation, canonical serialization, digest/signature coverage, test vectors and compromise assumptions in SEM protocol authority first. Hardware attestation is a separate optional tier and must never be inferred from OS type.

### 18.5 Collection authorization and shared-host privacy

Separate two collection classes:

**A. SEM operational health**
- Purpose: Runner online/health, supervisor version, supported protocol and capacity/load signals.
- Authorization: SEM enrollment and operational policy.
- Scope: Runner/host operational registry only.
- Project visibility: denied by default.

**B. Project-authorized repository/run evidence**
- Purpose: repository manifest/module observation or evidence for a specific Run.
- Authorization: project membership and repository binding checked by AI-PM; a bounded SEM dispatch/collection grant identifies exact project, repository, commit, Run (if applicable), allowed collectors and expiry.
- Scope: allowlisted repository roots and declared evidence classes only.
- Shared host: no broad host inventory, other-project paths, process lists, environment dumps or tenant metadata.
- Reassignment: new project binding requires fresh authorization; prior evidence remains under original immutable scope.
- Defaults: no arbitrary environment variables, secrets, home-directory scans, full process command lines, or unbounded logs. Redaction occurs before upload and is checked again server-side.
- Collection failures or denied fields are recorded as omissions; collectors must not silently broaden scope to “make the scan complete”.

### 18.6 Dependency gate checklist

No cognition-ingestion implementation may start until all applicable gates are independently verified at exact commits:

1. SEM Runner identity enrollment, key rotation/revocation and authorization are merged/released and tested.
2. Linux Runner Data Channel integration is merged/released, exact-head CI green, and real-host event/receipt tests pass.
3. Windows Runner WSS/data-channel integration is merged/released, exact-head CI green, including service/interactive-session behavior where supported.
4. Both platforms produce equivalent contract-level evidence with explicit platform-specific qualifiers.
5. SEM validates sequence/replay, generation fencing, payload integrity, artifact digest and terminal receipt.
6. AI-PM reconciles a real Runner Run end-to-end without mock executor, including retries, late events and process exit.
7. Delivery submission, Review and Human Acceptance remain separate and have real integration evidence.
8. Security tests cover cross-project binding, revoked key, replay, altered digest, shared-host scope, secret redaction and artifact substitution.
9. Only after gates 1–8 pass may a read-only/quarantined ProjC evidence intake pilot be considered.

The audit baseline's Draft PRs and mock-executor E2E do not satisfy these gates. Current PR state, exact HEAD and CI must be refreshed when the phase is actually authorized.

Additional exact-baseline clarifications:
- ProjC currently seeds three `object_type` values (`repository`, `tech_stack`, `repository_module`). Relationship and conflict are separate aggregates, not extra `object_type` values.
- `projc.source.source_kind` has a nine-value allowlist in migration 0025; `projc.proposal.origin_kind` has a separate six-value allowlist. A Runner intake would need to extend the appropriate checks independently.
- `projc.register_source` currently inserts without a natural-key uniqueness constraint; the historical contract treats one source per analysis as a call convention. `projc.evidence` has an evidence-identity unique constraint. The V1.1 idempotency proposal must preserve this asymmetry and require a transactional source idempotency ledger/constraint before retryable Runner ingestion.
- PC `register_evidence` already supports `evidence_type='test_result'` attached to a specific PC object revision. It does not provide dedicated Run/Delivery/attempt/verifier/environment pins. Extend this typed evidence path rather than inventing an unrelated second evidence store.



## 19. Second independent review disposition — 2026-12-07

Second review: [DEV-TASK-022 Second Independent Review](../reviews/DEV-TASK-022-SECOND-INDEPENDENT-REVIEW-2026-12-07.md).

The review confirmed the V1.1 responsibility split but tightened four important contracts:
- Current SEM Data Channel V1 covers identity-bound sessions, heartbeat/resource reports, pull delivery, receipts, process observations and release; it does **not** define arbitrary test/artifact evidence transport or a Runner-signed evidence envelope.
- SEM `internal-http` is plaintext and explicitly not transport security. Do not describe current channel evidence as hardware-attested or production-secure.
- PC already supports `test_result` evidence attached to a PC object revision; the missing part is a first-class Run/Delivery/attempt/verifier/environment traceability pin. ProjC `implements` remains unrelated to test validation.
- ProjC has three seeded `object_type` values; relationship/conflict are separate aggregates. `source_kind` and `origin_kind` have separate allowlists; source registration is not row-level idempotent while evidence identity is.

Current cross-repository gate snapshot:
- SEM Data Channel PR #24 and R2 hardening PR #28 remain Draft; PR #28 requires R3 independent review before merge.
- SEM R1 PR #25 and cross-repository G1 PR #26 remain Draft/CHANGES_REQUIRED.
- SEM identity revoke/re-enrollment design PR #33 remains Draft and has separate open owner/review gates.
- Linux and Windows Runner mainlines still do not contain SEM Data Channel clients. Windows README still says WSS while SEM's newer V1 direction is HTTP; this documentation mismatch must be reconciled before implementation.

Disposition: **Conditional acceptance for continued design only; not design freeze or implementation-ready.** DEV-TASK-022 remains In progress. No source/protocol/Runner implementation or runtime action is authorized.


## 20. V1.2 candidate — 2026-12-09 live evidence refresh

Status: **V1.2 candidate revision, still Draft.** This section updates the design's evidence baseline and gate checklist after the 2026-12-09 read-only refresh recorded in [Ledger §12](../plans/DEV-TASK-022-LIVE-CROSS-REPOSITORY-GATE-EVIDENCE-LEDGER-2026-12-07.md). No clause of Sections 1–19 is contradicted by current evidence; all V1.1 architecture contracts (responsibility split, evidence taxonomy, envelope separation of transport/receipt/attestation proofs, orthogonal validation dimensions, idempotency matrix, collection-authorization classes) **remain valid unchanged**. What changed is the factual baseline this design must cite.

### 20.1 Baseline refresh (replaces the §2 anchor table for planning purposes)

| Repository (current name) | Default-branch head at 2026-12-09 | Material change since audited anchor |
|---|---|---|
| `Idevance/ai-pm` | `master` `1e85c77d75cf145838f1068f3c1850fe07261f3d` | SDK consolidation landed: `crates/idevance-sem-sdk` (PR #53); exact-head PA-07/PA-08 CI success; in-repo Runner (`apps/ai-pm-runner`) still present (PR #26 still Draft) |
| `Idevance/sem` (formerly `smark-sem`) | `main` `73e643695c7c54bb7bb6a6e1db2398b4c4fa360b` | `idevance-sem-*` crate naming (PR #36) and `idevance-sem-protocol 0.1.0` publish wrapper + workflow (PR #38) merged; publication not completed (crates.io 404; workflow_dispatch publish attempt run 48064352956 failed at its occupied-version guard; fix branch `fix/sem-contract-publish-api-guard` @ `e9b3fc68` CI failing, no PR) |
| `Idevance/linux-runner` (formerly `smark-linux-runner`) | `main` `59380b34a1fdeb2d187099718250fb8d8927a37e` | LNX-07 real cgroup-v2 acceptance merged via PR #19; issue #18 (launch-before-exec integration) open |
| `Idevance/window-runner` (formerly `smark-window-runner`) | `main` `1203a07472177485f56e3d086225e2fc8f06b460` | unchanged |

Repository renames do not change any ownership or authority statement in this design; all SEM/Runner responsibility boundaries apply unchanged to the renamed repositories.

### 20.2 Identity-lifecycle status change and its trust implication

- Owner decision **IDL-OD-08 is decided** (2026-12-08): the legacy `recover-key` mutation surface must be removed before `runner revoke` ships; implementation exists in SEM PR #35 (`f7740510…`, Draft, three verified green runs including orchestrated PostgreSQL redeem-vs-revoke interleavings).
- The R6 design review of PR #33 (`eb4524b7…`) is **owner-directed same-executor review, explicitly not independent**; the prior R4-X independent expert review returned CHANGES_REQUIRED on R5. The revoke path explicitly drops the 900-second quiescence gate (recorded security downgrade), and R3-X-01 (planned-rotation exact-replay) remains open.
- **Design consequence:** the §6.1 identity chain and §18.6 gate 1 must not treat identity lifecycle as closed. The gate checklist below now requires an **independent security review of the identity lifecycle** (covering revoke, re-enrollment, quiescence-downgrade acceptance and R3-X-01) before any Runner-client implementation is authorized — a same-executor review or owner waiver does not satisfy it. If the Owner permanently waives independent review for identity lifecycle, that waiver must be recorded as an explicit risk-acceptance decision in the Owner decision register, not silently inherited.

### 20.3 Dependency gate checklist refresh (supersedes §18.6 states, not its ordering)

| § | Gate item | State at 2026-12-09 |
|---|---|---|
| 1 | SEM identity enrollment/rotation/revocation merged, released, tested **and independently reviewed** | Partially progressed: PR #34 (mutual key rotation) merged to main; revoke design R6 (PR #33) + implementation (PR #35) Draft; review non-independent; R3-X-01 open; **not satisfied** |
| 2 | Linux Runner Data Channel client merged/released with real-host event/receipt tests | Not started; identity branch unchanged; LNX-07 local containment merged (PR #19) but issue #18 open; **not satisfied** |
| 3 | Windows Runner Data Channel client merged/released | Not started; main and identity branch unchanged; **not satisfied** |
| 4 | Equivalent contract-level evidence both platforms | Not satisfied (no clients) |
| 5 | SEM validates sequence/replay, fencing, integrity, artifact digest, terminal receipt | Not satisfied; Data Channel stack #23/#24/#25/#26 unchanged Draft; contract still DRAFT/not wire-frozen, not on main |
| 6 | AI-PM real Runner Run E2E without mock executor | Not satisfied; `MockSemPort`/fake executor still current on master `1e85c77d`; DEV-TASK-021 still Proposed |
| 7 | Delivery/Review/Human Acceptance real integration evidence | Not satisfied |
| 8 | Security tests (cross-project binding, revoked key, replay, digest, shared-host, redaction, substitution) | Not satisfied |
| 9 | Quarantined ProjC intake pilot | Blocked by 1–8; ProjC allowlists re-verified unchanged at `1e85c77d` (origin_kind six values, source_kind nine values, no `runner_observation`); `pc.evidence` still lacks Run/Delivery/attempt/verifier/environment pins |

### 20.4 Current-source contract revalidation (fulfils §18.2 item 7 for this revision)

Re-read at exact ai-pm master SHA `1e85c77d75cf145838f1068f3c1850fe07261f3d` on 2026-12-09; results identical to the audited baseline the V1.1 contracts were written against:
- `projc.proposal.origin_kind` CHECK and `projc::proposal::ORIGIN_KINDS` remain the six-value allowlist; `projc.source.source_kind` remains nine values; neither contains a Runner-origin kind. A Runner intake still requires two independent allowlist extensions plus the dedicated entry point of §18.2.
- `pc.evidence` still supports `test_result` bound to a PC object revision with `file_path`+`commit_sha`, with no Run/Delivery/attempt/verifier/environment columns. §8 step 8 and G6-B remain exactly as written.
- AI-PM's SEM integration now goes through the consolidated `idevance-sem-sdk` crate; this is a dependency-naming change only and does not alter the Run/Delivery evidence model or add a real delivery loop.

### 20.5 What would trigger a substantive (contract-changing) revision

For traceability, the refresh identified these future triggers; none has occurred yet:
1. SEM Data Channel V1 wire-freeze (would let §18.4 name the exact V1 trust profile instead of "align with the draft").
2. Approval or rejection of `runner_observation` source/origin kinds in ProjC (would resolve §16 items 2/6).
3. A PC-owned validation-evidence model decision (would resolve §16 item 3 and G6-B).
4. An SEM decision on the evidence-envelope extension / artifact-fetch channel (would resolve G6-A scope).
5. Publication of `idevance-sem-protocol` and the outcome of the publish-guard fix (affects the SDK distribution assumption in §18.2 item 7, not the architecture).

V1.2 remains a candidate: it is not design-frozen, and DEV-TASK-022 is not implementation-ready. Implementation authorization remains separately gated per §17.
