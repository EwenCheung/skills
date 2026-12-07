#!/usr/bin/env bash
# Collect facts about the Claude Code + Codex setup. Changes nothing. Never prints secrets.
# Output: one line per check, tab-separated:  STATUS  AREA  ID  DETAIL
#   STATUS: ok (fine) | fix (missing or broken) | warn (works, but not as planned)
# Usage: check.sh [--quick]   (--quick skips the slow MCP connection test)
set -u
# Python always runs with -I (isolated): it must never import code from the current folder (the user's project).
# No here-documents (<<): macOS's bash 3.2 writes them to a temp file, which Codex's sandbox forbids.

MP=ewen-skills
CLAUDE_WANT="check-full-setup working-with-agent mattpocock-skills superpowers-picks herdr ponytail frontend-design codex"
CODEX_WANT="check-full-setup working-with-agent mattpocock-skills superpowers-picks herdr ponytail"
MCP_WANT="playwright context7"
CODEX_APP_MCP="node_repl computer-use codex_app cua_repl"   # added by the ChatGPT/Codex app, not by us
QUICK=0; [[ "${1:-}" == "--quick" ]] && QUICK=1
# Inside the Codex sandbox there is no network: skip checks that need it instead of reporting false problems.
NO_NET=0; [[ -n "${CODEX_SANDBOX_NETWORK_DISABLED:-}" ]] && NO_NET=1 && QUICK=1

out() { printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4"; }
has() { command -v "$1" >/dev/null 2>&1; }

# ---------- tools ----------
for t in git gh node npx python3; do
  if has "$t"; then out ok tools "$t" "installed"; else out fix tools "$t" "not installed"; fi
done
if has git; then
  if [[ -n "$(git config --global user.name)" && -n "$(git config --global user.email)" ]]; then
    out ok tools git-identity "user.name and user.email set"
  else
    out fix tools git-identity "git user.name or user.email not set"
  fi
fi
if has gh; then
  # GH_TELEMETRY=false: otherwise gh sends telemetry and creates a device-id file in your home folder.
  if GH_TELEMETRY=false gh auth status >/dev/null 2>&1; then out ok tools gh-auth "logged in to GitHub"
  elif (( NO_NET )); then out warn tools gh-auth "not checked: no network in the Codex sandbox"
  else out fix tools gh-auth "gh is not logged in"; fi
fi
has python3 || { out fix tools python3 "python3 is needed for the remaining checks"; exit 0; }
# Codex's config is TOML, and Python reads TOML only from 3.11 (tomllib). macOS ships 3.9, so look for a newer one.
PYTOML=""
for p in python3 python3.14 python3.13 python3.12 python3.11; do
  if has "$p" && "$p" -I -c 'import tomllib' 2>/dev/null; then PYTOML=$p; break; fi
done

# ---------- Claude Code ----------
if has claude; then
  out ok claude version "$(claude --version 2>/dev/null | head -1)"
  claude plugin marketplace list --json 2>/dev/null | python3 -I -c '
import json, sys
names = [m.get("name") for m in json.load(sys.stdin)]
print("ok\tclaude\tmarketplace\t%s added" % sys.argv[1] if sys.argv[1] in names
      else "fix\tclaude\tmarketplace\t%s not added" % sys.argv[1])' "$MP"
  claude plugin list --json 2>/dev/null | python3 -I -c '
import json, sys
mp, want = sys.argv[1], sys.argv[2].split()
user = {p["id"]: p for p in json.load(sys.stdin) if p.get("scope") == "user"}
missing = []
for name in want:
    p = user.get(f"{name}@{mp}")
    if p is None: missing.append(name)
    elif not p.get("enabled", True): print(f"fix\tclaude\tplugin:{name}\tinstalled but disabled")
    else: print("ok\tclaude\tplugin:%s\tv%s" % (name, p.get("version", "?")))
if missing: print("fix\tclaude\tplugins-missing\t" + " ".join(missing))' "$MP" "$CLAUDE_WANT"
else
  out fix claude installed "claude not found"
fi

# ---------- Codex ----------
CODEX_TOML="$HOME/.codex/config.toml"
if has codex; then
  bins=$(which -a codex 2>/dev/null | while read -r p; do python3 -I -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$p"; done | sort -u)
  n=$(printf '%s\n' "$bins" | grep -c .)
  if (( n == 1 )); then out ok codex binary "one codex install"
  else out fix codex binary "$n different codex installs on PATH: ${bins//$'\n'/ }"; fi
  out ok codex version "$(codex --version 2>/dev/null | head -1)"
  [[ -z $PYTOML ]] && out fix tools python3-toml "python3 $(python3 -I -c 'import sys; print("%d.%d" % sys.version_info[:2])') cannot read Codex's config (needs 3.11+): Codex config checks skipped"
  [[ -n $PYTOML ]] && "$PYTOML" -I -c '
import os, sys, tomllib
p = sys.argv[1]
cfg = tomllib.load(open(p, "rb")) if os.path.exists(p) else {}
model, effort = cfg.get("model"), cfg.get("model_reasoning_effort")
status = "ok" if model == "gpt-6.2-sol" and effort == "medium" else "warn"
print(f"{status}\tcodex\tdefault-model\tmodel={model} effort={effort} (plan: gpt-6.2-sol / medium)")
' "$CODEX_TOML"
  codex plugin marketplace list --json 2>/dev/null | python3 -I -c '
import json, sys
d = json.load(sys.stdin)
names = [m["name"] for m in (d if isinstance(d, list) else d.get("marketplaces", []))]
print("ok\tcodex\tmarketplace\t%s added" % sys.argv[1] if sys.argv[1] in names
      else "fix\tcodex\tmarketplace\t%s not added" % sys.argv[1])' "$MP"
  codex plugin list --json 2>/dev/null | python3 -I -c '
import json, sys
mp, want = sys.argv[1], sys.argv[2].split()
inst = {p["pluginId"]: p for p in json.load(sys.stdin).get("installed", [])}
missing = []
for name in want:
    p = inst.get(f"{name}@{mp}")
    if p is None: missing.append(name)
    elif not p.get("enabled", True): print(f"fix\tcodex\tplugin:{name}\tinstalled but disabled")
    else: print("ok\tcodex\tplugin:%s\tv%s" % (name, p.get("version", "?")))
if missing: print("fix\tcodex\tplugins-missing\t" + " ".join(missing))' "$MP" "$CODEX_WANT"
else
  out fix codex installed "codex not found"
fi

# ---------- always-on opening setup ----------
# Claude runs plugin hooks without asking. Codex runs a plugin hook only after you approve it once.
if [[ -f $CODEX_TOML && -n $PYTOML ]] && has codex; then
  "$PYTOML" -I -c '
import sys, tomllib
cfg = tomllib.load(open(sys.argv[1], "rb"))
if cfg.get("features", {}).get("hooks") is False:
    print("fix\talways-on\tcodex-hooks\thooks are turned off in Codex (features.hooks = false)")
state = cfg.get("hooks", {}).get("state", {})
trusted = [k for k, v in state.items() if "working-with-agent" in k and v.get("trusted_hash")]
print("ok\talways-on\tcodex-hook-trust\tworking-with-agent hook approved once (Codex asks again after every plugin update)" if trusted
      else "fix\talways-on\tcodex-hook-trust\tworking-with-agent hook not approved in Codex yet")
' "$CODEX_TOML"
fi

# ---------- duplicate skills (same skill as a personal skill and inside a plugin) ----------
claude_paths=$(has claude && claude plugin list --json 2>/dev/null | python3 -I -c '
import json, sys
print("\n".join(p.get("installPath", "") for p in json.load(sys.stdin) if p.get("scope") == "user"))')
codex_paths=$(has codex && codex plugin list --json 2>/dev/null | python3 -I -c '
import json, sys
print("\n".join(p.get("installedPath", "") for p in json.load(sys.stdin).get("installed", [])))')
printf '%s\n%s\n' "$claude_paths" "$codex_paths" | python3 -I -c '
import os, sys
home = os.path.expanduser("~")
def names(root, depth):
    found = set()
    for dirpath, dirs, files in os.walk(root):
        if dirpath[len(root):].count(os.sep) >= depth: dirs[:] = []
        if "SKILL.md" in files: found.add(os.path.basename(dirpath))
    return found
plugin_skills = set()
for line in sys.stdin:
    if line.strip() and os.path.isdir(line.strip()): plugin_skills |= names(line.strip(), 4)
personal = {}
for d, skip in ((f"{home}/.claude/skills", {"synced"}), (f"{home}/.agents/skills", set()), (f"{home}/.codex/skills", {".system"})):
    if os.path.isdir(d):
        for n in os.listdir(d):
            if n not in skip and os.path.exists(os.path.join(d, n, "SKILL.md")): personal.setdefault(n, []).append(d.replace(home, "~"))
dups = sorted(n for n in personal if n in plugin_skills)
if dups: print("warn\tduplicates\tskills\t" + ", ".join(f"{n} ({personal[n][0]})" for n in dups) + " also come from a plugin")
else: print("ok\tduplicates\tskills\tno skill installed twice")'

# ---------- MCP servers ----------
if has claude; then
  python3 -I -c '
import json, os, sys
p = os.path.expanduser("~/.claude.json")
servers = (json.load(open(p)).get("mcpServers") or {}) if os.path.exists(p) else {}
for name in sys.argv[1].split():
    s = servers.get(name)
    if s is None: print(f"fix\tmcp\tclaude:{name}\tnot added (user scope)"); continue
    text = json.dumps(s)
    if name == "context7" and ("--api-key" in text or "CONTEXT7_API_KEY=" in text or "\"CONTEXT7_API_KEY\": \"ctx" in text):
        print("fix\tsecrets\tclaude:context7\tContext7 token written in plain text in ~/.claude.json")
' "$MCP_WANT"
  if (( ! QUICK )); then
    health=$(timeout 90 claude mcp list 2>/dev/null)
    for name in $MCP_WANT; do
      line=$(printf '%s\n' "$health" | grep -E "^$name: ")
      if [[ -z $line ]]; then :
      elif [[ $line == *Connected* ]]; then out ok mcp "claude:$name" "connected"
      else out fix mcp "claude:$name" "configured but not connecting"; fi
    done
  fi
fi
if [[ -f $CODEX_TOML && -n $PYTOML ]] && has codex; then
  "$PYTOML" -I -c '
import sys, tomllib
cfg = tomllib.load(open(sys.argv[1], "rb"))
servers = cfg.get("mcp_servers", {})
want, app = sys.argv[2].split(), set(sys.argv[3].split())
for name in want:
    s = servers.get(name)
    if s is None: print(f"fix\tmcp\tcodex:{name}\tnot added"); continue
    if s.get("enabled") is False: print(f"fix\tmcp\tcodex:{name}\tadded but disabled"); continue
    if name == "context7":
        if "--api-key" in s.get("args", []) or "CONTEXT7_API_KEY" in (s.get("env") or {}):
            print("fix\tsecrets\tcodex:context7\tContext7 token written in plain text in ~/.codex/config.toml"); continue
        if "CONTEXT7_API_KEY" not in (s.get("env_vars") or []):
            print("fix\tmcp\tcodex:context7\tdoes not pass CONTEXT7_API_KEY through (env_vars)"); continue
    print(f"ok\tmcp\tcodex:{name}\tadded and enabled")
extra = sorted(n for n in servers if n not in want and n not in app)
if extra: print("warn\tmcp\tcodex:extra\tservers not in the plan: " + ", ".join(extra))
' "$CODEX_TOML" "$MCP_WANT" "$CODEX_APP_MCP"
fi

# ---------- secrets ----------
if [[ -n "${CONTEXT7_API_KEY:-}" ]]; then out ok secrets context7-env "CONTEXT7_API_KEY is set in this shell"
else out fix secrets context7-env "CONTEXT7_API_KEY is not set in this shell"; fi
if has security; then
  if security find-generic-password -s context7-api-key -a "$USER" >/dev/null 2>&1; then
    out ok secrets context7-keychain "token stored in macOS Keychain"
  else
    out fix secrets context7-keychain "no Context7 token in macOS Keychain"
  fi
  # shellcheck disable=SC2088  # "~/.zshrc" is text shown to the user, not a path
  if grep -qs "context7-api-key" "$HOME/.zshrc"; then out ok secrets context7-zshrc "~/.zshrc loads the token from Keychain"
  else out fix secrets context7-zshrc "~/.zshrc does not load the token from Keychain"; fi
fi
if [[ -n "${ANTHROPIC_API_KEY:-}" ]]; then
  out warn billing anthropic-api-key "ANTHROPIC_API_KEY is set: Claude Code may bill the API instead of your plan"
else
  out ok billing anthropic-api-key "ANTHROPIC_API_KEY not set (Claude uses your plan)"
fi

# ---------- Herdr ----------
for t in herdr-app hc; do
  if has "$t"; then out ok herdr "$t" "installed"; else out fix herdr "$t" "not installed (Herdr App)"; fi
done
if has herdr; then
  status=$(herdr integration status 2>/dev/null)
  for agent in claude codex; do
    line=$(printf '%s\n' "$status" | grep -E "^$agent: ")
    if [[ $line == *current* ]]; then out ok herdr "hook:$agent" "Herdr status hook current"
    else out fix herdr "hook:$agent" "Herdr status hook: ${line#*: }"; fi
  done
else
  out warn herdr herdr-cli "terminal herdr not installed (only needed for terminal Herdr and its hooks)"
fi
