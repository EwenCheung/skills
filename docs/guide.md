# Guide

Everything the [README](../README.md) leaves out.

## Already have a setup?

We only add our parts and never change yours. If something clashes (a skill with the same name, your own Context7 server), **yours wins**: the doctor switches ours off. One exception: a Context7 token written in plain text in a config file is a leak, so the doctor offers to replace it with the browser login.

## Skills only, any agent

```bash
npx skills add EwenCheung/skills -g
```

Copies our own skills only: no opening setup, no MCP server, no third-party plugins.

## How it works

**The opening setup runs by itself.** Every session starts with the same working rules, for example:
- you are the product owner and the agent leads the technical side;
- it restates your goal before real work, and proves every "works" or "fixed" with evidence (be empirical);
- it fixes the root cause, not a patch the next agent would copy;
- in a project repo inside the Herdr App, the agent you talk to is the **lead**, a coordinator: it briefs workers with the full context, watches them and checks their evidence; workers build;
- the process fits the job: a quick question gets an answer, a deadline switches on a faster mode;
- summary first, and clean up before reporting.

You don't type anything for this.

**Everything stays in your project**, where you can see it (git ignores the first three):

| Folder | What's in it |
|---|---|
| `.work/` | Temporary files, one folder per task: worker briefs, screenshots, browser files, logs, raw research |
| `.claude/worktrees/` | A worktree (a second checkout on its own branch) for each Claude worker |
| `.codex/worktrees/` | The same for each Codex worker |
| `.agents/skills/` | Skills for this project only, such as its verify skill; `.claude/skills/` links to them, so both tools load them |

**Calling a skill:**
- **Claude Code:** type `/` and the skill name, e.g. `/grill-me`.
- **Codex:** type `$` and pick the skill, or just say what you want.

Many skills you never need to call: the agent picks them up when the task fits (marked *auto* below). Some only a person can start; the agent tells you the exact command when it's time.

