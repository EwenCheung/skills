"""Run the documented parallel-work commands, exactly as written, in disposable repositories. Offline.

Live agents run them in tests/live/run.py.
"""
import os
from pathlib import Path
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory

skill = Path(__file__).resolve().parents[1] / "plugins/ewen-skills/skills/orchestration"
prepare, = re.findall(r"```bash\n(.*?)```", (skill / "SKILL.md").read_text(), re.S)
launch, = re.findall(r"```bash\n(.*?)```", (skill / "references/workers.md").read_text(), re.S)
probe, = re.findall(r"`(grants=\(.*?\))`", (skill / "references/verify-by-other-family.md").read_text())
SLICES = ("item-storage", "item-view")
SHELLS = [s for s in ("bash", "zsh") if shutil.which(s)]  # Claude Code runs commands in the user's shell


class Repo:
    def __init__(self, root):
        self.path = Path(root).resolve() / "project"
        self.path.mkdir()
        self.env = dict({k: v for k, v in os.environ.items() if not k.startswith("GIT_")},
                        HOME=str(self.path.parent), GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull)
        self.git("init", "-q", "-b", "main")
        self.git("config", "user.name", "Example Owner")
        self.git("config", "user.email", "owner@example.invalid")

    def commit(self):
        (self.path / "README.md").write_text("start\n")
        self.git("add", "README.md")
        self.git("commit", "-qm", "initial")
        (self.path / "README.md").write_text("preserve my draft\n")
        self.git("add", "README.md")
        (self.path / "notes.txt").write_text("mine\n")

    def git(self, *args, cwd=None):
        return self.run("git", *args, cwd=cwd).stdout.strip()

    def run(self, *args, cwd=None, check=True):
        return subprocess.run(args, cwd=cwd or self.path, env=self.env, check=check, text=True, capture_output=True, timeout=60)

    def state(self):
        """Everything of the user's that must not change."""
        return (self.run("git", "rev-parse", "HEAD", check=False).stdout, self.git("symbolic-ref", "HEAD"),
                self.git("status", "--porcelain"), self.git("diff", "--cached"), (self.path / ".git/config").read_text(),
                (self.path / ".git/info/exclude").read_text(), (self.path / ".gitignore").exists())

    def leftovers(self):
        return self.git("for-each-ref", "refs/heads"), self.git("worktree", "list"), sorted(p.name for p in self.path.iterdir())


