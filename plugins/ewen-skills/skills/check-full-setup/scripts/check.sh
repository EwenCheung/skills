#!/usr/bin/env bash
# Collect facts about the Claude Code + Codex setup. Changes nothing. Never prints secrets.
# Output: one line per check, tab-separated:  STATUS  AREA  ID  DETAIL
#   STATUS: ok (fine) | fix (missing or broken) | warn (works, but not as planned)
# Usage: check.sh [--claude|--codex] [--quick]  (default: both installed tools)
set -u
# Python always runs with -I (isolated): it must never import code from the current folder (the user's project).
# No here-documents (<<): macOS's bash 3.2 writes them to a temp file, which Codex's sandbox forbids.

MP=ewen-skills
ALL="ewen-skills mattpocock-skills herdr ponytail frontend-design playwright-cli socratic-tutor pstack-verify"
CLAUDE_ONLY="codex"   # approved exception: it hands a Claude session over to Codex
CLAUDE_WANT="$ALL $CLAUDE_ONLY"
CODEX_WANT="$ALL"
RETIRED="check-full-setup ewen-setup working-with-agent superpowers-picks skill-creator"   # plugins this marketplace used to ship; still installed = leftover
OUR_C7_URL="https://mcp.context7.com/mcp/oauth"
PW_CLI_VERSION="0.1.25"
MARKER="$HOME/.config/ewen-skills/setup-ok"
C_SETUP=0; X_SETUP=0                # is ewen-skills installed in Claude / in Codex?
QUICK=0
ONLY=""
for arg in "$@"; do
  case "$arg" in
    --quick) QUICK=1 ;;
    --claude|--codex) ONLY=${arg#--} ;;
    *) echo "Usage: check.sh [--claude|--codex] [--quick]" >&2; exit 2 ;;
  esac
done
# Inside the Codex sandbox there is no network: skip checks that need it instead of reporting false problems.
NO_NET=0; [[ -n "${CODEX_SANDBOX_NETWORK_DISABLED:-}" ]] && NO_NET=1 && QUICK=1

out() { printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4"; }
has() {
  case "$1" in claude|codex) [[ -z $ONLY || $ONLY == "$1" ]] || return 1 ;; esac
  command -v "$1" >/dev/null 2>&1
}
# Time limit for slow commands. macOS has no `timeout` (it comes with Homebrew's coreutils), so fall back to perl.
tmo() { local s=$1; shift
  if has timeout; then timeout "$s" "$@"; elif has gtimeout; then gtimeout "$s" "$@"
  else perl -e 'alarm shift; exec @ARGV' "$s" "$@"; fi; }

