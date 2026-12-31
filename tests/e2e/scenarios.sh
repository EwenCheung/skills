#!/usr/bin/env bash
# Runs inside the ewen-skills-e2e container (started by run.sh). Each scenario is a new user with an empty home
# folder: it installs from the served repo the way the README says, then checks the result with our own doctor.
set -uo pipefail
python3 -I /e2e/git-http.py /srv 8765 &
for _ in $(seq 20); do git ls-remote http://127.0.0.1:8765/skills.git >/dev/null 2>&1 && break; sleep 0.5; done
URL=http://127.0.0.1:8765/skills.git
BR=test-branch
BASE_PATH=$PATH
ALL="ewen-skills mattpocock-skills herdr ponytail frontend-design playwright-cli socratic-tutor pstack-verify"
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
installed_root() {
  # A marketplace clone and retired versions may also contain check.sh.
  "$1" plugin list --json 2>/dev/null | python3 -I -c '
import json, os, sys
plugins = json.load(sys.stdin)
key = "ewen-skills@ewen-skills"
if sys.argv[1] == "claude":
    print(next(p["installPath"] for p in plugins if p["id"] == key and p["scope"] == "user"))
else:
    version = next(p["version"] for p in plugins["installed"] if p["pluginId"] == key)
    print(os.path.expanduser("~/.codex/plugins/cache/ewen-skills/ewen-skills/" + version))
' "$1"
}
doctor() { # run the doctor from the copy that tool $1 installed; the rest go to check.sh
  local tool=$1 s; shift
  s="$(installed_root "$tool")/skills/check-full-setup/scripts/check.sh"
  if [[ ! -f $s ]]; then bad "no doctor installed in $tool"; : > "$HOME/check.out"; return; fi
  bash "$s" "$@" > "$HOME/check.out" 2>&1 || true; }
claude_plugins() { # one line per plugin we expect in Claude: name ok|missing|off|errors: ...
  claude plugin list --json 2>/dev/null | python3 -I -c '
import json, sys
want = sys.argv[1].split() + ["codex"]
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
  if grep -qE " (missing|off|errors)" "$HOME/plugins.txt"; then bad "one line installs all 9 plugins"; show "$HOME/plugins.txt"; show "$HOME/install.out"
  else ok "one line installs all 9 plugins, all on, no errors"; fi
  doctor claude   # full check: MCP servers and catalog too
  no_line "doctor: nothing to fix in the Claude plugins" "$HOME/check.out" "^fix${T}claude${T}"
  has_line "doctor: asks for the Context7 browser login" "$HOME/check.out" "^fix${T}mcp${T}claude:context7-login"
  no_line "doctor: no Playwright MCP server any more" "$HOME/check.out" "claude:playwright"
  has_line "doctor: the catalog is current" "$HOME/check.out" "^ok${T}updates${T}claude:catalog"
  has_line "doctor: offers the Playwright CLI" "$HOME/check.out" "^warn${T}tools${T}playwright-cli"
  has_line "doctor: setup not finished yet" "$HOME/check.out" "^warn${T}always-on${T}setup-marker"
  no_line "doctor: no Python error" "$HOME/check.out" "Traceback"
  local hook; hook="$(installed_root claude)/hooks/session-start.sh"
  local skill
  for skill in setup-a-project orchestration reporting check-full-setup browser-tools coding-style ui-design; do
    if [[ -f ${hook%/hooks/session-start.sh}/skills/$skill/SKILL.md ]]; then ok "installed Claude skill: $skill"
    else bad "missing Claude skill: $skill"; fi
  done
  bash "$hook" > "$HOME/hook.out" 2>&1
  has_line "opening setup: routes by intent" "$HOME/hook.out" "Choose the response"
  has_line "opening setup: ownership" "$HOME/hook.out" "Project ownership"
  has_line "opening setup: reporting" "$HOME/hook.out" "Use reporting"
  no_line "opening setup: no mandatory handover" "$HOME/hook.out" "HANDOVER.md"
  no_line "opening setup: no unsolicited reminder" "$HOME/hook.out" "Setup not finished"
  mkdir -p "$HOME/.config/ewen-skills"; touch "$HOME/.config/ewen-skills/setup-ok"
  bash "$hook" > "$HOME/hook.out" 2>&1
  no_line "opening setup: no reminder once the doctor marked it done" "$HOME/hook.out" "Setup not finished"
}