for shell in SHELLS:
    # A taken name or folder stops the recipe before it creates anything.
    for reason, setup in {
        "integration branch exists": lambda r: r.git("branch", "feature/cart-selection"),
        "last slice's branch exists": lambda r: r.git("branch", "feature/cart-selection-item-view"),
        "a branch called feature exists": lambda r: r.git("branch", "feature"),
        ".work is a file": lambda r: (r.path / ".work").write_text("existing notes"),
        "run folder exists": lambda r: (r.path / ".work/cart-selection").mkdir(parents=True),
        "run folder is a broken link": lambda r: ((r.path / ".work").mkdir(), (r.path / ".work/cart-selection").symlink_to("gone")),
        ".work is a link": lambda r: ((r.path.parent / "elsewhere").mkdir(), (r.path / ".work").symlink_to(r.path.parent / "elsewhere")),
        "no commit yet": None,
    }.items():
        with TemporaryDirectory() as tmp:
            repo = Repo(tmp)
            if setup:
                repo.commit()
                setup(repo)
            before = repo.state(), repo.leftovers()
            assert repo.run(shell, "-c", prepare, check=False).returncode != 0, f"{shell}: {reason}: did not stop"
            assert (repo.state(), repo.leftovers()) == before, f"{shell}: {reason}: left something behind"

    with TemporaryDirectory() as tmp:
        repo = Repo(tmp)
        repo.commit()
        before = repo.state()
        (repo.path / "docs").mkdir()
        repo.run(shell, "-c", prepare, cwd=repo.path / "docs")  # also from a subfolder
        assert repo.state() == before, f"{shell}: preparing changed the user's checkout or settings"
        run = repo.path / ".work/cart-selection"
        # An offline stand-in for the CLI: it accepts only the documented flags and does what the grants allow.
        tool = repo.path.parent / "bin/claude"
        tool.parent.mkdir()
        tool.write_text("""#!/bin/bash
set -eu
test "$1 $2 $4" = "-p --model --allowedTools"; shift 4
grants=(); while [ "$1" != -- ]; do grants+=("$1"); shift; done
test "$2" = "brief for $(basename "$PWD")"
[[ " ${grants[*]} " == *" Bash(npm test)"* ]] || { echo "npm test refused"; exit 1; }
for grant in "${grants[@]}"; do case $grant in
  "Edit(/$PWD/"*) file=${grant#Edit(/}; file=${file%)}; mkdir -p "$(dirname "$file")"; basename "$PWD" > "$file";;
  "Bash(npm test)") echo "npm test: pass";;
  *) echo "unexpected grant: $grant"; exit 1;;
esac; done
""")
        tool.chmod(0o700)
        repo.env["PATH"] = f"{tool.parent}:{repo.env['PATH']}"

        def start(task, command):
            (run / f"{task}.md").write_text(f"brief for {task}\n")
            done = repo.run(shell, "-c", f"run=cart-selection\ntask={task}\nmodel=sonnet\n{command}\nwait $!", check=False)
            assert done.returncode == 0, (task, done.stderr, (run / f"{task}.errors.txt").read_text())
            assert "npm test: pass" in (run / f"{task}.report.txt").read_text()

        for task in SLICES:
            start(task, launch)
            tree = run / task
            assert repo.git("branch", "--show-current", cwd=tree) == f"feature/cart-selection-{task}"
            assert (tree / "src/item.js").read_text().strip() == task
            (tree / "src/item.js").rename(tree / f"src/{task}.js")
            (tree / "test/item.test.js").unlink()
            repo.git("add", f"src/{task}.js", cwd=tree)
            repo.git("commit", "-qm", f"add {task}", cwd=tree)
            repo.git("merge", "-q", "--no-edit", f"feature/cart-selection-{task}", cwd=run / "integration")

        # The verifier: same command, a detached checkout, and only its own probe file.
        repo.git("worktree", "add", "-q", "--detach", str(run / "cart-check"), "feature/cart-selection")
        command, count = re.subn(r"^grants=.*$", lambda _: probe, launch, flags=re.M)
        assert count == 1
        start("cart-check", command)
        assert repo.git("status", "--porcelain", "-uall", cwd=run / "cart-check") == "?? test/verify-probe.test.js"

        # Documented clean-up, without force. Git refuses while something is unsaved.
        active = run / "integration"
        (run / "item-view/unsaved.txt").write_text("keep\n")
        assert repo.run("git", "worktree", "remove", "../item-view", cwd=active, check=False).returncode != 0
        (run / "item-view/unsaved.txt").unlink()
        for task in SLICES:
            repo.git("worktree", "remove", f"../{task}", cwd=active)
            repo.git("branch", "-d", f"feature/cart-selection-{task}", cwd=active)
        assert {p.stem for p in (active / "src").iterdir()} == set(SLICES)
        (repo.path / "docs").rmdir()
        assert repo.state() == before, f"{shell}: the user's checkout changed"
    print(f"OK ({shell}): taken names create nothing; two isolated writers and a verifier; one combined branch; user's work unchanged")

    # A branch arriving while the isolated clone is being tested must never be advanced.
    lead = (skill / "SKILL.md").read_text()
    clone, collect = re.findall(r"```sh\n(.*?)```", lead, re.S)
    for collision in (False, True):
        with TemporaryDirectory() as tmp:
            repo = Repo(tmp)
            repo.commit()
            base = repo.git("rev-parse", "HEAD")
            before = repo.state()
            setup = f"run=cart-selection\nbase={base}\n"
            branch = "feature/cart-selection"
            repo.run(shell, "-c", setup + clone)
            tree = repo.path / ".work/cart-selection/integration"
            assert repo.git("branch", "--show-current", cwd=tree) == branch
            assert repo.git("rev-parse", "HEAD", cwd=tree) == base
            assert repo.git("status", "--porcelain", cwd=tree) == ""
            assert repo.run(shell, "-c", setup + clone, check=False).returncode != 0
            repo.git("-c", "user.name=Example Owner", "-c", "user.email=owner@example.invalid",
                     "commit", "-qm", "test collection", "--allow-empty", cwd=tree)
            tip = repo.git("rev-parse", "HEAD", cwd=tree)
            if collision:
                repo.git("branch", branch, base)
            mismatch = repo.run(shell, "-c", collect.replace("FULL_TESTED_COMMIT_ID", base), check=False)
            assert mismatch.returncode != 0
            assert repo.git("rev-parse", "FETCH_HEAD") == tip
            result = repo.run(shell, "-c", collect.replace("FULL_TESTED_COMMIT_ID", tip), check=False)
            assert (result.returncode != 0) == collision
            assert repo.git("rev-parse", branch) == (base if collision else tip)
            assert repo.state() == before
    print(f"OK ({shell}): isolated clone collects the verified tip and preserves a late competing branch")
