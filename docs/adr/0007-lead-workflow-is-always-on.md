# 0007. The lead workflow is always on; AGENTS.md holds only the project

Partly superseded by [0019](0019-user-directed-workflow.md) for automatic project workflow.

Date: 2026-12-08 · Status: accepted; partly replaced by [0009](0009-workflow-v3.md): the lead flow is for code in a repo, sized to the job; and by [0013](0013-herdr-optional.md): Claude Code has workers without Herdr

## Context
The first version of `setup-a-project` wrote the team workflow into each project's `AGENTS.md`: Ewen talks only to the lead, the lead doesn't build, workers change code in their own worktrees, work reaches `main` by PR. Ewen wants that workflow by default in every session, whether or not the folder was set up, and the skills to know when to call each other. A copy in every project would also drift from the source.

## Decision
- **The workflow lives in the opening setup** (`plugins/working-with-agent/core.md`, rule 6) and in `herdr-orchestration`. Whenever the agent can start workers (the Herdr App, or terminal Herdr), it is the lead and doesn't change product code itself, not even a one-line fix. Without Herdr there are no workers, so it builds itself.
- **`AGENTS.md` holds only the project:** what it is and for whom, what makes the first version done, stack and limits, the repo. `CLAUDE.md` holds `@AGENTS.md`.
- **`setup-a-project` asks before it changes anything outside the folder's text files:** "Make this a git repo?" and "Connect it to GitHub? (a new private repo / one you have / no)" as choices. It asks for a short overview only if Ewen hasn't described the project; otherwise only the follow-ups that are really needed.

## Consequences
- One place to change the workflow, and every session gets it.
- Someone who opens the project without ewen-skills sees the project but not the workflow. That's fine: the workflow is Ewen's, not the project's.
