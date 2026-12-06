#!/usr/bin/env bash
# Test the working-with-agent SessionStart hook:
#   1. it prints valid SessionStart JSON that carries core.md (plus the right Herdr part);
#   2. it opens no network connection and writes no file (Linux: every system call is recorded with strace).
# The audit is checked against a deliberately bad command first, so a broken audit cannot pass silently.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
hook="$root/plugins/working-with-agent/hooks/session-start.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

# ---------- 1. output ----------
check_output() { # $1 case name, $2 text that must be present ("" for none), $3 text that must be absent
  python3 -c '
import json, sys
case, want, absent, core = sys.argv[1:5]
d = json.loads(sys.stdin.read())
o = d["hookSpecificOutput"]
assert o["hookEventName"] == "SessionStart", "wrong hookEventName"
ctx = o["additionalContext"]
assert core.strip() in ctx, "core.md is not in the output"
assert not want or want in ctx, "missing: " + want
assert not absent or absent not in ctx, "unexpected: " + absent
print("ok   output:", case)' "$1" "$2" "$3" "$(cat "$root/plugins/working-with-agent/core.md")"
}
env -u HC_TERMINAL_ID -u HERDR_ENV bash "$hook" | check_output "no Herdr" "" "## Herdr App" || fail "output without Herdr"
env -u HERDR_ENV HC_TERMINAL_ID=t9 bash "$hook" | check_output "Herdr App" "terminal t9" "## Terminal Herdr" || fail "output in the Herdr App"
env -u HC_TERMINAL_ID HERDR_ENV=1 bash "$hook" | check_output "terminal Herdr" "## Terminal Herdr" "## Herdr App" || fail "output in terminal Herdr"

# ---------- 2. no network, no writes ----------
if ! command -v strace >/dev/null; then
  echo "skip audit: strace not found (it runs in CI on Linux)"; exit 0
fi
audit() { # runs "$@" under strace; prints one line per network or write attempt
  : > "$tmp/trace"
  strace -f -qq -e trace=%network,%file,%desc -o "$tmp/trace" "$@" >/dev/null 2>"$tmp/strace-err" || true
  python3 - "$tmp/trace" <<'PY'
import re, sys
bad = []
for line in open(sys.argv[1]):
    if re.search(r"socket\((AF_INET|AF_INET6|PF_INET|PF_INET6)", line):
        bad.append("network: " + line.strip())
    m = re.search(r'\b(open|openat|creat)\(.*?"([^"]*)".*?(O_WRONLY|O_RDWR|O_CREAT|O_TRUNC|O_APPEND)', line)
    if m and not re.match(r"^/dev/(null|tty)$", m.group(2)):
        bad.append("write: " + line.strip())
    if re.search(r"\b(unlink|unlinkat|rename|renameat2?|mkdir|mkdirat|rmdir|symlink|symlinkat|link|linkat|truncate|chmod|fchmodat)\(", line):
        bad.append("change: " + line.strip())
print("\n".join(bad))
PY
}
# The audit must catch a bad command (a file write and a network socket)…
caught=$(audit bash -c 'echo x > "$1"; python3 -c "import socket; socket.socket()"' _ "$tmp/written")
[[ $caught == *"write:"* && $caught == *"network:"* ]] ||
  fail "the audit missed a planted write or network call (strace said: $(head -3 "$tmp/strace-err"))"
echo "ok   audit catches a planted write and a network socket"
# …and find nothing in the hook.
for envset in "-u HC_TERMINAL_ID -u HERDR_ENV" "HC_TERMINAL_ID=t9" "HERDR_ENV=1"; do
  # shellcheck disable=SC2086  # $envset is a list of env arguments on purpose
  found=$(audit env $envset bash "$hook")
  [[ -z $found ]] || fail "hook ($envset) did more than read:"$'\n'"$found"
done
echo "ok   hook opens no network connection and writes no file (3 environments)"
