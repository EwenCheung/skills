# Fixes, by check ID

Each section matches an `ID` printed by `scripts/check.sh`. Show the user the command before running it.
**User runs it** means the command needs their own terminal: a login, a browser, or a choice only they can make. Give them the exact line and wait.

## Tools

| ID | Fix |
|---|---|
| `git`, `gh`, `node`, `npx`, `python3` | Install only missing packages for the task. macOS uses `brew install` with git, node or python. Debian/Ubuntu uses `sudo apt-get install` with git, nodejs, npm or python3. Add gh only for GitHub |
| `node-version` | Node 20 or newer: `brew upgrade node`, or `nvm install 22` |
| `git-identity` | User runs: `git config user.name "Their Name"` and `git config user.email "their@email"` |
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
| `leftover:<name>` | Report only. Removal requires the [Clean Setup procedure](clean.md) |

## Plugins (Codex)

Codex doesn't install a plugin's companions, so the doctor installs each one.

| ID | Fix |
|---|---|
| `installed` | `brew install codex` (or `npm install -g @openai/codex`; keep only one) |
| `legacy-branch` | Confirm this is EwenCheung/skills. Show the [migration steps](https://github.com/EwenCheung/skills#existing-codex-install) and ask before replacing the registration. Preserve custom sources. Restart and recheck |
| `marketplace-list`, `plugin-list`, `codex:inventory` | Retry the scoped check once. If still incomplete, show which checks failed and stop dependent fixes. Check support for `codex plugin list --marketplace ewen-skills --json` without printing raw output |
| `binary` | Check `which -a codex` and the active version. An app-bundled binary can coexist with a CLI. Leave them installed unless a concrete conflict is confirmed and the user chooses a change |
| `marketplace` | `codex plugin marketplace add EwenCheung/skills` |
| `plugins-missing` | One step: `for p in <missing names>; do codex plugin add "$p@ewen-skills"; done` |
| `plugin:<name>` turned off | `codex plugin add <name>@ewen-skills` again |
| `leftover:<name>` | A retired plugin can still load from cache. Removal requires the [Clean Setup procedure](clean.md) |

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
| `skills` | Keep both copies and prefer the personal one. Show the plugin-qualified name if the user wants that copy. Never move or delete a personal skill during setup |

## MCP server (Context7 comes with ewen-skills)

| ID | Fix |
|---|---|
| `claude:context7-login` | User, inside Claude Code: `/mcp` → `plugin:ewen-skills:context7` → **Authenticate**. A browser opens; sign in to Context7 (free). No token to copy. With their own Context7, switch ours off instead (clash row): the row then goes away |
| `codex:context7-login` | User runs: `codex mcp login context7`. A browser opens; sign in |
| `claude:context7` not connecting | Check the internet connection, then log in again |
| `claude:context7-shared-url` | Keep both. A URL-wide deny rule would affect the personal server too. Explain the overlap and skip that fix |
| `claude:context7-twice` (clash) | Theirs wins: switch ours off. Add to `~/.claude/settings.json` under `"deniedMcpServers"` (merge with what's there): `{"serverUrl": "https://mcp.context7.com/mcp/oauth"}`. Restart Claude Code |
| `codex:context7-twice` (clash) | Add to `~/.codex/config.toml`: `[plugins."ewen-skills@ewen-skills".mcp_servers.context7]` with `enabled = false`. Restart Codex |

## Secrets

| ID | Fix |
|---|---|
| `claude:<server>` / `codex:<server>` (plain text) | A Context7 token is written into the config file. Context7 runs on the browser login only, so in every tool the check flags: remove that server (`claude mcp remove -s user <server>` / `codex mcp remove <server>`), then log in to ours in the browser (rows above). Have the user rotate the token at https://context7.com/dashboard, since it sat in a file |
| `anthropic-api-key` | Find where it's set: `grep -ln ANTHROPIC_API_KEY ~/.zshrc ~/.zprofile ~/.bash_profile ~/.profile 2>/dev/null` (prints file names only). Ask before removing the line |

Never print a token: no `cat`/`grep` of `~/.codex/config.toml` or `~/.claude.json`, no raw `codex mcp list` / `claude mcp list`, no `echo $CONTEXT7_API_KEY`.

## Herdr (optional)

| ID | Fix |
|---|---|
| `herdr-app`, `hc` | Part of the Herdr App: reinstall it from https://herdr.dev |
| `hook:claude`, `hook:codex` | `herdr integration install claude` / `herdr integration install codex` |
