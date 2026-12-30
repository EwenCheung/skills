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
11. No orphan skills: every skill of ours is reachable (the agent picks it by its description, unless it has
    disable-model-invocation; then core.md or a reachable skill of ours names it), has a row in SECURITY.md, and has
    test cases in its evals/ folder.
12. Every SKILL.md of ours has valid frontmatter: a name and a description, and no unquoted value with ": " or " #"
    (strict YAML parsers, like the skills CLI, drop the whole skill; Claude Code and Codex are lenient and hide it).
13. Model names live in one place: orchestration's model table. Everything else we ship points there.
14. Every skill command we name (`/name` or `$name` in core.md, our skills, README, manual setup) exists: in our skills,
    in a third-party plugin's skills at its pinned commit, or in the short list of built-in commands. Needs the network
    (a shallow, file-less git fetch per pin); skipped offline.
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

# 8. Check the native installs, documented totals and bundle dependencies.
setup = json.loads((root / "plugins/ewen-skills/.claude-plugin/plugin.json").read_text())
if catalog["metadata"]["version"] != setup["version"]:
    errors.append("Marketplace and ewen-skills plugin versions must match")
# Keep the first-run success criteria in sync with the bundle users actually install.
user_docs = [root / "README.md", root / "docs/setup.md", root / "docs/guide.md"]
readme = user_docs[0].read_text()
quick_start = readme.split("## Check your setup")[0]
if "## Install" not in quick_start or "<details" in quick_start:
    errors.append("README.md: keep Marketplace installation visible before setup")
for path in user_docs:
    content = readme.rpartition("<details>")[0] if path == user_docs[0] and "<details>" in readme else path.read_text()
    if re.search(r"\.zip\b|upload (?:a )?plugin|flow/packages|Use Ewen Flow", content, re.I):
        errors.append(f"{path.name}: keep account uploads separate from Marketplace setup")
for mode in ("fresh", "keep", "clean", "reset"):
    row = f"| {mode.title()} | `/check-full-setup {mode}` | `$ewen-skills:check-full-setup {mode}` |"
    for document in user_docs[:2]:
        if row not in document.read_text():
            errors.append(f"{document.name}: missing setup command pair for {mode}")
for commands in (
    "claude plugin install ewen-skills --marketplace EwenCheung/skills",
    "codex plugin marketplace add EwenCheung/skills &&\ncodex plugin add ewen-skills@ewen-skills",
):
    if f"```bash\n{commands}\n```" not in quick_start:
        errors.append(f"README.md: missing {commands.split()[0]} Marketplace quick start")
ready = next((line for line in user_docs[1].read_text().splitlines() if line.startswith("**Ready to build**")), "")
for count in (len(names), len(everyone)):
    if f"**{count}/{count}**" not in readme:
        errors.append(f"README.md: update the expected plugin total {count}/{count}")
for expected in (f"Claude Code ({len(names)})", f"Codex ({len(everyone)})", f"`{setup['version']}`"):
    if expected not in ready:
        errors.append(f"docs/setup.md: update the Ready to build check for {expected}")
deps = set(setup.get("dependencies", []))
for n in set(names) - {"ewen-skills"} - deps:
    errors.append(f"{n}: not in ewen-skills's dependencies, so 'claude plugin install ewen-skills' would skip it")
for n in deps - set(names):
    errors.append(f"{n}: an ewen-skills dependency that isn't in the catalog")
ours = [p["name"] for p in catalog["plugins"] if isinstance(p["source"], str)]
if ours != ["ewen-skills"]:
    errors.append(f"our plugins are {ours}: everything of ours lives in the one plugin ewen-skills (ADR 0008)")

# 11. No orphan skills: the agent sees each one by its description; a user-only skill must be named somewhere reachable.
entry_points = [root / "plugins/ewen-skills" / name for name in ("core.md", "routing.md", "hooks/session-start.sh")]
core = "\n".join(p.read_text() for p in entry_points)
skills = {s.parent.name: s.read_text() for s in sorted(root.glob("plugins/*/skills/*/SKILL.md"))}
named = lambda name, text: re.search(rf"(?<![\w-]){re.escape(name)}(?![\w-])", text)
user_only = lambda body: re.search(r"^disable-model-invocation:\s*true", body.split("\n---", 1)[0], re.M)
reached = {n for n, body in skills.items() if not user_only(body)}
todo = [core] + [skills[n] for n in reached]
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
        previous = json.loads(old.stdout)["version"]
        current = json.loads(pj.read_text())["version"]
        if not re.fullmatch(r"(0|[1-9]\d*)(\.(0|[1-9]\d*)){2}", current):
            errors.append(f"{folder}: expected a numeric major.minor.patch version")
        elif tuple(map(int, current.split("."))) <= tuple(map(int, previous.split("."))):
            errors.append(f"{folder}: changed since origin/main, increase {previous} instead of shipping {current}")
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

