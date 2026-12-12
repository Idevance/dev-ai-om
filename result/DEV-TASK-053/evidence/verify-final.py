#!/usr/bin/env python3
"""DEV-TASK-053 final history verification (portable rewrite, fourth pass).

Fourth pass: reinforcement required by the third-pass review of the fixed
verifier. The verification model is unchanged (same 296 mappings, same four
registered lineage collapses, same nine migration commits, same assertions);
only the failure semantics of the ancestry predicate and its observability
changed:

  - is_ancestor() is now a module-level function so it is independently
    testable.
  - is_ancestor() maps ONLY git exit 0 -> True and exit 1 -> False. ANY
    other exit code (e.g. 128) is a git operational error and raises
    RuntimeError preserving the exit code and the git stderr. It is never
    recorded as an ordinary assertion failure and never counted as a False
    ancestry result.
  - Executed ancestry calls are counted per repository label (destination /
    source) and reported as call statistics (executed calls, True count,
    False count) before the verdict.
  - A RuntimeError from any git call aborts the run with exit code 2
    ("FATAL git operational error"), distinguishable from the structured
    assertion-failure exit code 1.

Usage:
    python verify-final.py \
        --source-repo <source-repo-path> \
        --destination-repo <destination-repo-path> \
        --commit-map <commit-map-path> \
        --source-ref <source-ref> \
        --destination-ref <destination-ref>

What is asserted (any failure -> non-zero exit):
  1. Source baseline (--source-ref) resolves to d01825638e0f21520191ca31239a2a37263ba281.
  2. Destination migration tip (--destination-ref) resolves to
     66425e7a0539f6bc637e80b3459ab78af861d821. The destination repo's current
     HEAD is also reported separately so a remediation HEAD is distinguishable
     from the verified migration tip (history verification always targets the
     original migration tip).
  3. commit-map yields exactly 296 non-zero mappings with 296 unique
     destination SHAs (1:1, no many-to-one, no missing commits); source history
     has 1999 commits; destination history has exactly 296 + 9 = 305 commits and
     no unregistered extras.
  4. For every mapped commit: author name/email/date and committer
     name/email/date identical; subject identical or a pure SHA
     renormalization (hash tokens rewritten per commit-map only).
  5. Parent graph: for the 292 non-collapse commits the expected rewritten
     parent set (filter-repo semantics modeled in expected_parents()) equals
     the actual parent set exactly. The lineage-collapse findings must be
     EXACTLY the four registered cases; each case is individually asserted
     (registered parent present, single dropped expected rewrite, and the
     dropped rewrite is an ancestor of the registered parent in the
     destination — the fold preserved history, folding onto a closer surviving
     ancestor on the same lineage).
  6. The 9 migration/restructure commits match the documented series exactly
     (SHA prefix + subject), form a linear parent chain from the migration
     tip, and the chain root parent is 046aed7217ca (the rewritten old tip).

Exit-code contract:
  - exit 0: ALL CHECKS PASSED.
  - exit 1: ordinary assertion failures only, reported as the structured
    ERRORS list (a negative control must fail this way).
  - exit 2: FATAL git operational error (RuntimeError). The run aborts
    without printing a verdict: the error must never be convertible into an
    ordinary ancestry assertion failure or a False ancestry result.
"""

import argparse
import re
import subprocess
import sys
from functools import lru_cache

SHA40 = re.compile(r"[0-9a-f]{40}")

SOURCE_BASELINE = "d01825638e0f21520191ca31239a2a37263ba281"
DEST_MIGRATION_TIP = "66425e7a0539f6bc637e80b3459ab78af861d821"
MIGRATION_ROOT_PARENT_PREFIX = "046aed7217ca"
EXPECTED_SOURCE_COMMITS = 1999
EXPECTED_EXTRACTED = 296
EXPECTED_MIGRATION = 9

# Documented migration/restructure series (oldest first): (SHA prefix, subject)
EXPECTED_MIGRATION_SERIES = [
    ("d4cb8712", "chore: promote ai-frontend/ to repository root (standalone repo extraction)"),
    ("3a24f66b", "fix: repoint frontend scripts at standalone repo root, drop backend-only check:viz"),
    ("e5759f08", "chore(e2e): output Playwright reports to in-repo ignored e2e-artifacts/"),
    ("b23d87fb", "feat(e2e): resolve backend repository path via AI_PM_BACKEND_REPO"),
    ("3ef29022", "build: add standalone production Dockerfile"),
    ("ce324780", "ci(pause): adapt migrated frontend workflow for standalone repo"),
    ("73ce2b21", "docs: standalone-repo provenance, Docker usage and E2E backend contract"),
    ("8174b01c", "fix: convert migrated gate scripts to ESM (repo root is type:module)"),
    ("66425e7a", "docs(contracts): point generated-package truth source at backend repo"),
]

