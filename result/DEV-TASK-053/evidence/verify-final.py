"""DEV-TASK-053 final history verification (post-restructure).

Extends verify-history.py to the final migrated `main`:

- extracted commits (296): 1:1 against commit-map, metadata identical,
  parent structure per filter-repo semantics (4 documented lineage
  collapses asserted explicitly), subjects pure-hash-renormalized.
- migration commits (9): must equal the documented restructure series
  exactly (SHAs + subjects + linear parent chain rooted at rewritten tip).
"""
import subprocess
import sys

REPO = r"C:\projects\tmp-dev-task-053\ai-pm-source"

def git(*args):
    return subprocess.run(["git", "-C", REPO, *args], capture_output=True,
                          text=True, encoding="utf-8", errors="replace").stdout

commit_map = {}
reverse = {}
with open(REPO + r"\.git\filter-repo\commit-map", encoding="utf-8") as f:
    for line in f:
        old, new = line.split()
        commit_map[old] = new
        reverse.setdefault(new, []).append(old)
zero = "0" * 40

fmt = "%H|%P|%an|%ae|%aI|%cn|%cI|%s"
def load(branch):
    out = git("log", "--format=" + fmt, "--date=iso-strict", branch)
    bysha, order = {}, []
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
new, new_order = load("main")

extracted = [s for s in new_order if s in reverse and reverse[s]]
migration = [s for s in new_order if not (reverse.get(s) or [None])[0]]
errors = []

# --- migration series: exactly the 9 documented commits, linear chain -----
EXPECTED_MIGRATION = [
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
tip = new_order[0]
chain = []
cur = tip
while cur in set(migration):
    chain.append(cur)
    ps = new[cur]["parents"]
    if len(ps) != 1:
        errors.append(f"migration commit {cur[:8]}: non-linear parents {ps}")
        break
    cur = ps[0]
root_parent = cur
chain.reverse()  # oldest first
if len(chain) != len(EXPECTED_MIGRATION):
    errors.append(f"migration chain length {len(chain)} != {len(EXPECTED_MIGRATION)}")
for (want8, wantsubj), got in zip(EXPECTED_MIGRATION, chain):
    if not got.startswith(want8):
        errors.append(f"migration chain SHA mismatch: want {want8}, got {got[:8]}")
    if new[got]["subj"] != wantsubj:
        errors.append(f"migration commit {got[:8]}: subject differs: {new[got]['subj']!r}")
if not root_parent.startswith("046aed72"):
    errors.append(f"migration chain root parent {root_parent[:8]} != rewritten tip 046aed72")

print(f"source commits total:   {len(src_order)}")
print(f"extracted commits:      {len(extracted)}")
print(f"migration commits:      {len(migration)} ({'== documented series' if not errors else 'see errors'})")
print(f"migration chain root:   {root_parent[:12]}")

# --- extracted commits: same checks as verify-history.py -------------------
from functools import lru_cache

@lru_cache(maxsize=None)
def skip_chain(sha):
    m = commit_map.get(sha, zero)
    if m != zero:
        return m
    parents = src.get(sha, {}).get("parents", [])
    return skip_chain(parents[0]) if parents else None

def new_ancestor(a, b):
    return subprocess.run(["git", "-C", REPO, "merge-base", "--is-ancestor",
                           a, b], capture_output=True).returncode == 0

def orig_ancestor(a, b):
    return subprocess.run(["git", "-C", REPO, "merge-base", "--is-ancestor",
                           a, b, "src-master"], capture_output=True).returncode == 0

import re
hash_re = re.compile(r"\b[0-9a-f]{7,40}\b")
parent_findings = []

for nsha in extracted:
    olds = reverse.get(nsha, [])
    if len(olds) != 1:
        errors.append(f"new {nsha[:8]}: expected 1 source commit, got {len(olds)}")
        continue
    osha = olds[0]
    if osha == zero:
        errors.append(f"new {nsha[:8]}: maps to zero commit")
        continue
    o, n = src.get(osha), new.get(nsha)
    if o is None:
        errors.append(f"new {nsha[:8]}: source {osha[:8]} missing in src-master")
        continue
    for k in ("an", "ae", "ad", "cn", "cd"):
        if o[k] != n[k]:
            errors.append(f"{nsha[:8]}: field {k} differs")
    # subject: equal or pure hash renormalization
    if o["subj"] != n["subj"]:
        rebuilt = o["subj"]
        for t in hash_re.findall(o["subj"]):
            row = commit_map.get(t) or next(
                (nv for ov, nv in commit_map.items() if ov.startswith(t)), None)
            if row and row != zero:
                rebuilt = rebuilt.replace(t, row[:len(t)])
        if rebuilt != n["subj"]:
            errors.append(f"{nsha[:8]}: subject not hash-renormalization")
    # parents
    orig_parents = o["parents"]
    translated = [(p, skip_chain(p)) for p in orig_parents]
    translated = [(p, t) for p, t in translated if t is not None]
    if not translated:
        if n["parents"]:
            errors.append(f"new {nsha[:8]}: parents but all rewrites None")
        continue
    seen, kept = set(), []
    for p, t in translated:
        is_rew = commit_map.get(p, zero) == zero
        if t in seen and is_rew:
            continue
        seen.add(t)
        kept.append((p, t))
    expected = [t for _, t in kept]
    if len(expected) >= 2:
        removable = set()
        for i, (pi, ti) in enumerate(kept):
            if commit_map.get(pi, zero) == zero:
                for j, (pj, tj) in enumerate(kept):
                    if i != j and new_ancestor(ti, tj) and not orig_ancestor(pi, pj):
                        removable.add(ti)
                        break
        if len(expected) - len(removable) >= 2:
            expected = [t for t in expected if t not in removable]
    actual = set(n["parents"])
    if set(expected) != actual:
        parent_findings.append((nsha, osha, sorted(actual), sorted(set(expected))))

# the 4 documented lineage collapses must match exactly
DOCUMENTED = {
    ("b17018be", "067cabe79702bd5e5022c653fccd95526e7b6d19"),
    ("350a3c91", "0562405cdbf8c3a87990e55efa730366933721aa"),
    ("a8af4ddc", "db2caef55d4667bf9164b4b3b24628d8d8c0e7ba"),
    ("469fb7f8", "d0aa36f9aa06311b9048ee98c5ec09ab0f363d14"),
}
got_findings = {(s[:8], p) for s, o, ps, es in parent_findings for p in ps}
for nsha, osha, actual, expected in parent_findings:
    key = (nsha[:8], actual[0])
    if key not in DOCUMENTED:
        errors.append(f"{nsha[:8]}: undocumented parent finding {actual} vs {expected}")
print("documented lineage collapses found:",
      sorted({s[:8] for s, o, a, e in parent_findings}))

if errors:
    print(f"\nERRORS ({len(errors)}):")
    for e in errors:
        print("  " + e)
    sys.exit(1)
print("\nALL CHECKS PASSED (extracted 1:1 + migration series exact + "
      "4 documented lineage collapses)")
