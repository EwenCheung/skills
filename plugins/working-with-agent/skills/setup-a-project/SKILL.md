---
name: setup-a-project
description: Sets up a project folder for working with Ewen. Checks git and the GitHub link (and offers git init or a GitHub repo), asks what the project is about, writes it with the team rules into AGENTS.md (CLAUDE.md points to it), and sets up a lead terminal in the Herdr App. From then on Ewen talks only to the lead; the lead hands every task to workers and does no building itself. It ends with a short guide to our other skills for this project and how we'll work together. Use it whenever Ewen runs /setup-a-project or says "set up this project", "new project", "start a project here", "get this repo ready", "make this a lead project", or opens a fresh folder and wants to begin, even if he doesn't name this skill.
---

# Set up a project

This makes a folder ready for how Ewen works: the code in git and on GitHub, the project written down where every agent reads it, and a **lead** in the Herdr App that takes Ewen's messages and passes the work out. Ewen is the product owner. The lead is the tech lead, and the workers build.

Look first, then ask, then change. A new repo, a GitHub repo and files in Ewen's project are his to approve, so nothing is created before he says yes.

## 1. Look (read only)

Check these, and show them as one small ✔/✘ table:

| Check | How |
|---|---|
| In a git repo? | `git rev-parse --show-toplevel`. If the top is a parent folder (e.g. the home folder), say so: Ewen may want a repo of its own here |
| Linked to GitHub? | `git remote get-url origin`: is it a github.com URL? |
| GitHub login | `gh auth status` |
| Git name and email | `git config user.name`, `git config user.email` |
| State | the branch, and uncommitted changes (`git status --short`) |
| Project notes | does `AGENTS.md` or `CLAUDE.md` exist? Read them: they may already say what the project is |
| Herdr | `HC_TERMINAL_ID` set = you run in the Herdr App. Otherwise: is `herdr-app` installed? `HERDR_ENV=1` = terminal Herdr |
| Whole setup | `~/.config/ewen-skills/setup-ok` missing = suggest `/check-full-setup` in one line |

**In Codex:** `gh`, `hc` and `herdr-app` need the network or files outside the project. Request to run them outside the sandbox.

## 2. Ask about the project

In the same message as the table, ask what the project is about. Skip what AGENTS.md or the conversation already answers. At most these three:
1. What is it, and who is it for?
2. What does the first version need to do to count as done?
3. Any stack or limits you've decided (language, hosting, budget)? Otherwise the lead proposes them.

Keep this short. It's a setup, not a full interview. Offer `/grill-me` later for a deeper pass.

## 3. Propose the plan, then do it after yes

Once he has answered, show the plan as one list, with the draft of AGENTS.md, and ask once.

**Git and GitHub, only what's missing:**
- No repo: `git init -b main`, plus a `.gitignore` for the stack that ignores `research/` and `.env*`.
- No GitHub link: `gh repo create <name> --private --source . --remote origin`. Private unless Ewen says public, because a public repo is visible to everyone at once. A remote that isn't GitHub stays as it is; tell him.
- Not logged in: Ewen runs `gh auth login` himself; wait for him.
- No git name or email: Ewen sets them himself (`git config --global user.name "…"`, `… user.email "…"`).

**AGENTS.md:** Codex reads `AGENTS.md`, and Claude Code reads `CLAUDE.md`. So the project goes into `AGENTS.md`, and `CLAUDE.md` holds one line, `@AGENTS.md`, which loads it. Both tools then read the same text. If either file exists, add these sections to it and keep what's there; don't overwrite it. Draft:

