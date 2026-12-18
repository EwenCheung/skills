# Fixes, by check ID

Each section matches an `ID` printed by `scripts/check.sh`. Show the user the command before running it.
**User runs it** means the command needs their own terminal: a login, a browser, or a choice only they can make. Give them the exact line and wait.

## Tools

| ID | Fix |
|---|---|
| `git`, `gh`, `node`, `npx`, `python3` | macOS: `brew install git gh node python` (Homebrew: https://brew.sh). Linux (Debian/Ubuntu): `sudo apt-get install -y git gh nodejs npm python3` |
| `node-version` | Node 20 or newer: `brew upgrade node`, or `nvm install 22` |
| `git-identity` | User runs: `git config --global user.name "Their Name"` and `git config --global user.email "their@email"` |
| `gh-auth` | User runs: `gh auth login` (GitHub.com, HTTPS, browser login) |
| `python3-toml` | `brew install python` (Python 3.13+; macOS's own Python 3.9 can't read TOML). Open a new terminal and check again |
| `playwright-cli` | `npm install -g @playwright/cli@0.1.25` (this exact version: it matches the playwright-cli skill we ship) |
| `playwright-browser` | `playwright-cli install-browser chromium` |

## Plugins (Claude Code)

| ID | Fix |
|---|---|
| `installed` | Install Claude Code: https://code.claude.com/docs/en/setup |
| `marketplace`, `plugins-missing` | `claude plugin install ewen-skills --marketplace EwenCheung/skills` (adds the marketplace and installs everything). If only some are missing: `claude plugin install <name>@ewen-skills` for each |
| `plugin:<name>` turned off | `claude plugin enable <name>@ewen-skills` |
| `plugin:<name>` with an error such as "Dependency … is not installed" | An install was cut off half-way (e.g. a network drop). `claude plugin install <missing name>@ewen-skills` for each name in the error |
| `leftover:<name>` | `claude plugin uninstall <name>@ewen-skills` (our skills are all inside `ewen-skills` now) |

## Plugins (Codex)

Codex doesn't install a plugin's companions, so the doctor installs each one.

| ID | Fix |
|---|---|
| `installed` | `brew install codex` (or `npm install -g @openai/codex`; keep only one) |
| `binary` | Several codex installs on PATH: keep the Homebrew one. For an npm copy: `npm uninstall -g @openai/codex` (with the Node version that owns it). Re-check with `which -a codex` |
| `default-model` | In `~/.codex/config.toml`, set the top-level lines `model = "gpt-6.2-sol"` and `model_reasoning_effort = "medium"` (edit only those two lines) |
| `marketplace` | `codex plugin marketplace add EwenCheung/skills` |
| `plugins-missing` | One step: `for p in <missing names>; do codex plugin add "$p@ewen-skills"; done` |
| `plugin:<name>` turned off | `codex plugin add <name>@ewen-skills` again |
| `leftover:<name>` | `codex plugin remove <name>@ewen-skills`. After an update, Codex stops listing a plugin that left the catalog but still loads its skills; this command still removes it |

## Updates (report only; the user decides when)

| ID | Fix |
|---|---|
| `claude:catalog` | `claude plugin marketplace update ewen-skills`, then run the check again to see which plugins have a newer version |
| `claude:<plugin>` | `claude plugin update <plugin>@ewen-skills` for each listed plugin (updating `ewen-skills` alone doesn't update the others). Restart Claude Code |
| `codex:catalog` | `codex plugin marketplace upgrade ewen-skills` (updates the plugins too). Restart Codex, then approve the hooks again (Codex asks after every update) |

## Always-on

| ID | Fix |
|---|---|
| `codex-hooks` | In `~/.codex/config.toml` under `[features]`, set `hooks = true` |
| `codex-hook-trust` | User runs `codex` (interactive, any folder). On the **"Hooks need review"** screen choose **Review hooks** and approve the `ewen-skills` SessionStart hook (or type `/hooks` inside Codex). Codex asks again after **every** plugin update, also for ponytail's hooks. Codex won't run a plugin hook until a person approves it, so never write trust entries yourself |
| `setup-marker` | Written at the end of a successful run (SKILL.md, step 6). Nothing to fix by hand |

## Duplicates

| ID | Fix |
|---|---|
| `skills` | "Keep my setup": leave it; theirs and ours both load, and the user picks. To keep only ours, move their copy away: `mv ~/.claude/skills/<name> ~/agent-setup-backup-manual/` (or `~/.codex/skills/<name>`, `~/.agents/skills/<name>`) |

## MCP servers (they come with ewen-skills)

| ID | Fix |
|---|---|
| `claude:context7-login` | User, inside Claude Code: `/mcp` → `plugin:ewen-skills:context7` → **Authenticate**. A browser opens; sign in to Context7 (free). No token to copy. With their own Context7 and "Keep my setup", switch ours off instead (clash row): the row then goes away |
| `codex:context7-login` | User runs: `codex mcp login context7`. A browser opens; sign in |
| `claude:<name>` not connecting | Context7: check the internet connection, then log in again. Playwright: `npx -y @playwright/mcp@0.0.86 --help` must work (Node 20+) |
| `claude:<name>-twice` (clash) | "Keep my setup" means theirs wins: switch ours off. Add to `~/.claude/settings.json` under `"deniedMcpServers"` (merge with what's there): `{"serverUrl": "https://mcp.context7.com/mcp/oauth"}` for Context7, `{"serverCommand": ["npx", "-y", "@playwright/mcp@0.0.86"]}` for Playwright. Restart Claude Code |
| `codex:<name>-twice` (clash) | Add to `~/.codex/config.toml`: `[plugins."ewen-skills@ewen-skills".mcp_servers.<name>]` with `enabled = false`. Restart Codex |

**API-key route for Context7** (only if the browser login can't be used, or the user pasted a key into the chat):
- The key goes into the shell profile, never into a config file. The user opens `~/.zshrc` (Linux: `~/.bashrc`) and adds `export CONTEXT7_API_KEY="<key>"`.
- If they pasted it into the chat, append that line for them; don't print the key back.
- Then add a server that reads the key from the environment:
  - Claude: `claude mcp add -s user --transport http context7-key https://mcp.context7.com/mcp --header "CONTEXT7_API_KEY: \${CONTEXT7_API_KEY}"`.
  - Codex: add `[mcp_servers.context7-key]` with `url = "https://mcp.context7.com/mcp"` and `env_http_headers = { "CONTEXT7_API_KEY" = "CONTEXT7_API_KEY" }`.
- Then switch ours off as in the clash row above.

## Secrets

| ID | Fix |
|---|---|
| `claude:<server>` / `codex:<server>` (plain text) | A Context7 token is written into the config file. Fix every tool the check flags in one go, so the old token is left nowhere, and have the user rotate it at https://context7.com/dashboard, since it sat in a file. Offer two ways, as one question: **use ours** (recommended, no token at all): remove that server (`claude mcp remove -s user <server>` / `codex mcp remove <server>`) and log in to ours in the browser (rows above); or **keep theirs**: re-add it under the same name with the API-key route above, so the key lives in the shell profile. With "Keep my setup", lead with keep theirs |
| `anthropic-api-key` | Find where it's set: `grep -ln ANTHROPIC_API_KEY ~/.zshrc ~/.zprofile ~/.bash_profile ~/.profile 2>/dev/null` (prints file names only). Ask before removing the line |

Never print a token: no `cat`/`grep` of `~/.codex/config.toml` or `~/.claude.json`, no raw `codex mcp list` / `claude mcp list`, no `echo $CONTEXT7_API_KEY`.

## Herdr

| ID | Fix |
|---|---|
| `herdr-app`, `hc` | Install the Herdr App: https://herdr.dev |
| `herdr-cli` | Optional, for terminal Herdr: https://herdr.dev |
| `hook:claude`, `hook:codex` | `herdr integration install claude` / `herdr integration install codex` |

## Start fresh, and undo it

- Dry run: `bash <this-skill-dir>/scripts/reset-agents.sh`. Apply: `... --apply`.
- Everything goes into `~/agent-setup-backup-<date-time>/`.
- Undo: `bash ~/agent-setup-backup-<date-time>/restore.sh`. It moves files back where nothing has replaced them, copies the config files back (keeping the current ones as `*.after-reset`), and re-adds the marketplaces and plugins.