main() {
# ---------- tools ----------
for t in git node npx python3; do
  if has "$t"; then out ok tools "$t" "installed"; else out fix tools "$t" "not installed"; fi
done
if has node; then
  nv=$(node -p 'process.versions.node' 2>/dev/null)
  if [[ ${nv%%.*} -ge 20 ]] 2>/dev/null; then out ok tools node-version "v$nv"
  else out fix tools node-version "v$nv: Node 20 or newer is needed"; fi
fi
if has git; then
  if [[ -n "$(git config user.name)" && -n "$(git config user.email)" ]]; then
    out ok tools git-identity "user.name and user.email set"
  else
    out warn tools git-identity "git user.name or user.email not set"
  fi
fi
if has gh; then
  out ok tools gh "installed"
  # GH_TELEMETRY=false: otherwise gh sends telemetry and creates a device-id file in your home folder.
  if (( NO_NET )); then out warn tools gh-auth "not checked: no network in the Codex sandbox"
  elif (( ! QUICK )); then
    if GH_TELEMETRY=false gh auth status >/dev/null 2>&1; then out ok tools gh-auth "logged in to GitHub"
    else out warn tools gh-auth "optional for local work: gh is not logged in"; fi
  fi
else
  out warn tools gh "optional: needed for GitHub only"
fi
if has playwright-cli; then
  pv=$(playwright-cli --version 2>/dev/null | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
  if [[ $pv == "$PW_CLI_VERSION" ]]; then out ok tools playwright-cli "v$pv"
  else out warn tools playwright-cli "v${pv:-?} installed, the plan is v$PW_CLI_VERSION"; fi
else
  out warn tools playwright-cli "optional: install for browser checks"
fi
pw_cache="${PLAYWRIGHT_BROWSERS_PATH:-}"
[[ -z $pw_cache ]] && { [[ $(uname) == Darwin ]] && pw_cache="$HOME/Library/Caches/ms-playwright" || pw_cache="$HOME/.cache/ms-playwright"; }
if ls -d "$pw_cache"/chromium-* >/dev/null 2>&1 || ls -d "$pw_cache"/chromium_headless_shell-* >/dev/null 2>&1; then
  out ok tools playwright-browser "Chromium for Playwright installed"
else
  out warn tools playwright-browser "optional: no Chromium for Playwright yet"
fi
has python3 || { out fix tools python3 "python3 is needed for the remaining checks"; return 0; }
# Codex's config is TOML, and Python reads TOML only from 3.11 (tomllib). macOS ships 3.9, so look for a newer one.
PYTOML=""
for p in python3 python3.14 python3.13 python3.12 python3.11; do
  if has "$p" && "$p" -I -c 'import tomllib' 2>/dev/null; then PYTOML=$p; break; fi
done

# A newer catalog on GitHub than the copy this tool has? Compares commits only (git ls-remote); changes nothing.
catalog_fresh() { # tool, local clone, update command
  local tool=$1 clone=$2 cmd=$3 here there branch
  (( QUICK )) && return
  [[ -d $clone/.git ]] || return
  here=$(git -C "$clone" rev-parse HEAD 2>/dev/null) || return
  branch=$(git -C "$clone" rev-parse --abbrev-ref HEAD 2>/dev/null)
  if [[ $branch == HEAD || -z $branch ]]; then there=$(tmo 20 git -C "$clone" ls-remote origin HEAD 2>/dev/null | cut -f1)
  else there=$(tmo 20 git -C "$clone" ls-remote origin "refs/heads/$branch" 2>/dev/null | cut -f1); fi
  [[ -z $there ]] && return
  if [[ $here == "$there" ]]; then out ok updates "$tool:catalog" "up to date"
  else out warn updates "$tool:catalog" "a newer $MP is on GitHub: $cmd"; fi
}

# ---------- Claude Code ----------
if has claude; then
  out ok claude version "$(claude --version 2>/dev/null | head -1)"
  mjson=$(claude plugin marketplace list --json 2>/dev/null)
  printf '%s' "$mjson" | python3 -I -c '
import json, sys
names = [m.get("name") for m in json.load(sys.stdin)]
print("ok\tclaude\tmarketplace\t%s added" % sys.argv[1] if sys.argv[1] in names
      else "fix\tclaude\tmarketplace\t%s not added" % sys.argv[1])' "$MP" 2>/dev/null
  clone=$(printf '%s' "$mjson" | python3 -I -c '
import json, sys
print(next((m.get("installLocation", "") for m in json.load(sys.stdin) if m.get("name") == sys.argv[1]), ""))' "$MP" 2>/dev/null)
  claude plugin list --json 2>/dev/null | python3 -I -c '
import json, os, sys
mp, want, retired, clone = sys.argv[1], sys.argv[2].split(), sys.argv[3].split(), sys.argv[4]
user = {p["id"]: p for p in json.load(sys.stdin) if p.get("scope") == "user"}
def latest(name):  # version of one of our own plugins in the fetched catalog
    try: return json.load(open(os.path.join(clone, "plugins", name, ".claude-plugin", "plugin.json"))).get("version")
    except Exception: return None
missing = []
for name in want:
    p = user.get(f"{name}@{mp}")
    if p is None: missing.append(name); continue
    errs = p.get("errors") or []
    if not p.get("enabled", True): print(f"fix\tclaude\tplugin:{name}\tinstalled but turned off")
    elif errs: print(f"fix\tclaude\tplugin:{name}\t" + "; ".join(e.split(" — ")[0] for e in errs))
    else: print("ok\tclaude\tplugin:%s\tv%s" % (name, p.get("version", "?")))
    new, have = latest(name), p.get("version")
    if new and have and new != have:
        print(f"warn\tupdates\tclaude:{name}\tv{have} installed, v{new} available")
if missing: print("fix\tclaude\tplugins-missing\t" + " ".join(missing))
for name in retired:
    if f"{name}@{mp}" in user: print(f"warn\tclaude\tleftover:{name}\tno longer part of ewen-skills")
' "$MP" "$CLAUDE_WANT" "$RETIRED" "$clone"
  claude plugin list --json 2>/dev/null | grep -q "\"ewen-skills@$MP\"" && C_SETUP=1
  catalog_fresh claude "$clone" "claude plugin marketplace update $MP, then check again"
elif [[ $ONLY == claude ]]; then
  out fix claude installed "claude not found"
fi

# ---------- Codex ----------
CODEX_TOML="${CODEX_HOME:-$HOME/.codex}/config.toml"
codex_plugins=""
if has codex; then
  bins=$(which -a codex 2>/dev/null | while read -r p; do python3 -I -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$p"; done | sort -u)
  n=$(printf '%s\n' "$bins" | grep -c .)
  if (( n == 1 )); then out ok codex binary "one codex install"
  else out warn codex binary "$n different codex installs on PATH: ${bins//$'\n'/ }"; fi
  out ok codex version "$(codex --version 2>/dev/null | head -1)"
  [[ -z $PYTOML ]] && out fix tools python3-toml "python3 $(python3 -I -c 'import sys; print("%d.%d" % sys.version_info[:2])') cannot read Codex's config (needs 3.11+): Codex config checks skipped"
  mjson=$(tmo 8 codex plugin marketplace list --json 2>/dev/null) || mjson=""
  printf '%s' "$mjson" | python3 -I -c '
import json, sys
d = json.load(sys.stdin)
names = [m["name"] for m in (d if isinstance(d, list) else d["marketplaces"])]
print("ok\tcodex\tmarketplace\t%s added" % sys.argv[1] if sys.argv[1] in names
      else "fix\tcodex\tmarketplace\t%s not added" % sys.argv[1])' "$MP" 2>/dev/null || out warn codex marketplace-list "could not check marketplace registration"
  clone=$(printf '%s' "$mjson" | python3 -I -c '
import json, sys
d = json.load(sys.stdin)
print(next((m.get("root", "") for m in d.get("marketplaces", []) if m.get("name") == sys.argv[1]), ""))' "$MP" 2>/dev/null)
  # Other marketplaces can stall. Reuse one bounded inventory for all three checks.
  if codex_plugins=$(tmo 8 codex plugin list --marketplace "$MP" --json 2>/dev/null) &&
    rows=$(printf '%s' "$codex_plugins" | python3 -I -c '
import json, os, sys
mp, want, retired = sys.argv[1], sys.argv[2].split(), sys.argv[3].split()
plugins = json.load(sys.stdin)["installed"]
if not isinstance(plugins, list): sys.exit(1)
inst = {p["pluginId"]: p for p in plugins}
missing = []
for name in want:
    p = inst.get(f"{name}@{mp}")
    if p is None: missing.append(name)
    elif not p.get("enabled", True): print(f"fix\tcodex\tplugin:{name}\tinstalled but turned off")
    else: print("ok\tcodex\tplugin:%s\tv%s" % (name, p.get("version", "?")))
if missing: print("fix\tcodex\tplugins-missing\t" + " ".join(missing))
# A plugin dropped from the catalog vanishes from the plugin list after an upgrade, but Codex keeps its
# config entry and cache, and still loads its skills. So look there too.
home = os.path.dirname(sys.argv[4])
cfg = open(sys.argv[4]).read() if os.path.exists(sys.argv[4]) else ""
for name in retired:
    pid = f"{name}@{mp}"
    if pid in inst or "[plugins.%s]" % json.dumps(pid) in cfg or os.path.isdir(os.path.join(home, "plugins", "cache", mp, name)):
        print(f"warn\tcodex\tleftover:{name}\tno longer part of ewen-skills, but Codex still loads its skills")
' "$MP" "$CODEX_WANT" "$RETIRED" "$CODEX_TOML" 2>/dev/null); then
    printf '%s\n' "$rows"
    [[ $rows == *$'ok\tcodex\tplugin:ewen-skills\t'* ]] && X_SETUP=1
  else
    codex_plugins=""
    out warn codex plugin-list "inventory unavailable or timed out. Plugin, duplicate and plugin MCP checks incomplete"
  fi
  if [[ -d $clone/.git && $(git -C "$clone" branch --show-current 2>/dev/null) == feat/project-1-marketplace ]]; then
    out fix codex legacy-branch "upgrade stays on feat/project-1-marketplace. Follow README > Existing Codex install before fixing plugins"
  else
    catalog_fresh codex "$clone" "codex plugin marketplace upgrade $MP"
  fi
elif [[ $ONLY == codex ]]; then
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
trusted = [k for k, v in state.items() if k.startswith("ewen-skills@") and v.get("trusted_hash")]
print("ok\talways-on\tcodex-hook-trust\tewen-skills hook approved once (Codex asks again after every plugin update)" if trusted
      else "fix\talways-on\tcodex-hook-trust\tewen-skills hook not approved in Codex yet")
' "$CODEX_TOML"
fi
if [[ -f $MARKER ]]; then out ok always-on setup-marker "setup finished once (the opening setup stops reminding)"
else out warn always-on setup-marker "setup not finished yet: the opening setup reminds the agent to suggest /check-full-setup"; fi

# ---------- duplicate skills (same skill as a personal skill and inside a plugin) ----------
claude_paths=$(has claude && claude plugin list --json 2>/dev/null | python3 -I -c '
import json, sys
print("\n".join(p.get("installPath", "") for p in json.load(sys.stdin) if p.get("scope") == "user" and p.get("enabled", True)))')
coverage=complete
if has codex && [[ -z $codex_plugins ]]; then coverage=partial; fi
codex_paths=$([[ -n $codex_plugins ]] && printf '%s' "$codex_plugins" | python3 -I -c '
import json, os, sys
cache = os.path.join(os.environ.get("CODEX_HOME") or os.path.expanduser("~/.codex"), "plugins", "cache")
for p in json.load(sys.stdin).get("installed", []):
    if not p.get("enabled", True): continue
    path = p.get("installedPath")
    parts = [p.get(k) for k in ("marketplaceName", "name", "version")]
    if not path and all(isinstance(x, str) and x and "/" not in x and x not in (".", "..") for x in parts):
        path = os.path.join(cache, *parts)
    if path: print(path)')
printf '%s\n%s\n' "$claude_paths" "$codex_paths" | python3 -I -c '
import json, os, sys
home = os.path.expanduser("~")
def names(root, depth):
    # A cached checkout can contain skills the plugin never enabled.
    for folder in (".codex-plugin", ".claude-plugin"):
        try:
            with open(os.path.join(root, folder, "plugin.json")) as f:
                paths = json.load(f).get("skills")
        except (OSError, ValueError): continue
        if isinstance(paths, list):
            return {os.path.basename(s.rstrip("/")) for s in paths if isinstance(s, str)}
        break
    found = set()
    for dirpath, dirs, files in os.walk(root):
        if dirpath[len(root):].count(os.sep) >= depth: dirs[:] = []
        if "SKILL.md" in files: found.add(os.path.basename(dirpath))
    return found
plugin_skills = set()
for line in sys.stdin:
    if line.strip() and os.path.isdir(line.strip()): plugin_skills |= names(line.strip(), 4)
personal = {}
personal_dirs = [(f"{home}/.agents/skills", set())]
if sys.argv[1] != "codex": personal_dirs.append((f"{home}/.claude/skills", {"synced"}))
if sys.argv[1] != "claude": personal_dirs.append((os.path.join(os.path.dirname(sys.argv[2]), "skills"), {".system"}))
for d, skip in personal_dirs:
    if os.path.isdir(d):
        for n in os.listdir(d):
            if n not in skip and os.path.exists(os.path.join(d, n, "SKILL.md")): personal.setdefault(n, []).append(d.replace(home, "~"))
dups = sorted(n for n in personal if n in plugin_skills)
if dups: print("warn\tduplicates\tskills\t" + ", ".join(f"{n} ({personal[n][0]})" for n in dups) + " also come from a plugin")
elif sys.argv[3] == "complete": print("ok\tduplicates\tskills\tno personal skill duplicates found in checked plugins")' "$ONLY" "$CODEX_TOML" "$coverage"

# ---------- MCP server (Context7 comes with ewen-skills) ----------
# A server of your own that does the same job wins: ours is switched off (Claude: deniedMcpServers; Codex: the plugin's mcp_servers.<name>.enabled = false).
if has claude; then
  python3 -I -c '
import json, os, re, sys
url = sys.argv[1]
home = os.path.expanduser("~")
def load(p):
    try: return json.load(open(p))
    except Exception: return {}
own = (load(f"{home}/.claude.json").get("mcpServers") or {})
denied = json.dumps(load(f"{home}/.claude/settings.json").get("deniedMcpServers") or [])
setup = sys.argv[2] == "1"
def ref(v):  # only a reference to an environment variable (dollar sign, braces, a name): no secret in the file
    return re.fullmatch(r"(Bearer\s+)?\x24\{\w+\}", str(v).strip()) is not None
def plain(s):  # a token written into the config itself (we only say that it is there, never what it is)
    heads = s.get("headers") or s.get("http_headers") or {}
    args = [str(a) for a in s.get("args") or []]
    keys = [args[i + 1] for i, a in enumerate(args[:-1]) if a == "--api-key"] + [a[10:] for a in args if a.startswith("--api-key=")]
    return (any(k.lower() in ("authorization", "context7_api_key") and not ref(v) for k, v in heads.items())
            or any(not ref(k) for k in keys)
            or any(k == "CONTEXT7_API_KEY" and not ref(v) for k, v in (s.get("env") or {}).items())
            or "CONTEXT7_API_KEY=" in json.dumps(s) or "ctx7sk" in json.dumps(s))
mine = [n for n, s in own.items() if n == "context7" or "context7" in json.dumps(s)]
for n in mine:
    if plain(own[n]): print(f"fix\tsecrets\tclaude:{n}\tContext7 token written in plain text in ~/.claude.json")
if setup and any(own[n].get("url","").rstrip("/") == url for n in mine):
    print("warn\tmcp\tclaude:context7-shared-url\tshared Context7 URL. A deny rule could block both servers")
elif setup and mine and url in denied: print(f"ok\tmcp\tclaude:context7-yours\tyour own {mine[0]} is used; ewen-skills'"'"'s is switched off")
elif setup and mine: print(f"warn\tmcp\tclaude:context7-twice\tyour own {mine[0]} and ewen-skills'"'"'s both load")
' "$OUR_C7_URL" "$C_SETUP"
  if (( ! QUICK )); then
    health=$(tmo 90 claude mcp list 2>/dev/null)
    line=$(printf '%s\n' "$health" | grep -E "^plugin:ewen-skills:context7: ")
    if [[ -z $line ]]; then :
    elif [[ $line == *Connected* ]]; then out ok mcp claude:context7 "connected"
    elif [[ $line == *"Needs authentication"* ]]; then out fix mcp claude:context7-login "log in once in the browser"
    elif [[ $line == *"Not checked"* ]]; then out ok mcp claude:context7 "configured (starts when a trusted project needs it)"
    else out fix mcp claude:context7 "configured but not connecting"; fi
  fi
fi
if has codex; then
  [[ -f $CODEX_TOML && -n $PYTOML ]] && "$PYTOML" -I -c '
import json, sys, tomllib
cfg = tomllib.load(open(sys.argv[1], "rb"))
servers = cfg.get("mcp_servers", {})
ours = (cfg.get("plugins", {}).get("ewen-skills@ewen-skills", {}) or {}).get("mcp_servers", {})
setup = sys.argv[2] == "1"
def plain(s):  # a token written into the config itself (we only say that it is there, never what it is)
    heads = " ".join((s.get("http_headers") or {}).keys()).lower()
    return ("--api-key" in s.get("args", []) or "CONTEXT7_API_KEY" in (s.get("env") or {})
            or "ctx7sk" in json.dumps(s) or "authorization" in heads or "context7_api_key" in heads)
mine = [n for n, s in servers.items() if n == "context7" or "context7" in json.dumps(s)]
for n in mine:
    if plain(servers[n]): print(f"fix\tsecrets\tcodex:{n}\tContext7 token written in plain text in ~/.codex/config.toml")
off = (ours.get("context7") or {}).get("enabled") is False
if not setup: pass
elif "context7" in servers: print("ok\tmcp\tcodex:context7-yours\tyour own context7 replaces ewen-skills'"'"'s (same name)")
elif mine and off: print(f"ok\tmcp\tcodex:context7-yours\tyour own {mine[0]} is used; ewen-skills'"'"'s is switched off")
elif mine: print(f"warn\tmcp\tcodex:context7-twice\tyour own {mine[0]} and ewen-skills'"'"'s both load")
' "$CODEX_TOML" "$X_SETUP"
  if (( X_SETUP )); then
    tmo 8 codex mcp list --json 2>/dev/null | python3 -I -c '
import json, sys
url = sys.argv[1]
d = json.load(sys.stdin)
s = {s["name"]: s for s in (d if isinstance(d, list) else d.get("servers", []))}.get("context7")
# Skip a server of the same name that is not ours: yours replaces ours, and the check above reports it.
if s is None or url not in json.dumps(s.get("transport")): pass
elif not s.get("enabled", True): print("ok\tmcp\tcodex:context7\tswitched off")
elif s.get("auth_status") == "not_logged_in": print("fix\tmcp\tcodex:context7-login\tlog in once in the browser")
else: print("ok\tmcp\tcodex:context7\tadded" + (" and logged in" if s.get("auth_status") not in (None, "unsupported") else ""))
' "$OUR_C7_URL" 2>/dev/null || out warn mcp codex:inventory "could not check Context7 status"
  fi
fi

# ---------- billing ----------
if has claude && [[ -n "${ANTHROPIC_API_KEY:-}" ]]; then
  out warn billing anthropic-api-key "ANTHROPIC_API_KEY is set: Claude Code may bill the API instead of your plan"
elif has claude; then
  out ok billing anthropic-api-key "ANTHROPIC_API_KEY not set (Claude uses your plan)"
fi

# ---------- Herdr (optional: it shows workers in tabs; everything works without it) ----------
if has herdr-app || has hc; then
  for t in herdr-app hc; do
    if has "$t"; then out ok herdr "$t" "installed"; else out fix herdr "$t" "not installed (part of the Herdr App)"; fi
  done
else
  out ok herdr herdr-app "not installed (optional: shows each worker in a tab)"
fi
if has herdr; then
  status=$(herdr integration status 2>/dev/null)
  for agent in claude codex; do
    has "$agent" || continue
    line=$(printf '%s\n' "$status" | grep -E "^$agent: ")
    if [[ $line == *current* ]]; then out ok herdr "hook:$agent" "Herdr status hook current"
    else out fix herdr "hook:$agent" "Herdr status hook: ${line#*: }"; fi
  done
else
  out ok herdr herdr-cli "terminal herdr not installed (optional)"
fi
}

# Print the rows grouped by area, each area where it first appears (a check can print rows of two areas, e.g. secrets inside mcp).
main | awk -F'\t' '!($2 in seen) { seen[$2] = 1; order[++n] = $2 } { rows[$2] = rows[$2] $0 "\n" } END { for (i = 1; i <= n; i++) printf "%s", rows[order[i]] }'
