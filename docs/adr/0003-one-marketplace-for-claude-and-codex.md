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

## Hook naming and paths (verified 2026-12-07)
- Codex's trust screen uses the hook's `statusMessage` as its name. Without one it shows "Unnamed hook". Every hook we ship must set a `statusMessage` that says what it does.
- Codex expands `${CLAUDE_PLUGIN_ROOT}` to the installed plugin path, and shows the source plugin and exact command on the trust screen.
- Changing a hook's definition (including its `statusMessage`) makes it "new" again, so people must re-approve it. Keep hook definitions stable.

## Answered (2026-12-07)
Does approval survive a plugin update that does not change the hook definition? **No.** After the update from working-with-agent 0.1.2 to 0.1.3, where only the script changed, Codex showed "Hooks need review: 4 hooks are new or changed". That covered our hook and ponytail's three, whose catalog entry had changed because of the pin. Codex then skips those hooks until a person approves them again. The same screen says "Hooks can run outside the sandbox after you trust them". So after every update, Codex users re-approve: the README says so, and the doctor checks it from inside Codex.
