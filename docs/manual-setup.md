# Manual setup

What `claude plugin install ewen-setup` and `/check-full-setup` do, step by step, for anyone who prefers to run each command themselves. The doctor gives the same commands, one at a time, after you say yes: see [`fixes.md`](../plugins/ewen-setup/skills/check-full-setup/references/fixes.md).

## 1. Tools

| Need | macOS | Linux (Debian/Ubuntu) |
|---|---|---|
| git, GitHub CLI, Node 20+, Python 3 | `brew install git gh node python` | `sudo apt-get install -y git gh nodejs npm python3` |
| GitHub login | `gh auth login` | same |
| Playwright CLI (the version our skill is written for) | `npm install -g @playwright/cli@0.1.25` | same |
| A browser for it | `playwright-cli install-browser chromium` | same |

## 2. Plugins

**Claude Code**
```bash
claude plugin marketplace add EwenCheung/skills
for p in ewen-setup working-with-agent mattpocock-skills superpowers-picks herdr ponytail frontend-design playwright-cli socratic-tutor codex; do
  claude plugin install "$p@ewen-skills"
done
```

**Codex** (everything except `codex`, which exists only in Claude)
```bash
codex plugin marketplace add EwenCheung/skills
for p in ewen-setup working-with-agent mattpocock-skills superpowers-picks herdr ponytail frontend-design playwright-cli socratic-tutor; do
  codex plugin add "$p@ewen-skills"
done
```

Then in `~/.codex/config.toml`, under `[features]`, set `hooks = true`. Start `codex`, choose **Review hooks** and approve the `working-with-agent` hook (Codex asks again after every update).

## 3. MCP servers

They come with `ewen-setup`. Log in to Context7 once per tool, in the browser:
- Claude Code: `/mcp` → `plugin:ewen-setup:context7` → **Authenticate**.
- Codex: `codex mcp login context7`.

Playwright MCP needs no login.

**Already have your own Context7 or Playwright server?** Switch ours off:
- Claude: in `~/.claude/settings.json`, add to `"deniedMcpServers"`: `{"serverUrl": "https://mcp.context7.com/mcp/oauth"}` and/or `{"serverCommand": ["npx", "-y", "@playwright/mcp@0.0.86"]}`.
- Codex: in `~/.codex/config.toml`, add `[plugins."ewen-setup@ewen-skills".mcp_servers.context7]` (or `.playwright`) with `enabled = false`.

## 4. Herdr (optional)

Install the [Herdr App](https://herdr.dev), then `herdr integration install claude` and `herdr integration install codex`.

## 5. Mark it done

```bash
mkdir -p ~/.config/ewen-skills && touch ~/.config/ewen-skills/setup-ok
```

Until this file exists, the opening setup reminds the agent to suggest `/check-full-setup`.

## Start fresh by hand

`bash plugins/ewen-setup/skills/check-full-setup/scripts/reset-agents.sh` shows what would move (dry run). Add `--apply` to do it: everything goes into `~/agent-setup-backup-<date-time>/`, and `restore.sh` there puts it back.
