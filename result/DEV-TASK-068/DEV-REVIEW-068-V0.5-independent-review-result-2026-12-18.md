# DEV-REVIEW-068-V0.5 — Independent Design Review Result

- Review ID: DEV-REVIEW-068-V0.5-IND
- Parent Task: DEV-TASK-068
- Reviewer: independent AI review agent dispatched on 2026-12-18; **not** the V0.5 Candidate author and not affiliated with the author session
- Review date: 2026-12-18
- Reviewed target (exact blob): `docs/cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md` @ blob `02c2e0b1aa3477edc25506b851b0a841dbaca43e` (20,810 bytes). No other version was substituted.
- Owner scope decision: `docs/dev/tasks/DEV-TASK-068-V0.5-owner-scope-amendment-2026-12-18.md` @ blob `de61430daec7f8a1c0e6a035f678275e2fea6f79`
- Source baseline verified: `Idevance/congition@ade66d5584856921bcddedcc451f46615bea211a` (commit type verified via `git cat-file -t`; PR #4 merge commit, 2026-12-17 21:39:20 +0800)
- Review type: documentation/design review only. No congition source, test, manifest or configuration was modified; no database/schema/API/MCP/deployment/CUT-wire decision was made; no PR was created or merged; DEV-TASK-068 was not marked Completed.

---

## 1. Executive Summary

**Verdict: PASS WITH CONDITIONS** — V0.5 faithfully executes the Owner-confirmed **Single-Product / Single-Directory / Single-Writer** V1 scope, correctly removes the V0.4 multi-host coordination machinery, retains the Git-only cross-network boundary, and keeps the essential fail-closed evidence chain (write-ahead journal, manifest/staged-tree equality, immutable accepted CUTs, corrective new CUTs). The candidate is suitable to proceed to the implementation-design stage **after six normative-text amendments (C1–C6) are applied to the candidate itself**.

The six conditions are *not* new architecture. Five of them (C2–C6) reinstate normative content that existed in V0.3/V0.4, was independently reviewed there, and was over-compressed or silently dropped during the V0.5 simplification even though it is a **single-host local-correctness** concern, not a multi-host concern. One (C1) converts the candidate's "one active Writer process" operating assumption into the minimal resource-enforced enforcement sentence that V0.3 review condition C1 already required and that collapses to a trivial local form under the single-Writer topology. None of the conditions reintroduces distributed locking, fencing, leases, failover or cross-host recovery.

One process-integrity observation is recorded: the V0.5 author self-review states that V0.5 "retains local correctness: … one write-capable Workspace …" — the reviewed candidate text contains **no such rule** (Finding V5-02). The self-review was not treated as evidence; this discrepancy is reported as a finding against the candidate text.

Answers to the mandatory independent judgments (dispatch §七):

1. **Does V0.5 faithfully execute the Owner simplification?** Yes. §1–§3 and §13 implement the amendment (`de61430d`) verbatim in substance: independent directory/repository per product, one designated sequential Writer, Git-only cross-network sync, passive clones are not Writers, no HA claim, accepted-CUT immutability with new-CUT correction.
2. **Is there residual unnecessary multi-host design?** None found. Every distributed term in V0.5 (§2.2, §13) appears only as an explicit exclusion/deferral; the V0.4 per-Project Writer lanes, cross-host lanes, distributed repository Git lane and cross-host journal/payload requirements are all absent from the normative sections (§4–§9).
3. **Are necessary single-host correctness guarantees missing?** Yes — V5-01…V5-07 below (single-Writer enforcement, per-process single-Workspace rule, per-kind recovery predicates and per-kind staged verification, commit identity binding, recorded synchronization base, recovery allowlist + digest-verified pre-image, duplicate-operation integrity rule).
4. **Can V0.5 enter the implementation-design stage?** Yes, once C1–C6 are applied to the candidate and verified. No full re-review cycle is required; a lightweight addendum verification of the amended sections by this reviewer (or an equivalent independent check) suffices.
5. **Minimal fix list if not:** exactly C1–C6 in §12 below, plus three conformance-test additions; C7 folds into implementation design; C8 is an Owner documentation note.

## 2. Exact Candidate Identity

| Item | Value |
|---|---|
| Path | `docs/cognition/ROOMKIT-COGNITION-SERVICE-INTEGRATION-CONTRACT-CANDIDATE-V0.5.md` |
| Blob SHA-1 | `02c2e0b1aa3477edc25506b851b0a841dbaca43e` |
| Size | 20,810 bytes |
| Verified on `Idevance/dev-ai-om` `origin/main` @ `c1b642a2306d342984be71086488c3d560482e30` | `git rev-parse origin/main:<path>` = `02c2e0b1…` |
| Independently cross-checked via GitHub REST API | `GET /repos/Idevance/dev-ai-om/contents/<path>?ref=main` → `{"sha":"02c2e0b1aa3477edc25506b851b0a841dbaca43e","size":20810}` |
| Local working-tree copy | byte-identical (`git rev-parse main:<path>` = same SHA; local `main` is strictly ahead of `origin/main` by 5 unpushed documentation commits, 0 behind — no divergence) |

## 3. Reviewer Independence Declaration

- The reviewer did not author, co-author, edit or supervise any V0.1–V0.5 candidate, author self-review or review request in this Task.
- Reading order followed the review request §2 mandated sequence: governance/audit evidence → prior candidates and reviews → Owner amendment → review request → author self-review → **candidate last**. The author self-review (PASS WITH CONDITIONS) was therefore read before the candidate; its claims were used only as claims to be checked, never as evidence. Every finding below is derived from primary evidence: the candidate text itself, the V0.3/V0.4 normative text, the V0.3 independent review result, the Owner amendment, and direct source inspection of `Idevance/congition@ade66d55…`.
- Source facts cited in this report were re-verified directly from the congition objects at the pinned baseline commit; the candidate's own source-fact claims were not trusted on their face (results in §5).
- The V0.2 independent review result is **not present in this repository** (it was Owner-supplied in conversation; disclosed in the V0.3 review §1 and the V0.3 candidate §16). This review used the V0.3 candidate §16 finding traceability (IND-068-01…10) as the remediation baseline for V0.2 content and did not treat any V0.2 conclusion as independently re-established. This is an evidence limitation, disclosed.

## 4. Materials Read / Revision Manifest

All `dev-ai-om` paths below were read at local `main`, which is byte-identical to `origin/main` @ `c1b642a2` for every file listed (blob SHAs verified individually). Short SHA prefixes shown.

**Full reads**

| Blob | File |
|---|---|
| `02c2e0b1aa3477ed` | V0.5 Candidate (review target) |
| `de61430daec7f8a1` | DEV-TASK-068 V0.5 Owner Scope Amendment |
| `7dd6092571df8e71` | DEV-REVIEW-068 V0.5 author self-review (claims checked, not evidence) |
| `05800290658dcba3` | DEV-REVIEW-068 V0.5 independent review request |
| `e7d6c41259869ac2` | DEV-REVIEW-068-V0.3 independent review result (archived, `result/DEV-TASK-068/`) |
| `71e4994d4850461a` | V0.4 Candidate |
| `75d81f40fab70ae0` | V0.3 Candidate |
| `f84f38934a900d6a` | DEV-TASK-068 task document (incl. §12–§15 revision records) |
| `86c5bf3d76489a44` | Central `AGENTS.md` |
| `acf5a9dcd091d9e5` | `docs/cognition/README.md` |
| `c8b611cc7172a457` | `docs/cognition/loading-policy.md` |
| `8667edc6b681e5f0` | `KB-PC-PROJC-INDEPENDENT-REWRITE-ARCHITECTURE-BASELINE-V1.md` (IV-COG-REWRITE-001, incl. §16.1.1–§16.1.7, §16.2) |
| `8ad09c7ef5445565` | `protocol/CUT-PROTOCOL-BASELINE-V1.md` (full; §6 ACK/idempotency, §7 states, §8 outcomes, §9 callback) |
| `f403d8eee93aaef5` | `ROOMKIT-FILESYSTEM-V1-IMPLEMENTATION-INDEX.md` |
| `646e42cb77a7a179` | Taskbook 00 (repository/upstream audit) |
| `d3e12a726f56d765` | Taskbook 01 (Workspace foundation) |
| `61c1789a9658c998` | Taskbook 02 (read/search) |
| `ede00acf61b757fa` | Taskbook 03 (revision-safe mutations, incl. Owner 2026-12-17 `created_directories` rule) |
| `3b4255e81806dff8` | Taskbook 04 (move/delete/audit seam) |
| `6e2db1c8aa5d6fe7` | Taskbook 05 (consolidated security verification) |
| `cb96ec08a539009d` | `result/DEV-TASK-068/README.md` (index) |

**Targeted reads (sections relevant to this review)**

| Blob | File — sections |
|---|---|
| `c8039914899c5878` | V0.4 author self-review — §3 C1–C4/V3-05/V3-06 disposition, §4 V4-01…V4-07 |
| `2bb721134de74a34` | V0.4 independent review request — §3 Owner network boundary, §4 A–L questions, §5 traces, §18 V4 risk register |
| `062b7ddf5e6716b7` | V0.3 author self-review — §2 finding disposition, §3 cognition-fs scope |
| `273249aa560fd9ab` | V0.3 independent review request — scope/authority items |
| `1437323ab3798a52*` | `KB-V1-DESIGN-BASELINE.md` — authority/no-PostgreSQL/no-second-gate sections (lines 24–89, 162–213) |
| `b410a56df6d75759` | `PC-V1-SERVICE-DESIGN-CANDIDATE-2026-12-17.md` — DRAFT status, fixed human decision gate (lines 24, 42, 215–260) |
| `fe8e33f05f4c5d52*` | `PROJC-DATA-MODEL-AND-GOVERNANCE-BASELINE-V1.md` — rewrite-precedence notice, §4 relationship authority (lines 14, 62–69, 106) |
| `95e3745fb70cabbc` | V0.1 review result (REVISE R068-01…04) — verdict only |

\* exact 16-hex prefixes not captured for these three; full blob SHAs recorded during read session: KB-V1 `1437323ab3…`, ProjC `fe8e33f05f…` (prefix), PC-V1 `b410a56df6d757593c3da24461b26c9cdcab0c91` (full, from tree listing).

**Not read / not available (disclosed)**

- V0.2 Candidate and V0.2 author self-review (superseded historical targets; not re-read — their content reached this review only via V0.3 §16 traceability and the V0.3/V0.4 normative text).
- The Owner-supplied V0.2 independent review result (not in repository; see §3).
- `Idevance/ai-pm` legacy sources (out of scope; legacy is evidence-only per IV-COG-REWRITE-002).
- V0.4 was never independently reviewed (superseded by V0.5 before assignment); V4-01…V4-07 are dispositioned by this review directly, in §11.

## 5. Source Baseline Verification

`Idevance/congition@ade66d5584856921bcddedcc451f46615bea211a` verified and read. All crate files below have **identical blob SHAs** at `ade66d5` and at `congition/main` `3cb4b9b` (verified individually), so the local checkout facts are baseline facts.

| # | Fact relevant to V0.5 | Verification | Evidence |
|---|---|---|---|
| S1 | cognition-fs mutation exclusion is per-Workspace-instance, in-process | ✅ Confirmed | `workspace.rs` @ `895d74ffce…`: `lock: Arc<RwLock<()>>` per instance; `permit_id: WorkspaceId` from a process-global `AtomicU64` counter (`next_workspace_id`, workspace.rs:61–64); "There is no global lock" (lib.rs @ `3a34d708c6…`) |
| S2 | Permits are bound to the issuing Workspace instance; foreign permits refused | ✅ Confirmed | workspace.rs:55–58 doc ("a permit minted by one Workspace must never authorize another Workspace's read or mutation"); test `two_workspaces_on_the_same_root_are_distinct` @ `permit_binding.rs:282–300` @ `32969d3eeac71363` |
| S3 | Same-process double-open of one root creates two **unsynchronized** instances | ✅ Confirmed | same test: sibling instance's permit is `ForeignPermit` to the other, and "B mutates freely and completes while A holds its mutation permit" (permit_binding.rs:303+); no cross-instance serialization exists anywhere in the crate |
| S4 | `MutationAuditEvent` is immutable, returned to caller, never persisted by the crate | ✅ Confirmed | lib.rs module doc ("returns one immutable event for the trusted service to persist — no Worker, database or persistence layer is invented here"); `audit.rs` @ `a471bc7107…` |
| S5 | Audit context is optional; context-free mutations are still recorded (fields absent, not dropped) | ✅ Confirmed | audit.rs:20–27 ("a mutation is never unrecorded just because it ran context-free"); `set_audit_context`/`clear_audit_context` require the exclusive mutation permit and serialize with mutations; residual multi-Writer discipline explicitly delegated to the trusted service (audit.rs:216–232) |
| S6 | `Revision` tokens are process/session-scoped; fail closed across restarts; no force path | ✅ Confirmed | `revision.rs` @ `6bd9836b51…` docs: per-process session nonce; "every token minted by a previous process fails verification (fail closed across restarts)"; HMAC-SHA256-keyed tags; "there is no 'force' path" |
| S7 | cognition-fs contains **no** Git integration, journal, outbox, process execution or shell surface | ✅ Confirmed | grep over `crates/cognition-fs/src/` at the baseline for `git2|Command|std::process|journal|outbox`: zero hits; lib.rs public surface is file operations only (`read/list/glob/grep/write/edit/diff/move_file/delete/audit`) |
| S8 | Workspace root comes only from trusted `TrustedRoot`; no public API accepts an untrusted root | ✅ Confirmed | lib.rs contract highlights; `Workspace::open(root: TrustedRoot, kind)` (workspace.rs:145+); Taskbook 01 §5 |

**Conclusion:** V0.5 §4/§5/§6 source-fact claims ("bounded cognition-fs interface", "per-Workspace mutation exclusion", "Revision … not a durable restart credential", "adapter must not rely on … optional audit context as authorization") are **accurate** against the pinned baseline. The candidate's statement that cognition-fs does not own Git/CUT/queues/approval is correct (S7). V0.5 correctly does **not** claim that cognition-fs enforces cross-process or cross-instance exclusion — which is exactly why V5-01/V5-02 below require the service-layer enforcement sentences that V0.4 carried and V0.5 dropped.

## 6. Owner Decision Compliance

Checked against `de61430d` (Owner Scope Amendment) §2 binding scope items 1–9 and §3 deferred list, and against the dispatch §三 Owner decisions. No re-litigation of Owner decisions occurred.

| Owner decision | V0.5 implementation | Verdict |
|---|---|---|
| KB/PC/ProjC independent canonical directory + independent Git repository (§2.1) | §1, §3 table: one directory + one repository per product; "No cross-product shared directory or repository is introduced" (§3, line 74) | ✅ Compliant |
| One designated service runtime = sole Writer per product (§2.2) | §2.1, §6: "One designated Cognition service runtime owns write authority…; one active Writer process; queue is sequential/FIFO" | ✅ Compliant (enforcement gap → V5-01) |
| Sequential FIFO within a product (§2.3) | §6: "Requests are accepted into a durable FIFO queue and processed one at a time" | ✅ Compliant |
| No concurrent Writer same product, same or cross host (§2.4) | §2.2 first two exclusions; §6 "No second Writer … is started while the first is active or its state is ambiguous" | ✅ Compliant |
| No distributed election/lease/fencing/FIFO/lock; no cross-host journal recovery; no repository-wide distributed Git lock (§2.5) | §2.2 exclusions, §13 deferral rationale, §11 open decisions explicitly exclude distributed backends | ✅ Compliant — no distributed residue found in normative sections |
| Cross-network filesystem access prohibited; Git-only sync (§2.6) | §1, §3, §7: "Cross-network synchronization is Git-only. No NFS/SMB/network mount, remote filesystem access, shared working directory, shared Git metadata or shared index" | ✅ Compliant |
| Passive clone ≠ second Writer (§2.7) | §2.1, §3, §7: passive clones "do not write the same product's canonical content"; conformance §12(16)(17) | ✅ Compliant |
| Fail closed on divergence/external edits/ambiguous recovery (§2.8) | §6, §7, §9: recovery_blocked; remote_diverged; "No failure path may silently absorb external edits" | ✅ Compliant |
| Accepted CUT immutable; correction via new CUT (§2.9) | §8: "An accepted CUT is immutable. To correct accepted content, create a new CUT" | ✅ Compliant |
| Deferred capabilities are not V1 blockers (§3) | §2.2 "Their absence is an intentional scope decision, not an unresolved V1 implementation defect"; §13 | ✅ Compliant |
| Retained V1 correctness requirements (§4 of amendment) | Trusted context ✅ §5; bounded ops/envelopes ✅ §4/§5; local journal + same-host recovery ✅ §6; FIFO ✅ §6; manifest/staged-tree verification ✅ §7; commit evidence + idempotency ✅ §8/§9; immutable history ✅ §8; fail-closed ambiguity ✅ §6/§7/§9; separate domain authority ✅ §8 | ✅ Compliant — but with the completeness gaps in §7 of this report |
| Explicit no-HA limitation, Push-independent acceptance (§5) | §7 final paragraph: no HA durability for accepted-but-unpushed commits; "changing acceptance semantics or adding replication-before-acceptance requires a separate Owner decision"; §12(18) | ✅ Compliant |

ProjC-specific check: V0.5 §3 correctly models ProjC as **one product directory** with **one sequential Writer across the product** ("sequential requests across the product"), and §2.2 explicitly defers "Concurrent ProjC Project-directory mutations". This correctly removes the V0.4 per-Project concurrent lanes and does **not** reintroduce them. Per-Project Workspace scoping (architecture baseline §16.1.1) survives only as trusted Project-scope derivation in §5 — consistent with the amendment. One documentation-divergence note is recorded as V5-08 (non-blocking).

## 7. Findings Register

Severity scale: P0 critical / P1 major / P2 significant / P3 minor. "V1 Blocker" = must be discharged before implementation-design sign-off.

| Finding ID | Severity | Section | V1 Blocker | One-line summary |
|---|---|---|---|---|
| V5-01 | **P1** | §2.1, §6, §12(1) | **Yes** | Single-Writer exclusivity is an unenforced assumption; no resource-held ownership token or restart termination gate is normative |
| V5-02 | **P2** | §4, §6 (absent) | **Yes** | V0.4/C4 rule "exactly one write-capable Workspace instance per directory per process; second open rejected" was silently dropped; self-review incorrectly claims it is retained |
| V5-03 | **P2** | §6, §7(4) | **Yes** | Per-kind recovery idempotency predicates and per-kind staged-verification rules (create/replace/delete/move) compressed to one-liners; definitions exist only in superseded V0.3/V0.4 |
| V5-04 | **P2** | §7(6), §9 | **Yes** | §9 commit recovery searches history by request/CUT/manifest-digest identity, but no normative rule requires commits to carry that identity in their metadata |
| V5-05 | **P2** | §7(2)(6), §9 | **Yes** | "Actual working-tree changes" has no defined comparison base; the recorded synchronization-base rule of V0.4 §7.2(3)/§7.3 was dropped |
| V5-06 | **P2** | §6, §8 | **Yes** | Bounded recovery action allowlist and the digest-verified Git-HEAD pre-image rule (IND-068-05, V3-05) were dropped |
| V5-07 | P3 | §5, §6, §9 | No | Duplicate operation_seq/ID integrity rule (V0.3/V0.4 §5.4) dropped |
| V5-08 | P3 | (cross-doc) | No | Architecture baseline §16.1.1/§16.2 still describes per-Project concurrent Writers; V1 single-Writer amendment supersedes it for V1 — status-note recommended, Owner decision |

Finding type classification: V5-01–V5-06 are **verified defects of the candidate text** (verified against the candidate blob, prior reviewed normative text, and source where applicable). V5-07 is a **design gap** (specification completeness). V5-08 is an **Owner-decision/documentation item**. No finding in this review is a future enhancement disguised as a defect; future-enhancement items are listed separately in §13.

### V5-01 — Single-Writer exclusivity is an unenforced assumption (P1, V1 Blocker: Yes)

- **Section:** V0.5 §2.1 (lines 44–48), §6 (line 110), §12(1) (line 231).
- **Evidence:** §2.1 states "One designated Cognition service runtime owns write authority…; That runtime has one active Writer process". §6 states "No second Writer for the same product is started while the first is active or its state is ambiguous." §12(1) demands conformance evidence that "A second Writer for the same product is not started while the designated Writer is active." Nowhere does the candidate require any **mechanism**: no resource-held ownership token, no duplicate-launch refusal, no prior-process-termination gate before restart recovery. Source facts S1–S3 prove cognition-fs provides no cross-process exclusion (its lock is per in-process Workspace instance; even two instances in one process on one root are unsynchronized, `permit_binding.rs:282–300`). The write-ahead journal (§6) and its ordering guarantees assume exactly one appending process; a second live process appends to/interleaves with the same journal and mutates the same directory concurrently — §6's entire sequence, the §9 recovery identity, and the §7 evidence chain are void in that state.
- **Problem:** the single most load-bearing V1 invariant ("one active Writer") exists only as prose. An operator/supervisor error (duplicate deploy, restart race where the wedged old process has not exited) defeats every journal/evidence guarantee with no designed detection. V0.3 review already resolved this class at invariant level (IND-068-01/C1: termination proof must come from a resource-held ownership token, not heartbeat/DB inference); V0.4 §6.2 carried it normatively; V0.5's §13 defers only the **cross-host fencing** variant but silently dropped the **same-host** enforcement with it. The candidate even requires a test (§12(1)) for behavior it never specifies.
- **Impact:** without C1, the V1 model's correctness is an operational prayer; §12(1) is untestable as specified; a duplicate-launch or restart-race incident produces silent journal/manifest corruption instead of a fail-closed stop.
- **Required action (C1):** add two normative sentences to §2.1/§6 — (a) the designated runtime must hold a **resource-enforced single-Writer ownership token** for the product directory (e.g., an OS-level exclusive lock) acquired before any journal write or write-capable Workspace open, held for the process lifetime, released only by process death; a process that cannot acquire it must refuse to start writing (fail closed); (b) restart/replacement recovery may begin only once the previous Writer process is confirmed no longer active — on a single host, ownership-token acquisition doubles as termination proof. This is the local collapse of V0.3 C1; it introduces no distributed mechanism.

### V5-02 — Per-process single-Workspace rule silently dropped; self-review claims retention (P2, V1 Blocker: Yes)

- **Section:** V0.5 §4/§6 (rule absent).
- **Evidence:** V0.4 §6.4 (line 180): "**Within one process, exactly one write-capable Workspace instance may be opened for a given canonical directory.** A second write-capable open for the same directory in that process must be rejected by the service layer." — the resolved form of V0.3 condition C4, grounded in source fact S3 (`two_workspaces_on_the_same_root_are_distinct`: sibling instances are foreign-permit-bound and **not** mutually serialized). V0.5 contains no equivalent sentence (checked: §3 "A Workspace is a bounded filesystem-operation and authorization context"; §4 "per-Workspace mutation exclusion"; §5 Revision "scoped to the Workspace session" — nothing forbids a second instance). The author self-review §3 states V0.5 "retains local correctness: … one write-capable Workspace …" — the reviewed blob does not contain that rule.
- **Problem:** a regression of independently-reviewed normative content, plus an inaccurate retention claim in the self-review.
- **Impact:** an adapter bug (accidental double-open, e.g., re-open after error handling) silently removes mutation serialization and audit-context discipline within the very process that is supposed to be the sole Writer; two interleaved mutation streams can pass per-operation revision checks while corrupting CUT-level manifest attribution (audit.rs:216–232 residual).
- **Required action (C2):** reinstate the V0.4 §6.4 sentence verbatim (service-layer rejection) and add a conformance test (§12): a second write-capable Workspace open for the same directory in the same process is rejected.

### V5-03 — Per-kind recovery predicates and per-kind staged verification compressed away (P2, V1 Blocker: Yes)

- **Section:** V0.5 §6 (line 130): "Create/replace/edit/delete/move operations require exact operation-specific pre/postcondition checks." §7 step 4 (line 142): "Verify staged blob/tree content matches operation completion digests."
- **Evidence:** the exact definitions were independently reviewed and resolved IND-068-03/IND-068-04 in V0.3 §5.2/§7.2(6)–(7), carried verbatim in V0.4 §5.2/§7.2(7): create = absent ⇒ not executed, digest-match ⇒ executed, else ambiguous; replace/edit = pre-image digest ⇒ not executed, post-image digest ⇒ executed, else ambiguous; delete = existence + recorded pre-image ⇒ not executed, absence ⇒ executed **only when the journal proves the exact target and parent/path scope**, unexpected replacement/type ⇒ ambiguous; move = exact before/after pair states, both-present/both-absent/conflicting-destination ⇒ ambiguous. Staged verification per kind: create/replace ⇒ staged blob digest equality; delete ⇒ exact path absence; move ⇒ source absence + destination blob digest equality. V0.5 carries none of these definitions; V0.5 "Supersedes: V0.4 for future review" (line 6), so V0.4 is historical and cannot be cited as the operative norm.
- **Problem:** §6's one-liner and §7(4)'s digest sentence under-specify the two mechanisms where the prior reviews found the real failure modes (optional digest checks; undefined predicates). Deletes have no blob digest — §7(4) as written is literally inapplicable to delete/move without the per-kind rules.
- **Impact:** recovery code and staged verification are the core of §12(7)/(10) conformance; as written they are untestable and invite divergent/unsafe implementations; the ambiguous-state boundary (not-executed vs executed vs blocked) becomes implementer discretion — the exact discretion IND-068-05 removed.
- **Required action (C3):** reinstate the per-kind predicate table (V0.4 §5.2, local-only wording) and per-kind staged-equality rules (V0.4 §7.2(7)) into §6/§7 — approximately 10 lines.

### V5-04 — Commit identity binding unstated although §9 recovery depends on it (P2, V1 Blocker: Yes)

- **Section:** V0.5 §7 step 6 (line 144), §9 (line 182).
- **Evidence:** §9: "Commit recovery searches branch-reachable history for the exact service request ID, CUT ID and manifest digest". For that search to be possible, each accepted CUT's commit must durably carry those identifiers in its metadata. V0.3 §7.2(8) and V0.4 §7.2(9) both required "Create commit metadata binding service request ID, CUT ID and manifest digest." V0.5 §7(6) says only "Create one coherent commit for the accepted CUT and verify its parent/tree/path evidence" — no identity-binding requirement; §11.7 leaves only the *syntax* open, but the candidate never normatively requires the *binding* to exist.
- **Problem:** the §9 recovery mechanism references evidence the candidate never requires commits to contain. An implementer can fully comply with §7 and make §9 recovery impossible.
- **Impact:** crash-after-commit recovery (trace T4) silently degrades from "find exactly one matching commit" to "cannot identify any commit" — or worse, misattributes an unrelated commit.
- **Required action (C4):** one normative sentence in §7: each accepted CUT's commit metadata must durably bind the service request ID, CUT ID and manifest digest (exact trailer syntax remains §11.7); §9 recovery relies on this binding.

### V5-05 — Synchronization/diff base undefined; pre-CUT clean-state rule dropped (P2, V1 Blocker: Yes)

- **Section:** V0.5 §7 step 2 (line 140) "Verify actual working-tree changes are within the manifest", step 6 "verify its parent/tree/path evidence", §9 "local clone synchronization required".
- **Evidence:** V0.4 §7.2(3) and §7.3 (line 211) required: before a CUT, the lane synchronizes from the latest remote branch **only when idle and no journaled mutation or unpushed commit is pending**, and "The synchronization base commit must be recorded in the CUT's durable operation envelope/manifest"; differences from that base must be exactly attributable to the CUT's completed journal operations. V0.5 retains "local clone synchronization required" as an error state and prohibits network mounts, but defines neither what "actual working-tree changes" is measured against, nor any recorded base, nor a pre-CUT clean-state check. A passive clone's fetch/pull is "operationally controlled" (§7) with no normative anchor.
- **Problem:** "changes within the manifest" is not a checkable predicate without a base commit; parent verification in step 6 likewise needs an expected parent. Unpushed local commits or pre-existing dirty paths are either silently folded into the CUT (unsafe) or produce perpetually unexplainable failures (unsafe-adjacent ambiguity).
- **Impact:** the §7 evidence chain and the §9 "verify current HEAD and exact manifest" retry rule lose determinism; the pre-CUT state of a restored/cloned directory is unverifiable.
- **Required action (C5):** minimal rule in §6/§7: before the first mutation of a CUT, the Writer records the repository HEAD as the **synchronization base** in the request's durable envelope/manifest, verifies the working tree differs from that base only by this CUT's journaled operations (pre-existing dirty paths, untracked content or unpushed local commits block the CUT for reconciliation), and all §7 step-2/step-6 comparisons use that recorded base.

### V5-06 — Recovery allowlist and digest-verified pre-image rule dropped (P2, V1 Blocker: Yes)

- **Section:** V0.5 §6 (lines 125–128), §8 (line 172): "reconcile its journaled effects before processing later work… Ambiguous partial state remains recovery_blocked."
- **Evidence:** IND-068-05 resolved a bounded recovery action allowlist (V0.3 §5.2/§8; V0.4 same): exact intent replay under the operation predicate; evidence-backed recovered completion from observed bytes; journaled compensating forward operation in a controlled recovery context; explicit adjudication — and "no unjournaled file mutation". V3-05 added: for uncommitted speculative edits, the compensating pre-image is the recorded Git HEAD blob, usable **only after digest equality with the journaled precondition**; no unqualified checkout/reset. V0.5 keeps the three-way reconcile/blocked split but neither the allowlist nor the pre-image rule; "reconcile" is otherwise an undefined verb.
- **Problem:** IND-068-05's entire point was to bound implementer discretion during recovery; V0.5 reopens it. The HEAD-blob pre-image rule prevents both unsafe `checkout` shortcuts and pre-image fabrication from the (possibly mutated) working tree.
- **Impact:** recovery code has unbounded discretion; the historical failure class the V0.2 review found can re-enter at implementation time.
- **Required action (C6):** reinstate the four-item allowlist and the digest-verified HEAD-blob pre-image rule into §6/§8 (approximately 4 lines).

### V5-07 — Duplicate-operation integrity rule dropped (P3, V1 Blocker: No)

- **Section:** V0.5 §5/§6/§9 (absent).
- **Evidence:** V0.3/V0.4 §5.4: "Duplicate sequence numbers with different operation IDs or duplicate IDs with different envelopes are integrity errors." V0.5 defines allocation (§5) but no integrity reaction; §9's error list has no such entry.
- **Problem/Impact:** journal corruption detection is weakened; minor because §6's per-operation pre/postconditions still catch most duplication effects.
- **Required action (C7):** reinstate the sentence; may be discharged inside the implementation-design Task (fold into the C3 predicate table).

### V5-08 — Architecture-baseline wording divergence for V1 (P3, Owner documentation note; not a candidate defect)

- **Evidence:** IV-COG-REWRITE-001 §16.1.1/§16.2 (lines 312–314, 393–399) still describe "Different Project Workspaces may read and mutate their own directories concurrently" and lazy per-Project Writers. The Owner amendment `de61430d` and V0.5 §3 narrow V1 to one sequential Writer across the whole ProjC product. V0.5 correctly implements the amendment and does not contradict the baseline's *capability* (a future multi-Writer design may restore it), but a reader of the baseline alone would misread the V1 Writer model.
- **Required action (C8):** Owner may add a one-line status note to the baseline §16.1.1/§16.2 pointing to the 2026-12-18 V0.5 amendment as the V1 operating model. Not a candidate change; not blocking.

## 8. Local Journal and Recovery Assessment (dispatch §五.D)

| Question | Verdict | Basis |
|---|---|---|
| Journal intent durable before every filesystem side effect? | ✅ Yes | §6 write-ahead steps 1–4: allocate → persist intent+precondition → **confirm durability boundary** → only then execute; "If intent durability is unavailable, do not mutate" |
| operation_id + operation_seq sufficient for recognition and ordered recovery? | ✅ Yes, for same-host restart | §5 envelope: unique operation ID, strictly increasing per-request sequence; single Writer gives a strict total order; V5-07 adds the duplicate-integrity guard |
| Distinguish not-executed / executed-but-unrecorded / indeterminate? | ✅ Yes structurally, ⚠️ definitions relocated | §6 three-way reconciliation (precondition-only ⇒ retry per predicate; postcondition observed ⇒ recovered completion; else blocked) — but the exact per-kind predicates that make the distinction decidable were compressed away (V5-03/C3) |
| Torn records / partial writes handled? | ✅ Yes | §6: "Torn journal records or missing evidence fail closed unless verified prior records prove that no side effect could have occurred after the last complete intent" — identical in force to V0.3 §5.2 (resolved IND-068-09) |
| Same-host restart vs cross-host recovery distinguished? | ✅ Yes, explicitly | §2.2 exclusions ("Cross-host journal access or reconstruction…"), §6 ("V1 recovery is local to the designated product runtime/host. It does not promise automatic cross-host takeover or cross-host reconstruction"), §7 final paragraph (host-loss limitation) |
| Ambiguous recovery stops writes rather than guessing? | ✅ Yes | §6 "preserve files and enter recovery_blocked; do not guess, overwrite, reset or release the Writer"; §9 "No failure path may silently absorb external edits… or continue after ambiguous canonical state" |
| Post-image/payload for local reconstruction? | ✅ Yes | §6: "Each content-bearing operation records the exact intended post-image or a locally recoverable immutable payload plus its digest" — the correct local-only contraction of V4-07 |
| Journal is operational metadata, not a second content authority? | ✅ Yes | §4, §6 ("operational recovery metadata, not a second content authority"); outside canonical directory, excluded from Git staging |
| Cross-host Journal replication demanded? | ✅ No (correctly absent) | Consistent with amendment §3; reviewer does not require it |

**Overall:** the journal/recovery core survives the simplification intact; the residual defects are the missing predicate definitions (V5-03) and the missing recovery allowlist/pre-image rule (V5-06). With C3 and C6 applied, this section is fully conformant.

## 9. Git Integrity Assessment (dispatch §五.E)

- **Stage only manifest-authorized files; verify actual staged paths:** ✅ §7 steps 1–5 (isolated index "or equivalent isolated staging mechanism"; staged paths exactly equal manifest; pre-existing staged/untracked/unrelated content rejected). Conformance §12(9)–(11).
- **Verify staged blob/tree content against operation evidence:** ⚠️ structurally yes (§7 step 4 + "Any mismatch fails closed"), but per-kind rules (delete absence, move source-absence + destination digest) are missing — V5-03/C3.
- **Identify unexpected modifications and residual staged content:** ✅ steps 2 and 5, plus §9 "unexpected working-tree edit or manifest mismatch" error class and §12(14). The comparison-base defect is V5-05/C5 (without a recorded base, step 2 is not decidable).
- **Commit carries CUT/request/operation evidence:** ⚠️ parent/tree/path evidence is verified (step 6) and evidence is persisted before terminal state (step 7) — but identity binding inside commit metadata is unstated while §9 depends on it — V5-04/C4.
- **Push vs acceptance distinction:** ✅ §7 ("Push remains distinct from CUT acceptance"), §8 ("Callback failure does not undo acceptance. A timeout must not create a second logical commit"), §7 final paragraph host-loss limitation — exactly the amendment §5 wording; conformance §12(15)(18).
- **Remote divergence fail-closed:** ✅ "A non-fast-forward push or unexpected remote movement enters remote_diverged: preserve local and remote evidence, stop further writes/commit/push as appropriate, and require explicit reconciliation" (§7); adjudicator/bounded reconciliation correctly open (§11.11) — the acceptable simplified disposition of V4-01.
- **Automatic reset/clean/force-push danger paths:** ✅ merge/rebase/reset/force-push and silent history rewriting are prohibited (§7). One note, non-blocking: V0.5 does not restate the architecture-baseline §16.1.7 rule that startup residue cleanup may remove **only adapter-created temporary files** (the `.idevance-write-*` namespace, Task 04 F5 / Taskbook 03–04); the implementation design must inherit that rule from the baseline, and the Git adapter must never run `git clean`/`git reset` as "cleanup". Recommended as one sentence in the implementation-design Task; not a candidate defect because the baseline remains governing.

## 10. CUT and Domain Authority Assessment (dispatch §五.F)

Checked against `protocol/CUT-PROTOCOL-BASELINE-V1.md` @ `8ad09c7e…` (§6 ACK/idempotency, §7 terminal vocabulary, §8 evidence, §9 callback) — **no wire or semantic change** is introduced by V0.5. ✅

| Question | Verdict | Basis |
|---|---|---|
| ACK / idempotency / terminal states clear? | ✅ | §8: service request ID immutable; same-ID/same-payload returns existing state; same-ID/different-payload conflicts; outcomes accepted/discarded/failed implicitly via CUT Protocol §7 (V0.5 does not redefine vocabulary) |
| Same ID + same payload idempotent; same ID + different payload conflict? | ✅ | §8 line 157, verbatim CUT Protocol §6.2 semantics |
| Accepted built on correct Git commit evidence? | ✅ | §8: manifest finalized → staged tree verified → one coherent commit created and verified → commit evidence durably recorded → terminal accepted persisted → callback/outbox with same identity. Matches Protocol §8.1 ("A local file write, an uncommitted working-tree change or an unverified commit is not sufficient") and §9 rule 1 (terminal-first) |
| Correction of accepted CUT only via new CUT? | ✅ | §8: "Do not discard, revert or rewrite the accepted CUT's history"; business `discarded` is not an undo (§8 line 172); matches Protocol §3.3 |
| KB/PC/ProjC independent confirmation/approval authority? | ✅ | §8 bullets verified against: KB V1 baseline (Git-only authority, no PostgreSQL dependency, LLM autonomy, **no second general human gate** — KB-V1 lines 61–63, 173, 199); PC V1 candidate (fixed human decision gate, AI/service identities cannot approve/publish — PC-V1 lines 24, 42, 244–260); ProjC baseline (relationship confirmation authority stays with the Project domain — ProjC §4 line 69) |
| AI never approves protected decisions? | ✅ | §5 trusted-context derivation; §8 PC boundary; PC-V1 §6.2–6.3 caller-supplied actor fields are not identity evidence — the candidate adds no bypass |
| CUT Protocol V1 wire frozen? | ✅ No | §8 "The exact CUT wire contract remains governed by the Proposed CUT Protocol V1; this document does not freeze routes, schemas or transport"; §11.2 |

## 11. V0.4 Requirements Disposition

The V0.4 candidate was superseded before independent review. This review dispositioned each open item directly against V0.5 and the Owner amendment:

| Item | Disposition in V0.5 | Reviewer verdict |
|---|---|---|
| V4-01 remote-divergence adjudication | Simplified retention: stop + `remote_diverged` + explicit reconciliation; adjudicator/allowlist open (§11.11) | ✅ Acceptable for V1; must be specified in implementation design (already an open decision) |
| V4-02 repository Git-lane fencing (distributed) | Deferred (§2.2, §13) | ✅ Correct — pure multi-host concern |
| V4-03 multi-host clone synchronization | Deferred as concurrent-writer concern; Git-only passive-clone sync retained (§7) | ✅ Correct in scope; the **local** residue of the synchronization-base rule is V5-05/C5 |
| V4-04 external remote writer / branch authority | Detection + fail-closed retained (§7 unexpected remote movement → remote_diverged); server-side policy open (§11.6) | ✅ Acceptable for V1 |
| V4-05 accepted-but-unpushed commit durability | Explicit single-host limitation, no silent HA, Push-independent acceptance preserved (§7 final ¶) | ✅ Correct — matches amendment §5 verbatim in substance |
| V4-06 distributed lane lock ordering | Deferred (no distributed lanes) | ✅ Correct — with a single sequential Writer and no lock hierarchy, the deadlock class is structurally absent |
| V4-07 cross-host recovery payload | Deferred; **local** post-image/payload retention retained (§6) | ✅ Correct split; local half retained |
| C1 (termination proof/topology) | Deferred as "cross-host fencing" (§13) | ⚠️ Over-deleted: the same-host enforcement core is still required → **V5-01/C1** |
| C2a (instance-spanning Git lock) | Deferred with distributed Git coordination | ✅ Correct — single Writer makes it moot locally |
| C2b (journal reachability across instances) | Deferred with cross-host recovery | ✅ Correct — single-host local journal retained |
| C3 (normative stale-generation/identity rejection) | Dropped entirely | ⚠️ Partially over-deleted: stale-**process** rejection on same-host restart remains meaningful; folded into **C1** enforcement sentence (V5-01) rather than restored as a separate generation mechanism |
| C4 (one Workspace per directory per process) | Dropped entirely | ❌ Not a multi-host concern → **V5-02/C2** |
| V3-05 (HEAD-blob pre-image for compensation) | Dropped | ❌ Not a multi-host concern → **V5-06/C6** |
| V3-06 (heartbeat clock authority) | Deferred with leases | ✅ Correct — no lease/heartbeat in V1 |

**Conclusion:** the only improperly deferred items are C1's same-host core, C4, V3-05 and the per-kind definitions — exactly findings V5-01, V5-02, V5-06, V5-03. Everything genuinely distributed was correctly removed; nothing distributed was reintroduced.

## 12. Required Remediation (conditions)

**Conditions C1–C6 must be applied to the V0.5 candidate text (owner/author session applies; this reviewer or an equivalent independent check verifies the amended blob) before the implementation-design Task is dispatched.** They are sentence/table-level amendments to a DRAFT candidate; they change no architecture, no Owner decision, no protocol semantics and no congition source.

- **C1 (V5-01):** normative resource-enforced single-Writer ownership token + duplicate-launch fail-closed refusal + prior-process-termination gate before restart recovery (wording in V5-01).
- **C2 (V5-02):** reinstate "exactly one write-capable Workspace instance per canonical directory per process; a second open must be rejected by the service layer" (V0.4 §6.4 sentence) + conformance test.
- **C3 (V5-03):** reinstate the per-kind idempotency predicate table and per-kind staged-verification rules (V0.4 §5.2/§7.2(7), local wording).
- **C4 (V5-04):** normative commit-metadata binding of service request ID + CUT ID + manifest digest on every accepted CUT commit (syntax stays §11.7).
- **C5 (V5-05):** recorded synchronization base per CUT + pre-CUT clean-state check + all §7 comparisons defined against that base.
- **C6 (V5-06):** reinstate the bounded recovery action allowlist + digest-verified Git-HEAD pre-image rule.

**Dischargeable within the implementation-design Task (not re-blocking the candidate):**

- **C7 (V5-07):** duplicate operation_seq/ID integrity-error rule (fold into the C3 table).
- Conformance additions to §12: duplicate launch refused; second same-directory Workspace open rejected; recovery uses only allowlisted actions with digest-verified pre-image; commit identity binding verified by recovery search test.
- Implementation-design items already open in §11 and correctly so: journal backend + durability contract (KB without PostgreSQL), digest/serialization algorithm, Git library/private-index behavior, divergence adjudicator + bounded reconciliation, backup/restore procedure, OS service-account enforcement, residue-cleanup inheritance from baseline §16.1.7 (adapter-namespaced temp files only; no `git clean`/`reset`).

**Owner decisions (unchanged, correctly open):** §11.1–§11.12; plus optional C8 status note on the architecture baseline.

## 13. Future Enhancements (non-blocking, must not be read as V1 defects)

1. Multi-writer/multi-host operation of a product (distributed lanes, fencing, cross-host journal/payload, failover, distributed Git coordination) — deferred per amendment §3; a separately authorized design must precede any such work.
2. Automatic remote-divergence adjudication tooling beyond the bounded manual allowlist.
3. Backup/replication automation for the sole-Writer host (today: operational backup/restore procedure, §11.12).
4. Per-Project concurrent ProjC Writers (baseline §16.2 capability) if ProjC scale ever demands it — restore through a future amendment, not silently.
5. Journal compaction/retention/encryption policy tooling (§11.9).

## 14. Local Concurrency and Crash Traces (condensed)

Each trace: state → V0.5 behavior → verdict.

- **T1 Duplicate launch of the designated runtime (second process):** V0.5 prose forbids it but specifies no detection; cognition-fs permits it (S1–S3); both processes journal-append and mutate concurrently → journal/manifest corruption. **V0.5 inadequate → C1 required.** With C1: second process fails token acquisition, refuses to start (fail closed).
- **T2 Crash after intent, before mutation:** intent durable, no completion, tree unchanged → restart reconciles: not-executed; retry per predicate (§6). ✅ (predicate definitions restored by C3).
- **T3 Crash after mutation, before completion:** postcondition observed → recovered completion from bytes; ambiguous → recovery_blocked, Writer stays stopped. ✅ §6; local post-image payload enables reconstruction (§6).
- **T4 Crash after commit + ref update, before terminal persistence:** §9 branch-reachable search by request/CUT/manifest-digest identity + parent/tree/path evidence → evidence recovered, terminal persistence continues; multiple/ambiguous matches → adjudication. ✅ **provided** commits carry identity (V5-04/C4) and the expected parent/base was recorded (V5-05/C5).
- **T5 External editor mutates a manifest path during an active CUT:** completion digest vs worktree mismatch at §7 checks → fail closed, no commit. ✅. External edit to a non-manifest path: caught at step 2 **if** a recorded base defines "changes" — otherwise ill-defined → **C5 required**.
- **T6 Non-fast-forward push:** remote_diverged; local commit preserved; no automatic merge/rebase/reset/force-push; writes stopped pending reconciliation. ✅ §7; adjudicator open (§11.11) — acceptable per V4-01 disposition.
- **T7 Sole-host permanently lost after accepted-but-unpushed commit:** commit may be unrecoverable; documented limitation, no HA claim, Push kept independent of acceptance. ✅ §7 final ¶ + §12(18) — honest scope, matches amendment §5.
- **T8 Terminal persisted, callback delivery lost:** outbox retry with same request identity; no second commit; acceptance not reversed. ✅ §8/§9.

## 15. Final Verdict

**PASS WITH CONDITIONS.**

- **Conditions that must complete before implementation-design sign-off:** C1–C6 (candidate-text amendments per §12), followed by lightweight independent verification of the amended blob (addendum check of the amended sections; no full re-review required).
- **Conditions dischargeable in the later implementation-design Task:** C7, conformance-suite additions, and the §11 open-decision specifications (journal backend, digest algorithm, adjudication procedure, backup/restore, residue-cleanup rule inheritance).
- **Future enhancements (not V1 conditions):** §13 items; C8 Owner status note.

This verdict does **not** authorize: congition source/test/manifest changes, database/schema selection or migration, API/MCP implementation, deployment, CUT Protocol V1 freeze or status promotion, implementation PRs, merges, or marking DEV-TASK-068 Completed. V0.5 remains a DRAFT candidate; Owner acceptance of the amended candidate remains a separate decision.

**Final principle check:** what was reviewed — and what passes conditionally — is a single-product, single-directory, single-Writer system with local write-ahead journaling, exact Git evidence and fail-closed recovery. The conditions exist to keep it exactly that: every fix is a local, minimal, previously-reviewed sentence; none of them turns this into a distributed write platform.

*— End of DEV-REVIEW-068-V0.5-IND —*
