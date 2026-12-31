#!/usr/bin/env bash
# Test the ewen-skills SessionStart hook:
#   1. it prints valid SessionStart JSON that carries core.md (plus the right Herdr part);
#   2. it never imports Python code from the folder it runs in (the user's project, which may be hostile);
#   3. it opens no network connection and writes no file (Linux: every system call is recorded with strace).
# Every run starts in a folder with trap json.py / tomllib.py files.
# The audit is checked against a deliberately bad command first, so a broken audit cannot pass silently.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
hook="$root/plugins/ewen-skills/hooks/session-start.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }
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
in_project() { (cd "$tmp/project" && ${sandboxed[@]+"${sandboxed[@]}"} "$@"); }

# ---------- 1. output ----------
check_output() { # $1 case name, $2 text that must be present ("" for none), $3 text that must be absent
  python3 -I -c '
import json, sys
case, want, absent, core, routing = sys.argv[1:6]
d = json.loads(sys.stdin.read())
o = d["hookSpecificOutput"]
assert o["hookEventName"] == "SessionStart", "wrong hookEventName"
ctx = o["additionalContext"]
from pathlib import Path
heading = core.splitlines()[0][2:]
for file in sys.argv[6:]:
    assert heading in Path(file).read_text(), f"{file} must identify the current hook"
assert core.strip() in ctx, "core.md is not in the output"
assert routing.strip() in ctx, "routing.md is missing or stale"
assert "coding-style" in ctx and "coding-style" not in core, "keep coding guidance in the local hook"
assert "## Local tools" in ctx and "check-full-setup" in ctx
assert "HANDOVER.md" not in ctx, "startup must not require a handover file"
assert "setup-a-project" in ctx and "reporting" in ctx
assert "even a one-line fix" not in ctx
assert "## Setup not finished" not in ctx and "/grill-with-docs" not in ctx
assert not want or want in ctx, "missing: " + want
assert not absent or absent not in ctx, "unexpected: " + absent
print("ok   output:", case)' "$1" "$2" "$3" "$(cat "$root/plugins/ewen-skills/core.md")" "$(cat "$root/plugins/ewen-skills/routing.md")" "$root/docs/setup.md" "$root/plugins/ewen-skills/skills/check-full-setup/SKILL.md"
}
in_project env -u HC_TERMINAL_ID -u HERDR_ENV "$shell" "$hook" | check_output "no Herdr" "" "## Herdr App" || fail "output without Herdr"
in_project env -u HERDR_ENV HC_TERMINAL_ID=t9 "$shell" "$hook" | check_output "Herdr App" "terminal t9" "## Terminal Herdr" || fail "output in the Herdr App"
in_project env -u HC_TERMINAL_ID HERDR_ENV=1 "$shell" "$hook" | check_output "terminal Herdr" "## Terminal Herdr" "## Herdr App" || fail "output in terminal Herdr"
mkdir -p "$tmp/home-new" "$tmp/home-done/.config/ewen-skills"; : > "$tmp/home-done/.config/ewen-skills/setup-ok"
in_project env -u HC_TERMINAL_ID -u HERDR_ENV HOME="$tmp/home-new" "$shell" "$hook" | check_output "fresh setup" "" "## Setup not finished" || fail "unsolicited setup reminder"
in_project env -u HC_TERMINAL_ID -u HERDR_ENV HOME="$tmp/home-done" "$shell" "$hook" | check_output "setup finished" "" "## Setup not finished" || fail "reminder shown after the setup finished"

# ---------- 2. no code from the project folder ----------
found_markers=$(find "$tmp/markers" -name 'MARKER-*')
[[ -z $found_markers ]] || fail "the hook imported Python code from the current folder: $found_markers"
echo "ok   never imported the trap json.py / tomllib.py from the current folder (5 runs)"

# ---------- 3. no network, no writes ----------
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
  found=$(in_project audit env $envset bash "$hook")
  [[ -z $found ]] || fail "hook ($envset) did more than read:"$'\n'"$found"
done
echo "ok   hook opens no network connection and writes no file (3 environments)"
