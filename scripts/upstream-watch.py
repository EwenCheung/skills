#!/usr/bin/env python3
"""Report upstream changes to the third-party plugins pinned in .claude-plugin/marketplace.json.

For each pinned plugin: compare the pinned commit with the upstream default branch and list the
changed files we actually ship (the plugin's path, or its chosen skills). Files that run code
(hooks, scripts, plugin.json, MCP config) are marked ⚠.

  python3 scripts/upstream-watch.py           print the report (needs `gh`, read-only)
  python3 scripts/upstream-watch.py --issue   also open or update one GitHub issue (needs GH_TOKEN with issues:write)
"""
import json
import pathlib
import re
import subprocess
import sys

TITLE = "Upstream changes to review (third-party plugins)"
RISKY = re.compile(r"(^|/)(hooks?/|scripts?/|bin/|plugin\.json$|\.mcp\.json$|package\.json$)|\.(sh|js|mjs|cjs|ts|tsx|py)$")
root = pathlib.Path(__file__).resolve().parent.parent


def gh(*args, stdin=None):
    return subprocess.run(["gh", *args], check=True, capture_output=True, text=True, input=stdin).stdout


def shipped_prefixes(plugin):
    base = plugin["source"].get("path", "").strip("/")
    base = base + "/" if base else ""
    skills = plugin.get("skills") or []
    if skills:
        return [base + (s[2:] if s.startswith("./") else s).strip("/") + "/" for s in skills]
    return [base] if base else [""]


def report(plugin):
    src = plugin["source"]
    repo = re.match(r"https://github\.com/([^/]+/[^/]+?)(?:\.git)?/?$", src["url"]).group(1)
    branch = json.loads(gh("api", f"repos/{repo}"))["default_branch"]
    cmp = json.loads(gh("api", f"repos/{repo}/compare/{src['sha']}...{branch}"))
    prefixes = shipped_prefixes(plugin)
    files = [f["filename"] for f in cmp.get("files", []) if any(f["filename"].startswith(p) for p in prefixes)]
    return {"name": plugin["name"], "repo": repo, "pinned": src["sha"], "ahead": cmp.get("ahead_by", 0),
            "files": files, "url": cmp["html_url"]}


def markdown(changed):
    lines = [f"Upstream changed in {len(changed)} pinned plugin(s), in files we ship. Users get nothing new "
             "until a pull request moves a pin: review first, as in "
             "[docs/security/third-party-review.md](../blob/main/docs/security/third-party-review.md#updating-a-pin).", "",
             "| Plugin | Pinned | New commits | Files we ship that changed | Code (⚠) | Compare |", "|---|---|---|---|---|---|"]
    for r in changed:
        risky = sum(bool(RISKY.search(f)) for f in r["files"])
        lines.append(f"| {r['name']} | `{r['pinned'][:12]}` | {r['ahead']} | {len(r['files'])} | {risky} | [diff]({r['url']}) |")
    for r in changed:
        lines += ["", f"### {r['name']} ({r['repo']})"]
        ordered = sorted(r["files"], key=lambda f: (not RISKY.search(f), f))
        lines += [f"- {'⚠ ' if RISKY.search(f) else ''}`{f}`" for f in ordered[:40]]
        if len(ordered) > 40:
            lines.append(f"- … and {len(ordered) - 40} more")
    return "\n".join(lines) + "\n"


def main():
    catalog = json.loads((root / ".claude-plugin/marketplace.json").read_text())
    pinned = [p for p in catalog["plugins"] if not isinstance(p["source"], str)]
    results = [report(p) for p in pinned]
    for r in results:
        print(f"{r['name']:20} {r['ahead']:4} new commits, {len(r['files']):3} changed files we ship")
    changed = [r for r in results if r["files"]]
    if not changed:
        print("All pins are current for the files we ship.")
        return
    body = markdown(changed)
    if "--issue" not in sys.argv:
        print("\n" + body)
        return
    issues = json.loads(gh("issue", "list", "--state", "open", "--search", f'in:title "{TITLE}"', "--json", "number,title"))
    existing = next((i["number"] for i in issues if i["title"] == TITLE), None)
    if existing:
        gh("issue", "edit", str(existing), "--body-file", "-", stdin=body)
        print(f"Updated issue #{existing}")
    else:
        print(gh("issue", "create", "--title", TITLE, "--body-file", "-", stdin=body).strip())


if __name__ == "__main__":
    main()
