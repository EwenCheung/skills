#!/usr/bin/env python3
"""Repository rules that keep the marketplace trustworthy. Run: python3 tests/policy.py

1. Every third-party plugin is pinned to a full commit (source.sha).
2. Every pinned commit has a row in docs/security/third-party-review.md (no pin without a review).
3. Every hook we ship has a statusMessage (Codex shows it as the hook's name) and a timeout.
4. SECURITY.md names every hook script we ship and every third-party plugin.
5. Every Python call in the shell scripts we ship runs in isolated mode (-I).
6. The shell scripts we ship use no here-documents or here-strings (they break in Codex's sandbox on macOS).
"""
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

if errors:
    print("Policy check failed:\n  " + "\n  ".join(errors))
    sys.exit(1)
print(f"ok   policy: {sum(not isinstance(p['source'], str) for p in catalog['plugins'])} third-party plugins pinned "
      "and reviewed; every hook named, time-limited and described in SECURITY.md; Python always isolated; no here-documents")
