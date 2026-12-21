# DEV-TASK-109 — HCI-01 跨 Goal-chat 成果发现与复用交互设计

- Task ID: `DEV-TASK-109`
- Goal: HCI-01 Goal-chat 1.0 Alpha
- Type: DESIGN + DOCUMENTATION
- Status: **Completed · AI-approved with conditions**
- Authorization: Owner “go”, 2026-12-21; bounded design/documentation only.
- Last Updated: 2026-12-21
- Execution Links: design addendum and Alpha baseline update; no implementation/PR/merge/release/deployment.

## 1. Objective

Define how users naturally find and reuse retained Discussion Outputs from prior Goal-chats without a global knowledge-base UI or implicit broad access.

## 2. Design decisions

1. **Natural-language entry.** User asks in ordinary language to find, recall, compare or reuse a prior discussion result. No Output ID, Goal-chat ID, Subject ID or search form is required.
2. **LLM performs discovery.** Team Lead interprets the intent and searches only the user's currently authorized, discoverable retained Outputs. Candidate matching uses concise metadata/content needed for discovery; do not inject all historical Outputs into every execution context.
3. **Explicit request scopes this access.** A user request to find a prior result authorizes discovery for that request within existing access boundaries. A request to “参考/使用” a particular result authorizes reading and referencing the matched result for that stated purpose. It does not grant blanket or future access.
4. **No silent broad scan.** Without a relevant user request or other explicit authority, do not proactively scan all prior Goal-chats or read their full Output contents. If a potential match is merely suggested, ask before opening/using content outside the current context.
5. **Candidate presentation.** When multiple plausible matches exist, present a short list with title, concise summary, source Goal-chat/Subject and why it matches. Do not expose inaccessible content. If there is one clear match, present it with source context and allow the user to correct the match.
6. **Ambiguity handling.** If matches are materially ambiguous, ask one focused clarification; otherwise choose the best grounded match and state its source. Do not force the user to learn internal identifiers.
7. **Reference semantics.** Reusing an existing Output creates/uses a reference to the original Output. It does not copy content into a new local Output, transfer ownership, alter maturity, or imply adoption.
8. **Adoption remains explicit.** If user says “参考/比较/分析”, this is use as source, not adoption. If user says to make it the current accepted conclusion/decision, explain what is being adopted and obtain explicit confirmation when the intent is not unambiguous.
9. **Derived Output.** If discussion materially transforms the source into a new synthesis and user explicitly asks to retain it, create a new Output owned by current Goal-chat/current Subject with provenance to the source Output. Mere reading, summarizing for the current answer, or referencing does not create a retained Output.
10. **Access failure.** If source access is denied or cannot be verified, do not infer permission from prior relationship, Subject fork, shared user, or a reference. Explain that the source cannot be accessed and ask the user to provide authorized content or choose another source.
11. **Source transparency.** Every surfaced match and substantive reuse identifies its source Goal-chat and Subject where available. Distinguish source text/facts from current analysis and any new synthesis.
12. **No global knowledge base.** Alpha has no dedicated cross-Goal-chat search page, global Output library, folders/tags/ranking, persistent search subscription, or automatic synchronization. Discovery is conversational and on demand.
13. **No authority changes.** Discovery, reading and reference do not equal Explicit Adoption, Candidate Handoff, CUT confirmation or Task creation. Existing AI-PM authority remains unchanged.

## 3. Minimal interaction

1. User asks naturally: “之前讨论过类似方案吗？” / “找回我们之前关于 X 的结论” / “参考上次的决定分析这个问题”.
2. Team Lead interprets whether the user asked to discover, read/reference, compare, or adopt.
3. LLM searches the authorized discovery scope only.
4. LLM presents the best match or a concise candidate list with provenance; asks one clarification only if needed.
5. User can select/correct, request detail, compare, reference, or dismiss.
6. LLM uses the source within the requested purpose; any adoption follows Explicit Adoption.
7. If a materially new synthesis is to be retained, user explicitly requests retention and a new local Output is created with provenance.

## 4. Acceptance criteria

- [x] Natural-language request is the primary discovery entry.
- [x] No IDs or structured search form are required.
- [x] Discovery is on-demand and limited to authorized accessible Outputs.
- [x] Read/reference scope follows user intent and does not create blanket future permission.
- [x] Candidate results show provenance and do not expose inaccessible content.
- [x] Ambiguity results in at most one focused clarification.
- [x] Reference does not copy, transfer ownership or imply adoption.
- [x] New retained synthesis is distinct and source-linked.
- [x] No global knowledge-base UI or complex search system is introduced.
- [x] Baseline and evidence records updated and read back.
- [x] No implementation/API/schema/tests/runtime/PR/merge/release/deployment performed.

## 5. Review outcome

**Completed · AI-approved with conditions; design consistency PASS WITH CONDITIONS.**

Conditions: the implementation must use authoritative access checks at discovery and read time; a user's request is scoped to the requested purpose and cannot be treated as blanket permission; no inaccessible source metadata/content may leak; adoption remains separate from reference. This is a logical interaction contract, not a physical search/index/API design.

No independent reviewer review was performed.

## 6. Authorization boundary

Only bounded design/documentation was authorized. No source code, UI, API/DTO, schema/index, migration, test, runtime, PR, merge, release or deployment work was performed or authorized.
