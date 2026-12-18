#!/usr/bin/env bash
# Runs inside the ewen-skills-e2e container (started by run.sh). Each scenario is a new user with an empty home
# folder: it installs from the served repo the way the README says, then checks the result with our own doctor.
set -uo pipefail
python3 -I /e2e/git-http.py /srv 8765 &
for _ in $(seq 20); do git ls-remote http://127.0.0.1:8765/skills.git >/dev/null 2>&1 && break; sleep 0.5; done
URL=http://127.0.0.1:8765/skills.git
BR=test-branch
BASE_PATH=$PATH
ALL="ewen-skills mattpocock-skills superpowers-picks herdr ponytail frontend-design playwright-cli socratic-tutor pstack-verify"
pass=0; failed=0
T=$'\t'

ok()  { echo "ok    $*"; pass=$((pass+1)); }
bad() { echo "FAIL  $*"; failed=$((failed+1)); }
show() { sed 's/^/      | /' "$1" | head -"${2:-40}"; }
has_line() { # description, file, extended regex
  if grep -qE -- "$3" "$2"; then ok "$1"; else bad "$1 (expected: $3)"; show "$2"; fi; }
no_line() {
  if grep -qE -- "$3" "$2"; then bad "$1"; grep -E -- "$3" "$2" | sed 's/^/      | /' | head -10; else ok "$1"; fi; }
fresh() {
  HOME=$(mktemp -d /tmp/home.XXXX); export HOME; cd "$HOME" || exit 1
  export NPM_CONFIG_PREFIX="$HOME/.npm-global" PATH="$HOME/.npm-global/bin:$BASE_PATH"
  git config --global user.name "New User"; git config --global user.email new.user@example.com
  echo; echo "== $1"; }
find_in() { find "$HOME/.$1/plugins" -path "*$2" 2>/dev/null | grep -m1 "$3"; }
doctor() { # run the doctor from the copy that tool $1 installed; the rest go to check.sh
  local tool=$1 s; shift
  s=$(find_in "$tool" /check-full-setup/scripts/check.sh ewen-skills)
  if [[ -z $s ]]; then bad "no doctor installed in $tool"; : > "$HOME/check.out"; return; fi
  bash "$s" "$@" > "$HOME/check.out" 2>&1 || true; }
