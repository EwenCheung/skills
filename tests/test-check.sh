#!/usr/bin/env bash
# Test the check-full-setup doctor (check.sh) against a fake home with fake tokens in plain text.
# It runs from a folder with trap json.py / tomllib.py files, like a hostile project would have.
#   - every line has the STATUS AREA ID DETAIL format;
#   - it flags the plain-text tokens but never prints one;
#   - it changes no file in the home folder;
#   - it never imports Python code from the current folder;
#   - inside the Codex sandbox (no network) it does not report gh-auth as broken;
#   - without Python 3.11+ (macOS ships 3.9) it says the Codex checks were skipped instead of dropping them.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
check="$root/plugins/ewen-skills/skills/check-full-setup/scripts/check.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

# A Python that can read TOML (3.11+), found on the caller's PATH; the last case hides it on purpose.
pyexe=$(for p in python3 python3.14 python3.13 python3.12 python3.11; do
  command -v "$p" >/dev/null && "$p" -c 'import tomllib, sys; print(sys.executable)' 2>/dev/null && break
done)
[[ -n $pyexe ]] || fail "this test needs Python 3.11+"
mkdir "$tmp/bin"; ln -s "$pyexe" "$tmp/bin/python3"
command -v gh >/dev/null && ln -s "$(command -v gh)" "$tmp/bin/gh"   # so the gh-auth check runs too

cp -R "$root/tests/fixtures/home" "$tmp/home"
# Codex 0.174 omits installedPath. One cached skill is excluded by its manifest.
cache="$tmp/home/.codex/plugins/cache/ewen-skills/ewen-skills/0.3.0"
mkdir -p "$cache/.codex-plugin"
echo '{"skills":["./included"]}' > "$cache/.codex-plugin/plugin.json"
for skill in included excluded; do
  mkdir -p "$cache/$skill" "$tmp/home/.agents/skills/$skill"
  touch "$cache/$skill/SKILL.md" "$tmp/home/.agents/skills/$skill/SKILL.md"
done
cp -R "$tmp/home" "$tmp/home.before"
cp -R "$root/tests/fixtures/project-with-traps" "$tmp/project"; mkdir "$tmp/markers"
# macOS: run like Codex's sandbox does, with no file writes and no network, under macOS's own bash 3.2
# (it writes here-documents to temp files, which a sandbox forbids, and then falls back to the current
# folder). Writes are allowed only in markers/, so a trap can still leave its marker. Linux uses strace.
sandboxed=(); shell=bash
if command -v sandbox-exec >/dev/null; then
  shell=/bin/bash
  markers=$(cd "$tmp/markers" && pwd -P)
  sandboxed=(sandbox-exec -p "(version 1)(allow default)(deny network*)(deny file-write*)(allow file-write* (literal \"/dev/null\") (literal \"/dev/tty\") (regex #\"^/dev/fd/\") (subpath \"$markers\"))")
  "${sandboxed[@]}" /bin/bash -c 'echo x > "$1"' _ "$tmp/written" 2>/dev/null || true
  [[ ! -e $tmp/written ]] || fail "the macOS sandbox did not block a planted write"
  echo "ok   macOS: runs in a no-write, no-network sandbox with /bin/bash $(/bin/bash -c 'echo $BASH_VERSION'); the sandbox blocks a planted write"
fi

run() { # $1 = extra PATH entries in front ("" for none); the rest: extra env assignments
  local front=$1; shift
  (cd "$tmp/project" && ${sandboxed[@]+"${sandboxed[@]}"} env -i PATH="$front$root/tests/fixtures/bin:$tmp/bin:/usr/bin:/bin:/usr/local/bin" \
    HOME="$tmp/home" USER=test CONTEXT7_API_KEY=planted-fake-token-e ANTHROPIC_API_KEY=planted-fake-token-f "$@" \
    "$shell" "$check" ${only:+"--$only"} > "$tmp/out" 2> "$tmp/err") || fail "check.sh exited with an error: $(cat "$tmp/err")"
}

run ""
python3 - "$tmp/out" <<'PY' || exit 1
import re, sys
lines = open(sys.argv[1]).read().splitlines()
assert lines, "no output"
for l in lines:
    assert re.fullmatch(r"(ok|fix|warn)\t[a-z0-9-]+\t\S+\t.+", l), "bad line format: " + repr(l)
text = "\n".join(lines)
assert "planted" not in text.lower(), "a token was printed"
for want in ["fix\tsecrets\tclaude:context7\t", "fix\tsecrets\tcodex:context7\t",
             "fix\tclaude\tplugin:ewen-skills\tDependency",          # a half-finished install is caught
             "fix\tclaude\tplugins-missing\t",
             "warn\tclaude\tleftover:check-full-setup\t",
             "warn\tclaude\tleftover:working-with-agent\t",          # merged into ewen-skills
             "fix\tcodex\tplugins-missing\tmattpocock-skills",        # Codex doesn't install ewen-skills's companions
             "fix\tmcp\tclaude:context7-login\t",
             "ok\tmcp\tcodex:context7-yours\t",                       # the user's context7 has our name, so it replaces ours
             "warn\tcodex\tleftover:check-full-setup\t",              # hidden from the plugin list, still in config.toml
             "warn\tcodex\tleftover:working-with-agent\t",
             "warn\tbilling\tanthropic-api-key\t"]:
    assert want in text, "missing: " + want.replace("\t", " | ")
