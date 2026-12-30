# 0011. Everything stays in the project

Partly superseded by [0022](0022-project-partnership.md) for worktree naming and private temporary data.

Date: 2026-12-18 · Status: accepted

## Context
Ewen wants what agents make for a project kept inside that project's folder, where the user can see it, never in a hidden place elsewhere. Until now, worker worktrees sat beside the project (`../<repo>-<task>`), briefs, screenshots and browser files went to the system temp folder, and raw research to `research/`. Ewen also wants skills for one project only.

## Findings (tested 2026-12-18)
- Claude Code's own `claude -w <name>` puts a worktree at `<project>/.claude/worktrees/<name>`.
- Codex's `workspace-write` sandbox refuses writes to `<project>/.codex/` and `<project>/.agents/` (its config and skills); `.claude/` and `.work/` are writable.
- A Codex worker can write in its own worktree under `.codex/worktrees/`. It can't write the project's `.work/` unless started with `-c 'sandbox_workspace_write.writable_roots=["<project>/.work"]'`. (A project under `/tmp` hides this: Codex always allows `/tmp`.)
- A Claude worker in `.claude/worktrees/<task>` writes its own worktree, but writes to the project's `.work/` are refused without `--add-dir <project>/.work`.
- Codex reads project skills from `.agents/skills/` and `.codex/skills/`; Claude from `.claude/skills/`.
- `.git/info/exclude` hides `.work/` and both worktree folders in every worktree, without changing a tracked file.
- vitest ran the tests of worktree copies inside the project even with them in `.gitignore`; TypeScript skipped them.

## Decision
- **Temporary files** (briefs, screenshots, browser files, logs, raw research): `<project>/.work/<task>/`. One folder for both tools: Codex can't write `.codex/`, and a Claude lead with Codex workers keeps everything in one place. A skill that says to write to the OS temp folder or outside the repo (Matt Pocock's `/handoff`, `/implement-spec`'s notes) writes to `.work/` too.
- **Worktrees:** `.claude/worktrees/<task>` for a Claude worker, `.codex/worktrees/<task>` for a Codex worker, so the folder shows who works there.
- **Project skills:** `.agents/skills/<name>/`, linked from `.claude/skills/<name>` (one copy, both tools), as the verify skill already was.
- Git ignores `.work/`, `.claude/worktrees/` and `.codex/worktrees/`: `setup-a-project` adds them to `.gitignore`; otherwise the lead adds them to `.git/info/exclude`.
- Workers get write access to `.work/`: Claude `--add-dir <project>/.work`, Codex the extra writable root.
- Rule 15 of core.md; herdr-orchestration, its references, browser-tools, ui-design and setup-a-project follow it.

## Consequences
- The user finds every brief, screenshot and worktree in the project; deleting the project deletes them.
- When the test count grows after the first worktree, the lead offers to exclude both worktree folders in the test runner's config.
- Outside a project, a temp folder is still fine.
