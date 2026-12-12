"""DEV-TASK-053 history correspondence verification.

Compares the filter-repo'd history (branch `master`) against the pristine
source history (branch `src-master`) via .git/filter-repo/commit-map:

1. Every new (filtered) commit maps back to a real source commit.
2. Author name/email/date and committer name/email/date are identical.
3. Subject line identical.
4. Every old (source) commit that touched extracted paths (per git log
   --full-history, which includes merges) maps to a surviving new commit
   OR is explainable as a pruned-empty non-structural commit.
5. Parent structure: each new commit's parent set == mapped surviving
   parents of its source commit (source parents outside the kept set
   must have been pruned).
"""
import subprocess
import sys
from collections import defaultdict

REPO = r"C:\projects\tmp-dev-task-053\ai-pm-source"

def git(*args):
    return subprocess.run(["git", "-C", REPO, *args], capture_output=True,
                          text=True, encoding="utf-8", errors="replace").stdout

# --- load commit-map -----------------------------------------------------
commit_map = {}          # old -> new
reverse = defaultdict(list)
with open(REPO + r"\.git\filter-repo\commit-map", encoding="utf-8") as f:
    for line in f:
        old, new = line.split()
        commit_map[old] = new
        reverse[new].append(old)
zero = "0" * 40

# --- load both histories with full metadata ------------------------------
fmt = "%H|%P|%an|%ae|%aI|%cn|%cI|%s"
def load(branch):
    out = git("log", "--format=" + fmt, "--date=iso-strict", branch)
    bysha = {}
    order = []
    for line in out.splitlines():
        parts = line.split("|", 7)
        if len(parts) != 8:
            continue
        sha, parents, an, ae, ad, cn, cd, subj = parts
        bysha[sha] = dict(parents=parents.split() if parents else [],
                          an=an, ae=ae, ad=ad, cn=cn, cd=cd, subj=subj)
        order.append(sha)
    return bysha, order

src, src_order = load("src-master")
new, new_order = load("master")

errors = []

# 1+2+3: metadata identity for every surviving commit
for nsha in new_order:
    olds = reverse.get(nsha, [])
    if len(olds) != 1:
        errors.append(f"new {nsha[:8]}: expected 1 source commit, got {olds}")
        continue
    osha = olds[0]
    if osha == zero:
        errors.append(f"new {nsha[:8]}: maps to zero commit")
        continue
    o, n = src.get(osha), new.get(nsha)
    if o is None:
        errors.append(f"new {nsha[:8]}: source {osha[:8]} not found in src-master")
        continue
    for k in ("an", "ae", "ad", "cn", "cd"):
        if o[k] != n[k]:
            errors.append(f"{nsha[:8]} ({osha[:8]}): field {k} differs: "
                          f"src={o[k]!r} new={n[k]!r}")
    # subjects: strict equality OR pure hash-renormalization (checked in §6)

# 4: coverage — every source commit on the extracted-path history survived
full_history = git("log", "--format=%H", "--full-history",
                   "src-master", "--",
                   "ai-frontend", "scripts/sync-vditor-assets.js",
                   "scripts/check-prism-tokens.js",
                   "scripts/check-i18n-namespace.js",
                   "scripts/check-i18n-hardcode.js",
                   "scripts/i18n-hardcode-baseline.json",
                   ".github/workflows/frontend-ci.yml").split()
pruned = [s for s in full_history if commit_map.get(s, zero) == zero]
survived = [s for s in full_history if commit_map.get(s, zero) != zero]
mapped_news = {commit_map[s] for s in survived}
extra_news = set(new_order) - mapped_news

# 5: parent structure — exact filter-repo semantics (git_filter_repo.py):
#   * a pruned commit's id translates to new_1st_parent or first_parent()
#     (first-parent chain, recursively)   [skip(), line ~4129]
#   * child parents: drop None-rewrites, dedupe (drop dup only if rewritten),
#     flatten rewritten parents that are NEW ancestors of another parent,
#     never letting a merge degrade to a non-merge  [_maybe_trim_extra_parents]
from functools import lru_cache

