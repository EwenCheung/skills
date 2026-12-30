#!/usr/bin/env bash
# SessionStart hook (Claude Code and Codex): load shared routing and local entry points.
set -e
dir=$(cd "$(dirname "$0")/.." && pwd)
text=$(cat "$dir/core.md" "$dir/routing.md")
text+=$'\n\n'"## Local tools
Read coding-style before writing or reviewing code. Name it in code and review briefs. For project implementation, coordination or a requested handoff, use orchestration and its delivery reference. Consult HANDOVER.md when continuing work. Preview bulk changes to user files and get approval before applying them. Use setup-a-project only for explicit initialization. Offer check-full-setup only on request or for a setup blocker. When CLAUDE.md imports AGENTS.md, edit AGENTS.md. Keep delivery local unless the user authorizes a remote action."
if [[ -n "${HC_TERMINAL_ID:-}" ]]; then
  text+=$'\n\n'"## Herdr App
You run in the Herdr App as terminal ${HC_TERMINAL_ID}. Use \`herdr-app\` for the window (tabs, panes) and \`hc\` for terminals and agents; \`hc --help\` and \`herdr-app commands\` give the syntax. For approved code changes in a git repo you are the lead: read the orchestration skill and its references/herdr.md before you start; use visible Herdr terminals for delegated work."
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
