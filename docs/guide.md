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
| Build | Say “Build the approved tickets” | Same request | Tested changes and either a local handover or a PR |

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
