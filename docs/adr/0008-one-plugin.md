# 0008. One plugin of ours: ewen-skills

Date: 2026-12-08 · Status: retirement handling superseded by [0016](0016-setup-modes.md) · Partly supersedes [0006](0006-one-line-install.md) (the entry plugin `ewen-setup`) and [0003](0003-one-marketplace-for-claude-and-codex.md) (two plugins of ours)

## Context
We shipped three plugins of our own over time: `check-full-setup`, then `ewen-setup` (the entry plugin) and `working-with-agent` (the opening setup and our skills). Ewen: "i only want everything in one plugin which is my ewen skills". Splitting brought no benefit to users, who always need all of it, and cost a version bump, a catalog entry and doctor entries per plugin.

## Decision
- **One plugin, `ewen-skills`** (`plugins/ewen-skills/`): the opening setup (core.md and its hook), every skill of ours, `.mcp.json`, and `dependencies` on every third-party plugin. Users install only this one: `claude plugin install ewen-skills --marketplace EwenCheung/skills`, or two lines in Codex.
- `ewen-setup`, `working-with-agent` and `check-full-setup` are **retired plugins**: the doctor lists them as leftovers in both tools and offers to remove them (`RETIRED` in `check.sh`).
- `tests/policy.py` requires our only plugin to be `ewen-skills`, and every skill of ours to be reachable from core.md (directly or through a router skill), described in SECURITY.md and covered by evals.

## Consequences
- One version to raise, one hook to approve in Codex (its key changes, so Codex asks once after the update).
- The plugin rename means existing users run the install line once more; README "Update" says so.
