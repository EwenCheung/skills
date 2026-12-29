# 0006. One-line install: an entry plugin carries everything, the doctor finishes the job

Date: 2026-12-07 · Status: setup choices superseded by [0016](0016-setup-modes.md); the entry plugin is now `ewen-skills` ([0008](0008-one-plugin.md)); its Playwright MCP server dropped by [0012](0012-slim-down.md) · Supersedes [0004](0004-mcp-servers.md)

## Context
Setting up meant about 15 commands per tool, plus MCP servers added by hand and a Context7 token kept in the macOS Keychain. Ewen wants a new user to get the same setup with one line (Claude) or two (Codex), on any computer, without handing a token to an agent. Design: `docs/specs/2026-12-07-one-line-install-design.md` (in git history; removed by [0013](0013-herdr-optional.md)); spikes S1-S8 in its section 7.

## Decision
- **Entry plugin `ewen-setup`** (it replaces the `check-full-setup` plugin; the skill keeps its name). Its `dependencies` list every other plugin in the catalog, so `claude plugin install ewen-setup --marketplace EwenCheung/skills` installs everything (S2).
- **Codex: two lines, then the doctor.** Codex ignores `dependencies`, so `/check-full-setup` installs the rest after the user says yes (Ewen's pick).
- **MCP servers ship inside `ewen-setup` (`.mcp.json`).** Both tools load it. Context7 uses its hosted OAuth endpoint: the user logs in once per tool in the browser, and no token is written anywhere. Playwright MCP runs locally at an exact version (`@playwright/mcp@0.0.86`).
- **No Keychain, no token in files.** We never ask for a token. If the user pastes one into the chat, the doctor helps with an environment-variable route.
- **Keep or start fresh.** On a machine with an existing setup, the doctor asks once. "Keep": theirs wins on a clash (ours switched off with `deniedMcpServers` / `enabled = false`). "Start fresh": everything moves into `~/agent-setup-backup-<date-time>/` with a `restore.sh`; nothing is deleted.
- **Updates are reported, not applied.** Claude's `plugin update ewen-setup` doesn't update dependencies (S6), so the doctor lists each plugin to update.
- **A setup marker** (`~/.config/ewen-skills/setup-ok`) tells the opening setup to stop suggesting `/check-full-setup`.
- **New plugins:** `playwright-cli` (Microsoft) and `socratic-tutor` (Jane Street), pinned and reviewed. New skills in `working-with-agent`: `second-opinion` (with a same-tool fallback), `advisor`, `browser-tools`.

## Consequences
- A dropped plugin stays installed for existing users, so the doctor checks for leftovers (`check-full-setup` itself is the first).
- An interrupted Claude install leaves a half state; the doctor reads the plugin's `errors` and offers the missing installs.
- CI checks that the catalog, `ewen-setup`'s dependencies and the doctor's lists agree; that versions are exact; and that a changed plugin has a new version.
