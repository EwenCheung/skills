#!/usr/bin/env bash
# SessionStart hook (Claude Code and Codex): inject core.md plus the Herdr part for this environment.
dir=$(cd "$(dirname "$0")/.." && pwd)
text=$(cat "$dir/core.md")
if [[ -n "${HC_TERMINAL_ID:-}" ]]; then
  text+=$'\n\n'"## Herdr App
You run in the Herdr App as terminal ${HC_TERMINAL_ID}. Use \`herdr-app\` for the window (tabs, panes) and \`hc\` for terminals and agents; \`hc --help\` and \`herdr-app commands\` give the syntax. If you are the lead, read the herdr-orchestration skill before starting any worker."
elif [[ "${HERDR_ENV:-}" == 1 ]]; then
  text+=$'\n\n'"## Terminal Herdr
You run inside terminal Herdr. Use \`herdr\` commands and read the herdr skill first. Terminal Herdr does not share agents with the Herdr App."
fi
if command -v python3 >/dev/null; then
  # -I (isolated): never import from the current folder, which is the user's project.
  # A pipe, not a here-string: macOS's bash 3.2 writes here-strings to a temp file, which Codex's sandbox forbids.
  printf '%s\n' "$text" | python3 -I -c 'import json,sys; print(json.dumps({"hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": sys.stdin.read()}}))'
else
  printf '%s\n' "$text"
fi