```markdown
# <Project name>

## Project
- What and for whom: <…>
- First version is done when: <…>
- Stack and limits: <…, or "the lead proposes, Ewen decides">
- Repo: <github URL>

## How we work
- Ewen is the product owner; the lead agent is the tech lead. Ewen talks only to the lead, in the `lead` tab of the Herdr App space `<name>`.
- The lead leads and doesn't build. It triages every message, writes a task brief, hands the work to a worker (herdr-orchestration), checks the result with the brief's check command, and reports to Ewen. Workers change the product code, each in its own git worktree, never the lead.
- The lead may: read code and docs, plan, run tests and checks to verify, review diffs, open PRs, and keep AGENTS.md, IDEAS.md and the briefs up to date.
- New ideas that aren't urgent go to IDEAS.md. Work reaches `main` by PR, and Ewen merges.
```

**Then commit:** `chore: project setup` (AGENTS.md, CLAUDE.md, .gitignore), and push if there's a GitHub remote. No AI attribution in the commit.

**Why the lead doesn't build:** the lead stays free, so Ewen is never waiting on a lead that is deep in a task. Its context stays on decisions instead of code. Each change arrives as a reviewable worktree and PR. This holds even for a one-line fix, because one quick fix becomes the habit.

## 4. Set up the lead in the Herdr App

| Where you are | What to do |
|---|---|
| In the Herdr App (`HC_TERMINAL_ID` set) | **You are the lead.** Find your space and tab with `hc get "$HC_TERMINAL_ID" --json` (labels `herdr.space`, `herdr.tab`). Run `herdr-app do space.rename --id <space> --name <project>` and `herdr-app do tab.rename --id <tab> --name lead`, then pin yourself: `herdr-app do terminal.pin --terminal "$HC_TERMINAL_ID" --pinned true` |
| Herdr App installed, but you're outside it | Open a new space with the lead in it, on the tool Ewen is using now. Claude: `herdr-app do space.new --name <project> --folder "$PWD" --tab lead --argv '["claude","--model","opus","--effort","high"]' --task "You are the lead of this project. Read AGENTS.md, then tell Ewen in two lines that you're ready."`. Codex: the same with `--argv '["codex","-m","gpt-6.2-sol","-c","model_reasoning_effort=high"]'`. Then tell Ewen to talk only to that lead from now on; this session is done |
| Terminal Herdr only (`HERDR_ENV=1`) | This pane is the lead. Workers start in sibling panes with `herdr agent start` (the herdr skill). Write that into AGENTS.md instead of the Herdr App line |
| No Herdr | Say the lead setup needs the Herdr App (`/check-full-setup` installs it, or https://herdr.dev). Do steps 1–3 now; the lead tab comes later |

## 5. If Ewen gave a task along with the setup

For example, "set this up, then fix the login bug". Finish the setup first. Then treat the task the way the lead treats every task:
1. Write the brief.
2. Get his OK if the brief needed decisions.
3. Start a worker for it (herdr-orchestration).
4. Say which worker has it.

Don't fix it yourself: that's the first time the "lead doesn't build" rule counts.

## 6. Finish with a short guide

End with three short parts, in this order.

**What's set up:** a before → after table (repo, GitHub, AGENTS.md, the lead).

**Skills for this project:** a table of at most 8 rows, picked for this project (a UI project gets frontend-design and browser-tools; an API project doesn't). Use the right form for each tool: Claude `/name`, Codex `$name`. For example:

| You want to | Use |
|---|---|
| Sharpen an idea | `/grill-me` |
| Plan a feature | `/to-spec` → `/to-tickets` → `/implement-spec` |
| Build it test-first | `tdd` (the worker uses it by itself) |
| Fix a bug | `diagnosing-bugs` |
| Cross-check risky work | `/second-opinion` |
| Learn something you need for this project | `/socratic-tutor` |
| Something in the setup is broken | `/check-full-setup` |

**How we'll work together:** four or five lines:
- You talk only to the lead.
- Ideas go to IDEAS.md, and the lead brings them up at the next break.
- The lead asks before handing out work that needs your decision.
- Workers build in their own worktrees, in the `workers` tab.
- You get a short report and a PR with a change table, and you merge.
