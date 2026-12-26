---
name: setup-a-project
description: Sets up a project folder for working with the user. Checks git and the GitHub link and asks, as yes/no choices, whether to make it a git repo and connect it to GitHub; asks for a short overview only if the user hasn't described the project; writes the project into AGENTS.md (CLAUDE.md points to it), starts HANDOVER.md, and sets up the lead (a pinned tab when the Herdr App is there). Ends with a short guide to the next step, the skills for this project, and how we'll work together. Use it whenever the user runs /setup-a-project or says "set up this project", "new project", "start a project here", "get this repo ready" or "make this a lead project", or opens a fresh folder to begin, even without naming this skill.
---

# Set up a project

Makes a folder ready for how the user works: the code in git (and on GitHub if wanted), the project written where every agent reads it, and a **lead** (in its own tab when the Herdr App is there). Matt Pocock's own setup skill configures his skills (issue tracker, labels, domain docs); this one doesn't copy it. The workflow itself (the lead coordinates, workers build, evidence before "done") comes from the opening setup every session gets; this skill adds only what is special about *this* project.

A new repo, a GitHub repo and files in the project are the user's to approve. Skip decisions the user already made. “Private” alone does not authorize creating a GitHub repo.

## 1. Look (read only)

Show the result as one ✔/✘ table:

