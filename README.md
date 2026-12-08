# Ewen's agent setup

[![checks](https://github.com/EwenCheung/skills/actions/workflows/checks.yml/badge.svg)](https://github.com/EwenCheung/skills/actions/workflows/checks.yml) · [Security](SECURITY.md)

One plugin marketplace that gives **Claude Code and Codex the same setup**:
- how the agent works with you;
- a doctor that installs and checks everything;
- hand-picked skills from Matt Pocock, obra/superpowers, Anthropic, Microsoft, Jane Street and others.

Install once, and both tools work the same way. Every skill is available on both sides; the one exception is named below.

Marketplace: **`ewen-skills`** · Repo: `EwenCheung/skills`

**What runs on your machine:**
- one start-up hook of ours (reads two files, no network, no writes);
- the doctor script, only when you run it;
- the hooks of two third-party plugins (ponytail, codex), pinned to commits we reviewed;
- two MCP servers: Context7 runs on Context7's servers; Playwright runs locally at a fixed version.

Every pull request is checked automatically. [SECURITY.md](SECURITY.md) lists what each part reads, writes and sends.

## Installation (30-second setup)

You need **Claude Code or Codex** (a subscription) and **Node 20+** (`npx --version`). Everything else, the setup installs or tells you how.

### 1. Get the plugins

<details open>
<summary><strong>Claude Code</strong> (one line)</summary>

```bash
claude plugin install ewen-setup --marketplace EwenCheung/skills
```

Installs every plugin and both MCP servers.

</details>

<details>
<summary><strong>Codex</strong> (two lines)</summary>

```bash
codex plugin marketplace add EwenCheung/skills
codex plugin add ewen-setup@ewen-skills
```

Codex can't install a plugin's companions by itself, so step 2 installs the rest.

</details>

<details>
<summary><strong>Skills only, any agent</strong> (last option)</summary>

```bash
npx skills add EwenCheung/skills -g
```

Copies our own skills only: no opening setup, no MCP servers, no third-party plugins.

</details>

### 2. Run `/check-full-setup`

Start a new session and run `/check-full-setup`. In Codex, ask it to "run check-full-setup". It will:

- Check the whole setup in **both** tools and show a ✔/✘ table.
- If you use the other tool too, offer to set it up there as well.
- Install what's missing (plugins, the Playwright CLI and browser, git and GitHub CLI), **one item at a time, after you say yes**.
- Ask you to log in to **Context7** once, in your browser: no token to copy.
- If you already have a setup, ask whether to **keep it** or **start fresh** (see below).
- In Codex, remind you to approve the hooks (Codex asks a person to approve each plugin hook).

### 3. Done

Start a new session and ask: *"What does rule 5 of your opening setup say?"* It should answer with the triage rule. That means the opening setup is active.

### Already have a setup?

| You want to | What happens |
|---|---|
| **Keep your setup** | We only add our parts and never change yours. If something clashes (a skill with the same name, your own Context7 or Playwright server), **yours wins**. Our copy is switched off unless you pick ours |
| **Start fresh** | The doctor lists what will go and **moves it into `~/agent-setup-backup-<date-time>/`** (nothing is deleted). Then it sets everything up as on a new machine |

## Start using it

**The opening setup runs by itself.** Every session starts with Ewen's working rules, for example:
- you are the product owner and the agent leads the technical side;
- in the Herdr App, the agent you talk to is the lead: it hands every build task to workers and doesn't build itself, in every folder;
- no flattery;
- summary first;
- the triage of new messages;
- clean up before reporting.

You don't type anything for this.

**Calling a skill:**
- **Claude Code:** type `/` and the skill name, e.g. `/grill-me`.
- **Codex:** type `$` and pick the skill, or just say what you want.

Many skills you never need to call: the agent picks them up when the task fits (marked *auto* below).

**A typical day:**

| You want to | Use |
|---|---|
| Start a new project | `/setup-a-project`: asks whether to use git and GitHub, writes what the project is into AGENTS.md, and sets up a lead tab in the Herdr App |
| Sharpen an idea or plan | `/grill-me` (or `/grill-with-docs` in a code repo) |
| Plan a feature | `/to-spec` → `/to-tickets` → `/implement-spec` |
| Build it test-first | `tdd` *(auto)* |
| Fix a hard bug | `diagnosing-bugs` *(auto)* |
| Make a UI look designed, not templated | `frontend-design` *(auto)*, then check it in a browser with `browser-tools` *(auto)* |
| Cross-check finished or risky work | `/second-opinion`: Claude asks Codex, or Codex asks Claude, in a new Herdr tab you can watch |
| Get unstuck at a hard moment | `advisor` *(auto)*: a quick question to a stronger model |
| Run several agents in parallel | `herdr-orchestration` *(auto)*, in the [Herdr App](https://herdr.dev) |
| Hand a Claude session over to Codex | `/codex:transfer` (Claude only) |
| Learn something properly | `/socratic-tutor`: "teach me…" |
| Something seems broken or missing | `/check-full-setup` |

## What's in the marketplace

| Plugin | What you get | Claude | Codex |
|---|---|:-:|:-:|
| `ewen-setup` | The entry plugin. `check-full-setup` (doctor and installer), the Context7 and Playwright MCP servers, and it pulls in every plugin below | ✔ | ✔ |
| `working-with-agent` | The opening setup (a start-up hook), plus our skills `setup-a-project`, `herdr-orchestration`, `second-opinion`, `advisor`, `browser-tools` | ✔ | ✔ |
| `mattpocock-skills` | [mattpocock/skills](https://github.com/mattpocock/skills), 27 skills: grill-me, grill-with-docs, to-spec, to-tickets, implement-spec, tdd, diagnosing-bugs, research, code-review, triage, handoff, prototype… | ✔ | ✔ |
| `superpowers-picks` | 2 skills from [obra/superpowers](https://github.com/obra/superpowers): verification-before-completion, receiving-code-review | ✔ | ✔ |
| `herdr` | The official [Herdr](https://herdr.dev) skill for terminal Herdr | ✔ | ✔ |
| `ponytail` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail): simplest code that works, plus audit and review skills. The status bar is Claude-only | ✔ | ✔ |
| `frontend-design` | Anthropic's design skill for distinctive UI | ✔ | ✔ |
| `playwright-cli` | Microsoft's skill for the [Playwright CLI](https://github.com/microsoft/playwright-cli): quick browser checks with few tokens | ✔ | ✔ |
| `socratic-tutor` | [Jane Street's](https://github.com/janestreet/agent_skills) tutoring skill: placement, skill map, spaced review | ✔ | ✔ |
| `codex` | OpenAI's [Codex plugin for Claude Code](https://github.com/openai/codex-plugin-cc), used for `/codex:transfer`. **The one exception:** it lets Claude hand over to Codex, so it exists only in Claude | ✔ | – |

**MCP servers** (inside `ewen-setup`):

| Server | What for | Login |
|---|---|---|
| context7 | Current, version-specific library docs | Once per tool, in the browser. Runs on Context7's servers |
| playwright | Long browser test runs that keep a logged-in profile | None. Runs locally at a fixed version |

**Which browser tool when:** our `browser-tools` skill tells the agent:
- `playwright-cli` for quick checks;
- the Playwright MCP server for long runs and logins;
- each app's own built-in browser when you want to watch or use your real logins;
- Computer Use for apps outside the browser.

It always runs the browser where you can see it.

## Update

`/check-full-setup` tells you when a newer version exists. To update:

```bash
# Claude Code
claude plugin marketplace update ewen-skills
claude plugin update <plugin>@ewen-skills        # each plugin the doctor lists: updating ewen-setup alone doesn't update the others

# Codex
codex plugin marketplace upgrade ewen-skills
```

**Coming from the version before `ewen-setup`?** After the marketplace update, run the install line once more: `claude plugin install ewen-setup@ewen-skills` (Codex: `codex plugin add ewen-setup@ewen-skills`). Then `/check-full-setup` installs what's new and offers to remove the old `check-full-setup` plugin.

- **Restart afterwards.** Updates load in a new session.
- **In Codex, approve the hooks again after every update.** Codex resets hook approval when a plugin changes.
- Third-party plugins come **at their pinned, reviewed commits**. Upstream changes reach you only after a review.

## Troubleshooting

| Problem | Fix |
|---|---|
| `Plugin "<x>" not found` | `claude plugin marketplace update ewen-skills` (or `codex plugin marketplace upgrade ewen-skills`), then try again |
| Codex ignores the opening setup | The hook isn't approved yet: run `codex` and approve it, or type `/hooks` |
| Context7 asks to log in | Claude: `/mcp` → `plugin:ewen-setup:context7` → Authenticate. Codex: `codex mcp login context7` |
| No browser for Playwright | `/check-full-setup` installs it, or run `playwright-cli install-browser chromium` |
| A skill shows up twice | You also have it from another source (e.g. a personal copy, or Claude's synced `socratic-tutor`). `/check-full-setup` names both |
| Claude bills the API instead of your plan | `ANTHROPIC_API_KEY` is set in your shell; remove it |
| You'd rather do it all by hand | [docs/manual-setup.md](docs/manual-setup.md) |

## For maintainers

```
.claude-plugin/marketplace.json        # the catalog, read by Claude Code and Codex
plugins/
  ewen-setup/                          # entry plugin: dependencies, .mcp.json, skills/check-full-setup/
                                       #   (scripts/check.sh, scripts/reset-agents.sh for "start fresh", references/fixes.md)
  working-with-agent/                  # core.md (opening setup), hooks/, our skills
scripts/upstream-watch.py              # lists upstream changes to the pinned third-party plugins
tests/                                 # policy.py, test-hook.sh, test-check.sh (+ fixtures/)
.github/workflows/                     # checks.yml (every PR), upstream-watch.yml (monthly)
SECURITY.md                            # what runs, how it's checked, how to report a problem
docs/                                  # specs/, adr/ (decisions), security/ (reviews), manual-setup.md
.agents/skills/ewen-skills-maintainer # project skill for agents changing this repo (linked into .claude/skills/)
```

- **Agents working on this repo** get the project skill `ewen-skills-maintainer` (in `.agents/skills/`, linked into `.claude/skills/`; never shipped to users). It tells them whose skill it is, every file that must change together, and how to check both tools.
- **Add or change a skill:** always with the `skill-creator` skill. It goes in `plugins/<plugin>/skills/<name>/SKILL.md`.
- **Both sides:** a new skill or plugin must work in Claude and Codex. CI fails otherwise, unless it's a named, approved exception.
- **Release a change:** raise `version` in that plugin's `.claude-plugin/plugin.json`. Claude ignores changes without a new version, and CI fails if you forget.
- **Remove a skill** inside its plugin, not by dropping the plugin. A plugin dropped from the catalog stays installed for users (the doctor cleans it up).
- **Third-party plugins** use `url` or `git-subdir` sources, pinned with `sha`. To move a pin:
  1. read the monthly "Upstream changes to review" issue;
  2. review the change by the method in [docs/security/third-party-review.md](docs/security/third-party-review.md);
  3. update `sha` and the review row in one PR.
- **Test a branch before merging:** `claude plugin marketplace add EwenCheung/skills#<branch>` or `codex plugin marketplace add EwenCheung/skills --ref <branch>`.
- **Before pushing:** `claude plugin validate . && python3 tests/policy.py && bash tests/test-hook.sh && bash tests/test-check.sh`.

Design: [docs/specs/](docs/specs/) · Decisions: [docs/adr/](docs/adr/)