claude_plugins() { # one line per plugin we expect in Claude: name ok|missing|off|errors: ...
  claude plugin list --json 2>/dev/null | python3 -I -c '
import json, sys
want = sys.argv[1].split() + ["codex", "skill-creator"]
try: listed = json.load(sys.stdin)
except ValueError: listed = []   # no list at all: every plugin counts as missing
got = {p["id"].split("@")[0]: p for p in listed if p["id"].endswith("@ewen-skills")}
for n in want:
    p = got.get(n)
    print(n, "missing" if not p else "off" if not p.get("enabled") else ("errors: " + "; ".join(p["errors"])) if p.get("errors") else "ok")
' "$ALL"; }

s_claude() {
  fresh "New user, Claude Code: the one install line"
  claude plugin install ewen-skills --marketplace "$URL#$BR" > "$HOME/install.out" 2>&1
  claude_plugins > "$HOME/plugins.txt"
  if grep -qE " (missing|off|errors)" "$HOME/plugins.txt"; then bad "one line installs all 11 plugins"; show "$HOME/plugins.txt"; show "$HOME/install.out"
  else ok "one line installs all 11 plugins, all on, no errors"; fi
  doctor claude   # full check: MCP servers and catalog too
  no_line "doctor: nothing to fix in the Claude plugins" "$HOME/check.out" "^fix${T}claude${T}"
  has_line "doctor: asks for the Context7 browser login" "$HOME/check.out" "^fix${T}mcp${T}claude:context7-login"
  has_line "doctor: the Playwright MCP server connects" "$HOME/check.out" "^ok${T}mcp${T}claude:playwright"
  has_line "doctor: the catalog is current" "$HOME/check.out" "^ok${T}updates${T}claude:catalog"
  has_line "doctor: offers the Playwright CLI" "$HOME/check.out" "^fix${T}tools${T}playwright-cli"
  has_line "doctor: setup not finished yet" "$HOME/check.out" "^warn${T}always-on${T}setup-marker"
  no_line "doctor: no Python error" "$HOME/check.out" "Traceback"
  local hook; hook=$(find_in claude /hooks/session-start.sh ewen-skills)
  bash "$hook" > "$HOME/hook.out" 2>&1
  has_line "opening setup: reminds the agent to suggest /check-full-setup" "$HOME/hook.out" "Setup not finished"
  mkdir -p "$HOME/.config/ewen-skills"; touch "$HOME/.config/ewen-skills/setup-ok"
  bash "$hook" > "$HOME/hook.out" 2>&1
  no_line "opening setup: no reminder once the doctor marked it done" "$HOME/hook.out" "Setup not finished"
}

s_codex() {
  fresh "New user, Codex: two install lines, then the doctor installs the rest"
  mkdir -p "$HOME/.codex"
  { codex plugin marketplace add "$URL" --ref "$BR"; codex plugin add ewen-skills@ewen-skills; } > "$HOME/install.out" 2>&1
  doctor codex --quick
  has_line "doctor: lists the 8 plugins Codex didn't install" "$HOME/check.out" "^fix${T}codex${T}plugins-missing${T}.*mattpocock-skills.*pstack-verify"
  no_line "doctor: doesn't ask for the Claude-only plugins (codex, skill-creator)" "$HOME/check.out" "^fix${T}codex${T}plugins-missing${T}(.* )?(codex|skill-creator)( |$)"
  # The fix from fixes.md: one loop.
  local missing p; missing=$(awk -F'\t' '$1=="fix" && $2=="codex" && $3=="plugins-missing" {print $4}' "$HOME/check.out")
  for p in $missing; do codex plugin add "$p@ewen-skills" >> "$HOME/install.out" 2>&1; done
  doctor codex --quick
  no_line "after the doctor's fix: nothing to fix in the Codex plugins" "$HOME/check.out" "^fix${T}codex${T}"
  no_line "doctor: Codex hooks are on (the default)" "$HOME/check.out" "^fix${T}always-on${T}codex-hooks"
  has_line "doctor: asks you to approve the hook in Codex" "$HOME/check.out" "^fix${T}always-on${T}codex-hook-trust"
  (cd "$HOME" && codex debug prompt-input hi > "$HOME/prompt.out" 2>&1)
  # Skills the model can pick by itself. User-only skills (disable-model-invocation, e.g. grill-me) are left out of
  # this list by design; they are checked as files below.
  local s seen=0 miss=""
  for s in setup-a-project ui-design browser-tools herdr-orchestration check-full-setup grilling tdd verification-before-completion playwright-cli socratic-tutor frontend-design; do
    if grep -q -- "$s" "$HOME/prompt.out"; then seen=$((seen+1)); else miss+=" $s"; fi
  done
  if [[ -z $miss ]]; then ok "the Codex model sees all $seen sample skills (ours and third-party)"; else bad "the Codex model is missing skills:$miss"; fi
  miss=""
  for s in grill-me to-spec to-tickets implement-spec handoff create-verification-skill maintain-verification-skill; do
    [[ -n $(find "$HOME/.codex/plugins" -path "*/$s/SKILL.md" 2>/dev/null) ]] || miss+=" $s"; done
  if [[ -z $miss ]]; then ok "user-only skills (grill-me, to-spec, create-verification-skill…) are installed for \$name"; else bad "user-only skills missing:$miss"; fi
  codex mcp list --json > "$HOME/mcp.json" 2>&1
  has_line "Codex loads ewen-skills' Context7 server, waiting for its login" "$HOME/mcp.json" '"context7"'
  has_line "Codex loads ewen-skills' Playwright server" "$HOME/mcp.json" '"playwright"'
}

s_skills() {
  fresh "Skills only, any agent: npx skills"
  npx -y skills@1.10.1 add "$URL#$BR" --list > "$HOME/skills.out" 2>&1
  has_line "npx skills finds setup-a-project" "$HOME/skills.out" "setup-a-project"
  has_line "npx skills finds check-full-setup" "$HOME/skills.out" "check-full-setup"
  no_line "npx skills hides the project-only maintainer skill" "$HOME/skills.out" "ewen-skills-maintainer"
}

s_keep() {
  fresh "Existing setup, keep it: their own Context7 server and their own grill-me skill"
  mkdir -p "$HOME/.claude/skills/grill-me"
  printf -- '---\nname: grill-me\ndescription: my own grilling\n---\nAsk hard questions.\n' > "$HOME/.claude/skills/grill-me/SKILL.md"
  claude mcp add -s user --transport http context7 https://mcp.context7.com/mcp > /dev/null 2>&1
  claude plugin install ewen-skills --marketplace "$URL#$BR" > "$HOME/install.out" 2>&1
  doctor claude --quick
  has_line "doctor: sees their Context7 next to ours" "$HOME/check.out" "^warn${T}mcp${T}claude:context7-twice"
  has_line "doctor: sees grill-me twice" "$HOME/check.out" "^warn${T}duplicates${T}skills${T}.*grill-me"
  # The fix from fixes.md: theirs wins, ours is switched off.
  python3 -I -c '
import json, os
p = os.path.expanduser("~/.claude/settings.json")
d = json.load(open(p)) if os.path.exists(p) else {}
d.setdefault("deniedMcpServers", []).append({"serverUrl": "https://mcp.context7.com/mcp/oauth"})
json.dump(d, open(p, "w"), indent=2)'
  doctor claude --quick
  has_line "after the fix: theirs is used, ours is off" "$HOME/check.out" "^ok${T}mcp${T}claude:context7-yours"
  claude mcp list > "$HOME/mcp.out" 2>&1   # a throwaway home: no real tokens here
  no_line "Claude no longer loads our Context7" "$HOME/mcp.out" "plugin:ewen-skills:context7"
  has_line "Claude still loads theirs" "$HOME/mcp.out" "^context7:"
}

s_fresh() {
  fresh "Existing setup, start fresh: back up, reset, restore"
  mkdir -p "$HOME/.claude/skills/my-notes"
  printf -- '---\nname: my-notes\ndescription: my notes\n---\nNotes.\n' > "$HOME/.claude/skills/my-notes/SKILL.md"
  claude mcp add -s user --transport http my-docs https://example.com/mcp > /dev/null 2>&1
  claude plugin install ewen-skills --marketplace "$URL#$BR" > "$HOME/install.out" 2>&1
  mkdir -p "$HOME/.codex"
  { codex plugin marketplace add "$URL" --ref "$BR"; codex plugin add ewen-skills@ewen-skills; } >> "$HOME/install.out" 2>&1
  local reset; reset=$(find_in claude /check-full-setup/scripts/reset-agents.sh ewen-skills)
  claude_plugins > "$HOME/before.txt"
  bash "$reset" > "$HOME/dry.out" 2>&1
  has_line "dry run lists the personal skill" "$HOME/dry.out" "my-notes"
  claude_plugins > "$HOME/after-dry.txt"
  if [[ -d $HOME/.claude/skills/my-notes ]] && cmp -s "$HOME/before.txt" "$HOME/after-dry.txt"; then ok "dry run changes nothing"
  else bad "dry run changed something"; fi
  bash "$reset" --apply > "$HOME/apply.out" 2>&1
  local backup; backup=$(find "$HOME" -maxdepth 1 -name "agent-setup-backup-*" | head -1)
  if [[ -d $backup/home/.claude/skills/my-notes && ! -e $HOME/.claude/skills/my-notes ]]; then ok "the personal skill moved into the backup"
  else bad "the personal skill did not move into the backup"; show "$HOME/apply.out"; fi
  if [[ -f $backup/home/.claude.json ]]; then ok ".claude.json copied into the backup"; else bad ".claude.json not in the backup"; fi
  claude_plugins > "$HOME/after.txt"
  if grep -q " ok$" "$HOME/after.txt"; then bad "plugins still installed after the reset"; show "$HOME/after.txt"; else ok "plugins uninstalled"; fi
  claude mcp list > "$HOME/mcp.out" 2>&1
  no_line "their MCP server removed" "$HOME/mcp.out" "^my-docs:"
  bash "$backup/restore.sh" > "$HOME/restore.out" 2>&1
  if [[ -f $HOME/.claude/skills/my-notes/SKILL.md ]]; then ok "restore: the personal skill is back"
  else bad "restore: the personal skill is not back"; show "$HOME/restore.out"; fi
  claude mcp list > "$HOME/mcp.out" 2>&1
  has_line "restore: their MCP server is back" "$HOME/mcp.out" "^my-docs:"
  claude_plugins > "$HOME/restored.txt"
  if cmp -s "$HOME/before.txt" "$HOME/restored.txt"; then ok "restore: the same Claude plugins are back"
  else bad "restore: Claude plugins differ"; diff "$HOME/before.txt" "$HOME/restored.txt" | sed 's/^/      | /'; show "$HOME/restore.out"; fi
  codex plugin list --json > "$HOME/codex.json" 2>/dev/null
  has_line "restore: ewen-skills is back in Codex" "$HOME/codex.json" '"ewen-skills@ewen-skills"'
  has_line "restore: Codex follows the same branch again" "$HOME/.codex/config.toml" "^ref = \"$BR\""
}

s_update() {
  fresh "Update: a user of the old version (check-full-setup + working-with-agent) moves to ewen-skills"
  # Their own copy of the catalog repo, so "the new version lands on main" can happen during the test.
  mkdir -p "$HOME/srv"; git clone -q --bare /srv/skills.git "$HOME/srv/skills.git"
  python3 -I /e2e/git-http.py "$HOME/srv" 8766 & local srv=$!
  for _ in $(seq 20); do git ls-remote http://127.0.0.1:8766/skills.git >/dev/null 2>&1 && break; sleep 0.5; done
  local U=http://127.0.0.1:8766/skills.git
  { claude plugin marketplace add "$U"; claude plugin install check-full-setup@ewen-skills; claude plugin install working-with-agent@ewen-skills
    mkdir -p "$HOME/.codex"; codex plugin marketplace add "$U"; codex plugin add check-full-setup@ewen-skills; codex plugin add working-with-agent@ewen-skills
  } > "$HOME/old.out" 2>&1
  git -C "$HOME/srv/skills.git" update-ref refs/heads/main refs/heads/test-branch   # the new version is merged
  # README, "Update", plus the one-time line for users of the old version.
  { claude plugin marketplace update ewen-skills; claude plugin install ewen-skills@ewen-skills
    codex plugin marketplace upgrade ewen-skills; codex plugin add ewen-skills@ewen-skills; } > "$HOME/update.out" 2>&1
  doctor claude --quick
  has_line "doctor (Claude): the old check-full-setup plugin is a leftover" "$HOME/check.out" "^warn${T}claude${T}leftover:check-full-setup"
  has_line "doctor (Claude): the old working-with-agent plugin is a leftover" "$HOME/check.out" "^warn${T}claude${T}leftover:working-with-agent"
  claude plugin uninstall check-full-setup@ewen-skills >> "$HOME/update.out" 2>&1
  claude plugin uninstall working-with-agent@ewen-skills >> "$HOME/update.out" 2>&1
  grep -E "^warn${T}updates${T}claude:" "$HOME/check.out" | cut -f3 | cut -d: -f2 | while read -r p; do
    claude plugin update "$p@ewen-skills" >> "$HOME/update.out" 2>&1; done
  doctor claude --quick
  no_line "after the doctor's fixes: no leftover, no update waiting, nothing to fix (Claude)" "$HOME/check.out" "^(fix${T}claude|warn${T}claude${T}leftover|warn${T}updates${T}claude:)"
  claude_plugins > "$HOME/plugins.txt"
  no_line "all 11 plugins on, no errors (Claude)" "$HOME/plugins.txt" " (missing|off|errors)"
  doctor codex --quick
  has_line "doctor (Codex): the old check-full-setup plugin is a leftover" "$HOME/check.out" "^warn${T}codex${T}leftover:check-full-setup"
  has_line "doctor (Codex): the old working-with-agent plugin is a leftover" "$HOME/check.out" "^warn${T}codex${T}leftover:working-with-agent"
  local missing p; missing=$(awk -F'\t' '$1=="fix" && $2=="codex" && $3=="plugins-missing" {print $4}' "$HOME/check.out")
  for p in $missing; do codex plugin add "$p@ewen-skills" >> "$HOME/update.out" 2>&1; done
  codex plugin remove check-full-setup@ewen-skills >> "$HOME/update.out" 2>&1
  codex plugin remove working-with-agent@ewen-skills >> "$HOME/update.out" 2>&1
  doctor codex --quick
  no_line "after the doctor's fixes: nothing to fix, no leftover (Codex)" "$HOME/check.out" "^(fix${T}codex|warn${T}codex${T}leftover)"
  kill "$srv" 2>/dev/null
}

s_browser() {
  fresh "Playwright CLI: the doctor's fix installs the matching version and a browser"
  git clone -q -b "$BR" "$URL" "$HOME/repo"
  { npm install -g --no-fund --no-audit @playwright/cli@0.1.25; playwright-cli install-browser chromium; } > "$HOME/pw.out" 2>&1
  bash "$HOME/repo/plugins/ewen-skills/skills/check-full-setup/scripts/check.sh" --quick > "$HOME/check.out" 2>&1
  has_line "doctor: Playwright CLI at the matching version" "$HOME/check.out" "^ok${T}tools${T}playwright-cli"
  has_line "doctor: a browser for it is installed" "$HOME/check.out" "^ok${T}tools${T}playwright-browser"
}

for s in "${@:-claude codex skills keep fresh update browser}"; do
  for one in $s; do "s_$one"; done
done
echo; echo "$pass passed, $failed failed"
(( failed == 0 ))
