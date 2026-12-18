#!/usr/bin/env python3
"""Repository rules that keep the marketplace trustworthy. Run: python3 tests/policy.py

1. Every third-party plugin is pinned to a full commit (source.sha).
2. Every pinned commit has a row in docs/security/third-party-review.md (no pin without a review).
3. Every hook we ship has a statusMessage (Codex shows it as the hook's name) and a timeout.
4. SECURITY.md names every hook script we ship and every third-party plugin.
5. Every Python call in the shell scripts we ship runs in isolated mode (-I).
6. The shell scripts we ship use no here-documents or here-strings (they break in Codex's sandbox on macOS).
7. Both tools get every plugin: the doctor's lists (check.sh) match the catalog, and only approved exceptions are Claude-only.
8. ewen-skills pulls in every other plugin in the catalog (its dependencies), so one install line gets everything.
9. Exact versions: the MCP servers we ship and the install commands in the doctor's fixes pin an exact version (no @latest).
10. A changed plugin of ours has a raised version (Claude ignores a change without one). Compared with origin/main.
11. No orphan skills: every skill of ours is reachable (named in core.md, or in the SKILL.md of a reachable skill of
    ours, such as a router like ui-design), has a row in SECURITY.md, and has test cases in its evals/ folder.
12. Every SKILL.md of ours has valid frontmatter: a name and a description, and no unquoted value with ": " or " #"
    (strict YAML parsers, like the skills CLI, drop the whole skill; Claude Code and Codex are lenient and hide it).
"""
import subprocess
import json
import pathlib
import re
import sys

root = pathlib.Path(__file__).resolve().parent.parent
errors = []
catalog = json.loads((root / ".claude-plugin/marketplace.json").read_text())
review = (root / "docs/security/third-party-review.md").read_text()
security = (root / "SECURITY.md").read_text()

for p in catalog["plugins"]:
    name, src = p["name"], p["source"]
    if isinstance(src, str):  # our own plugin, inside this repo
        continue
    sha = src.get("sha", "")
    if not re.fullmatch(r"[0-9a-f]{40}", sha):
        errors.append(f"{name}: third-party source is not pinned to a full commit (source.sha)")
        continue
    if not re.search(rf"^\|\s*`?{re.escape(name)}`?\s*\|.*`{sha}`", review, re.M):
        errors.append(f"{name}: pinned commit {sha[:12]} has no row in docs/security/third-party-review.md")
    if name not in security:
        errors.append(f"{name}: not described in SECURITY.md")

for hooks_file in sorted(root.glob("plugins/*/hooks/hooks.json")):
    rel = hooks_file.relative_to(root)
    for event, groups in json.loads(hooks_file.read_text()).get("hooks", {}).items():
        for group in groups:
            for h in group.get("hooks", []):
                where = f"{rel} {event}"
                if not h.get("statusMessage", "").strip():
                    errors.append(f"{where}: hook has no statusMessage (Codex would show 'Unnamed hook')")
                if not h.get("timeout"):
                    errors.append(f"{where}: hook has no timeout")
                for script in re.findall(r"[\w./-]+\.(?:sh|py|js|mjs)", h.get("command", "")):
                    if pathlib.Path(script).name not in security:
                        errors.append(f"{where}: {pathlib.Path(script).name} is not described in SECURITY.md")

# Python in the scripts we ship must run isolated (-I): without it, a json.py in the user's project would run.
for sh in sorted([*root.glob("plugins/**/*.sh"), *root.glob("scripts/*.sh")]):
    for n, line in enumerate(sh.read_text().splitlines(), 1):
        code = "" if line.lstrip().startswith("#") else line
        if re.search(r'(\bpython3(?:\.\d+)?|"\$PYTOML"|"\$p")\s+(?!-I\b)-', code):
            errors.append(f"{sh.relative_to(root)}:{n}: Python runs without -I (isolated mode)")
        if "<<" in code:
            errors.append(f"{sh.relative_to(root)}:{n}: here-document or here-string: macOS bash 3.2 needs a temp file "
                          "for it, which Codex's sandbox forbids")

# 7. Both tools, every plugin. Claude-only plugins need Ewen's OK and are named here and in check.sh.
APPROVED_CLAUDE_ONLY = {
    "codex",          # /codex:transfer hands a Claude session over to Codex; Codex can't use it
    "skill-creator",  # Anthropic's, with the test loop; Codex has its own built-in skill-creator (approved 2026-12-08)
}
names = [p["name"] for p in catalog["plugins"]]
check_sh = (root / "plugins/ewen-skills/skills/check-full-setup/scripts/check.sh").read_text()
def sh_list(var):
    m = re.search(rf'^{var}="([^"]*)"', check_sh, re.M)
    return set(m.group(1).split()) if m else set()
everyone, claude_only = sh_list("ALL"), sh_list("CLAUDE_ONLY")
for n in names:
    if n not in everyone | claude_only:
        errors.append(f"{n}: in the catalog but not in check.sh (ALL or CLAUDE_ONLY), so the doctor never checks it")
for n in (everyone | claude_only) - set(names):
    errors.append(f"{n}: in check.sh but not in the catalog")
