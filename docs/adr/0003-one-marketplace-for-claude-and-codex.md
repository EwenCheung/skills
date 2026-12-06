# 0003. One plugin marketplace serves both Claude Code and Codex

Date: 2026-12-07 · Status: accepted

## Context
Ewen wants one place to install the whole setup in both tools and keep them in sync. Options were a plugin marketplace, or `npx skills add` (skills only, no hooks, no versions).

## Spike results (Codex 0.174.0, Claude Code 2.1.337)
- Codex reads `.claude-plugin/marketplace.json` and plugins that only have `.claude-plugin/plugin.json`. No separate Codex catalog or manifest is needed.
- Source types: Codex supports `local`, `url`, `git-subdir`, `npm`, but **not `github`**. So third-party plugins use `url` (git URL) or `git-subdir`, which Claude also supports.
- `git-subdir` + `strict: false` + `skills: [...]` loads only the listed skills in both tools.
- Codex runs a plugin's hooks only after a person approves them ("Hooks need review" screen or `/hooks`). The approval is stored as a hash in `~/.codex/config.toml`. We never write it ourselves.
- Both tools accept `hookSpecificOutput.additionalContext` from a SessionStart hook.
- A test install of all 8 (Claude) and 6 (Codex) plugins into throwaway config folders succeeded.

## Decision
One catalog, `.claude-plugin/marketplace.json` (name `ewen-skills`), for both tools. Our plugins: `check-full-setup` (doctor and installer) and `working-with-agent` (opening setup hook + herdr-orchestration). Each skill comes from exactly one install path, never also as a personal skill.

## Why
Same source and commit for both tools, so there is nothing to copy. Hooks and versions work, unlike npx skills. The double install (once per tool) is hidden behind `/check-full-setup`.

## Open
Codex's own hook behaviour (does it expand `${CLAUDE_PLUGIN_ROOT}`, does approval survive plugin updates) is confirmed only once Ewen approves the hook.
