# ewen-skills

[![checks](https://github.com/EwenCheung/skills/actions/workflows/checks.yml/badge.svg)](https://github.com/EwenCheung/skills/actions/workflows/checks.yml) · [Security](SECURITY.md)

One plugin that gives **Claude Code and Codex the same setup**: working rules for every session, a doctor that installs and checks everything, and hand-picked skills from Matt Pocock, Anthropic, Microsoft, Jane Street, Lauren Tan (poteto) and others.

Agents are fast, but they guess what you want, claim things work without checking, and leave a mess. This setup makes them restate your goal, prove every "works" with evidence, and keep everything they make inside your project, where you can see it.

## Install

You need Claude Code or Codex, logged in, and Node 20+.

### 1. Get the plugin

<details open>
<summary><strong>Claude Code</strong>: one line</summary>

```bash
claude plugin install ewen-skills --marketplace EwenCheung/skills
```

</details>

<details>
<summary><strong>Codex</strong>: two lines (the doctor installs the rest)</summary>

```bash
codex plugin marketplace add EwenCheung/skills
codex plugin add ewen-skills@ewen-skills
```

</details>

<details>
<summary><strong>Any other agent</strong>: our skills only</summary>

```bash
npx skills add EwenCheung/skills -g
```

Copies our own skills: no working rules, no MCP server, no third-party plugins.

</details>

### 2. Run `/check-full-setup`

Start a new session and type `/check-full-setup` (Codex: "run check-full-setup"). It shows a ✔/✘ table of both tools and fixes what's missing, one item at a time, after you say yes. Context7 asks for a browser login once; there's no token to copy.

### 3. Done

Check it: ask *"What does rule 3 of your opening setup say?"* The answer is "Be empirical".

## How it works

**Working rules, every session.** A start-up hook gives the agent the same rules in both tools. You don't type anything for this:
- you are the product owner; the agent leads the technical side;
- it restates your goal before real work, and proves every "works" or "fixed" with evidence: a command and its output, a test that went red then green, a screenshot;
- it fixes the root cause, not a patch the next agent would copy;
- the process fits the job: a question gets an answer, a deadline switches on a faster mode;
- it reports summary first, keeps `HANDOVER.md` current, and cleans up before it says done.

**You talk to one agent, the lead.** For code in a git repo, it plans, briefs workers, checks their evidence and opens the pull request; workers write the code, each in its own copy of the repo (a git worktree). Risky work (auth, payments, data, migrations) is checked by the other model family, Claude ↔ Codex, by driving the real app.

| Where you work | Workers |
|---|---|
| Claude Code | Background subagents. Nothing to install |
| Codex | No workers: Codex builds on a branch itself, and uses subagents for research and reviews |
| The [Herdr App](https://herdr.dev) (optional) | You watch every worker, Claude or Codex, in its own tab. Install it if you like to see the work happen |

**Everything stays in your project**, where you can see it (git ignores the first three):

| Folder | What's in it |
|---|---|
| `.work/` | Temporary files, one folder per task: briefs, screenshots, logs, raw research |
| `.claude/worktrees/`, `.codex/worktrees/` | The workers' copies of the repo, each on its own branch |
| `.agents/skills/` | Skills for this project only, such as its verify skill |
| `AGENTS.md`, `HANDOVER.md` | What the project is; where the work stands now |

**Calling a skill:** Claude Code: type `/` and the name. Codex: type `$` and the name, or just say what you want. Most skills start by themselves when the task fits (*auto* below). A few only you can start; the agent tells you the exact command when it's time.

## A typical day

Matt Pocock's skills are the main chain: idea → spec → tickets → build → PR.

| You want to | Use |
|---|---|
| Start a project | `/setup-a-project`: asks about git and GitHub, writes what the project is into AGENTS.md, starts HANDOVER.md. Then `/setup-matt-pocock-skills` picks where tickets live |
| Sharpen an idea | `/grill-me` (`/grill-with-docs` in a code repo) |
| Plan a feature | `/to-spec` → `/to-tickets`; the lead builds it, one worker per ticket (Codex: `$implement-spec`) |
| Build it test-first | `tdd`, then `code-review` *(auto)* |
| Fix a hard bug | `diagnosing-bugs` *(auto)* |
| Prove the app works | the project's verify skill drives the app like a user and keeps evidence. Make it once with `/create-verification-skill` |
| Design a UI | `ui-design` *(auto)*: picks `prototype`, `frontend-design` or `browser-tools` and shows screenshots |
| Run work in parallel, or get a cross-check | `orchestration` *(auto)* |
| Hand a Claude session to Codex | `/codex:transfer` (Claude only) |
| Learn something properly | `/socratic-tutor`: "teach me…" |
| Something seems broken | `/check-full-setup` |

## What's inside

| Plugin | What you get |
|---|---|
| `ewen-skills` | **The one to install.** The working rules (a start-up hook), our skills, the Context7 MCP server, and every plugin below |
| `mattpocock-skills` | [Matt Pocock's skills](https://github.com/mattpocock/skills): grill-me, to-spec, to-tickets, tdd, diagnosing-bugs, research, code-review, triage, prototype… |
| `herdr` | The [Herdr](https://herdr.dev) skill, for terminal Herdr |
| `ponytail` | [ponytail](https://github.com/DietrichGebert/ponytail): the simplest code that works, plus audit and review |
| `frontend-design` | Anthropic's skill for distinctive UI |
| `playwright-cli` | Microsoft's [Playwright CLI](https://github.com/microsoft/playwright-cli) skill: browser checks with few tokens |
| `socratic-tutor` | [Jane Street's](https://github.com/janestreet/agent_skills) tutoring skill |
| `pstack-verify` | From Lauren Tan's [pstack](https://github.com/cursor/plugins/tree/main/pstack): `create-verification-skill` and `maintain-verification-skill` |
| `codex` | OpenAI's [Codex plugin for Claude Code](https://github.com/openai/codex-plugin-cc), for `/codex:transfer`. Claude only |

Every plugin works in both tools except `codex`. Third-party plugins come at a pinned, reviewed commit: upstream changes reach you only after a review ([SECURITY.md](SECURITY.md)).

**Our skills:** `check-full-setup` (doctor and installer), `setup-a-project`, `orchestration` (workers, cross-checks, building a spec), `ui-design`, `browser-tools` (which browser tool when: `playwright-cli` for checks and logged-in runs, each app's own browser to watch, Computer Use outside the browser).

**MCP server:** Context7, current library docs. Log in once per tool, in the browser.

## Already have a setup?

We only add our parts. On a clash (a skill with the same name, your own Context7 server) **yours wins**: the doctor switches ours off. One exception: a Context7 token in plain text in a config file is a leak, so the doctor offers the browser login instead.

## Update

`/check-full-setup` tells you when a newer version exists.

```bash
# Claude Code
claude plugin marketplace update ewen-skills
claude plugin update <plugin>@ewen-skills   # each plugin the doctor lists

# Codex
codex plugin marketplace upgrade ewen-skills
```

Restart afterwards. In Codex, approve the hook again: Codex asks after every update. A plugin we dropped stays installed until you remove it; the doctor lists it and gives the command.

## Troubleshooting

| Problem | Fix |
|---|---|
| `Plugin "<x>" not found` | Update the marketplace (above), then try again |
| Codex ignores the working rules | The hook isn't approved yet: run `codex` and approve it, or type `/hooks` |
| Context7 asks to log in | Claude: `/mcp` → `plugin:ewen-skills:context7` → Authenticate. Codex: `codex mcp login context7` |
| No browser for Playwright | `/check-full-setup` installs it, or `playwright-cli install-browser chromium` |
| A skill shows up twice | You have it from another source too; `/check-full-setup` names both |
| Claude bills the API instead of your plan | `ANTHROPIC_API_KEY` is set in your shell; remove it |

<details>
<summary><strong>Set it up by hand</strong></summary>

What the install line and `/check-full-setup` do, as commands. The doctor runs the same ones, after you say yes ([fixes.md](plugins/ewen-skills/skills/check-full-setup/references/fixes.md)).

1. **Tools:** git, GitHub CLI, Node 20+, Python 3 (`brew install git gh node python`, or `apt-get install git gh nodejs npm python3`); `gh auth login`; `npm install -g @playwright/cli@0.1.25`; `playwright-cli install-browser chromium`.
2. **Claude Code:**
   ```bash
   claude plugin marketplace add EwenCheung/skills
   for p in ewen-skills mattpocock-skills herdr ponytail frontend-design playwright-cli socratic-tutor pstack-verify codex; do claude plugin install "$p@ewen-skills"; done
   ```
3. **Codex:**
   ```bash
   codex plugin marketplace add EwenCheung/skills
   for p in ewen-skills mattpocock-skills herdr ponytail frontend-design playwright-cli socratic-tutor pstack-verify; do codex plugin add "$p@ewen-skills"; done
   ```
   Set `hooks = true` under `[features]` in `~/.codex/config.toml`, start `codex`, choose **Review hooks** and approve the `ewen-skills` hook.
4. **Context7:** Claude: `/mcp` → `plugin:ewen-skills:context7` → Authenticate. Codex: `codex mcp login context7`. Your own Context7 server instead? Claude: add `{"serverUrl": "https://mcp.context7.com/mcp/oauth"}` to `deniedMcpServers` in `~/.claude/settings.json`. Codex: a server of yours named `context7` already replaces ours.
5. **Herdr App** (optional): install it from [herdr.dev](https://herdr.dev), then `herdr integration install claude` and `herdr integration install codex`.
6. **Mark it done:** `mkdir -p ~/.config/ewen-skills && touch ~/.config/ewen-skills/setup-ok`. Until this file exists, the agent reminds you to run `/check-full-setup`.

</details>

<details>
<summary><strong>For maintainers</strong></summary>

```
.claude-plugin/marketplace.json   # the catalog, read by Claude Code and Codex
plugins/ewen-skills/              # our one plugin: core.md (the working rules), hooks/, .mcp.json, skills/, evals/
tests/                            # policy.py, test-hook.sh, test-check.sh, e2e/ (Docker)
docs/adr/                         # decisions;  docs/security/: third-party reviews
HANDOVER.md                       # where the work stands now
.agents/skills/ewen-skills-maintainer   # how to change this repo (for agents)
```

- **Two kinds of skills.** Workflow skills (core.md, Matt Pocock's chain, `setup-a-project`, `orchestration`, `check-full-setup`) change only when Ewen specifies how. Add-on skills (design, browser, teaching…) keep growing.
- **Change a skill** with Anthropic's `skill-creator` (`claude plugin install skill-creator@claude-plugins-official`), test cases in its `evals/`, and raise `version` in `plugins/ewen-skills/.claude-plugin/plugin.json`: Claude ignores a change without a new version.
- **Both tools:** everything ships to Claude and Codex; `codex` is the one approved exception.
- **CI checks** every PR: pins reviewed, hooks named, model names only in `orchestration`'s model table, every skill command we name exists at its pin, no secrets. Run it locally: `claude plugin validate . && python3 tests/policy.py && bash tests/test-hook.sh && bash tests/test-check.sh`.
- **Test a branch:** `claude plugin marketplace add EwenCheung/skills#<branch>` or `codex plugin marketplace add EwenCheung/skills --ref <branch>`.

</details>
