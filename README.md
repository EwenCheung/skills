# ewen-skills

[![checks](https://github.com/EwenCheung/skills/actions/workflows/checks.yml/badge.svg)](https://github.com/EwenCheung/skills/actions/workflows/checks.yml) · [Security](SECURITY.md)

Build a project with Claude Code or Codex, or bring one skill into work you already do. Install once. Choose what you want to do each time you open a project.

| Start here | What you get |
|---|---|
| [Build a project](#build-a-project) | Go from an empty folder or an existing repo to a tested change. Stay local or use GitHub. |
| [Explore capabilities](#explore-capabilities) | Try design, architecture, testing or tutoring with a single request. Keep your current workflow. |

## Install

Choose **one** signed-in CLI. Have Git and Node 20+ available. The setup check uses Python 3 (3.11+ for Codex configuration). GitHub, browser testing and the Herdr App are optional.

**Where to type** — Run the shell blocks in Terminal. Enter slash commands, plugin-qualified names starting with `$` and example requests in your agent's chat. Pick just one tool below.

**Already used ewen-skills in Codex?** [Check your installation first](#existing-codex-install). This includes older installs named `working-with-agent` or `check-full-setup`. If you already use the Claude bundle, go to [Update](#update).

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

### 2. Check your setup

Open a fresh **agent chat** (run `claude` or `codex` in Terminal). In Codex, review the session hook when prompted or open `/hooks`. Only you can approve it. Then run the command for your tool.

| Claude Code | Codex |
|---|---|
| `/check-full-setup` | `$ewen-skills:check-full-setup` |

The check (the “doctor”) shows what is missing and asks before making changes. Claude Code installs the bundle in one step. A new Codex install needs your OK to add seven companion plugins. An upgrade may need fewer. For Context7 library docs, sign in through the browser when prompted. Never paste a key. Restart after changes, approve any new hooks you trust and repeat the check. You can leave GitHub and Playwright for later.

**Ready to build** — Ask the check to show the enabled plugins. Check the total for this marketplace in your tool, **Claude Code (9)** or **Codex (8)**. The list should include `ewen-skills` version `0.6.1`. Resolve missing plugins, incomplete checks and old opening rules before continuing. A pending Context7 login affects library docs.

### 3. Try one task

In a fresh session ask *“Summarize the working rules that loaded and suggest a first task for this folder. Don’t change files yet.”* Expect the **Working with the user** rules and a next step. If the rules are missing, see [Troubleshooting](#troubleshooting). To prove the setup can deliver something, try the short project below.

## Build a project

Open an empty folder in Terminal and start `claude` or `codex` there. Use the **agent chat** for the steps below. In an existing project, name the change you want and tell the agent what to preserve.

1. Run `/setup-a-project` in Claude Code or `$ewen-skills:setup-a-project` in Codex. Add this request to the same message.

   > Make a shopping list for me. Keep it local with Git. I want to add an item, check it off and still see it checked after refreshing. Use a single HTML page with no login. Set up the project files, then build and test it.

2. Review the proposed setup. Expect `AGENTS.md` with the goal, `CLAUDE.md` pointing to it and `HANDOVER.md` with progress. Local Git needs no GitHub account or pull request.
3. Open the page at the address the agent gives you. Add *Milk*, check it off, refresh and confirm the checkmark stays. Ask the agent for its own test evidence.
4. Start a new session in that folder and ask *“Read the handover. What works and what should I do next?”*

### For larger features

Configure tracking once per project. Choose local Markdown for solo work or GitHub Issues for a shared GitHub repo. Use the full Codex names when typing or pasting.

| Step | Claude Code | Codex | Result |
|---|---|---|---|
| Choose a tracker | `/setup-matt-pocock-skills` | `$mattpocock-skills:setup-matt-pocock-skills` | A place to keep specs and tickets |
| Clarify the idea | `/grill-with-docs` | `$mattpocock-skills:grill-with-docs` | Decisions and open questions |
| Agree on scope | `/to-spec` | `$mattpocock-skills:to-spec` | A written spec |
| Plan delivery | `/to-tickets` | `$mattpocock-skills:to-tickets` | Small testable tasks and dependencies |
| Build | Say “Build the approved tickets” | Same request | Tested changes and either a local handover or a PR |

## Explore capabilities

Try these in your current project. You can skip project setup. The bundle installs the skills together. Pick what to use by asking for a result.

| When | Try this | Look for |
|---|---|---|
| UI design | “Show me two ways to lay out this form on a phone before changing it.” | Comparable prototypes and screenshots |
| Architecture | “Which boundary would make this module easier to test? Show me one example.” | An example using your code and its trade-offs |
| Test-driven development | “Add blank-item validation test-first.” | A failing test, the fix and a passing run |
| Browser verification | “Add Milk, check it off and reload. Show me what survived.” | A browser check and evidence. Install Playwright when needed |
| Debugging | “Find out why the list disappears on refresh.” | A reproduction and a regression test |
| Learning | “Teach me how browser storage works by asking me questions.” | A diagnostic question and practice at your level |

For a reusable project check, run `/create-verification-skill` or `$pstack-verify:create-verification-skill` in Codex. For a tutoring session, use `/socratic-tutor` or `$socratic-tutor:socratic-tutor` in Codex.

## How it works

**Working rules, every session.** A start-up hook gives the agent the same rules in both tools. You don't type anything for this:
- you are the product owner; the agent leads the technical side;
- it restates your goal before real work, and proves every "works" or "fixed" with evidence: a command and its output, a test that went red then green, a screenshot;
- it fixes the root cause, not a patch the next agent would copy;
- when you give a deadline, the agent runs a main-path smoke test in place of full test-first development and routine review. Risky changes still need independent verification. You decide when to merge the PR, even under a deadline.
- it reports summary first, keeps `HANDOVER.md` current, and cleans up before it says done.

**You talk to one agent, the lead.** For code in a git repo, it plans and checks the work. When workers can use separate copies of the repo (Git worktrees), each builds in its own copy. Risky work (auth, payments, data, migrations) is checked by the other model family, Claude ↔ Codex, by driving the real app. If the second tool is unavailable, a fresh session checks the work and reports the fallback.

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

We only add our parts. Duplicate skills stay installed. In Codex the check compares your personal skills with this marketplace only. The check lists conflicts so you can choose, with your personal skill preferred. If you have your own Context7 server, the doctor offers to switch ours off. One exception: a Context7 token in plain text in a config file is a leak, so the doctor offers the browser login instead.

### Existing Codex install

In **Terminal**, check which marketplace you have.

```bash
codex plugin marketplace list
```

- No `ewen-skills` row? Use the [two Codex install lines](#1-get-the-plugin).
- If you use a fork or a custom checkout, keep it and follow its maintainer’s instructions.
- For the standard GitHub install, check the branch in **Terminal**. If your row shows a different folder, use that folder after `-C`.

```bash
git -C "${CODEX_HOME:-$HOME/.codex}/.tmp/marketplaces/ewen-skills" branch --show-current
```

**On `main`** — Go to [Update](#update). If you only registered the marketplace, also run `codex plugin add ewen-skills@ewen-skills` after the update.

**On `feat/project-1-marketplace`** — A regular upgrade stays on that old branch. For this repository only, run the block below in **Terminal** to replace the marketplace registration with the default branch. Installed plugins stay in place. If the download fails after removal, retry the two install lines in step 1. For any other branch or an empty result, confirm the source before changing it.

```bash
codex plugin marketplace remove ewen-skills &&
codex plugin marketplace add EwenCheung/skills &&
codex plugin add ewen-skills@ewen-skills
```

Run the branch check again. Expect `main`. Continue to [step 2](#2-check-your-setup). Review removal of `working-with-agent`, the standalone `check-full-setup` and `superpowers-picks` if listed. Old hooks can keep loading until you remove their plugins and restart. Keep any personal skills.

## Update

The [setup check](#2-check-your-setup) reports available updates. If you installed from an older Codex branch, [check the branch first](#existing-codex-install). For a regular update, run only your tool’s block in **Terminal**.

**Claude Code**

```bash
claude plugin marketplace update ewen-skills
claude plugin update ewen-skills@ewen-skills
```

Repeat the second command with each companion name the check lists in place of the first `ewen-skills`.

**Codex**

```bash
codex plugin marketplace upgrade ewen-skills
```

Restart and [repeat the setup check](#2-check-your-setup). In Codex, approve the hook again. Codex asks after every update. A plugin we dropped stays installed until you remove it; the doctor lists it and gives the command.

## Troubleshooting

| Problem | Fix |
|---|---|
| Codex reports a different source or cannot find `ewen-skills` | [Check the installed branch](#existing-codex-install) before retrying. Upgrading a pinned branch keeps the pin |
| Plugin inventory unavailable or timed out | Ask the agent to repeat the check. If it still fails, check `codex plugin list --marketplace ewen-skills` in Terminal. An incomplete check cannot tell which plugins are missing |
| Claude cannot find a plugin | [Update the marketplace](#update) and retry |
| Codex ignores the working rules | The hook isn't approved yet: run `codex` and approve it, or type `/hooks` |
| Context7 asks to log in | Claude: `/mcp` → `plugin:ewen-skills:context7` → Authenticate. Codex: `codex mcp login context7` |
| No browser for Playwright | `/check-full-setup` installs it, or `playwright-cli install-browser chromium` |
| A skill shows up twice | You have it from another source too; `/check-full-setup` names both |
| Claude bills the API instead of your plan | `ANTHROPIC_API_KEY` is set in your shell; remove it |

<details>
<summary><strong>Set it up by hand</strong></summary>

What the install line and `/check-full-setup` do, as commands. The doctor runs the same ones, after you say yes ([fixes.md](plugins/ewen-skills/skills/check-full-setup/references/fixes.md)).

1. **Tools:** Git, Node 20+ and Python 3.11+. For GitHub, install gh and run `gh auth login`. For browser checks run `npm install -g @playwright/cli@0.1.25` and `playwright-cli install-browser chromium`.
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