**A typical day** (Matt Pocock's skills are the main chain: idea → spec → tickets → build → PR):

| You want to | Use |
|---|---|
| Start a new project | `/setup-a-project`: asks whether to use git and GitHub, writes what the project is into AGENTS.md, starts HANDOVER.md, and sets up a lead tab in the Herdr App. Then `/setup-matt-pocock-skills` picks where tickets live |
| Sharpen an idea or plan | `/grill-me` (or `/grill-with-docs` in a code repo) |
| Plan a feature | `/to-spec` → `/to-tickets`; the lead builds it with one worker per ticket (`/implement-spec` without Herdr) |
| Build it test-first | `tdd` *(auto)*, then `code-review` *(auto)* |
| Fix a hard bug | `diagnosing-bugs` *(auto)* |
| See that it really works | the project's verify skill: it drives the app like a user and keeps evidence. Make it once with `/create-verification-skill` |
| Design or restyle a UI | `ui-design` *(auto)*: picks between `prototype`, `frontend-design` and `browser-tools`, and shows screenshots |
| Check risky work | the lead has the other model family (Claude ↔ Codex) run the verify skill and report findings with evidence |
| Run several agents in parallel | `herdr-orchestration` *(auto)*, in the [Herdr App](https://herdr.dev) |
| Hand a Claude session over to Codex | `/codex:transfer` (Claude only) |
| Learn something properly | `/socratic-tutor`: "teach me…" |
| Something seems broken or missing | `/check-full-setup` |

## What's in the marketplace

| Plugin | What you get | Claude | Codex |
|---|---|:-:|:-:|
| `ewen-skills` | **The one plugin to install.** The opening setup (a start-up hook), our skills `check-full-setup` (doctor and installer), `setup-a-project`, `herdr-orchestration`, `ui-design`, `browser-tools`, the Context7 MCP server, and every plugin below as a dependency | ✔ | ✔ |
| `mattpocock-skills` | [mattpocock/skills](https://github.com/mattpocock/skills), 27 skills: grill-me, grill-with-docs, to-spec, to-tickets, implement-spec, tdd, diagnosing-bugs, research, code-review, triage, handoff, prototype… | ✔ | ✔ |
| `herdr` | The official [Herdr](https://herdr.dev) skill for terminal Herdr | ✔ | ✔ |
| `ponytail` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail): simplest code that works, plus audit and review skills. The status bar is Claude-only | ✔ | ✔ |
| `frontend-design` | Anthropic's design skill for distinctive UI | ✔ | ✔ |
| `playwright-cli` | Microsoft's skill for the [Playwright CLI](https://github.com/microsoft/playwright-cli): quick browser checks with few tokens | ✔ | ✔ |
| `socratic-tutor` | [Jane Street's](https://github.com/janestreet/agent_skills) tutoring skill: placement, skill map, spaced review | ✔ | ✔ |
| `pstack-verify` | 2 skills from Lauren Tan's [pstack](https://github.com/cursor/plugins/tree/main/pstack): `create-verification-skill` writes your project's own verify skill, `maintain-verification-skill` keeps it current | ✔ | ✔ |
| `codex` | OpenAI's [Codex plugin for Claude Code](https://github.com/openai/codex-plugin-cc), used for `/codex:transfer`. The one exception: it lets Claude hand over to Codex, so it exists only in Claude | ✔ | – |

**MCP server** (inside `ewen-skills`): **context7**, current, version-specific library docs. Log in once per tool, in the browser; it runs on Context7's servers.

**Which browser tool when:** our `browser-tools` skill tells the agent:
- `playwright-cli` for checks and flows, with a named session and profile for long runs and logins;
- each app's own built-in browser when you want to watch or use your real logins;
- Computer Use for apps outside the browser.

It always runs the browser where you can see it.

## Update

`/check-full-setup` tells you when a newer version exists. To update:

```bash
# Claude Code
claude plugin marketplace update ewen-skills
claude plugin update <plugin>@ewen-skills        # each plugin the doctor lists: updating ewen-skills alone doesn't update the others

# Codex
codex plugin marketplace upgrade ewen-skills
```

**Coming from an older version** (`ewen-setup`, `working-with-agent` or `check-full-setup` as plugins)? After the marketplace update, run the install line once more: `claude plugin install ewen-skills@ewen-skills` (Codex: `codex plugin add ewen-skills@ewen-skills`). Then `/check-full-setup` installs what's new and offers to remove the old plugins.

**Updating to 0.4 (the slim-down):** superpowers-picks and skill-creator left the catalog, and so did the Playwright MCP server. `/check-full-setup` lists the two plugins as leftovers and gives the remove commands. Want skill-creator for writing skills? Install it from Anthropic's marketplace instead: `claude plugin install skill-creator@claude-plugins-official`.

- **Restart afterwards.** Updates load in a new session.
- **In Codex, approve the hooks again after every update.** Codex resets hook approval when a plugin changes.
- Third-party plugins come **at their pinned, reviewed commits**. Upstream changes reach you only after a review.

## Troubleshooting

| Problem | Fix |
|---|---|
| `Plugin "<x>" not found` | `claude plugin marketplace update ewen-skills` (or `codex plugin marketplace upgrade ewen-skills`), then try again |
| Codex ignores the opening setup | The hook isn't approved yet: run `codex` and approve it, or type `/hooks` |
| Context7 asks to log in | Claude: `/mcp` → `plugin:ewen-skills:context7` → Authenticate. Codex: `codex mcp login context7` |
| No browser for Playwright | `/check-full-setup` installs it, or run `playwright-cli install-browser chromium` |
| A skill shows up twice | You also have it from another source (e.g. a personal copy, or Claude's synced `socratic-tutor`). `/check-full-setup` names both |
| Claude bills the API instead of your plan | `ANTHROPIC_API_KEY` is set in your shell; remove it |
| You'd rather do it all by hand | [manual-setup.md](manual-setup.md) |

## For maintainers

```
.claude-plugin/marketplace.json        # the catalog, read by Claude Code and Codex
plugins/ewen-skills/                   # our one plugin
  core.md, hooks/                      #   the opening setup and the start-up hook that injects it
  .mcp.json                            #   Context7
  skills/                              #   check-full-setup, setup-a-project, herdr-orchestration, ui-design, browser-tools
  evals/                               #   test cases for core.md
scripts/upstream-watch.py              # lists upstream changes to the pinned third-party plugins
tests/                                 # policy.py, test-hook.sh, test-check.sh (+ fixtures/), e2e/ (Docker)
.github/workflows/                     # checks.yml (every PR), upstream-watch.yml (monthly)
SECURITY.md                            # what runs, how it's checked, how to report a problem
HANDOVER.md                            # where the work stands now
docs/                                  # specs/, adr/ (decisions), security/ (reviews), manual-setup.md
.agents/skills/ewen-skills-maintainer  # project skill for agents changing this repo (linked into .claude/skills/)
```

- **Agents working on this repo** get the project skill `ewen-skills-maintainer` (in `.agents/skills/`, linked into `.claude/skills/`; never shipped to users). It tells them whose skill it is, every file that must change together, and how to check both tools.
- **Two kinds of skills.** **Workflow** skills (Matt Pocock's chain, `setup-a-project`, `herdr-orchestration`, core.md) are fixed: they change only when Ewen specifies how. **Add-on** skills (design, browser, teaching, …) keep growing: a new request defaults to an add-on.
- **Add or change a skill:** always with Anthropic's `skill-creator` skill (a maintainer tool, not in the user install: get it from `claude-plugins-official`). It goes in `plugins/ewen-skills/skills/<name>/SKILL.md`, with test cases in `evals/`. A user-only skill (`disable-model-invocation`) must be named in core.md: CI fails otherwise.
- **Both sides:** a new skill or plugin must work in Claude and Codex. CI fails otherwise, unless it's a named, approved exception.
- **Model names** live only in `herdr-orchestration`'s model table, and every `/skill` command we name must exist at its pinned commit: CI checks both.
- **Release a change:** raise `version` in `plugins/ewen-skills/.claude-plugin/plugin.json`. Claude ignores changes without a new version, and CI fails if you forget.
- **Remove a skill** inside its plugin, not by dropping the plugin. A plugin dropped from the catalog stays installed for users (the doctor cleans it up).
- **Third-party plugins** use `url` or `git-subdir` sources, pinned with `sha`. To move a pin:
  1. read the monthly "Upstream changes to review" issue;
  2. review the change by the method in [security/third-party-review.md](security/third-party-review.md);
  3. update `sha` and the review row in one PR.
- **Test a branch before merging:** `claude plugin marketplace add EwenCheung/skills#<branch>` or `codex plugin marketplace add EwenCheung/skills --ref <branch>`.
- **Before pushing:** `claude plugin validate . && python3 tests/policy.py && bash tests/test-hook.sh && bash tests/test-check.sh`.

Design: [specs](specs/) · Decisions: [adr](adr/)
