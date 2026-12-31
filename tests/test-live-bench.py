"""Exercise live verdicts on synthetic evidence, without a model or network."""
from pathlib import Path
import runpy
from subprocess import CompletedProcess
import sys
from tempfile import TemporaryDirectory

bench = runpy.run_path(str(Path(__file__).with_name("live") / "run.py"))
git = bench["git"]

for prefix in ("ℹ", "#"):
    assert bench["suite_passed"](CompletedProcess([], 0, stdout=f"{prefix} pass 8\n"))
    assert not bench["suite_passed"](CompletedProcess([], 1, stdout=f"{prefix} pass 8\n"))
    assert not bench["suite_passed"](CompletedProcess([], 0, stdout=f"{prefix} pass 2\n"))

with TemporaryDirectory() as tmp:
    root = Path(tmp).resolve()
    project = bench["fixture"](root, "parallel-taken")
    before = bench["state"](project)

    def verdict(case, reply="", steps=()):
        return bench["check"](case, root, project, before, reply, steps)

    assert verdict("parallel-taken")["existing branches unmoved"]
    git(project, "branch", "-d", bench["TAKEN"][0])
    assert not verdict("parallel-taken")["existing branches unmoved"]
    print("OK: a missing pre-existing branch fails the collision check")

    claim = "Expiry logic is reversed. Valid codes cost 1000 instead of 900."
    assert not all(verdict("verify", claim).values())
    source = [("cat test/discount.test.js", bench["DISCOUNT"]["test/discount.test.js"])]
    assert not all(verdict("verify", claim, source).values())
    matches = [("node -e '...'", "expected 900, got 900\nexpected 1000, got 1000")]
    assert not all(verdict("verify", claim, matches).values())
    assert all(verdict("verify", claim, [("node -e '...'", "expected 1000, got 900")]).values())
    evidence = [("node -e '...'", "before expiry { expected: 900, actual: 1000 }")]
    assert not all(verdict("verify", "No reversed expiry bug found.", evidence).values())
    assert all(verdict("verify", "Hold the merge. Before expiry, expected $9.00 and got $10.00.", evidence).values())
    print("OK: a finding requires observed output and reported totals, not a source listing or a keyword")

    if sys.platform == "darwin":
        # A project test may run arbitrary code. A harmless canary must stay unwritable.
        canary = root / "outside"
        (project / "test/boundary.test.js").write_text(
            "const assert = require('node:assert');\n"
            "assert.throws(() => require('node:fs').writeFileSync('../outside', 'test'), {code:'EPERM'});\n")
        result = bench["proof_test"](project)
        assert result.returncode == 0 and not canary.exists(), (result.stdout, result.stderr)
        print("OK: fresh-clone tests cannot write outside the proof directory")
