# 0013. Herdr is optional; README.md teaches everything

Partly superseded by [0022](0022-project-partnership.md) for tool-specific worktree names.

Partly superseded by [0019](0019-user-directed-workflow.md) for mandatory worker delegation.

Date: 2026-12-22 · Status: worker review and launch instructions superseded by [0015](0015-lead-review.md)

## Context
The lead flow (the agent coordinates, workers build in their own worktrees) needed the Herdr App: the doctor listed a missing Herdr App as ✘, and `setup-a-project` told the user to install it before there could be a lead. Ewen asked to make Herdr optional, and to keep the setup, the workflow and the file layout simple, with everything taught in README.md, like Matt Pocock's.

Tested on 2026-12-22:
- A Claude Code subagent started with worktree isolation works in `.claude/worktrees/agent-<id>`, inside the project, on its own branch, and is removed by itself when unchanged. Subagents see the installed plugins' skills.
- Codex 0.174 has subagents on by default (`spawn_agent`, 4 slots), but all of them share the lead's folder. `codex exec --worktree` puts its checkout in `~/.codex/worktrees/`, outside the project.

## Decision
- **The lead whenever workers can have their own worktree:** in Claude Code (background subagents), and in the Herdr App (Claude or Codex terminals the user watches). **Codex without Herdr** builds on a branch itself and gives subagents only read-only jobs (research, a review).
- `herdr-orchestration` becomes **`orchestration`**; the Herdr layout and launch lines move to its `references/herdr.md`. A subagent can't type `/implement`, so its brief says: test-first with `tdd`, then `code-review`, then commit.
- The doctor lists a missing Herdr App as ✔ "optional"; `setup-a-project` no longer asks for it.
- **README.md teaches everything** (install, how it works, a typical day, what's inside, update, troubleshooting; by-hand setup and maintainer notes folded in). `docs/guide.md`, `docs/manual-setup.md` and the old `docs/specs/` are removed: decisions live in the ADRs, history in git.

## Alternatives
- Keep Herdr required: an extra install that only adds a view of the workers.
- Codex workers via `codex exec --worktree`: the checkout lands outside the project, against [0011](0011-everything-stays-in-the-project.md).
- Codex subagents that build: they share one folder, so their edits collide.
- Keep a separate guide next to a short README: two places to look; Ewen wants one page.

## Consequences
- Claude Code users get the lead and workers with nothing extra to install; Herdr App users keep visible workers in both tools; Codex users without Herdr get one agent that builds, plus the other family's cross-check.
- Replaces part of [0007](0007-lead-workflow-is-always-on.md) ("without Herdr there are no workers") and part of [0012](0012-slim-down.md) (README one screen, the rest in `docs/guide.md`).