s_codex() {
  fresh "New user, Codex: two install lines, then the doctor installs the rest"
  mkdir -p "$HOME/.codex"
  { codex plugin marketplace add "$URL" --ref "$BR" && codex plugin add ewen-skills@ewen-skills; } > "$HOME/install.out" 2>&1
  doctor codex --quick
  has_line "doctor: lists the 7 plugins Codex didn't install" "$HOME/check.out" "^fix${T}codex${T}plugins-missing${T}.*mattpocock-skills.*pstack-verify"
  no_line "doctor: doesn't ask for the Claude-only codex plugin" "$HOME/check.out" "^fix${T}codex${T}plugins-missing${T}(.* )?codex( |$)"
  # The fix from fixes.md: one loop.
  local missing p; missing=$(awk -F'\t' '$1=="fix" && $2=="codex" && $3=="plugins-missing" {print $4}' "$HOME/check.out")
  for p in $missing; do codex plugin add "$p@ewen-skills" >> "$HOME/install.out" 2>&1; done
  doctor codex --quick
  no_line "after the doctor's fix: nothing to fix in the Codex plugins" "$HOME/check.out" "^fix${T}codex${T}"
  no_line "doctor: Codex hooks are on (the default)" "$HOME/check.out" "^fix${T}always-on${T}codex-hooks"
  has_line "doctor: asks you to approve the hook in Codex" "$HOME/check.out" "^fix${T}always-on${T}codex-hook-trust"
  (cd "$HOME" && codex debug prompt-input hi > "$HOME/prompt.out" 2>&1)
  # Skills the model can pick by itself. User-only skills (disable-model-invocation, e.g. grill-me) are left out of
  # this list by design; test their actual prompt expansion below.
  local s seen=0 miss=""
  for s in setup-a-project coding-style ui-design browser-tools orchestration reporting check-full-setup grilling tdd playwright-cli socratic-tutor frontend-design; do
    if grep -q -- "$s" "$HOME/prompt.out"; then seen=$((seen+1)); else miss+=" $s"; fi
  done
  if [[ -z $miss ]]; then ok "the Codex model sees all $seen sample skills (ours and third-party)"; else bad "the Codex model is missing skills:$miss"; fi
  if python3 -I /e2e/codex-commands.py /README.md /docs/setup.md /docs/guide.md; then ok "Documented commands load their skills in Codex"
  else bad "Codex command expansion"; fi
  mkdir -p "$HOME/.agents/skills/grill-me"
  touch "$HOME/.agents/skills/grill-me/SKILL.md"
  doctor codex --codex --quick
  has_line "Codex sees the personal and plugin copies" "$HOME/check.out" "^warn${T}duplicates${T}skills${T}.*grill-me"
  no_line "Codex-only check skips Claude" "$HOME/check.out" "^fix${T}claude${T}"
  codex mcp list --json > "$HOME/mcp.json" 2>&1
  has_line "Codex loads ewen-skills' Context7 server, waiting for its login" "$HOME/mcp.json" '"context7"'
  no_line "Codex has no Playwright server from ewen-skills" "$HOME/mcp.json" '"playwright"'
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
  if ! grep -q '^mattpocock-skills ok$' < <(claude_plugins); then
    bad "Claude dependency installation failed before the duplicate check"
    show "$HOME/install.out"
    return
  fi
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

s_update() {
  fresh "Update: a user of the last version (with superpowers-picks, skill-creator and a Playwright server) moves to this one"
  # Their own copy of the catalog repo, so "the new version lands on main" can happen during the test.
  mkdir -p "$HOME/srv"; git clone -q --bare /srv/skills.git "$HOME/srv/skills.git"
  python3 -I /e2e/git-http.py "$HOME/srv" 8766 & local srv=$!
  for _ in $(seq 20); do git ls-remote http://127.0.0.1:8766/skills.git >/dev/null 2>&1 && break; sleep 0.5; done
  local U=http://127.0.0.1:8766/skills.git missing p
  # A failed old install would silently turn this into a fresh install.
  if ! { claude plugin install ewen-skills --marketplace "$U" &&
    claude plugin list --json | python3 -I -c '
import json, sys
installed = {p["id"] for p in json.load(sys.stdin) if p["scope"] == "user"}
missing = {"superpowers-picks@ewen-skills", "skill-creator@ewen-skills"} - installed
if missing: sys.exit("Missing upgrade fixtures: " + ", ".join(sorted(missing)))' &&
    mkdir -p "$HOME/.codex" && codex plugin marketplace add "$U" &&
    codex plugin add ewen-skills@ewen-skills; } > "$HOME/old.out" 2>&1; then
    bad "old release failed to install before upgrade"; show "$HOME/old.out"; kill "$srv"; return
  fi
  ok "old release installed with both retired Claude plugins"
  doctor codex --quick   # the last version's doctor installs its companions in Codex, superpowers-picks among them
  missing=$(awk -F'\t' '$1=="fix" && $2=="codex" && $3=="plugins-missing" {print $4}' "$HOME/check.out")
  for p in $missing; do codex plugin add "$p@ewen-skills" >> "$HOME/old.out" 2>&1; done
  git -C "$HOME/srv/skills.git" update-ref refs/heads/main refs/heads/test-branch   # the new version is merged
  # docs/setup.md, "Update".
  { claude plugin marketplace update ewen-skills; claude plugin update ewen-skills@ewen-skills
    codex plugin marketplace upgrade ewen-skills; } > "$HOME/update.out" 2>&1
  doctor claude --quick
  has_line "doctor (Claude): superpowers-picks is a leftover" "$HOME/check.out" "^warn${T}claude${T}leftover:superpowers-picks"
  has_line "doctor (Claude): skill-creator is a leftover" "$HOME/check.out" "^warn${T}claude${T}leftover:skill-creator"
  for p in superpowers-picks skill-creator; do claude plugin uninstall "$p@ewen-skills" >> "$HOME/update.out" 2>&1; done
  grep -E "^warn${T}updates${T}claude:" "$HOME/check.out" | cut -f3 | cut -d: -f2 | while read -r p; do
    claude plugin update "$p@ewen-skills" >> "$HOME/update.out" 2>&1; done
  doctor claude --quick
  no_line "after the doctor's fixes: no leftover, no update waiting, nothing to fix (Claude)" "$HOME/check.out" "^(fix${T}claude|warn${T}claude${T}leftover|warn${T}updates${T}claude:)"
  claude_plugins > "$HOME/plugins.txt"
  no_line "all 9 plugins on, no errors (Claude)" "$HOME/plugins.txt" " (missing|off|errors)"
  claude mcp list > "$HOME/mcp.out" 2>&1   # a throwaway home: no real tokens here
  no_line "after the update, Claude loads no Playwright server from ewen-skills" "$HOME/mcp.out" "plugin:ewen-skills:playwright"
  doctor codex --quick
  has_line "doctor (Codex): superpowers-picks is a leftover" "$HOME/check.out" "^warn${T}codex${T}leftover:superpowers-picks"
  codex plugin remove superpowers-picks@ewen-skills >> "$HOME/update.out" 2>&1
  doctor codex --quick
  no_line "after the doctor's fixes: nothing to fix, no leftover (Codex)" "$HOME/check.out" "^(fix${T}codex|warn${T}codex${T}leftover)"
  kill "$srv" 2>/dev/null
}

s_migrate() {
  fresh "Codex pinned to the pre-bundle branch follows the setup guide migration"
  local old=feat/project-1-marketplace u=http://127.0.0.1:8767/skills.git srv p missing
  mkdir -p "$HOME/.codex" "$HOME/srv"
  git clone -q --bare /srv/skills.git "$HOME/srv/skills.git"
  git -C "$HOME/srv/skills.git" update-ref refs/heads/main "refs/heads/$BR"
  python3 -I /e2e/git-http.py "$HOME/srv" 8767 & srv=$!
  for _ in $(seq 20); do git ls-remote "$u" >/dev/null 2>&1 && break; sleep 0.5; done
  {
    codex plugin marketplace add "$u" --ref "$old" &&
    codex plugin add working-with-agent@ewen-skills &&
    codex plugin add check-full-setup@ewen-skills &&
    codex plugin marketplace upgrade ewen-skills
  } > old.out 2>&1 || { bad "old installation"; show old.out; kill "$srv"; return; }
  local repo="$HOME/.codex/.tmp/marketplaces/ewen-skills"
  if [[ $(git -C "$repo" branch --show-current) == "$old" ]]; then ok "upgrade kept the configured branch"
  else bad "expected the old branch after upgrade"; fi
  git clone -q -b "$BR" "$URL" "$HOME/current"
  bash "$HOME/current/plugins/ewen-skills/skills/check-full-setup/scripts/check.sh" --codex --quick > check.out
  has_line "new doctor directs old users to migration" check.out "^fix${T}codex${T}legacy-branch"
  # Route the guide to the disposable git server instead of the public repository.
  sed -i "s|^REPO = .*|REPO = '$u'|" "$HOME/current/setup.py"
  printf '2\n3\nn\n' | python3 -I "$HOME/current/setup.py" > preview.out
  has_line "guide identifies the pinned branch before consent" preview.out "Switch the old Codex registration"
  # Run the documented block inside this disposable container, substituting only the Git server.
  sed -n '/^codex plugin marketplace remove ewen-skills/,/^codex plugin add ewen-skills@ewen-skills/p' /docs/setup.md |
    sed "s|EwenCheung/skills|$u|g" > migrate.sh
  if [[ ! -s migrate.sh ]] || ! bash -e migrate.sh > migrate.out 2>&1; then
    bad "Setup guide migration absent or failed"; [[ ! -e migrate.out ]] || show migrate.out; kill "$srv"; return
  fi
  if [[ $(git -C "$repo" branch --show-current) == main ]]; then ok "Setup guide switches to main"
  else bad "migration did not reach main"; fi
  # A retired standalone doctor can still be cached. Use the one in the new bundle.
  local script
  script=$(find "$HOME/.codex/plugins/cache/ewen-skills/ewen-skills" -path '*/check-full-setup/scripts/check.sh' -print -quit)
  bash "$script" --codex --quick > check.out
  has_line "old opening rules reported" check.out "^warn${T}codex${T}leftover:working-with-agent"
  local clean backup
  clean="$(dirname "$script")/cleanup.py"
  python3 -I "$clean" codex > preview.out
  has_line "Clean previews the old hook" preview.out "review.*working-with-agent@ewen-skills"
  backup=$(python3 -I "$clean" codex --backup working-with-agent@ewen-skills check-full-setup@ewen-skills)
  if [[ -f $backup/plugins.json && -d $backup/cache/ewen-skills/working-with-agent ]]; then ok "selected plugins backed up"
  else bad "incomplete backup"; kill "$srv"; return; fi
  missing=$(awk -F'\t' '$3=="plugins-missing" {print $4}' check.out)
  for p in $missing; do codex plugin add "$p@ewen-skills" >> migrate.out 2>&1; done
  for p in working-with-agent check-full-setup; do codex plugin remove "$p@ewen-skills" >> migrate.out 2>&1; done
  bash "$script" --codex --quick > check.out
  if [[ $(grep -c "^ok${T}codex${T}plugin:" check.out) == 8 ]]; then ok "all eight Codex plugins enabled"
  else bad "incomplete migrated install"; show check.out; fi
  no_line "no retired rules or missing plugins" check.out "leftover:|plugins-missing|plugin-list"
  printf '2\n2\nn\n' | python3 -I "$HOME/current/setup.py" > resume.out
  has_line "guide resumes without reinstalling" resume.out 'Already installed'
  has_line "guide passes Keep into chat" resume.out 'check-full-setup keep'
  # Simulate a user requesting restoration of exactly one retired plugin.
  cp -R "$backup/cache/ewen-skills/working-with-agent" "$HOME/.codex/plugins/cache/ewen-skills/"
  python3 -I -c '
import json, sys
pid = "working-with-agent@ewen-skills"
record = json.load(open(sys.argv[1]))["plugins"][pid]
assert record["enabled"] is True
print("\n[plugins." + json.dumps(pid) + "]\nenabled = true")
' "$backup/plugins.json" >> "$HOME/.codex/config.toml"
  python3 -I "$clean" codex > restored.out
  has_line "backup restores selected retired registration and code" restored.out "review.*working-with-agent@ewen-skills"
  no_line "unselected retired plugin stays removed" restored.out "check-full-setup@ewen-skills"
  kill "$srv"
}

s_guide() {
  fresh "Guide installs both CLIs and migrates the old Codex branch"
  local u=http://127.0.0.1:8768/skills.git srv
  mkdir -p "$HOME/srv" "$HOME/.codex"
  git clone -q --bare /srv/skills.git "$HOME/srv/skills.git"
  git -C "$HOME/srv/skills.git" update-ref refs/heads/main "refs/heads/$BR"
  python3 -I /e2e/git-http.py "$HOME/srv" 8768 & srv=$!
  for _ in $(seq 20); do git ls-remote "$u" >/dev/null 2>&1 && break; sleep 0.5; done
  git clone -q --depth 1 "$u" guide
  sed -i "s|^REPO = .*|REPO = '$u'|" guide/setup.py
  printf '1\n1\ny\nn\n' | python3 -I guide/setup.py > start.out 2>&1
  has_line "Claude guide reaches Fresh chat" start.out "/check-full-setup fresh"
  printf '2\n1\ny\nn\n' | python3 -I guide/setup.py > start.out 2>&1
  has_line "Codex guide reaches Fresh chat" start.out "ewen-skills:check-full-setup fresh"
  fresh "Old Codex marketplace in another disposable home"
  mkdir -p "$HOME/.codex"
  git clone -q --depth 1 "$u" guide
  sed -i "s|^REPO = .*|REPO = '$u'|" guide/setup.py
  codex plugin marketplace add "$u" --ref feat/project-1-marketplace > old.out 2>&1 || bad "guide migration fixture"
  printf '2\n3\ny\nn\n' | python3 -I guide/setup.py > clean.out 2>&1
  has_line "Codex guide migrates before Clean preview" clean.out "ewen-skills:check-full-setup clean"
  has_line "Codex guide explains migration" clean.out "Switch the old Codex registration"
  kill "$srv"
}

s_reset() {
  local tool
  for tool in claude codex; do
    fresh "Reset an existing $tool installation, then recover a selected plugin"
    if python3 -I /e2e/reset.py "$tool"; then ok "$tool reset and recovery"
    else bad "$tool reset and recovery"; fi
  done
}

s_browser() {
  fresh "Playwright CLI: the doctor's fix installs the matching version and a browser"
  git clone -q -b "$BR" "$URL" "$HOME/repo"
  { npm install -g --no-fund --no-audit @playwright/cli@0.1.25; playwright-cli install-browser chromium; } > "$HOME/pw.out" 2>&1
  bash "$HOME/repo/plugins/ewen-skills/skills/check-full-setup/scripts/check.sh" --quick > "$HOME/check.out" 2>&1
  has_line "doctor: Playwright CLI at the matching version" "$HOME/check.out" "^ok${T}tools${T}playwright-cli"
  has_line "doctor: a browser for it is installed" "$HOME/check.out" "^ok${T}tools${T}playwright-browser"
}

for s in "${@:-claude codex skills keep update migrate guide reset browser}"; do
  for one in $s; do "s_$one"; done
done
echo; echo "$pass passed, $failed failed"
(( failed == 0 ))
