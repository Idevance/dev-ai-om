#!/usr/bin/env python3
"""DEV-TASK-053 round-4 independent tests for is_ancestor() in verify-final.py.

Third-pass review reinforcement directive (2026-12-12), requirement 2: the
archived fatal-error demonstration only exercised resolve(); is_ancestor()
itself must be tested directly against the real git exit codes:

  T1  ancestor commit pair      -> git exit 0   -> True
  T2  non-ancestor commit pair  -> git exit 1   -> False
  T3  invalid commit argument   -> git exit 128 -> RuntimeError whose message
       preserves BOTH the git stderr and the exit code; the failed call must
       NOT be recorded via fail() (no ordinary assertion error) and must NOT
       be counted in the ancestry statistics as a False result.

Additionally asserts the ancestry call-statistics bookkeeping: only executed
(True/False) calls are counted, and executed == true + false.

The tests import the actual archived verifier module (no copy, no stub) and
run against a real synthetic git repository (two commits A <- B) so the exit
codes come from git itself.

Exit 0 iff every assertion passes.
"""

import importlib.util
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
VERIFIER = os.path.join(HERE, "verify-final.py")


def load_verifier():
    spec = importlib.util.spec_from_file_location("verify_final_r4", VERIFIER)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def git(repo, *args):
    r = subprocess.run(["git", "-C", repo, *args], capture_output=True, text=True,
                       encoding="utf-8", errors="replace")
    if r.returncode != 0:
        raise RuntimeError(f"git {' '.join(args)} failed:\n{r.stderr}")
    return r.stdout


def build_synthetic_repo(root):
    """Two-commit linear repo: A <- B. Returns (repo_path, sha_a, sha_b)."""
    repo = os.path.join(root, "test-repo")
    os.makedirs(repo)
    git(repo, "init", "-b", "main")
    git(repo, "config", "user.name", "DEV-TASK-053 is_ancestor test")
    git(repo, "config", "user.email", "dev-task-053-is-ancestor-test@example.invalid")
    with open(os.path.join(repo, "a.txt"), "w", encoding="utf-8") as f:
        f.write("A\n")
    git(repo, "add", "a.txt")
    git(repo, "commit", "-m", "commit A")
    sha_a = git(repo, "rev-parse", "HEAD").strip()
    with open(os.path.join(repo, "b.txt"), "w", encoding="utf-8") as f:
        f.write("B\n")
    git(repo, "add", "b.txt")
    git(repo, "commit", "-m", "commit B (child of A)")
    sha_b = git(repo, "rev-parse", "HEAD").strip()
    return repo, sha_a, sha_b


def main():
    vf = load_verifier()
    print(f"loaded verifier module from: {VERIFIER}")
    print("is_ancestor() source contract: exit 0 -> True, exit 1 -> False, "
          "any other exit code -> RuntimeError\n")

    checks = []  # (name, bool)
    tmp = tempfile.mkdtemp(prefix="dt053-r4-is-ancestor-")
    try:
        repo, sha_a, sha_b = build_synthetic_repo(tmp)
        print(f"synthetic repo: {repo}")
        print(f"  A (ancestor):    {sha_a}")
        print(f"  B (descendant):  {sha_b}\n")
        label = "predicate-test"

        # T1: ancestor pair -> git exit 0 -> True
        r = vf.is_ancestor(repo, sha_a, sha_b, label)
        checks.append(("T1  is_ancestor(A, B) returns True (git exit 0)", r is True))

        # T2: non-ancestor pair -> git exit 1 -> False
        r = vf.is_ancestor(repo, sha_b, sha_a, label)
        checks.append(("T2  is_ancestor(B, A) returns False (git exit 1)", r is False))

        # T3: invalid commit argument -> git exit 128 -> RuntimeError
        bogus = "0123456789abcdef0123456789abcdef01234567"
        stats_before = dict(vf.ancestry_stats[label])
        errors_before = len(vf.errors)
        raised = None
        try:
            vf.is_ancestor(repo, bogus, sha_b, label)
        except RuntimeError as e:
            raised = e
        msg = str(raised) if raised else ""
        checks.append(("T3  invalid commit raises RuntimeError", raised is not None))
        checks.append(("T3  message preserves the git exit code (128)",
                       "exit code 128" in msg))
        checks.append(("T3  message preserves the git stderr",
                       raised is not None and "fatal" in msg.lower()))
        checks.append(("T3  failed call is NOT recorded via fail() as an ordinary "
                       "assertion error", len(vf.errors) == errors_before))
        checks.append(("T3  failed call is NOT counted as a False ancestry result",
                       dict(vf.ancestry_stats[label]) == stats_before))

        # call-statistics bookkeeping (executed calls only)
        s = vf.ancestry_stats[label]
        checks.append(("stats  executed == True + False (no hidden outcomes)",
                       s["calls"] == s["true"] + s["false"]))
        checks.append(("stats  exactly the two executed calls counted (1 True, 1 False)",
                       s["calls"] == 2 and s["true"] == 1 and s["false"] == 1))
        checks.append(("stats  no ordinary assertion errors accumulated",
                       len(vf.errors) == 0))

        print(f"T3 RuntimeError message (verbatim):\n{msg}\n")
        print(f"ancestry_stats[{label!r}] = {s}")
        print(f"verifier module errors list: {vf.errors}\n")

        failed = 0
        for name, ok in checks:
            print(f"  [{'PASS' if ok else 'FAIL'}] {name}")
            failed += 0 if ok else 1
        print(f"\n{len(checks) - failed}/{len(checks)} checks passed")
        sys.exit(0 if failed == 0 else 1)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    main()
