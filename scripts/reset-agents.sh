#!/usr/bin/env bash
# Reset Claude Code and Codex to their factory skills, so everything can be
# reinstalled from our own marketplace.
#
# Removes (global / user level only):
#   Claude: user plugins, extra marketplaces, ~/.claude/skills (except `synced`),
#           ~/.claude/agents, ~/.claude/commands, ~/.claude/CLAUDE.md, stale plugin cache
#   Shared: ~/.agents/skills (read by Codex, symlinked into Claude) and its lock file entries
#   Codex:  ~/.codex/skills (except `.system`), ~/.codex/AGENTS.md, ~/.codex/prompts,
#           plugins and marketplaces that are not OpenAI's own
# Also removes MCP servers you added (Claude user scope; Codex config.toml).
# Keeps: built-in/system skills, claude.ai-synced skills, OpenAI app plugins and their MCP servers,
#        hooks (e.g. Herdr status), settings, logins, history, project-level installs.
#
# Usage:
#   scripts/reset-agents.sh           dry run: only lists what would be removed
#   scripts/reset-agents.sh --apply   remove it
set -euo pipefail

APPLY=0
[[ "${1:-}" == "--apply" ]] && APPLY=1
(( APPLY )) && echo "APPLYING reset" || echo "DRY RUN (nothing is removed; pass --apply to do it)"

run() {  # print the action; perform it only with --apply
  echo "  - $*"
  if (( APPLY )); then "$@" >/dev/null 2>&1 || echo "    ! failed: $*"; fi
}

# Print the entries of a directory except the ones named in the remaining args.
entries_except() {
  local dir=$1; shift
  [[ -d $dir ]] || return 0
  local f name keep
  for f in "$dir"/* "$dir"/.[!.]*; do
    [[ -e $f || -L $f ]] || continue
    name=${f##*/}; keep=0
    for k in "$@"; do [[ $name == "$k" ]] && keep=1; done
    (( keep )) || echo "$f"
  done
}

echo "Claude Code"
if command -v claude >/dev/null; then
  for id in $(claude plugin list --json 2>/dev/null | python3 -I -c '
import json, sys
for p in json.load(sys.stdin):
    if p.get("scope") == "user" and not p["id"].endswith("@builtin"): print(p["id"])'); do
    run claude plugin uninstall "$id"
  done
  for mp in $(claude plugin marketplace list --json 2>/dev/null | python3 -I -c '
import json, sys
for m in json.load(sys.stdin):
    if m["name"] != "claude-plugins-official": print(m["name"])'); do
    run claude plugin marketplace remove "$mp"
  done
  # User-scope MCP servers (claude.ai connectors live in your account, not here).
  for name in $(python3 -I -c '
import json, os
p = os.path.expanduser("~/.claude.json")
print("\n".join(json.load(open(p)).get("mcpServers") or {}) if os.path.exists(p) else "")'); do
    run claude mcp remove -s user "$name"
  done
fi
while IFS= read -r f; do run rm -rf "$f"; done < <(entries_except "$HOME/.claude/skills" synced)
for f in "$HOME/.claude/agents" "$HOME/.claude/commands" "$HOME/.claude/CLAUDE.md"; do
  [[ -e $f ]] && run rm -rf "$f"
done

echo "Shared skills (~/.agents)"
while IFS= read -r f; do run rm -rf "$f"; done < <(entries_except "$HOME/.agents/skills")
lock="$HOME/.agents/.skill-lock.json"
if [[ -f $lock ]] && (( APPLY )); then
  python3 -I -c '
import json, sys
p = sys.argv[1]; d = json.load(open(p)); d["skills"] = {}
json.dump(d, open(p, "w"), indent=2)' "$lock"
fi
[[ -f $lock ]] && echo "  - clear skill entries in $lock"

echo "Codex"
while IFS= read -r f; do run rm -rf "$f"; done < <(entries_except "$HOME/.codex/skills" .system)
for f in "$HOME/.codex/AGENTS.md" "$HOME/.codex/prompts"; do
  [[ -e $f ]] && run rm -rf "$f"
done
if command -v codex >/dev/null; then
  for id in $(codex plugin list --json 2>/dev/null | python3 -I -c '
import json, sys
for p in json.load(sys.stdin).get("installed", []):
    if not p["marketplaceName"].startswith("openai-"): print(p["pluginId"])'); do
    run codex plugin remove "$id"
  done
  for mp in $(codex plugin marketplace list --json 2>/dev/null | python3 -I -c '
import json, sys
d = json.load(sys.stdin)
for m in (d if isinstance(d, list) else d.get("marketplaces", [])):
    if not m["name"].startswith("openai-"): print(m["name"])'); do
    run codex plugin marketplace remove "$mp"
  done
  # MCP servers you added in config.toml. node_repl and computer-use are added by the
  # ChatGPT/Codex app itself; servers that come from plugins are not in config.toml.
  for name in $(python3 -I -c '
import os, tomllib
p = os.path.expanduser("~/.codex/config.toml")
app = {"node_repl", "computer-use"}
if os.path.exists(p):
    for n in tomllib.load(open(p, "rb")).get("mcp_servers", {}):
        if n not in app: print(n)'); do
    run codex mcp remove "$name"
  done
fi

# Plugin cache folders whose plugin is no longer installed (Claude leaves them behind).
if (( APPLY )) && command -v claude >/dev/null; then
  echo "Claude plugin cache"
  installed=$(claude plugin list --json 2>/dev/null | python3 -I -c '
import json, sys
print(" ".join(p["id"] for p in json.load(sys.stdin)))')
  for d in "$HOME"/.claude/plugins/cache/*/*/; do
    [[ -d $d ]] || continue
    plugin=$(basename "$d"); mp=$(basename "$(dirname "$d")")
    [[ " $installed " == *" $plugin@$mp "* ]] || run rm -rf "$d"
  done
  find "$HOME/.claude/plugins/cache" -mindepth 1 -maxdepth 1 -type d -empty -delete
fi

echo "Done. Restart Claude Code and Codex so they reload."