assert "secrets\tclaude:context7-key" not in text, "flagged a key read from the environment (${CONTEXT7_API_KEY}) as plain text"
assert "codex:context7-login" not in text, "asked to log in to the user's own context7 as if it were ours"
assert "\tmcp\tclaude:playwright" not in text, "reported the user's own Playwright server: ewen-skills ships none any more"
assert "\therdr\t" in text and not re.search(r"^(fix|warn)\therdr\t", text, re.M), "Herdr is optional: without it, nothing to fix"
dups = next(l for l in lines if "\tduplicates\t" in l)
assert "included" in dups and "excluded" not in dups, dups
areas = [l.split("\t")[1] for l in lines]
blocks = [a for i, a in enumerate(areas) if i == 0 or a != areas[i - 1]]
assert len(blocks) == len(set(blocks)), "rows not grouped by area: " + " ".join(blocks)
print(f"ok   {len(lines)} lines, all in format; plain-text tokens flagged, none printed")
PY
grep -qi planted "$tmp/err" && fail "a token was printed to stderr"
grep -q "temp file" "$tmp/err" && fail "check.sh needed a temp file (breaks in Codex's sandbox): $(cat "$tmp/err")"

changed=$(diff -rq "$tmp/home.before" "$tmp/home" | sed "s|$tmp/||g") || fail "check.sh changed files in the home folder:"$'\n'"$changed"
echo "ok   no file in the home folder changed"

for only in claude codex; do
  run ""
  other=claude
  if [[ $only == claude ]]; then other=codex; fi
  grep -q "^ok.*$only.*version" "$tmp/out" || fail "missing $only"
  if grep -Eq "[[:space:]]${other}([[:space:]]|:|-hook)" "$tmp/out"; then fail "checking $only also checked $other"; fi
  if grep -Eq '^fix[[:space:]]+tools[[:space:]]+(gh|git-identity|playwright)' "$tmp/out"; then fail "optional tools blocked $only"; fi
done
unset only
echo "ok   one tool only, optional dependencies do not block setup"

git init -q -b feat/project-1-marketplace "$tmp/legacy"
only=codex run "" FAKE_ROOT="$tmp/legacy"
grep -q $'^fix\tcodex\tlegacy-branch\t' "$tmp/out" || fail "no migration guidance for pinned branch"
git -C "$tmp/legacy" symbolic-ref HEAD refs/heads/main
only=codex run "" FAKE_ROOT="$tmp/legacy"
if grep -q 'legacy-branch' "$tmp/out"; then fail "proposed migration on main"; fi
echo "ok   migration applies only to the legacy branch"

# A deny rule for the bundled URL would also disable this personal server.
cp "$tmp/home/.claude.json" "$tmp/original.json"
echo '{"mcpServers":{"context7":{"url":"https://mcp.context7.com/mcp/oauth"}}}' > "$tmp/home/.claude.json"
only=claude run ""
grep -q $'^warn\tmcp\tclaude:context7-shared-url\t' "$tmp/out" || fail "shared server URL was not protected"
mv "$tmp/original.json" "$tmp/home/.claude.json"
echo "ok   Keep protects an identical Context7 endpoint"

for fault in timeout invalid; do
  only=codex run "" FAKE_PLUGINS="$fault"
  grep -q $'^warn\tcodex\tplugin-list\t' "$tmp/out" || fail "no warning when plugin inventory is $fault"
  grep -q $'^fix\tsecrets\tcodex:context7\t' "$tmp/out" || fail "lost independent checks"
  if grep -Eq 'plugins-missing|^ok[[:space:]]+duplicates|Traceback' "$tmp/out" "$tmp/err"; then fail "incorrect result on $fault"; fi
done
echo "ok   partial Codex checks keep independent findings without guessing installed plugins"

run "" FAKE_MCP=ours
grep -q $'^fix\tmcp\tcodex:context7-login\t' "$tmp/out" || fail "no codex:context7-login when our Context7 isn't logged in"
echo "ok   Codex: asks for the login of our Context7 only"

run "" CODEX_SANDBOX_NETWORK_DISABLED=1
if grep -q $'^fix\ttools\tgh-auth' "$tmp/out"; then fail "gh-auth reported broken inside the Codex sandbox"; fi
echo "ok   Codex sandbox: gh-auth not reported as broken"

run "$root/tests/fixtures/py39:" REAL_PYTHON="$pyexe"
grep -q $'^fix\ttools\tpython3-toml\t' "$tmp/out" || fail "no python3-toml line when Python cannot read TOML"
grep -q Traceback "$tmp/err" && fail "check.sh crashed without tomllib: $(cat "$tmp/err")"
grep -qi planted "$tmp/out" && fail "a token was printed (no-tomllib case)"
echo "ok   without Python 3.11+: says Codex checks were skipped, no crash"

found_markers=$(find "$tmp/markers" -name 'MARKER-*')
[[ -z $found_markers ]] || fail "check.sh imported Python code from the current folder: $found_markers"
echo "ok   never imported the trap json.py / tomllib.py from the current folder"