# Registered lineage-collapse cases (complete exact set):
# (destination commit SHA prefix, registered actual parent full SHA in destination)
REGISTERED_LINEAGE_COLLAPSES = [
    ("b17018be", "067cabe79702bd5e5022c653fccd95526e7b6d19"),
    ("350a3c91", "0562405cdbf8c3a87990e55efa730366933721aa"),
    ("a8af4ddc", "db2caef55d4667bf9164b4b3b24628d8d8c0e7ba"),
    ("469fb7f8", "d0aa36f9aa06311b9048ee98c5ec09ab0f363d14"),
]

FMT = "%H|%P|%an|%ae|%aI|%cn|%cI|%s"


def git(repo, *args, check=True):
    r = subprocess.run(["git", "-C", repo, *args], capture_output=True,
                       text=True, encoding="utf-8", errors="replace")
    if check and r.returncode != 0:
        raise RuntimeError(f"git -C {repo} {' '.join(args)} failed:\n{r.stderr}")
    return r.stdout


def resolve(repo, ref):
    out = git(repo, "rev-parse", "--verify", ref + "^{commit}").strip()
    return out


def load_history(repo, ref):
    """Return (by_sha dict, oldest->newest not needed) in log order (newest first)."""
    by_sha, order = {}, []
    for line in git(repo, "log", "--format=" + FMT, ref).splitlines():
        parts = line.split("|", 7)
        if len(parts) != 8:
            continue
        sha, parents, an, ae, ad, cn, cd, subj = parts
        by_sha[sha] = dict(parents=parents.split() if parents else [],
                           an=an, ae=ae, ad=ad, cn=cn, cd=cd, subj=subj)
        order.append(sha)
    return by_sha, order


def load_commit_map(path):
    """Parse a git-filter-repo commit-map. The file starts with a literal
    'old new' header line which is skipped; only 40-hex rows are data."""
    commit_map, reverse, nonzero = {}, {}, []
    rows = 0
    with open(path, encoding="utf-8") as f:
        for line in f:
            parts = line.split()
            if len(parts) != 2 or not SHA40.fullmatch(parts[0]):
                continue  # header or malformed
            old, new = parts
            rows += 1
            commit_map[old] = new
            reverse.setdefault(new, []).append(old)
            if new != ZERO:
                nonzero.append((old, new))
    return commit_map, reverse, nonzero, rows


ZERO = "0" * 40
errors = []

# Executed ancestry calls per repository label: label -> {"calls","true","false"}.
# Only completed (True/False) calls are counted; a git operational error raises
# RuntimeError and aborts the run before the verdict, so it can never be counted
# as a False ancestry result.
ancestry_stats = {}


def fail(msg):
    errors.append(msg)


def is_ancestor(repo, a, b, label):
    # git merge-base --is-ancestor accepts exactly two commit arguments.
    # Exit 0 means "a is an ancestor of b" -> True; exit 1 means "not an
    # ancestor" -> False; ANY other exit code (e.g. 128) is a git operational
    # error and must never be silently converted into a False ancestry result
    # or an ordinary assertion failure: raise RuntimeError preserving the
    # exit code and the git stderr.
    result = subprocess.run(
        ["git", "-C", repo, "merge-base", "--is-ancestor", a, b],
        capture_output=True, text=True,
    )
    if result.returncode not in (0, 1):
        raise RuntimeError(
            f"{label} ancestry check git operational error "
            f"({a[:8]} -> {b[:8]}): exit code {result.returncode}\n"
            f"{result.stderr.strip()}"
        )
    stats = ancestry_stats.setdefault(label, {"calls": 0, "true": 0, "false": 0})
    stats["calls"] += 1
    if result.returncode == 0:
        stats["true"] += 1
        return True
    stats["false"] += 1
    return False


