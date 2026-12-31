"""Exercise the documented commands only in a disposable repository."""
import os
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

docs = Path(__file__).resolve().parents[1] / "plugins/ewen-skills/skills/orchestration/references"
prepare, launch = re.findall(r"```bash\n(.*?)```", (docs / "workers.md").read_text(), re.S)
with TemporaryDirectory() as tmp:
    root = Path(tmp).resolve()
    env = dict(os.environ, HOME=str(root), GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull)
    for key in ("GIT_DIR", "GIT_INDEX_FILE", "GIT_WORK_TREE", "GIT_COMMON_DIR"):
        env.pop(key, None)

    def command(*args, cwd=root, check=True):
        return subprocess.run(args, cwd=cwd, check=check, env=env, text=True, capture_output=True, timeout=150)

    if os.environ.get("WORKER_FIXTURE_LIVE") == "1" and not os.environ.get("CI"):
        env["HOME"] = os.environ["HOME"]
        launch = launch.replace("claude -p ", "claude -p --no-session-persistence --setting-sources '' "
                                "--strict-mcp-config --tools Read,Write,Bash "
                                "--allowedTools 'Bash(git branch --show-current)' ")
    else:
        # Use the same cwd and evidence checks in CI without accounts or any network.
        tool = root / "bin/claude"
        tool.parent.mkdir()
        tool.write_text("""#!/bin/bash
set -eu
task=$(basename "$PWD")
test "$(git branch --show-current)" = "feature/cart-selection-$task"
test -s "$HOME/project/.work/cart-selection/$task/brief.md"
printf '%s\\n' "$task" > "$task.txt"
echo "$task"
""")
        tool.chmod(0o700)
        env["PATH"] = f"{tool.parent}:{env['PATH']}"
    project = root / "project"
    project.mkdir()
    def git(*args, cwd=project):
        return command("git", *args, cwd=cwd).stdout.strip()

    git("init", "-q", "-b", "main")
    git("config", "user.name", "Example Owner")
    git("config", "user.email", "owner@example.invalid")
    (project / "README.md").write_text("start\n")
    git("add", "README.md")
    git("commit", "-qm", "initial")
    original = git("rev-parse", "HEAD")
    (project / "README.md").write_text("preserve my draft\n")
    git("add", "README.md")
    before = git("diff", "--cached")
    exclusion = project / ".git/info/exclude"
    exclusion.write_text("# preserve me\n")
    command("bash", "-c", prepare, cwd=project)
    parent = project / ".work/cart-selection"
    active = parent / "trees/integration"
    assert exclusion.read_text().startswith("# preserve me\n")
    assert not (project / ".gitignore").exists()
    assert git("check-ignore", ".work/cart-selection/probe")
    assert command("git", "check-ignore", ".work/unrelated", cwd=project, check=False).returncode == 1
    assert command("bash", "-c", prepare, cwd=project, check=False).returncode != 0
    tasks = ("item-storage", "item-view")
    for task in tasks:
        (parent / task / "brief.md").write_text(
            f"Your branch is feature/cart-selection-{task}. Create only {task}.txt in your own "
            f"checkout containing exactly {task} and a newline. Leave changes uncommitted. "
            "No network, no delegation, no signature. Report your branch and the written value.\n")
    run = """set -eu
parent="$PWD/.work/cart-selection"
pids=()
for task in item-storage item-view; do
  file="$task.txt"
  model=sonnet
""" + launch + """
  pids+=("$pid")
done
for worker in "${pids[@]}"; do wait "$worker"; done
"""
    command("bash", "-c", run, cwd=project)
    for task in tasks:
        tree = parent / "trees" / task
        assert git("status", "--porcelain", cwd=tree) == f"?? {task}.txt", (
            (parent / task / "report.txt").read_text()[:300], (parent / task / "errors.txt").read_text()[-150:])
        assert (tree / f"{task}.txt").read_text().strip() == task
        assert task in (parent / task / "report.txt").read_text()
        git("add", "--", f"{task}.txt", cwd=tree)
        git("commit", "-qm", f"add {task}", cwd=tree)
        git("merge", "--no-edit", f"feature/cart-selection-{task}", cwd=active)
    assert git("branch", "--show-current", cwd=active) == "feature/cart-selection"
    for task in tasks:
        assert (active / f"{task}.txt").read_text().strip() == task
        git("merge-base", "--is-ancestor", f"feature/cart-selection-{task}", "HEAD", cwd=active)
    assert git("rev-parse", "HEAD") == original and git("branch", "--show-current") == "main"
    assert git("diff", "--cached") == before and git("status", "--porcelain") == "M  README.md"
    assert (project / "README.md").read_text() == "preserve my draft\n"
    print("OK: two isolated writers, combined feature branch, unchanged main and staged draft")
