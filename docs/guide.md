# Using ewen-skills

[Install](../README.md#install) · [First project](#build-a-project) · [Larger features](#for-larger-features) · [Individual skills](#explore-capabilities) · [Plugin list](#whats-inside)

## Build a project

Start in your project folder. Describe the outcome. Expect a recommendation, a concrete example and the trade-off behind important product choices.

**Existing project.** “Set up this half-built app for our workflow. What would you do next?” Expect a read-only assessment of existing rules, unfinished work and the next check. A project can be ready without new files, GitHub or a handover. For a specific fix, just describe it.

**New project.** “Make a local shopping list on a single page. Add Milk, check it off and verify it stays checked after refresh. No login or remote.” Expect a working path and evidence. The agent owns technical choices within those limits. For setup alone, say “Set up this folder” or use `/setup-a-project` in Claude Code or `$ewen-skills:setup-a-project` in Codex.

**Come back later.** Ask “What is verified and what should we check next?” The agent reads what is available. Bring over decisions that exist only in another chat. For a different reader, say “Explain the project to a new teammate and give them one safe first check.” Reports stay in chat unless you ask to save or send one.

### For larger features

Describe the first user outcome and the stopping point. The agent can plan and verify one feature at a time, with independent work in parallel when useful. No tracker is required.

<details>
<summary>Optional expert commands for a formal spec and tickets</summary>

Choose local Markdown or an authorized shared tracker if you want written tickets.

| Step | Claude Code | Codex | Result |
|---|---|---|---|
| Choose a tracker | `/setup-matt-pocock-skills` | `$mattpocock-skills:setup-matt-pocock-skills` | A place to keep specs and tickets |
| Clarify the idea | `/grill-with-docs` | `$mattpocock-skills:grill-with-docs` | Decisions and open questions |
| Agree on scope | `/to-spec` | `$mattpocock-skills:to-spec` | A written spec |
| Plan delivery | `/to-tickets` | `$mattpocock-skills:to-tickets` | Small testable tasks and dependencies |
| Build | Say “Build the approved tickets” | Same request | Tested changes and a summary, or a PR if authorized |

</details>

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
| Reporting | “Summarize this for my VP.” | Evidence and limits in a few sentences. No automatic file or sending |
| Learning | “Teach me how browser storage works by asking me questions.” | A diagnostic question and practice at your level |

For a reusable project check, run `/create-verification-skill` or `$pstack-verify:create-verification-skill` in Codex. For a tutoring session, use `/socratic-tutor` or `$socratic-tutor:socratic-tutor` in Codex.

## How it works

**Each request stands on its own.** A lesson or a critique stays focused, even inside a project. Planning a first version gives you an outcome, a test and what can wait. Ask to resume and the agent uses the latest visible checkpoint. Ask it to build and it checks the requested change. Ask for setup to prepare a folder or adopt an existing project.

The marketplace plugin loads these rules at startup. In Codex, review the hook when prompted. If your plan is in a separate chat, [bring a short handoff](flow.md).

You can set the stopping point in plain language.

| Ask for | What happens |
|---|---|
| “Plan only” | Get the first useful outcome and a test. No file changes. |
| “Build and test locally” | The agent chooses technical details, checks the result and keeps work local. |
| “Open a draft PR” | The agent shares the reviewed change and stops before merge. |
| “Pause” or “Change the goal” | The lead stops or redirects affected work, including workers. |

In every project, branch, worktree and PR names describe the task. The agent checks the user’s Git identity and leaves assistant credit out of code, docs, commits, co-author trailers and PR metadata. Human contributions and required license notices stay intact. If a host enforces tool credit, the agent should stop before publication. The user decides scope, cost, sensitive data sharing and release. A deadline changes priorities. It grants no extra permissions. Delegate a merge by naming the PRs you want merged.

**You talk to one agent, the lead.** For code in a git repo, it plans and checks the work. The lead can handle small tasks directly. Independent tasks can run in separate copies of the repo (Git worktrees). Risky work (auth, payments, data, migrations) gets an independent check against the real app when possible. The agent needs permission before sharing project data with another provider and reports any gaps in verification.

| Where you work | Workers |
|---|---|
| Claude Code | Direct work or permitted reviewers and isolated workers |
| Codex | Codex can build directly on a branch and use read-only agents for research or reviews |
| The [Herdr App](https://herdr.dev) (optional) | You watch every worker, Claude or Codex, in its own tab. Install it if you like to see the work happen |

**Existing instructions stay in place.** Temporary work uses ignored paths when available, otherwise a permitted temporary directory. Browser profiles stay outside the repository.

| Folder | What's in it |
|---|---|
| `.work/` | Temporary files, one folder per task: briefs, screenshots, logs, raw research |
| `.work/<run>/trees/<task>` | The workers' copies of the repo, each on its own branch |
| `.agents/skills/` | Skills for this project only, such as its verify skill |
| `AGENTS.md`, `CLAUDE.md` | Existing rules. A handover file is optional and created only on request |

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

**Our skills:** `check-full-setup` for installation and recovery, `setup-a-project` for project adoption, `orchestration` for decisions and delivery, `coding-style` for architecture and readable code, `ui-design` for appearance, `browser-tools` for evidence, and `reporting` for summaries and handovers.

**MCP server:** Context7, current library docs. Log in once per tool, in the browser.