def main():
    ap = argparse.ArgumentParser(description="DEV-TASK-053 portable final history verifier")
    ap.add_argument("--source-repo", required=True)
    ap.add_argument("--destination-repo", required=True)
    ap.add_argument("--commit-map", required=True)
    ap.add_argument("--source-ref", required=True)
    ap.add_argument("--destination-ref", required=True)
    args = ap.parse_args()

    # --- 1/2. baselines -------------------------------------------------------
    src_resolved = resolve(args.source_repo, args.source_ref)
    if src_resolved != SOURCE_BASELINE:
        fail(f"source baseline mismatch: {args.source_ref} -> {src_resolved} != {SOURCE_BASELINE}")
    tip_resolved = resolve(args.destination_repo, args.destination_ref)
    if tip_resolved != DEST_MIGRATION_TIP:
        fail(f"destination migration tip mismatch: {args.destination_ref} -> "
             f"{tip_resolved} != {DEST_MIGRATION_TIP}")
    dest_head = resolve(args.destination_repo, "HEAD")
    print(f"source baseline (--source-ref):        {src_resolved}")
    print(f"destination migration tip (--destination-ref): {tip_resolved}")
    print(f"destination repo current HEAD:         {dest_head}"
          + ("" if dest_head == tip_resolved else
             "  [remediation HEAD, differs from verified migration tip — history "
             "verification targets the migration tip]"))

    # --- commit map -----------------------------------------------------------
    commit_map, reverse, nonzero, map_rows = load_commit_map(args.commit_map)
    if map_rows != EXPECTED_SOURCE_COMMITS:
        fail(f"commit-map data rows {map_rows} != {EXPECTED_SOURCE_COMMITS}")
    if len(nonzero) != EXPECTED_EXTRACTED:
        fail(f"commit-map non-zero mappings {len(nonzero)} != {EXPECTED_EXTRACTED}")
    tip_rewrite = commit_map.get(SOURCE_BASELINE)
    if tip_rewrite is None:
        fail(f"commit-map has no rewrite row for source baseline {SOURCE_BASELINE}")
    dest_values = [n for _, n in nonzero]
    if len(set(dest_values)) != len(dest_values):
        fail("commit-map has many-to-one destination mappings (duplicate destination SHAs)")
    dup_targets = {d: s for d, s in reverse.items() if d != ZERO and len(s) > 1}
    if dup_targets:
        fail(f"commit-map maps multiple source commits to one destination: {dup_targets}")

    # --- histories ------------------------------------------------------------
    src, src_order = load_history(args.source_repo, args.source_ref)
    new, new_order = load_history(args.destination_repo, args.destination_ref)
    print(f"source commits total:                  {len(src_order)} (expected {EXPECTED_SOURCE_COMMITS})")
    if len(src_order) != EXPECTED_SOURCE_COMMITS:
        fail(f"source history size {len(src_order)} != {EXPECTED_SOURCE_COMMITS}")

    extracted = [s for s in new_order if reverse.get(s)]
    migration = [s for s in new_order if not reverse.get(s)]
    print(f"extracted commits in destination:      {len(extracted)} (expected {EXPECTED_EXTRACTED})")
    print(f"migration commits in destination:      {len(migration)} (expected {EXPECTED_MIGRATION})")
    if len(extracted) != EXPECTED_EXTRACTED:
        fail(f"extracted commit count {len(extracted)} != {EXPECTED_EXTRACTED}")
    if len(new_order) != EXPECTED_EXTRACTED + EXPECTED_MIGRATION:
        fail(f"destination history has unregistered commits: {len(new_order)} != "
             f"{EXPECTED_EXTRACTED + EXPECTED_MIGRATION}")
    mapped_src = {s for s, n in nonzero}
    missing_in_src = [s for s in mapped_src if s not in src]
    if missing_in_src:
        fail(f"{len(missing_in_src)} mapped source commits absent from source history")
    missing_in_dest = [d for d in dest_values if d not in new]
    if missing_in_dest:
        fail(f"{len(missing_in_dest)} mapped destination commits absent from destination history")

    # --- migration series (walk from the migration tip) ------------------------
    tip = new_order[0]
    if tip != DEST_MIGRATION_TIP:
        fail(f"destination log tip {tip} != {DEST_MIGRATION_TIP}")
    chain, cur = [], tip
    while cur in set(migration):
        chain.append(cur)
        ps = new[cur]["parents"]
        if len(ps) != 1:
            fail(f"migration commit {cur[:8]}: non-linear parents {ps}")
            break
        cur = ps[0]
    chain.reverse()
    root_parent = cur
    if len(chain) != len(EXPECTED_MIGRATION_SERIES):
        fail(f"migration chain length {len(chain)} != {len(EXPECTED_MIGRATION_SERIES)}")
    for (want8, wantsubj), got in zip(EXPECTED_MIGRATION_SERIES, chain):
        if not got.startswith(want8):
            fail(f"migration chain SHA mismatch: want {want8}, got {got[:8]}")
        elif new[got]["subj"] != wantsubj:
            fail(f"migration commit {got[:8]}: subject differs: {new[got]['subj']!r}")
    if not root_parent.startswith(MIGRATION_ROOT_PARENT_PREFIX):
        fail(f"migration chain root parent {root_parent[:8]} != {MIGRATION_ROOT_PARENT_PREFIX}")
    if tip_rewrite is not None and root_parent != tip_rewrite:
        fail(f"commit-map rewrite of source baseline {tip_rewrite[:8]} != migration chain "
             f"root parent {root_parent[:8]} (rewritten-tip relationship broken)")
    print(f"migration chain root parent:           {root_parent[:12]}")

    # --- extracted commits: metadata, subjects, parents ------------------------
    @lru_cache(maxsize=None)
    def skip_chain(sha):
        """Nearest surviving ancestor walking the source first-parent chain."""
        m = commit_map.get(sha, ZERO)
        if m != ZERO:
            return m
        parents = src.get(sha, {}).get("parents", [])
        return skip_chain(parents[0]) if parents else None

    def new_ancestor(a, b):
        return is_ancestor(args.destination_repo, a, b, "destination")

    def orig_ancestor(a, b):
        return is_ancestor(args.source_repo, a, b, "source")

    hash_re = re.compile(r"\b[0-9a-f]{7,40}\b")
    parent_findings = []  # (nsha, osha, actual_parents, expected_parents, dropped)

    for nsha in extracted:
        olds = reverse.get(nsha, [])
        if len(olds) != 1:
            fail(f"new {nsha[:8]}: expected 1 source commit, got {len(olds)}")
            continue
        osha = olds[0]
        if osha == ZERO:
            fail(f"new {nsha[:8]}: maps to zero commit")
            continue
        o, n = src.get(osha), new.get(nsha)
        if o is None:
            fail(f"new {nsha[:8]}: source {osha[:8]} missing in source history")
            continue
        for k in ("an", "ae", "ad", "cn", "cd"):
            if o[k] != n[k]:
                fail(f"{nsha[:8]}: field {k} differs: {o[k]!r} vs {n[k]!r}")
        if o["subj"] != n["subj"]:
            rebuilt = o["subj"]
            for t in hash_re.findall(o["subj"]):
                row = commit_map.get(t) or next(
                    (nv for ov, nv in commit_map.items() if ov.startswith(t)), None)
                if row and row != ZERO:
                    rebuilt = rebuilt.replace(t, row[:len(t)])
            if rebuilt != n["subj"]:
                fail(f"{nsha[:8]}: subject not a registered SHA renormalization")

        # parent model: filter-repo semantics as documented for this migration
        orig_parents = o["parents"]
        translated = [(p, skip_chain(p)) for p in orig_parents]
        translated = [(p, t) for p, t in translated if t is not None]
        kept, seen = [], set()
        for p, t in translated:
            is_rew = commit_map.get(p, ZERO) == ZERO
            if t in seen and is_rew:
                continue
            seen.add(t)
            kept.append((p, t))
        expected = [t for _, t in kept]
        if len(expected) >= 2:
            removable = set()
            for i, (pi, ti) in enumerate(kept):
                if commit_map.get(pi, ZERO) == ZERO:
                    for j, (pj, tj) in enumerate(kept):
                        if i != j and new_ancestor(ti, tj) and not orig_ancestor(pi, pj):
                            removable.add(ti)
                            break
            if len(expected) - len(removable) >= 2:
                expected = [t for t in expected if t not in removable]
        actual = n["parents"]
        if set(expected) != set(actual):
            dropped = [t for t in expected if t not in actual]
            added = [t for t in actual if t not in expected]
            parent_findings.append((nsha, osha, actual, expected, dropped, added))

    # --- lineage collapse: exact set assertion ---------------------------------
    # finding identity = (destination commit, the substituted parent). For
    # merges there may be several actual parents, so pair on the parent that
    # replaced the dropped model rewrite (exactly one per registered case).
    got = set()
    for f in parent_findings:
        nsha, osha, actual, expected, dropped, added = f
        if len(added) != 1:
            fail(f"{nsha[:8]}: expected exactly one substituted parent, got added={added}")
        else:
            got.add((nsha[:8], added[0]))
    want = set(REGISTERED_LINEAGE_COLLAPSES)
    print(f"\nlineage-collapse findings found: {sorted(got)}")
    if got != want:
        fail(f"lineage-collapse set mismatch:\n  found:    {sorted(got)}\n"
             f"  expected: {sorted(want)}")
    if len(parent_findings) != len(REGISTERED_LINEAGE_COLLAPSES):
        fail(f"lineage-collapse finding count {len(parent_findings)} != "
             f"{len(REGISTERED_LINEAGE_COLLAPSES)}")

    # --- per-case detailed assertions ------------------------------------------
    for nsha, osha, actual, expected, dropped, added in parent_findings:
        reg = next((p for d, p in REGISTERED_LINEAGE_COLLAPSES if nsha.startswith(d)), None)
        print(f"\ncase {nsha[:8]} (source {osha[:8]}):")
        print(f"  original commit SHA:          {osha}")
        print(f"  original parent SHA(s):       {src[osha]['parents']}")
        for p in src[osha]["parents"]:
            m = commit_map.get(p, ZERO)
            t = skip_chain(p)
            print(f"    parent {p[:8]}: commit-map -> {'PRUNED' if m == ZERO else m[:8]}"
                  f"; first-parent chain rewrite -> {t[:8] if t else None}")
        print(f"  expected (model) parents:     {expected}")
        print(f"  actual destination parents:   {actual}")
        print(f"  registered parent:            {reg}")
        if reg is None:
            fail(f"{nsha[:8]}: no registered collapse case matches this commit")
            continue
        if reg not in actual:
            fail(f"{nsha[:8]}: registered parent {reg} not among actual parents {actual}")
        if added != [reg]:
            fail(f"{nsha[:8]}: actual \\ expected must be exactly the registered parent "
                 f"{reg[:8]}, got {added}")
        if len(dropped) != 1:
            fail(f"{nsha[:8]}: expected exactly one dropped rewrite, got {dropped}")
        else:
            d = dropped[0]
            is_anc = new_ancestor(d, reg)
            print(f"  fold explanation: model rewrite {d[:8]} of the pruned parent is "
                  f"ancestor of registered parent {reg[:8]} in destination: {is_anc}")
            print(f"  (filter-repo folded the pruned parent ref onto a closer surviving "
                  f"ancestor on the same lineage; first-parent-chain model overshoots; "
                  f"no history lost since {d[:8]} remains reachable via {reg[:8]})")
            if not is_anc:
                fail(f"{nsha[:8]}: dropped rewrite {d[:8]} is NOT an ancestor of "
                     f"registered parent {reg[:8]} — fold would lose history")
        if not new_ancestor(reg, nsha):
            fail(f"{nsha[:8]}: registered parent {reg[:8]} is not an ancestor of the commit")

    # --- ancestry call statistics (third-pass reinforcement) --------------------
    print()
    for label in ("destination", "source"):
        s = ancestry_stats.get(label, {"calls": 0, "true": 0, "false": 0})
        print(f"{label} ancestry calls executed:         {s['calls']} "
              f"(True: {s['true']}, False: {s['false']}; only executed calls are counted — "
              f"a git operational error raises RuntimeError and aborts before the verdict)")

    # --- verdict ----------------------------------------------------------------
    print()
    if errors:
        print(f"ERRORS ({len(errors)}):")
        for e in errors:
            print("  " + e)
        sys.exit(1)
    print(f"ALL CHECKS PASSED: {EXPECTED_EXTRACTED} extracted commits 1:1 "
          f"(metadata identical, subjects hash-renormalized only, parent graph exact) + "
          f"{EXPECTED_MIGRATION} migration commits exact + lineage-collapse set equals the "
          f"{len(REGISTERED_LINEAGE_COLLAPSES)} registered cases with ancestry preserved.")
    sys.exit(0)


if __name__ == "__main__":
    try:
        main()
    except RuntimeError as e:
        # A git operational error (any non-0/1 ancestry exit, a failing
        # check=True git call) must never surface as an ordinary assertion
        # failure: abort with a dedicated exit code and no verdict.
        print(f"FATAL git operational error — verification aborted without a "
              f"verdict: {e}", file=sys.stderr)
        sys.exit(2)
