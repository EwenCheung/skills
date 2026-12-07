# Fixes, by check ID

Each section matches an `ID` printed by `scripts/check.sh`. Show the user the command before running it.
**User runs it** means the command needs their own terminal: a login, a password prompt, or a choice only they can make. Give them the exact line and wait.

## Tools

| ID | Fix |
|---|---|
| `git`, `gh`, `node`, `npx`, `python3` | `brew install git gh node python` (Homebrew: https://brew.sh) |
| `git-identity` | User runs: `git config --global user.name "Their Name"` and `git config --global user.email "their@email"` |
| `gh-auth` | User runs: `gh auth login` (choose GitHub.com, HTTPS, browser login) |
| `python3-toml` | `brew install python` (gives Python 3.13+; macOS's own Python 3.9 cannot read TOML). Then open a new terminal and run the check again: the Codex config checks were skipped until then. |

## Plugins (Claude Code)

| ID | Fix |
|---|---|
| `installed` | Install Claude Code: https://code.claude.com/docs/en/setup |
| `marketplace` | `claude plugin marketplace add EwenCheung/skills` |
| `plugins-missing` | One step for all of them: `claude plugin install <name>@ewen-skills` for each missing name |
| `plugin:<name>` disabled | `claude plugin enable <name>@ewen-skills` |

**Update everything (Claude):** `claude plugin marketplace update ewen-skills`, then `claude plugin update <name>@ewen-skills` for each installed plugin.

## Plugins (Codex)

| ID | Fix |
|---|---|
| `installed` | `brew install codex` (or `npm install -g @openai/codex`; keep only one) |
| `binary` | Several codex installs on PATH: keep the Homebrew one. For an npm copy: `npm uninstall -g @openai/codex` (run with the node version that owns it). Re-check with `which -a codex` |
| `default-model` | In `~/.codex/config.toml`, set the top-level lines `model = "gpt-6.2-sol"` and `model_reasoning_effort = "medium"` (edit only those two lines) |
| `marketplace` | `codex plugin marketplace add EwenCheung/skills` |
| `plugins-missing` | One step: `codex plugin add <name>@ewen-skills` for each missing name |
| `plugin:<name>` disabled | `codex plugin add <name>@ewen-skills` again |

**Update everything (Codex):** `codex plugin marketplace upgrade ewen-skills`. If a plugin still shows the old version, run `codex plugin add <name>@ewen-skills` again.

## Always-on

| ID | Fix |
|---|---|
| `codex-hooks` | In `~/.codex/config.toml` under `[features]`, set `hooks = true` |
| `codex-hook-trust` | User runs `codex` (interactive, any folder). On the **"Hooks need review"** screen choose **Review hooks** and approve the `working-with-agent` SessionStart hook (or type `/hooks` inside Codex). Codex asks again after **every** plugin update (the screen says "new or changed"), also for ponytail's hooks. Codex will not run a plugin hook until a person approves it, so never write trust entries yourself |

## Duplicates

| ID | Fix |
|---|---|
| `skills` | Remove the personal copy, keep the plugin one: `rm -rf ~/.claude/skills/<name>` / `~/.codex/skills/<name>`, or `npx skills remove -g <name>` for `~/.agents/skills` |

## MCP servers

Plan: **playwright** (drive a real browser for UI tests) and **context7** (current library docs). No token goes into any config file: Context7 reads `CONTEXT7_API_KEY` from the environment.

| ID | Fix |
|---|---|
| `claude:playwright` | `claude mcp add -s user playwright -- npx @playwright/mcp@latest` |
| `claude:context7` | `claude mcp add -s user context7 -- npx -y @upstash/context7-mcp` (Claude passes its own environment to the server, so `CONTEXT7_API_KEY` reaches it) |
| `codex:playwright` | `codex mcp add playwright -- npx @playwright/mcp@latest` |
| `codex:context7` | `codex mcp remove context7` (if present), then append the block below to `~/.codex/config.toml`. Codex only passes the variables listed in `env_vars` |
| `codex:extra` | Optional: `codex mcp remove <name>` for servers the user no longer wants. Ask per server |
| not connecting | See the error without printing arguments: `claude mcp list 2>&1 \| grep -E '^(playwright\|context7):' \| sed -E 's/--api-key [^ ]+/--api-key ***/'`. For playwright: `npx playwright install chromium`. For context7: check `CONTEXT7_API_KEY` is set (below) |

```toml
[mcp_servers.context7]
command = "npx"
args = ["-y", "@upstash/context7-mcp"]
env_vars = ["CONTEXT7_API_KEY"]
```

## Secrets

The Context7 token lives in the macOS Keychain. `~/.zshrc` loads it into `CONTEXT7_API_KEY` for every new shell.

| ID | Fix |
|---|---|
| `context7-keychain` | User gets a token at https://context7.com/dashboard, then runs in their own terminal: `security add-generic-password -U -s context7-api-key -a "$USER" -w` (it asks for the token twice; it is never shown in the chat) |
| `context7-zshrc` | Append this line to `~/.zshrc`: `export CONTEXT7_API_KEY="$(security find-generic-password -s context7-api-key -a "$USER" -w 2>/dev/null)"` |
| `context7-env` | Usually fixed by the two above. The user must open a new terminal and restart Claude Code / Codex so they pick it up |
| `claude:context7` / `codex:context7` (plain text) | Remove the server (`claude mcp remove -s user context7` / `codex mcp remove context7`) and add it again the way shown under MCP servers. Keychain first, so the token is not lost |
| `anthropic-api-key` | Find where it is set: `grep -ln ANTHROPIC_API_KEY ~/.zshrc ~/.zprofile ~/.bash_profile ~/.profile 2>/dev/null` (prints file names only). Ask before removing the line |

Never print a token: no `security ... -w` on its own, no `cat`/`grep` of `~/.codex/config.toml` or `~/.claude.json`, no raw `codex mcp list` / `claude mcp list` (they show server arguments), no `echo $CONTEXT7_API_KEY`.

## Herdr

| ID | Fix |
|---|---|
| `herdr-app`, `hc` | Install the Herdr App: https://herdr.dev |
| `herdr-cli` | Optional, for terminal Herdr: https://herdr.dev |
| `hook:claude`, `hook:codex` | `herdr integration install claude` / `herdr integration install codex` |
