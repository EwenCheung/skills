# 0002. Claude vs Codex: route by task type, cross-check, fall back on limits

Date: 2026-12-06 · Status: accepted; partly replaced by [0006](0006-one-line-install.md) (the `codex` plugin stays in Claude for `/codex:transfer` only) and [0009](0009-workflow-v3.md) (cross-checks are now verification runs by the other family, not reviews)

## Context
The lead agent can start workers on Claude Code or Codex CLI. Ewen wants the right tool per task, more use of Codex where it is as good (more quota), and a fallback when one runs out.

## Findings
- Benchmarks (SWE-bench Pro, Terminal-Bench 4.0, WebDev Arena) put Opus 5.5 / Fable 5.2 and GPT-6.2 Astra/Sol within error bars, except WebDev Arena, where Claude leads for UI.
- GPT-6.2 Sol costs much less per task; Codex plans give more volume.
- Neither CLI has a special exit code for usage limits; limits show as text, so detection is a text match.

## Decision
| Task | Default | Fallback |
|---|---|---|
| UI, many-file refactor, long run, research, writing | Claude | Codex |
| Bounded backend/API, tests and test-fix loops, bulk edits | Codex | Claude |
| Code review | the other family from the author | same family, fresh session |

- Quota: skip Codex above ~85% `used_percent` (from `~/.codex/sessions`); Claude workers get `CLAUDE_CODE_RETRY_WATCHDOG_MAX_USAGE_LIMIT_WAIT_MS=60000`; on a limit-message match, restart on the other CLI in the same worktree.
- Tasks go to Codex only through `hc run … codex`, never `/codex:rescue`. The Codex plugin for Claude stays for `/codex:review`, `/codex:adversarial-review` and `/codex:transfer`.

## Why
Benchmarks don't separate the two, so route by cost, quota and task fit, and use the other family as a reviewer. Nothing smarter than a lookup table until there is our own data.

## Links
https://code.claude.com/docs/en/errors · https://code.claude.com/docs/en/headless · https://learn.chatgpt.com/docs/pricing · https://arena.ai/leaderboard/code/webdev · https://llm-stats.com/blog/research/gpt-6-2-astra-sol-launch