# 13. Model names in one place.
MODEL_HOME = root / "plugins/ewen-skills/skills/orchestration/SKILL.md"
model = re.compile(r"\bgpt-\d|--model\s+(opus|sonnet|haiku|fable)\b|\bclaude-(opus|sonnet|haiku|fable)-\d|--advisor\s+\w")
shipped = [f for f in root.glob("plugins/ewen-skills/**/*") if f.is_file() and "evals" not in f.parts and f.suffix in (".md", ".sh", ".json")]
for f in sorted(shipped):
    if f == MODEL_HOME:
        continue
    for n, line in enumerate(f.read_text().splitlines(), 1):
        if model.search(line):
            errors.append(f"{f.relative_to(root)}:{n}: names a model; model names live only in orchestration's model table")

# 14. Every skill command we name exists.
BUILT_IN = {"name", "mcp", "hooks", "effort", "codex:transfer", "codex:setup"}  # placeholders and the tools' own commands
def pinned_skills(p):
    """Skill folder names a third-party catalog entry ships at its pinned commit, or None offline."""
    import tempfile
    src = p["source"]
    with tempfile.TemporaryDirectory() as d:
        run = lambda *a: subprocess.run(["git", "-C", d, *a], capture_output=True, text=True, timeout=120)
        run("init", "-q", "--bare")
        if run("fetch", "-q", "--depth", "1", "--filter=blob:none", src["url"], src["sha"]).returncode != 0:
            return None
        files = run("ls-tree", "-r", "--name-only", src["sha"]).stdout.splitlines()
    base = (src.get("path", "").strip("/") + "/") if src.get("path") else ""
    dirs = {f[len(base):-len("/SKILL.md")] for f in files if f.startswith(base) and f.endswith("/SKILL.md")}
    if p.get("skills"):
        dirs = {d for d in dirs if any(d == s.strip("./").rstrip("/") for s in p["skills"])}
        for s in p["skills"]:
            if s.strip("./").rstrip("/") not in dirs:
                errors.append(f"{p['name']}: lists skill {s}, which is not at the pinned commit")
    return {d.rsplit("/", 1)[-1] for d in dirs}
known, offline = set(skills) | BUILT_IN, False
qualified = {"ewen-skills:" + name for name in skills}
for p in catalog["plugins"]:
    if isinstance(p["source"], str):
        continue
    found = pinned_skills(p)
    if found is None:
        offline = True; break
    known |= found
    if p["name"] not in APPROVED_CLAUDE_ONLY:
        qualified.update(p["name"] + ":" + name for name in found)
if offline:
    print("skip rule 14 (skill commands exist): a pinned plugin could not be fetched (offline?)")
else:
    texts = [*entry_points, *user_docs,
             *root.glob("plugins/*/skills/*/SKILL.md"), *root.glob("plugins/*/skills/*/references/*.md")]
    for f in sorted(texts):
        for n, line in enumerate(f.read_text().splitlines(), 1):
            for prefix, cmd in re.findall(r"`\\?([/$])([a-z][a-z0-9-]*(?::[a-z][a-z0-9-]*)?)(?=[` ])", line):
                if cmd not in (qualified if prefix == "$" else known):
                    errors.append(f"{f.relative_to(root)}:{n}: names the skill command {cmd}, which no plugin ships at its pin")

if errors:
    print("Policy check failed:\n  " + "\n  ".join(errors))
    sys.exit(1)
print(f"ok   policy: {sum(not isinstance(p['source'], str) for p in catalog['plugins'])} third-party plugins pinned "
      "and reviewed; every hook named, time-limited and described in SECURITY.md; Python always isolated; no here-documents; "
      "both tools get every plugin; ewen-skills pulls in all; exact versions; changed plugins have a new version; no orphan skills; valid skill frontmatter; model names in one place"
      + ("; command check skipped" if offline else "; every skill command we name exists"))
