#!/usr/bin/env bash
# Test the check-full-setup doctor (check.sh) against a fake home with fake tokens in plain text:
#   - every line has the STATUS AREA ID DETAIL format;
#   - it flags the plain-text tokens but never prints one;
#   - it changes no file in the home folder;
#   - inside the Codex sandbox (no network) it does not report gh-auth as broken;
#   - without Python 3.11+ (macOS ships 3.9) it says the Codex checks were skipped instead of dropping them.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
check="$root/plugins/check-full-setup/skills/check-full-setup/scripts/check.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

# A Python that can read TOML (3.11+), found on the caller's PATH; the case below hides it on purpose.
pydir=$(for p in python3 python3.14 python3.13 python3.12 python3.11; do
  command -v "$p" >/dev/null && "$p" -c 'import tomllib, sys, os; print(os.path.dirname(sys.executable))' 2>/dev/null && break
done)
[[ -n $pydir ]] || fail "this test needs Python 3.11+"

cp -R "$root/tests/fixtures/home" "$tmp/home"
cp -R "$tmp/home" "$tmp/home.before"

run() { # extra env assignments as arguments
  env -i PATH="$root/tests/fixtures/bin:$pydir:/usr/bin:/bin:/usr/local/bin" HOME="$tmp/home" USER=test \
    CONTEXT7_API_KEY=planted-fake-token-e ANTHROPIC_API_KEY=planted-fake-token-f "$@" \
    bash "$check" > "$tmp/out" 2> "$tmp/err" || fail "check.sh exited with an error: $(cat "$tmp/err")"
}

run
python3 - "$tmp/out" <<'PY' || exit 1
import re, sys
lines = open(sys.argv[1]).read().splitlines()
assert lines, "no output"
for l in lines:
    assert re.fullmatch(r"(ok|fix|warn)\t[a-z-]+\t\S+\t.+", l), "bad line format: " + repr(l)
text = "\n".join(lines)
assert "planted" not in text.lower(), "a token was printed"
for want in ["fix\tsecrets\tclaude:context7\t", "fix\tsecrets\tcodex:context7\t",
             "warn\tmcp\tcodex:extra\tservers not in the plan: exa",
             "fix\tclaude\tplugin:check-full-setup\tinstalled but disabled",
             "warn\tbilling\tanthropic-api-key\t"]:
    assert want in text, "missing: " + want.replace("\t", " | ")
print(f"ok   {len(lines)} lines, all in format; plain-text tokens flagged, none printed")
PY
grep -qi planted "$tmp/err" && fail "a token was printed to stderr"

changed=$(diff -rq "$tmp/home.before" "$tmp/home" | sed "s|$tmp/||g") || fail "check.sh changed files in the home folder:"$'\n'"$changed"
echo "ok   no file in the home folder changed"

run CODEX_SANDBOX_NETWORK_DISABLED=1
if grep -q $'^fix\ttools\tgh-auth' "$tmp/out"; then fail "gh-auth reported broken inside the Codex sandbox"; fi
echo "ok   Codex sandbox: gh-auth not reported as broken"

run PYTHONPATH="$root/tests/fixtures/no-tomllib"
grep -q $'^fix\ttools\tpython3-toml\t' "$tmp/out" || fail "no python3-toml line when Python cannot read TOML"
grep -q Traceback "$tmp/err" && fail "check.sh crashed without tomllib: $(cat "$tmp/err")"
grep -qi planted "$tmp/out" && fail "a token was printed (no-tomllib case)"
echo "ok   without Python 3.11+: says Codex checks were skipped, no crash"
