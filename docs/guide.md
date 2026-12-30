# Using ewen-skills

[Install](../README.md#install) · [First project](#build-a-project) · [Larger features](#for-larger-features) · [Individual skills](#explore-capabilities) · [Plugin list](#whats-inside)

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
| Build | Say “Build the approved tickets” | Same request | Tested changes and a local handover, or a PR if authorized |

## Explore capabilities

Try these in your current project. You can skip project setup. The examples below assume you completed the [setup check](setup.md#verify-your-setup). Pick what to use by asking for a result.

| When | Try this | Look for |
|---|---|---|
| UI design | “Show me two ways to lay out this form on a phone before changing it.” | Comparable prototypes and screenshots |
| Architecture | “Which boundary would make this module easier to test? Show me one example.” | An example using your code and its trade-offs |
| Test-driven development | “Add blank-item validation test-first.” | A failing test, the fix and a passing run |
| Browser verification | “Add Milk, check it off and reload. Show me what survived.” | A browser check and evidence. Install Playwright when needed |
| Readable code | “This file is hard to follow. Simplify it and tell me which checks you kept.” | Fewer single-use functions and guards, with the same tests passing |
| Debugging | “Find out why the list disappears on refresh.” | A reproduction and a regression test |
| Learning | “Teach me how browser storage works by asking me questions.” | A diagnostic question and practice at your level |

For a reusable project check, run `/create-verification-skill` or `$pstack-verify:create-verification-skill` in Codex. For a tutoring session, use `/socratic-tutor` or `$socratic-tutor:socratic-tutor` in Codex.

## How it works

**Each request stands on its own.** A lesson or a critique stays focused, even inside a project. Planning a first version gives you an outcome, a test and what can wait. Ask to resume and the agent uses the latest visible checkpoint. Ask it to build and it checks the requested change. Only ask for project setup if you want project files initialized.

The marketplace plugin loads these rules at startup. In Codex, review the hook when prompted. If your plan is in a separate chat, [bring a short handoff](flow.md).

You can set the stopping point in plain language.

| Ask for | What happens |
|---|---|
| “Plan only” | Get the first useful outcome and a test. No file changes. |
| “Build and test locally” | The agent chooses technical details, checks the result and keeps work local. |
| “Open a draft PR” | The agent shares the reviewed change and stops before merge. |
| “Pause” or “Change the goal” | The lead stops or redirects affected work, including workers. |

The user decides scope, cost, sensitive data sharing and release. A deadline changes priorities. It grants no extra permissions. Delegate a merge by naming the PRs you want merged.

**You talk to one agent, the lead.** For code in a git repo, it plans and checks the work. The lead can handle small tasks directly. Independent tasks can run in separate copies of the repo (Git worktrees). Risky work (auth, payments, data, migrations) gets an independent check against the real app when possible. The agent needs permission before sharing project data with another provider and reports any gaps in verification.

| Where you work | Workers |
|---|---|
| Claude Code | Background subagents. Nothing to install |
| Codex | Codex can build directly on a branch and use read-only agents for research or reviews |
| The [Herdr App](https://herdr.dev) (optional) | You watch every worker, Claude or Codex, in its own tab. Install it if you like to see the work happen |

**Project files** live in your project folder.

| Folder | What's in it |
|---|---|
| `.work/` | Temporary files, one folder per task: briefs, screenshots, logs, raw research |
| `.claude/worktrees/`, `.codex/worktrees/` | The workers' copies of the repo, each on its own branch |
| `.agents/skills/` | Skills for this project only, such as its verify skill |
| `AGENTS.md`, `HANDOVER.md` | What the project is; where the work stands now |

## What's inside

| Plugin | What you get |
|---|---|
| `ewen-skills` | **The one to install.** The working rules, our skills and the Context7 MCP server. Claude Code installs the companions below automatically. In Codex, the setup check offers to add them |
| `mattpocock-skills` | [Matt Pocock's skills](https://github.com/mattpocock/skills): grill-me, to-spec, to-tickets, tdd, diagnosing-bugs, research, code-review, triage, prototype… |
| `herdr` | The [Herdr](https://herdr.dev) skill, for terminal Herdr |
| `ponytail` | [ponytail](https://github.com/DietrichGebert/ponytail): the simplest code that works, plus audit and review |
| `frontend-design` | Anthropic's skill for distinctive UI |
| `playwright-cli` | Microsoft's [Playwright CLI](https://github.com/microsoft/playwright-cli) skill: browser checks with few tokens |
| `socratic-tutor` | [Jane Street's](https://github.com/janestreet/agent_skills) tutoring skill |
| `pstack-verify` | From Lauren Tan's [pstack](https://github.com/cursor/plugins/tree/main/pstack): `create-verification-skill` and `maintain-verification-skill` |
| `codex` | OpenAI's [Codex plugin for Claude Code](https://github.com/openai/codex-plugin-cc), for `/codex:transfer`. Claude only |

Every plugin works in both tools except `codex`. Third-party plugins come at a pinned, reviewed commit: upstream changes reach you only after a review ([SECURITY.md](../SECURITY.md)).

**Our skills:** `check-full-setup` (doctor, installer and [Reset](setup.md#reset-your-plugins)), `setup-a-project`, `orchestration` (workers, cross-checks, building a spec), `coding-style` (how code should read, and which coding skill when), `ui-design`, `browser-tools` (which browser tool when: `playwright-cli` for checks and logged-in runs, each app's own browser to watch, Computer Use outside the browser).

**MCP server:** Context7, current library docs. Log in once per tool, in the browser.
