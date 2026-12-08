---
name: setup-a-project
description: Sets up a project folder for working with Ewen. Checks git and the GitHub link and asks, as yes/no choices, whether to make it a git repo and connect it to GitHub; asks for a short overview of the project if Ewen hasn't described it (otherwise only the follow-ups that are really needed); writes the project into AGENTS.md (CLAUDE.md points to it); and sets up a lead terminal in the Herdr App. Ends with a short guide to our other skills for this project and how we'll work together. Use it whenever Ewen runs /setup-a-project or says "set up this project", "new project", "start a project here", "get this repo ready", "make this a lead project", or opens a fresh folder and wants to begin, even if he doesn't name this skill.
---

# Set up a project

This makes a folder ready for how Ewen works: the code in git and on GitHub if he wants it there, the project written down where every agent reads it, and a **lead** in the Herdr App that takes his messages and passes the work out.

How the lead works (Ewen talks only to the lead, the lead doesn't build, workers change code in their own worktrees) is not written by this skill. It comes from the opening setup that every session gets (core.md rule 6, and herdr-orchestration), so it holds in every folder, set up or not. This skill adds what is special about *this* project.

A new repo, a GitHub repo and files in Ewen's project are his to approve. Skip any question his message already answers: "yes go ahead, keep it private" is already a yes to a private GitHub repo.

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

## 2. Git and GitHub: ask yes or no

Ask only about what's missing, as choices Ewen can pick. If you have a question tool (in Claude Code: AskUserQuestion), use it with these options. Otherwise ask in plain words and number the options, so he can answer with one word.

| What the check found | Ask |
|---|---|
| Not a git repo | "Make this folder a git repo?" **Yes** / **No** |
| No GitHub link | "Connect it to GitHub?" **Yes, a new private repo** (`<folder name>`) / **Yes, a repo I already have** (he gives the URL) / **No, keep it local for now** |
| A remote that isn't GitHub | Don't ask. Tell him, and leave it as it is |
| Already on GitHub | Nothing to ask |

If he says no to git, skip the GitHub question: GitHub needs git.

His pick is the approval, so do it right away:
- Git: `git init -b main`, plus a `.gitignore` for the stack that ignores `research/` and `.env*`.
- A new GitHub repo: `gh repo create <name> --private --source . --remote origin`. Private unless he says public, because a public repo is visible to everyone at once.
- A repo he already has: `git remote add origin <url>`.
- Not logged in to GitHub: Ewen runs `gh auth login` himself; wait for him. No git name or email: he sets them himself (`git config --global user.name "…"`, `… user.email "…"`).

## 3. Ask about the project

Ask this after the git and GitHub picks, in its own message, so it's the last thing Ewen reads: a question tool's dialog can hide text written next to it.

- **Ewen hasn't said what it is**, and AGENTS.md or CLAUDE.md doesn't say either: ask one open question, with no example answers. For example: "Give me a short overview: what is it, and who is it for?" His own words carry what matters, and options would steer him.
- **He has described it:** don't ask for an overview again. Ask a follow-up only for what the lead needs and can't work out alone. Usually that's what the first version must do to count as done. Ask at most two, and none if it's already clear. Don't ask about stack or hosting if he hasn't decided them: the lead proposes those, and Ewen decides.

Keep it short. It's a setup, not an interview. Offer `/grill-me` later for a deeper pass.

## 4. Write AGENTS.md: the project only

Codex reads `AGENTS.md`, and Claude Code reads `CLAUDE.md`. So the project goes into `AGENTS.md`, and `CLAUDE.md` holds one line, `@AGENTS.md`, which loads it. Both tools then read the same text.

```markdown
# <Project name>

<What it is and who it's for, in one or two lines, in Ewen's words.>

## First version is done when
- <…>

## Stack and limits
- <…, or "Not decided yet: the lead proposes, Ewen decides.">

## Repo
<GitHub URL, or "local only">
```

- Leave out the team workflow (who talks to whom, the lead doesn't build, worktrees, PRs). It's already in every session's opening setup. A second copy here would drift apart from it.
- If AGENTS.md or CLAUDE.md exists, add only what's missing and keep everything else. Put `@AGENTS.md` on the first line of an existing CLAUDE.md.
- Then commit `chore: project setup` (AGENTS.md, CLAUDE.md, .gitignore), and push if there's a GitHub remote. No AI attribution in the commit. With no git, just write the files.

## 5. Set up the lead in the Herdr App

| Where you are | What to do |
|---|---|
| In the Herdr App (`HC_TERMINAL_ID` set) | **You are the lead.** Find your space and tab with `hc get "$HC_TERMINAL_ID" --json` (labels `herdr.space`, `herdr.tab`). Run `herdr-app do space.rename --id <space> --name <project>` and `herdr-app do tab.rename --id <tab> --name lead`, then pin yourself: `herdr-app do terminal.pin --terminal "$HC_TERMINAL_ID" --pinned true` |
| Herdr App installed, but you're outside it | Open a new space with the lead in it, on the tool Ewen is using now. Claude: `herdr-app do space.new --name <project> --folder "$PWD" --tab lead --argv '["claude","--model","opus","--effort","high"]' --task "You are the lead of this project. Read AGENTS.md, then tell Ewen in two lines that you're ready."`. Codex: the same with `--argv '["codex","-m","gpt-6.2-sol","-c","model_reasoning_effort=high"]'`. Then tell Ewen to talk only to that lead from now on; this session is done |
| Terminal Herdr only (`HERDR_ENV=1`) | This pane is the lead. Workers start in sibling panes with `herdr agent start` (the herdr skill) |
| No Herdr | Say the lead setup needs the Herdr App (`/check-full-setup` installs it, or https://herdr.dev). Do steps 1–4 now; the lead tab comes later |

## 6. If Ewen gave a task along with the setup

For example, "set this up, then fix the login bug". Finish the setup first. Then handle the task the way the lead handles every task (opening setup, rule 6): write the brief, get his OK, start a worker for it, and say which worker has it. Outside the Herdr App, the new lead does this.

Don't fix it yourself, not even a small fix: that's the first time the "lead doesn't build" rule counts, and one quick fix becomes the habit.

## 7. Finish with a short guide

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

**How we'll work together:** four or five lines. This is the always-on workflow, said for this project:
- You talk only to the lead.
- Ideas go to IDEAS.md, and the lead brings them up at the next break.
- The lead asks before handing out work that needs your decision.
- Workers build in their own worktrees, in the `workers` tab.
- You get a short report and a PR with a change table, and you merge.
