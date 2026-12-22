# 0004. MCP servers: only Playwright and Context7, set up by the doctor, token in Keychain

Date: 2026-12-07 · Status: superseded by [0006](0006-one-line-install.md); the Playwright server dropped by [0012](0012-slim-down.md)

## Context
Codex had 7 user-added MCP servers (context7, playwright, deepwiki, ddg, exa, excel, chrome-devtools), some with tokens in plain text in `~/.codex/config.toml`.

## Decision
- Keep **playwright** (UI tests in a real browser) and **context7** (current library docs). Drop deepwiki (context7 and `gh` cover it), ddg and exa (built-in web search), excel (no use) and chrome-devtools (overlaps Playwright).
- MCP servers are **not** bundled in plugins. `check-full-setup` checks them and adds them with `claude mcp add -s user` / `codex mcp add`.
- The Context7 token lives in the macOS Keychain. `~/.zshrc` loads it into `CONTEXT7_API_KEY`. Claude passes its environment to MCP servers; Codex needs `env_vars = ["CONTEXT7_API_KEY"]`. No token in any config file.
- Never run `codex mcp list` / `claude mcp list` raw in an agent session: they print server arguments, which can hold tokens.

## Why
Ewen's choice (simpler, user-owned tokens). Two servers cover the real needs. Tokens in config files and transcripts are leaks: one happened in this session.

## Links
Context7 reads `CONTEXT7_API_KEY` (upstash/context7 `packages/mcp/src/index.ts`) · https://context7.com/dashboard