for n in claude_only - APPROVED_CLAUDE_ONLY:
    errors.append(f"{n}: Claude-only, but not an approved exception (ask Ewen, then add it to APPROVED_CLAUDE_ONLY)")

# 8. One install line gets everything.
setup = json.loads((root / "plugins/ewen-skills/.claude-plugin/plugin.json").read_text())
deps = set(setup.get("dependencies", []))
for n in set(names) - {"ewen-skills"} - deps:
    errors.append(f"{n}: not in ewen-skills's dependencies, so 'claude plugin install ewen-skills' would skip it")
for n in deps - set(names):
    errors.append(f"{n}: an ewen-skills dependency that isn't in the catalog")
ours = [p["name"] for p in catalog["plugins"] if isinstance(p["source"], str)]
if ours != ["ewen-skills"]:
    errors.append(f"our plugins are {ours}: everything of ours lives in the one plugin ewen-skills (ADR 0008)")

# 11. No orphan skills: reachable from core.md, directly or through a router skill of ours.
core = (root / "plugins/ewen-skills/core.md").read_text()
skills = {s.parent.name: s.read_text() for s in sorted(root.glob("plugins/*/skills/*/SKILL.md"))}
named = lambda name, text: re.search(rf"(?<![\w-]){re.escape(name)}(?![\w-])", text)
reached, todo = set(), [core]
while todo:
    text = todo.pop()
    for name, body in skills.items():
        if name not in reached and named(name, text):
            reached.add(name); todo.append(body)
for skill in sorted(root.glob("plugins/*/skills/*/SKILL.md")):
    name = skill.parent.name
    if name not in reached:
        errors.append(f"{name}: not reachable from core.md (name it there, or in a router skill that core.md names)")
    if not re.search(rf"`{re.escape(name)}`", security):
        errors.append(f"{name}: no row in SECURITY.md")
    if not any(skill.parent.glob("evals/*/prompt.md")):
        errors.append(f"{name}: no test cases in evals/")

# 9. Exact versions.
for mcp in sorted(root.glob("plugins/*/.mcp.json")):
    for name, s in json.loads(mcp.read_text()).get("mcpServers", {}).items():
        for arg in s.get("args", []):
            if arg.startswith("@") or (arg[:1].isalpha() and "/" not in arg and arg not in ("-y", "--yes")):
                if not re.search(r"@\d+\.\d+\.\d+$", arg) and not arg.startswith("-"):
                    errors.append(f"{mcp.relative_to(root)} {name}: package {arg} has no exact version")
for f in sorted(root.glob("plugins/*/skills/*/references/*.md")) + sorted(root.glob("plugins/*/skills/*/SKILL.md")):
    for n, line in enumerate(f.read_text().splitlines(), 1):
        if "@latest" in line:
            errors.append(f"{f.relative_to(root)}:{n}: uses @latest; pin an exact version")

# 10. A changed plugin has a raised version.
def git(*a):
    return subprocess.run(["git", "-C", str(root), *a], capture_output=True, text=True)
base = git("merge-base", "origin/main", "HEAD").stdout.strip()
if base:
    changed = set(git("diff", "--name-only", base, "--").stdout.split()) | set(git("ls-files", "--others", "--exclude-standard").stdout.split())
    for pj in sorted(root.glob("plugins/*/.claude-plugin/plugin.json")):
        folder = pj.parent.parent.relative_to(root).as_posix() + "/"
        if not any(c.startswith(folder) for c in changed):
            continue
        old = git("show", f"{base}:{pj.relative_to(root).as_posix()}")
        if old.returncode != 0:
            continue  # a new plugin
        if json.loads(old.stdout).get("version") == json.loads(pj.read_text()).get("version"):
            errors.append(f"{folder}: changed since origin/main but its version is still {json.loads(pj.read_text()).get('version')}")
else:
    print("skip version rule: origin/main not available (CI checks out with fetch-depth: 0)")

# 12. Valid frontmatter, checked without a YAML library (CI's Python may not have one).
for skill in sorted(root.glob("plugins/*/skills/*/SKILL.md")) + sorted(root.glob(".agents/skills/*/SKILL.md")):
    m = re.match(r"---\n(.*?)\n---\n", skill.read_text(), re.S)
    rel = skill.relative_to(root)
    if not m:
        errors.append(f"{rel}: no frontmatter"); continue
    fields = dict(re.match(r"([\w-]+):\s?(.*)", l).groups() for l in m.group(1).splitlines() if re.match(r"[\w-]+:", l))
    for key in ("name", "description"):
        if not fields.get(key):
            errors.append(f"{rel}: frontmatter has no {key}")
    for key, value in fields.items():
        if value and value[0] not in "'\"|>" and (": " in value or " #" in value):
            errors.append(f"{rel}: unquoted {key} contains ': ' or ' #': invalid YAML, so strict parsers drop the skill")

if errors:
    print("Policy check failed:\n  " + "\n  ".join(errors))
    sys.exit(1)
print(f"ok   policy: {sum(not isinstance(p['source'], str) for p in catalog['plugins'])} third-party plugins pinned "
      "and reviewed; every hook named, time-limited and described in SECURITY.md; Python always isolated; no here-documents; "
      "both tools get every plugin; ewen-skills pulls in all; exact versions; changed plugins have a new version; no orphan skills; valid skill frontmatter")
