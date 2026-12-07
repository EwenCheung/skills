# EwenCheung/skills

[![checks](https://github.com/EwenCheung/skills/actions/workflows/checks.yml/badge.svg)](https://github.com/EwenCheung/skills/actions/workflows/checks.yml) · [Security](SECURITY.md)

Ewen's whole agent setup as **one plugin marketplace for both Claude Code and Codex**.
Both tools read the same catalog (`.claude-plugin/marketplace.json`), so one repo keeps them in sync.
After the first plugin, the `check-full-setup` skill checks everything (plugins, MCP servers, tokens, git, Codex, Herdr) and installs what is missing.

Marketplace name: **`ewen-skills`** · Repo: `EwenCheung/skills`

**What runs on your machine:** one start-up hook of ours (reads one file, no network, no writes), the doctor script (only when you run it), and the hooks of two third-party plugins (ponytail, codex), each pinned to a commit we reviewed. Every pull request is checked automatically. [SECURITY.md](SECURITY.md) lists what each part reads, writes and sends, and how to report a problem privately.

## What gets installed

| Plugin | What it does | Claude Code | Codex |
|---|---|:-:|:-:|
| `check-full-setup` | Doctor and installer. Checks the whole setup, shows a ✔/✘ table, fixes after you say yes | ✔ | ✔ |
| `working-with-agent` | Opening setup injected at every session start (roles, stance, reporting, triage, cleanup, skill lookup table), plus the `herdr-orchestration` skill | ✔ | ✔ |
| `mattpocock-skills` | [mattpocock/skills](https://github.com/mattpocock/skills): grilling, tdd, to-spec / to-tickets / implement-spec, diagnosing-bugs, research, code-review | ✔ | ✔ |
| `superpowers-picks` | 2 skills from [obra/superpowers](https://github.com/obra/superpowers): verification-before-completion, receiving-code-review (no superpowers hooks) | ✔ | ✔ |
| `herdr` | The official [Herdr](https://herdr.dev) skill for terminal Herdr | ✔ | ✔ |
| `ponytail` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail): simplest code that works (has its own always-on hook) | ✔ | ✔ |
| `frontend-design` | Anthropic's frontend design skill | ✔ | – |
| `codex` | OpenAI's [Codex plugin for Claude Code](https://github.com/openai/codex-plugin-cc): `/codex:review`, `/codex:adversarial-review`, `/codex:transfer` | ✔ | – |

MCP servers are **not** inside the plugins (they need your own token). `check-full-setup` adds them for you:

| MCP server | Why |
|---|---|
| playwright | Drive a real browser to test UI |
| context7 | Current, version-specific library docs. Needs a free token from [context7.com](https://context7.com/dashboard) |

## Before you start

You need, on macOS:

| Tool | Check | Install |
|---|---|---|
| Homebrew | `brew --version` | https://brew.sh |
| git, gh (logged in) | `gh auth status` | `brew install git gh`, then `gh auth login` |
| Node + npx, Python 3 | `npx --version`, `python3 --version` | `brew install node python` |
| Claude Code | `claude --version` | https://code.claude.com/docs/en/setup |
| Codex CLI (one install only) | `which -a codex` shows one path | `brew install codex` |
| Herdr App (for multi-agent work) | `hc --help` | https://herdr.dev |

## Install (fresh setup)

### Step 0 (optional): factory reset

Only if you want to start clean. The script removes the global plugins, skills and MCP servers you added in both tools, and keeps logins, settings, history and the Herdr hooks.

```bash
git clone https://github.com/EwenCheung/skills.git ~/Documents/GitHub/skills
cd ~/Documents/GitHub/skills
scripts/reset-agents.sh            # dry run: lists what would be removed
scripts/reset-agents.sh --apply    # really remove it
```

> **Warning:** this also removes MCP servers, including a Context7 server whose token is written in `~/.codex/config.toml`. If you want to keep that token, put it in the Keychain first (Step 3); otherwise make a new one on the Context7 dashboard.

### Step 1: Claude Code

```bash
claude plugin marketplace add EwenCheung/skills
for p in check-full-setup working-with-agent mattpocock-skills superpowers-picks herdr ponytail frontend-design codex; do
  claude plugin install "$p@ewen-skills"
done
```

Inside a Claude Code session the same works as `/plugin marketplace add EwenCheung/skills` and `/plugin install <name>@ewen-skills`.
Ponytail prints "4 userConfig options not yet set": they are optional (task board, webhook). Change them any time with `/plugin configure ponytail@ewen-skills`.

### Step 2: Codex

```bash
codex plugin marketplace add EwenCheung/skills
for p in check-full-setup working-with-agent mattpocock-skills superpowers-picks herdr ponytail; do
  codex plugin add "$p@ewen-skills"
done
```

`frontend-design` and `codex` are Claude-only, so they are left out here.

### Step 3: Context7 token in the macOS Keychain

The token never goes into a config file. It lives in the Keychain, and your shell loads it into `CONTEXT7_API_KEY`.

```bash
# 1. store the token (it asks for it twice; paste the token from context7.com/dashboard)
security add-generic-password -U -s context7-api-key -a "$USER" -w

# 2. load it in every new shell
echo 'export CONTEXT7_API_KEY="$(security find-generic-password -s context7-api-key -a "$USER" -w 2>/dev/null)"' >> ~/.zshrc
```

Then **open a new terminal**, so `CONTEXT7_API_KEY` is set.

### Step 4: MCP servers

```bash
# Claude Code (user scope = all projects). Claude passes its environment on, so context7 gets the token.
claude mcp add -s user playwright -- npx @playwright/mcp@latest
claude mcp add -s user context7 -- npx -y @upstash/context7-mcp

# Codex
codex mcp add playwright -- npx @playwright/mcp@latest
cat >> ~/.codex/config.toml <<'EOF'

[mcp_servers.context7]
command = "npx"
args = ["-y", "@upstash/context7-mcp"]
env_vars = ["CONTEXT7_API_KEY"]
EOF
```

Codex only passes the environment variables listed in `env_vars` to an MCP server, which is why context7 is added by hand there.
If Playwright says the browser is missing: `npx playwright install chromium`.

### Step 5: approve the start-up hook in Codex

Claude Code runs plugin hooks straight away. Codex asks a person to approve each new hook first.

1. Run `codex` (interactive, in any folder).
2. On the **"Hooks need review"** screen choose **Review hooks** and approve the `working-with-agent` SessionStart hook. (Later, `/hooks` inside Codex shows them again.)

### Step 6: restart and check

1. Quit and restart Claude Code and Codex (new terminal tabs).
2. In Claude Code run **`/check-full-setup`**. Everything should be ✔. If something is ✘, it shows the fix and asks before running it.
3. Quick test that the opening setup is active: in a new Claude Code **and** Codex session ask *"What does rule 5 of your opening setup say?"* They should answer with the triage rule (apply now / backlog to `IDEAS.md` / hand to a worker / stop).

You can also run the check script directly, without an agent:

```bash
bash ~/Documents/GitHub/skills/plugins/check-full-setup/skills/check-full-setup/scripts/check.sh
```

### Shortcut

After Step 1's first command plus `claude plugin install check-full-setup@ewen-skills`, you can let the doctor do Steps 1–4 for you: run `/check-full-setup` in Claude Code and answer yes/no. You still type the token into the Keychain prompt yourself (Step 3) and approve the Codex hook yourself (Step 5).

## Update

```bash
# Claude Code
claude plugin marketplace update ewen-skills
claude plugin update <name>@ewen-skills        # per plugin

# Codex
codex plugin marketplace upgrade ewen-skills   # if a plugin still shows the old version: codex plugin add <name>@ewen-skills
```

Or ask Claude Code to "update my setup": `check-full-setup` runs both and re-checks.

**In Codex, approve the hooks again after every update.** Codex resets the approval when a plugin changes: run `codex`, and on "Hooks need review" choose **Review hooks**. Until then the opening setup doesn't load in Codex. Claude Code runs the updated hooks without asking.

An update brings our latest plugins and the third-party plugins **at their pinned commits**. Third-party code moves only after a review: see [Pinned third-party plugins](#pinned-third-party-plugins).

## Install from a branch (before a PR is merged)

```bash
claude plugin marketplace add EwenCheung/skills#<branch>
codex plugin marketplace add EwenCheung/skills --ref <branch>
```

Or from a local clone: `claude plugin marketplace add ./` and `codex plugin marketplace add "$PWD"`.

## Troubleshooting

| Problem | Fix |
|---|---|
| `Plugin "<x>" not found` | `claude plugin marketplace update ewen-skills` (or `codex plugin marketplace upgrade ewen-skills`) and try again |
| Codex ignores the opening setup | The hook isn't approved (Codex asks again after every update): run `codex` and approve it, or use `/hooks` |
| context7 doesn't connect | `CONTEXT7_API_KEY` isn't set in the shell that started the agent. Open a new terminal; check with `[ -n "$CONTEXT7_API_KEY" ] && echo set` |
| A skill shows up twice | The same skill is also a personal skill in `~/.claude/skills` or `~/.agents/skills`. Remove the personal copy (`check-full-setup` finds these) |
| Claude bills the API instead of your plan | `ANTHROPIC_API_KEY` is set in your shell; remove it |

## Repo layout (for maintaining it)

```
.claude-plugin/marketplace.json        # the catalog, read by Claude Code and Codex
plugins/
  check-full-setup/                    # doctor: skills/check-full-setup/{SKILL.md, scripts/check.sh, references/fixes.md, evals/}
  working-with-agent/                  # core.md (opening setup), hooks/ (SessionStart), skills/herdr-orchestration/
scripts/reset-agents.sh                # factory reset for both tools
scripts/upstream-watch.py              # lists upstream changes to the pinned third-party plugins
tests/                                 # policy.py, test-hook.sh, test-check.sh (+ fixtures/)
.github/workflows/                     # checks.yml (every PR), upstream-watch.yml (monthly)
SECURITY.md                            # what runs, how it's checked, how to report a problem
docs/security/                         # third-party review record, baseline security review
docs/specs/                            # design
docs/adr/                              # decision records
research/                              # raw research notes (git-ignored)
```

- **Add or change a skill:** always with the `skill-creator` skill; put it in `plugins/<plugin>/skills/<name>/SKILL.md`.
- **Release a change:** bump `version` in that plugin's `.claude-plugin/plugin.json`. Installed copies only update when the version changes.
- **Third-party plugins** use `url` or `git-subdir` sources, each pinned with `sha` (see below). Codex does not support the `github` source type, so don't use it.
- **Before pushing**, run what CI runs: `claude plugin validate . && python3 tests/policy.py && bash tests/test-hook.sh && bash tests/test-check.sh` (the hook's system-call audit runs only on Linux, in CI).

### Pinned third-party plugins

Each third-party entry in the catalog has `"sha": "<full commit>"`. Claude Code and Codex install exactly that commit (tested for both source types), so an upstream change can't reach users unseen. To move a pin:

1. Read the monthly issue "Upstream changes to review" (or run `python3 scripts/upstream-watch.py`). Files that run code are marked ⚠.
2. Review the change: `plugin.json`, hooks and the scripts they run first. The method is in [docs/security/third-party-review.md](docs/security/third-party-review.md).
3. In one pull request: change `sha` in the catalog, update that plugin's row and notes in the review record, and bump `metadata.version`. CI fails if a pin has no review row.

Design: [docs/specs/2026-12-04-working-with-agent-design.md](docs/specs/2026-12-04-working-with-agent-design.md) · Decisions: [docs/adr/](docs/adr/)