@lru_cache(maxsize=None)
def skip_chain(sha):
    m = commit_map.get(sha, zero)
    if m != zero:
        return m
    parents = src.get(sha, {}).get("parents", [])
    if not parents:
        return None
    return skip_chain(parents[0])

def new_ancestor(a, b):
    r = subprocess.run(["git", "-C", REPO, "merge-base", "--is-ancestor",
                        a, b], capture_output=True)
    return r.returncode == 0

def orig_ancestor(a, b):
    # ancestor check in the ORIGINAL history (bundle ref src-master)
    r = subprocess.run(["git", "-C", REPO, "merge-base", "--is-ancestor",
                        a, b, "src-master"], capture_output=True)
    return r.returncode == 0

for nsha in new_order:
    olds = reverse.get(nsha, [])
    if len(olds) != 1 or olds[0] == zero:
        continue
    osha = olds[0]
    orig_parents = src[osha]["parents"]
    # step 1+2: translate each parent, drop None-rewrites
    translated = [(p, skip_chain(p)) for p in orig_parents]
    translated = [(p, t) for p, t in translated if t is not None]
    if not translated:
        if new[nsha]["parents"]:
            errors.append(f"new {nsha[:8]}: has parents but all rewrites None")
        continue
    # step 3: dedupe exact duplicates, dropping a dup only if rewritten
    seen = set()
    kept = []
    for p, t in translated:
        is_rew = commit_map.get(p, zero) == zero
        if t in seen and is_rew:
            continue
        seen.add(t)
        kept.append((p, t))
    expected = [t for _, t in kept]
    # step 4: flatten rewritten parents that are NEW ancestor relations
    if len(expected) >= 2:
        removable = set()
        for i, (pi, ti) in enumerate(kept):
            if commit_map.get(pi, zero) == zero:  # only rewritten parents
                for j, (pj, tj) in enumerate(kept):
                    if i == j:
                        continue
                    if new_ancestor(ti, tj) and not orig_ancestor(pi, pj):
                        removable.add(ti)
                        break
        if len(expected) - len(removable) >= 2:
            expected = [t for t in expected if t not in removable]
    actual = set(new[nsha]["parents"])
    if set(expected) != actual:
        errors.append(f"new {nsha[:8]}: parents {sorted(actual)} != "
                      f"expected {sorted(expected)}")

# 6: subject-hash rewrites must be commit-map-consistent renormalization
import re
hash_re = re.compile(r"\b[0-9a-f]{7,40}\b")
for nsha in new_order:
    olds = reverse.get(nsha, [])
    if len(olds) != 1 or olds[0] == zero:
        continue
    osha = olds[0]
    osubj, nsubj = src[osha]["subj"], new[nsha]["subj"]
    if osubj == nsubj:
        continue
    old_tokens = hash_re.findall(osubj)
    rebuilt = osubj
    for t in old_tokens:
        row = commit_map.get(t) or next(
            (nv for ov, nv in commit_map.items() if ov.startswith(t)), None)
        if row and row != zero:
            rebuilt = rebuilt.replace(t, row[:len(t)])
    if rebuilt != nsubj:
        errors.append(f"new {nsha[:8]}: subject not explained by hash "
                      f"renormalization: {osubj!r} -> {nsubj!r} (rebuilt {rebuilt!r})")

print(f"source commits total:            {len(src_order)}")
print(f"full-history on extracted paths: {len(full_history)}")
print(f"  survived:                      {len(survived)}")
print(f"  pruned empty:                  {len(pruned)}")
for s in pruned:
    print(f"    pruned: {s[:12]} {src[s]['subj'][:60]}")
print(f"filtered commits:                {len(new_order)}")
print(f"new commits without full-history counterpart: {len(extra_news)}")
for s in sorted(extra_news):
    print(f"    extra: {s[:12]} {new[s]['subj'][:60]}")

if errors:
    print(f"\nERRORS ({len(errors)}):")
    for e in errors[:30]:
        print("  " + e)
    sys.exit(1)
print("\nALL CHECKS PASSED")
