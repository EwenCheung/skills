# 0012. Slim down: a short core.md, fewer parts

Partly superseded by [0022](0022-project-partnership.md) for automatic handovers and idea capture.

Partly superseded by [0019](0019-user-directed-workflow.md) for startup instructions and manual command placement.

Date: 2026-12-18 · Status: accepted; the README part replaced by [0013](0013-herdr-optional.md)

## Context
Ewen wants the setup as light and simple as it can be. A review of the whole framework (2026-12-18) found weight that buys little:
- core.md was ~2,600 tokens injected into every session: 15 rules and a 27-row table, most of it lead how-to and rows for skills the agent already finds by their descriptions.
- Two places held project ideas (IDEAS.md and HANDOVER.md) and two held a handover (`/handoff` and HANDOVER.md).
- The Playwright MCP server duplicated playwright-cli, which keeps a login across steps with a named session and a profile (`-s=<task>`, `--profile`, `state-save`/`state-load`).
- superpowers-picks shipped two skills that core's rules and Matt Pocock's skills already cover; skill-creator is a maintainer tool, not a user one.
- The doctor's "start fresh" script (reset-agents.sh, 194 lines plus a restore script) served a rare case, with the most risk: it moves the user's files.
- Model names were hard-coded in 14 places; README ran to 227 lines.
- setup-a-project re-implemented Matt Pocock's `/setup-matt-pocock-skills` (issue tracker, labels, templates), so the two could drift.

## Decision
- **core.md** keeps the principles and only the skills a person must start (`disable-model-invocation` ones); the agent finds the rest by description. The lead, worker, triage and deadline-mode rules move into herdr-orchestration; the opening setup's Herdr part points the lead there. About 1,400 tokens (−45%).
- **Two kinds of skills:** workflow skills (core.md, Matt's chain, setup-a-project, herdr-orchestration, check-full-setup) change only on Ewen's spec; add-on skills keep growing. Written into core.md, the guide and the maintainer skill.
- **Ideas** go under `## Ideas` in HANDOVER.md. **HANDOVER.md is the standing handover**; the `/handoff` row is gone (the skill still works when typed, writing to `.work/`, next to a rewritten HANDOVER.md).
- **Removed:** the Playwright MCP server, superpowers-picks, skill-creator (from the user install; maintainers get it from `claude-plugins-official`), reset-agents.sh and the "keep or start fresh" question: the user's own setup simply wins on a clash. The doctor reports a removed plugin still installed as a leftover.
- **Model names** live only in herdr-orchestration's model table. **setup-a-project** hands Matt's configuration to `/setup-matt-pocock-skills`, which the user types; its CLAUDE.md edit lands in AGENTS.md through core rule 10.
- **README** is one screen; the rest is in `docs/guide.md`. (Replaced by [0013](0013-herdr-optional.md): README.md teaches everything.)
- **CI** (tests/policy.py): rule 13, model names in one place; rule 14, every `/skill` command we name exists in our skills or at a third-party plugin's pinned commit (a shallow, file-less git fetch per pin; skipped offline). Rule 11 now counts a skill reachable by its description.

## Alternatives
- Keep core.md's full table: every row is paid in every session, and the descriptions already carry the same routing.
- Keep the Playwright MCP server for long runs: playwright-cli's named sessions and profiles cover them, and one browser tool is easier to trust.
- Keep "start fresh": its job (back up and remove an old setup) is rare and done more safely by hand.

## Consequences
- Herdr optional (native subagents when Herdr is absent) is the next, separate change.
- Existing users: after updating, the doctor lists superpowers-picks and skill-creator as leftovers to remove. Codex asks to approve the changed hook again.
- Proved by test runs: the same cases, old setup against new; the regressions they found were fixed and re-run (HANDOVER.md has the numbers).
