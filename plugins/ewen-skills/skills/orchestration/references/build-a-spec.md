# Build a spec

A spec with tickets from `/to-tickets` is a **task graph**: each ticket lists what blocks it, so there is always a **frontier** of tickets ready to start. This is Matt Pocock's `/implement-spec` with your workers (Claude Code subagents, or Herdr terminals the user sees). The user's OK on the spec is the go-ahead; nothing needs typing. A Codex lead without Herdr has no building workers: give the user `$implement-spec` instead.

1. Read the spec and its tickets (AGENTS.md, `## Agent skills`, names the issue tracker). Work out the frontier.
2. Create the **integration branch** in a worktree of its own: `git worktree add .claude/worktrees/spec-<feature> -b spec/<feature> main` (a Codex lead: `.codex/worktrees/spec-<feature>`). Your own checkout stays on main; merges and ticket status changes happen in that worktree. A local tracker's spec and tickets (`.scratch/<feature>/`) are committed there first, so every ticket worktree has them.
3. For each frontier ticket (4 at most; the rest wait): a worker building on its own branch from `spec/<feature>`, as SKILL.md's "Building code" says (a Claude subagent: its brief says to branch from `spec/<feature>` first). The brief carries the spec's goal and background, and: "Before reporting done, merge the tip of `spec/<feature>` into your branch." (A Codex worker can't, `.git` is read-only: you merge the tip after committing its work.)
4. When a worker reports done: re-run its check and look at its evidence (a Codex worker's work you commit on its branch first), then merge its branch into `spec/<feature>`. A clean merge you do; conflicts go to a worker. Close the ticket the way the tracker does.
5. Start the tickets that just became unblocked. Repeat until every ticket is merged.
6. Verify `spec/<feature>` against main with the other family ([verify-by-other-family.md](verify-by-other-family.md)). Both families wrote tickets: the family that didn't write the riskiest ones verifies, and the report says which tickets had a same-family check. All reproduced findings go to one fresh worker.
7. Open the PR from `spec/<feature>` with the `pr` skill, closing the spec and its tickets. Report to the user with the change table.
8. Remove the ticket worktrees and branches (`git branch -D`: they're merged into the integration branch, not main). The integration branch and its worktree go when the PR merges.