| Check | How |
|---|---|
| Git repo | `git rev-parse --show-toplevel`. A parent folder as the top (e.g. the home folder) means this folder may want a repo of its own |
| GitHub link | Check whether origin points to GitHub without displaying credentials in its URL |
| GitHub login | Only after GitHub is chosen, check `gh auth status` |
| Git identity | `git config user.name`, `git config user.email` |
| State | branch, and uncommitted changes (`git status --short`) |
| Project notes | `AGENTS.md`, `CLAUDE.md`, `HANDOVER.md`, `docs/agents/` (Matt's setup done?): read what exists |
| Herdr | `HC_TERMINAL_ID` set: the Herdr App. Else `herdr-app` installed? `HERDR_ENV=1`: terminal Herdr |
| Whole setup | `~/.config/ewen-skills/setup-ok` missing: suggest the setup check from the opening table in one line |

**In Codex:** check the active permissions. If a needed command is blocked, explain why and request only the access required where supported.

## 2. Git and GitHub: yes or no

Ask only about what's missing, as choices. With a question tool (Claude Code: AskUserQuestion), use these options; otherwise number them so one word answers.

| Found | Ask |
|---|---|
| Not a git repo | "Make this folder a git repo?" **Yes** / **No** |
| No GitHub link | "Connect it to GitHub?" **Yes, a new private repo** (`<folder name>`) / **Yes, a repo I already have** (the user gives the URL) / **No, keep it local for now** |
| A remote that isn't GitHub | Nothing to ask: say so and leave it |
| Already on GitHub | Nothing to ask |

No to git means no GitHub question: GitHub needs git. With both missing, ask one question: **Git and a new private GitHub repo** / **Git and a repo I already have** / **Git only, local for now** / **No git**. Record the choice in AGENTS.md. Respect it throughout setup, implementation and handover. No Git means files only. Local Git means commits and branches only. Neither needs a GitHub login, remote, push, invite or PR. Leave other hosts alone. Inside another repo, confirm the root before changing either repo.

Apply just the chosen steps. Check login before using GitHub.
- New Git repo only, run `git init -b main`. Add ignore rules in step 4.
- New GitHub repo: `gh repo create <name> --private --source . --remote origin`. Private unless the user says public: a public repo is visible to everyone at once.
- Link a chosen remote only if origin is missing, using `git remote add origin <url>`. Never replace an existing remote.
- For approved invitations to a private repo, confirm the GitHub usernames and invite each (`gh api -X PUT repos/<owner>/<repo>/collaborators/<user>`).
- GitHub only, let the user run `gh auth login` if needed. Before committing only, ask for missing Git identity and suggest repo-local `git config user.name "…"` and `git config user.email "…"`.

## 3. Ask about the project

In its own message, after the git and GitHub picks: a question tool's dialog can hide text written beside it.

- **Not described yet** (and AGENTS.md doesn't say): one open question, no example answers: "Give me a short overview: what is it, and who is it for?" The user's own words carry what matters; options would steer.
- **Already described:** at most two follow-ups, only for what the lead needs and can't work out, usually what the first version must do to count as done. None if it's clear. Stack and hosting the lead proposes later.
- **A deadline, or the user said "go":** skip optional questions. Keep the approval and safety checks. Write the files now with your proposal for what's missing, marked *(proposed)*, and ask in the finish guide with your picks, so "ok" confirms them.

A setup, not an interview: offer `/grill-with-docs` later for a deeper pass.

## 4. Write the project files

Confirm permission for project files before writing. Preserve existing instructions and pending work. If setup would mix with staged work or overwrite edits, pause to agree how to separate them. For an existing project going to GitHub, confirm destination, visibility and actual base branch, then create the setup branch from that base before committing. Stop on divergent or unrelated history. Never assume main or force-push.

**`AGENTS.md`**, the project only (the workflow is in every session already, and a copy would drift):

```markdown
# <Project name>

<What it is and who it's for, in one or two lines, in the user's words.>

## Goal now
- <A new project: the first version is done when …; a running one: the current goal and how we'll know it's met.>

## Deadline
<Only if there is one: what and when. It switches on deadline mode.>

## Stack and limits
- <…, or "Not decided yet: the lead proposes, the user decides.">

## Repo
<GitHub URL, or "local only">
```

Matt Pocock's `/setup-matt-pocock-skills` later adds its `## Agent skills` block here: it edits CLAUDE.md when one exists, and the opening setup sends that edit to AGENTS.md.

**`CLAUDE.md`**: line 1 `@AGENTS.md`, line 2 "Edit AGENTS.md, not this file: Codex reads only AGENTS.md." An existing CLAUDE.md: move its content into AGENTS.md word for word (check no line is lost), then reduce CLAUDE.md to those two lines.

**`HANDOVER.md`**: goal now, done (the setup), next (the first task), open decisions, `## Ideas` (empty for now), links.

**`.gitignore`** for new and existing Git repos. Add missing rules for `.env*`, `.work/`, `.claude/worktrees/` and `.codex/worktrees/`. Keep explicit safe example exceptions after the ignore rule so they still apply. Check `git check-ignore .env.local` and `git ls-files -- ".env*" "*/.env*"`. Ignore rules cannot protect tracked files.

Without Git, finish with files alone. With Git, commit only reviewed setup paths as `chore: project setup`. Local Git stops there.

**GitHub only.** Before the first push review staged paths and all outgoing history including deleted files (`git log --name-only --format= <outgoing-ref>` for an empty remote). Check for credentials, private keys, real environment files and personal data. Use a redacted history scan when available. If anything is suspect or review is incomplete, pause before publishing, report paths only and ask how to proceed. Never rewrite history or remove tracked files automatically.

- New project with an empty remote. Push its initial commit to the agreed branch.
- Existing history. If the remote is empty, push the reviewed original base first. Push the setup branch and open a PR. Until it merges start work from the setup branch.

## 5. The lead

| Where | Do |
|---|---|
| In the Herdr App (`HC_TERMINAL_ID` set) | **You are the lead.** `hc get "$HC_TERMINAL_ID" --json` gives `herdr.space` and `herdr.tab`. Run `herdr-app do space.rename --id <space> --name <project>`, `herdr-app do tab.rename --id <tab> --name lead`, `herdr-app do terminal.pin --terminal "$HC_TERMINAL_ID" --pinned true` |
| User opted into the installed Herdr App from outside it | A new space with the lead, on the tool in use now. `herdr-app do space.new --name <project> --folder "$PWD" --tab lead --argv '<the lead command for the tool in use, from orchestration's model table, as a JSON list>' --task "You are the lead of this project. Read AGENTS.md and HANDOVER.md. Continue the first task recorded there, or report readiness if none."`. Tell the user to talk to that lead from now on; this session is done |
| Terminal Herdr only (`HERDR_ENV=1`) | This pane is the lead; workers start in sibling panes (the herdr skill) |
| No Herdr selected | Nothing to set up. In Claude Code you are the lead, with background workers; in Codex you build on a branch (orchestration). The [Herdr App](https://herdr.dev) is optional: it shows every worker in a tab |

## 6. A task that came with the setup

Record the first task in HANDOVER.md before a handoff. Continue it after setup, in the new lead session if one was opened. Without Git, work in place. In Codex without Herdr, build on a local branch. Otherwise use orchestration for an isolated worker. Only report a lead tab as ready after confirming it.

## 7. Finish with a short guide

Tailor the guide to the chosen route.

**What's set up:** a before → after table (repo, GitHub, AGENTS.md, HANDOVER.md, the lead).

**Next step.** Continue an approved task immediately. Reuse agreed tracking and skip setup if already configured. Only when a spec or tickets need tracking configured, suggest `/setup-matt-pocock-skills` (Codex `$mattpocock-skills:setup-matt-pocock-skills`). This picks where tickets live and the triage labels; each question has a recommended answer, so a word is enough. Give your pick for the tracker: **GitHub Issues** when others work on the project too and it's on GitHub (a page per ticket, comments, PRs that close tickets), **local files** in `.scratch/` otherwise. `/to-spec`, `/to-tickets` and `/triage` need it.

**Skills for this project:** at most 8 rows, picked for this project (a UI project gets ui-design; an API project doesn't). Use full plugin prefixes in Codex, as in the opening table. Examples below use Claude syntax. For tutoring in Codex use `$socratic-tutor:socratic-tutor`.

| You want to | Use |
|---|---|
| Sharpen an idea | `/grill-with-docs` |
| Plan a bigger feature | `/to-spec` → `/to-tickets`; ask the lead to build the approved tickets |
| Fix a bug | tell the lead; workers use `diagnosing-bugs` |
| See it working | the verify skill (`/create-verification-skill` once the app runs) |
| Design a screen | `ui-design` |
| Learn something for this project | `/socratic-tutor` |
| The setup is broken | `/check-full-setup` |

**How we'll work together**, four or five lines for this project:
- You talk only to the lead; it restates your goal before work starts.
- New ideas go under `## Ideas` in HANDOVER.md; the lead raises them at the next break.
- With Git, workers build in their own worktrees inside the project (`.claude/worktrees/`, `.codex/worktrees/`) and prove their work with evidence; in the Herdr App you watch them in the `workers` tab, and in Codex without it the lead builds on a branch itself. Briefs, screenshots and notes go in `.work/`.
- Show the result, evidence and one next action. Local projects get a local handover. For GitHub include the PR and change table, and the user merges (the lead in deadline mode).
