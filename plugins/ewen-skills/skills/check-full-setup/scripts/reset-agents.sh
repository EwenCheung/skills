#!/usr/bin/env bash
# "Start fresh": take Claude Code and Codex back to their factory skills, so everything can be
# reinstalled from ewen-skills. Nothing is deleted: everything goes into a backup folder first.
#
# Moves into ~/agent-setup-backup-<date-time>/ (user level only):
#   Claude: ~/.claude/skills (except `synced`), ~/.claude/agents, ~/.claude/commands, ~/.claude/CLAUDE.md
#   Shared: ~/.agents/skills (read by Codex, linked into Claude)
#   Codex:  ~/.codex/skills (except `.system`), ~/.codex/AGENTS.md, ~/.codex/prompts
#   Claude's leftover plugin cache folders
# Copies there first: ~/.claude.json, ~/.claude/settings.json, ~/.codex/config.toml, ~/.agents/.skill-lock.json,
#   and the lists of plugins and marketplaces.
# Then uninstalls: user plugins and extra marketplaces in both tools, and the MCP servers you added
#   (Claude user scope; Codex config.toml). Their settings are in the copies above.
# Keeps: built-in/system skills, claude.ai-synced skills, OpenAI app plugins and their MCP servers,
#   hooks (e.g. Herdr status), logins, history, project-level installs.
# The backup folder gets a restore.sh that puts everything back.
#
# Usage:
#   reset-agents.sh           dry run: only lists what would happen
#   reset-agents.sh --apply   do it
set -euo pipefail

APPLY=0
[[ "${1:-}" == "--apply" ]] && APPLY=1
BACKUP="$HOME/agent-setup-backup-$(date +%Y%m%d-%H%M%S)"
(( APPLY )) && echo "APPLYING reset; backup: $BACKUP" || echo "DRY RUN (nothing changes; pass --apply to do it). Backup would go to $BACKUP"
PYTOML=""
for p in python3 python3.14 python3.13 python3.12 python3.11; do
  if command -v "$p" >/dev/null 2>&1 && "$p" -I -c 'import tomllib' 2>/dev/null; then PYTOML=$p; break; fi
done

