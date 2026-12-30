# 0015. The lead reviews worker changes and the user merges PRs

Partly superseded by [0022](0022-project-partnership.md) for worker commits and deadline shortcuts.

Partly superseded by [0019](0019-user-directed-workflow.md) for merge authority when explicitly delegated.

2026-12-26 · Accepted · Partly supersedes [0009](0009-workflow-v3.md) and [0013](0013-herdr-optional.md).

## Context

A coding worker must work alone. The pinned [implement skill](https://github.com/mattpocock/skills/blob/c31e1691f9d22911b0819d8bf8e4624fdf190a9f/skills/engineering/implement/SKILL.md) includes a commit and [code-review](https://github.com/mattpocock/skills/blob/c31e1691f9d22911b0819d8bf8e4624fdf190a9f/skills/engineering/code-review/SKILL.md) uses two more agents. A sandboxed Codex worker cannot write Git metadata. A deadline also used to transfer merge authority without a separate user decision.

## Decision

Start workers with a brief and a known base commit. Workers implement, test and return evidence. Claude workers commit on isolated branches. The lead reviews changes, commits sandboxed Codex work and integrates ticket branches. Without a tracker or separate reviewers the lead reviews the diff directly against project standards and the request.

A deadline reduces routine checks to a smoke test. Risky changes still need independent verification. The user retains the final PR merge. Local projects stay local.

## Alternatives

Launching the full implementation chain inside a worker would require nested delegation and Git access. The brief keeps worker permissions narrow and leaves the upstream skills available for direct use.
