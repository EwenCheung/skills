#!/usr/bin/env bash
# SessionStart hook (Claude Code and Codex): load shared routing and local entry points.
set -e
dir=$(cd "$(dirname "$0")/.." && pwd)
text=$(cat "$dir/core.md" "$dir/routing.md")
text+=$'\n\n'"## Local tools
Read coding-style before writing or reviewing code. For UI appearance use ui-design. Choose browser-tools for browser evidence. Use orchestration for delivery, coordination or consequential project decisions. Use setup-a-project only for explicit setup, including existing projects. Use reporting for requested reports and handovers. Offer check-full-setup on request or for a setup blocker. Use available specialists quietly. If a skill is manual-only, do the work directly where possible or offer one relevant command. Never claim a skill ran when it did not.
Keep work local unless authorized. Preview bulk file changes before approval. Before a commit or PR, follow the Project ownership rule above, check \`git var GIT_AUTHOR_IDENT\` and \`git var GIT_COMMITTER_IDENT\`, and review the staged diff. Full checks: $dir/skills/orchestration/references/ownership.md"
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