run() {  # print the action; perform it only with --apply
  echo "  - $*"
  if (( APPLY )); then "$@" >/dev/null 2>&1 || echo "    ! failed: $*"; fi
}
stash() {  # move a file or folder into the backup, keeping its path under the home folder
  local rel=${1#"$HOME"/}
  mkdir -p "$BACKUP/home/$(dirname "$rel")" && mv "$1" "$BACKUP/home/$rel" && printf '%s\n' "$rel" >> "$BACKUP/moved.txt"
}
keep_copy() {  # copy a config file into the backup before anything changes it
  [[ -f $1 ]] || return 0
  local rel=${1#"$HOME"/}
  echo "  - copy $1 into the backup"
  if (( APPLY )); then mkdir -p "$BACKUP/home/$(dirname "$rel")" && cp -p "$1" "$BACKUP/home/$rel" && printf '%s\n' "$rel" >> "$BACKUP/copied.txt"; fi
}
note() { (( APPLY )) && printf '%s\n' "$1" >> "$BACKUP/restore.sh"; return 0; }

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

if (( APPLY )); then
  mkdir -p "$BACKUP"
  # shellcheck disable=SC2016  # these lines go into restore.sh as written; they expand when it runs
  printf '%s\n' '#!/usr/bin/env bash' \
    "# Restore what reset-agents.sh moved and removed on $(date '+%Y-%m-%d %H:%M'). Run: bash \"\$0\"" \
    '# Files come back only where nothing has taken their place. Then the marketplaces and plugins are added again,' \
    '# and last the config files are copied back over the current ones (kept next to them as *.after-reset),' \
    '# so your own settings win.' \
    'set -u' 'B=$(cd "$(dirname "$0")" && pwd)' \
    'if [[ -f $B/moved.txt ]]; then while IFS= read -r r; do if [[ -e $HOME/$r ]]; then echo "skip (exists): ~/$r"; else mkdir -p "$(dirname "$HOME/$r")"; mv "$B/home/$r" "$HOME/$r" && echo "back: ~/$r"; fi; done < "$B/moved.txt"; fi' \
    > "$BACKUP/restore.sh"
fi

echo "Backup of settings"
for f in "$HOME/.claude.json" "$HOME/.claude/settings.json" "$HOME/.codex/config.toml" "$HOME/.agents/.skill-lock.json"; do keep_copy "$f"; done

echo "Claude Code"
if command -v claude >/dev/null; then
  (( APPLY )) && claude plugin list --json > "$BACKUP/claude-plugins.json" 2>/dev/null || true
  (( APPLY )) && claude plugin marketplace list --json > "$BACKUP/claude-marketplaces.json" 2>/dev/null || true
  # List the plugins before anything changes: removing a marketplace also drops its plugins from the list.
  claude_ids=$(claude plugin list --json 2>/dev/null | python3 -I -c '
import json, sys
for p in json.load(sys.stdin):
    if p.get("scope") == "user" and not p["id"].endswith("@builtin"): print(p["id"])')
  for id in $claude_ids; do run claude plugin uninstall "$id"; done
  while IFS=$'\t' read -r mp add; do
    [[ -n $mp ]] || continue
    run claude plugin marketplace remove "$mp"
    note "claude plugin marketplace add '$add' || true"
  done < <(claude plugin marketplace list --json 2>/dev/null | python3 -I -c '
import json, sys
for m in json.load(sys.stdin):
    if m["name"] == "claude-plugins-official": continue
    src = m.get("repo") or m.get("url") or m.get("path") or m.get("installLocation", "")
    if m.get("ref") and (m.get("repo") or m.get("url")): src += "#" + m["ref"]   # the branch it was added from
    print(m["name"] + "\t" + src)')
  for id in $claude_ids; do note "claude plugin install '$id' || true"; done
  # User-scope MCP servers (claude.ai connectors live in your account, not here). Their settings are in the copy of ~/.claude.json.
  for name in $(python3 -I -c '
import json, os
p = os.path.expanduser("~/.claude.json")
print("\n".join(json.load(open(p)).get("mcpServers") or {}) if os.path.exists(p) else "")'); do
    run claude mcp remove -s user "$name"
  done
fi
while IFS= read -r f; do run stash "$f"; done < <(entries_except "$HOME/.claude/skills" synced)
for f in "$HOME/.claude/agents" "$HOME/.claude/commands" "$HOME/.claude/CLAUDE.md"; do
  [[ -e $f ]] && run stash "$f"
done

echo "Shared skills (~/.agents)"
while IFS= read -r f; do run stash "$f"; done < <(entries_except "$HOME/.agents/skills")
lock="$HOME/.agents/.skill-lock.json"
if [[ -f $lock ]] && (( APPLY )); then
  python3 -I -c '
import json, sys
p = sys.argv[1]; d = json.load(open(p)); d["skills"] = {}
json.dump(d, open(p, "w"), indent=2)' "$lock"
fi
[[ -f $lock ]] && echo "  - clear skill entries in $lock (a copy is in the backup)"

echo "Codex"
while IFS= read -r f; do run stash "$f"; done < <(entries_except "$HOME/.codex/skills" .system)
for f in "$HOME/.codex/AGENTS.md" "$HOME/.codex/prompts"; do
  [[ -e $f ]] && run stash "$f"
done
if command -v codex >/dev/null; then
  (( APPLY )) && codex plugin list --json > "$BACKUP/codex-plugins.json" 2>/dev/null || true
  (( APPLY )) && codex plugin marketplace list --json > "$BACKUP/codex-marketplaces.json" 2>/dev/null || true
  codex_ids=$(codex plugin list --json 2>/dev/null | python3 -I -c '
import json, sys
for p in json.load(sys.stdin).get("installed", []):
    if not p["marketplaceName"].startswith("openai-"): print(p["pluginId"])')
  for id in $codex_ids; do run codex plugin remove "$id"; done
  while IFS=$'\t' read -r mp add; do
    [[ -n $mp ]] || continue
    # Codex keeps the branch only in config.toml: read it before the marketplace is removed.
    ref=""
    [[ -n $PYTOML ]] && ref=$("$PYTOML" -I -c '
import os, sys, tomllib
p = os.path.expanduser("~/.codex/config.toml")
d = tomllib.load(open(p, "rb")) if os.path.exists(p) else {}
print(((d.get("marketplaces") or {}).get(sys.argv[1]) or {}).get("ref", ""))' "$mp")
    run codex plugin marketplace remove "$mp"
    rflag=""; [[ -n $ref ]] && rflag=" --ref '$ref'"
    note "codex plugin marketplace add '$add'$rflag || true"
  done < <(codex plugin marketplace list --json 2>/dev/null | python3 -I -c '
import json, sys
d = json.load(sys.stdin)
for m in (d if isinstance(d, list) else d.get("marketplaces", [])):
    if m["name"].startswith("openai-"): continue
    print(m["name"] + "\t" + ((m.get("marketplaceSource") or {}).get("source") or m.get("root", "")))')
  for id in $codex_ids; do note "codex plugin add '$id' || true"; done
  # MCP servers you added in config.toml (settings are in the copy of config.toml). node_repl and
  # computer-use are added by the ChatGPT/Codex app itself; servers that come from plugins are not in config.toml.
  if [[ -n $PYTOML ]]; then
    for name in $("$PYTOML" -I -c '
import os, tomllib
p = os.path.expanduser("~/.codex/config.toml")
app = {"node_repl", "computer-use", "codex_app", "cua_repl"}
if os.path.exists(p):
    for n in tomllib.load(open(p, "rb")).get("mcp_servers", {}):
        if n not in app: print(n)'); do
      run codex mcp remove "$name"
    done
  else
    echo "  ! python 3.11+ not found: MCP servers in ~/.codex/config.toml were left as they are"
  fi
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
    [[ " $installed " == *" $plugin@$mp "* ]] || run stash "${d%/}"
  done
fi

if (( APPLY )); then
  # shellcheck disable=SC2016  # written into restore.sh as is; it expands when restore.sh runs
  printf '%s\n' '# Last: the config files, so your own settings win.' \
    'if [[ -f $B/copied.txt ]]; then while IFS= read -r r; do [[ -f $HOME/$r ]] && cp -p "$HOME/$r" "$HOME/$r.after-reset"; cp -p "$B/home/$r" "$HOME/$r" && echo "back: ~/$r"; done < "$B/copied.txt"; fi' >> "$BACKUP/restore.sh"
  chmod +x "$BACKUP/restore.sh"
  echo "Done. Backup: $BACKUP   To undo: bash $BACKUP/restore.sh"
else
  echo "Dry run done. Nothing changed."
fi
echo "Restart Claude Code and Codex so they reload."
