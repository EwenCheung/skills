# 0014. A first project can stay local

Partly superseded by [0022](0022-project-partnership.md) for automatic setup files and mandatory setup questions.

2026-12-26 · Accepted · Partly supersedes [0009](0009-workflow-v3.md) on tracker setup and delivery. Keeps [0013](0013-herdr-optional.md) for worker isolation.

## Context

A user may want a complete project workflow or one capability. The bundle can serve both. In Codex CLI 0.174 short names in plain text failed to load manual skills. The pinned [implement-spec](https://github.com/mattpocock/skills/blob/c31e1691f9d22911b0819d8bf8e4624fdf190a9f/skills/engineering/implement-spec/SKILL.md) requires independent writing agents, while Codex without Herdr shares a checkout.

## Decision

- Keep one bundle. Show both paths at the start of README. Check the selected CLI first. Offer GitHub and browser tools when needed.
- Use plugin-qualified Codex commands. Test the actual request before generation with a loopback endpoint.
- Configure the tracker separately when needed. Local work ends in files or commits. Review history and staged paths before first publication.
- For a spec in Codex without Herdr, the lead builds sequentially. Isolated workers remain available in Claude Code and Herdr.

## Alternatives

Separate bundles would add installation choices and duplicate dependencies. Delegating writes into the same folder would risk overlapping edits. An automatic push would publish history even when the user only chose local Git.
