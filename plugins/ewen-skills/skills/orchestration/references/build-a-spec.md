# Build a spec

Read the approved spec and tickets from the tracker in AGENTS.md. Start only tickets whose blockers are complete. Use the actual base branch, including an unmerged setup branch. Keep HANDOVER.md current in the checkout the user will reopen. For local projects replace every PR or remote step below with a local summary and leave the tested branch available for review.

## Codex without Herdr, or any folder without Git

Implement the tickets yourself one at a time. The upstream implement-spec skill requires isolated writing agents, so skip it here. Use one integration branch if Git is available, otherwise work in place. Keep the spec and tickets accessible. For each ready ticket use tdd, run its check, review the diff and commit only its changes when using Git. Mark it complete in the tracker and recompute readiness. If unfinished work has no ready ticket, report the blockers. Subagents may only research or review. Run the full suite and drive the real flow, then follow the lead’s risk checks. Report evidence, remaining limits and the branch or files. For connected projects open the PR with the pr skill.

## Claude Code or Herdr with Git

1. Read the spec and its tickets (AGENTS.md, `## Agent skills`, names the issue tracker). The frontier is the set of unblocked tickets.
2. Create the **integration branch** in a worktree of its own: `git worktree add .claude/worktrees/spec-<feature> -b spec/<feature> <base>` (a Codex lead: `.codex/worktrees/spec-<feature>`). Your own checkout stays on the base; merges and ticket status changes happen in that worktree. A local tracker's spec and tickets (`.scratch/<feature>/`) are committed there first, so every ticket worktree has them.
3. For each frontier ticket (4 at most; the rest wait): a worker building on its own branch from `spec/<feature>`, as SKILL.md's "Building code" says (a Claude subagent: its brief says to branch from `spec/<feature>` first). The brief carries the spec's goal and background, and: "Before reporting done, merge the tip of `spec/<feature>` into your branch." (A Codex worker can't, `.git` is read-only: you merge the tip after committing its work.)
4. When a worker reports done: re-run its check, drive the changed flow and inspect the evidence (a Codex worker's work you commit on its branch first), then merge its branch into `spec/<feature>`. A clean merge you do; conflicts go to a worker. Close the ticket the way the tracker does.
5. Start the tickets that just became unblocked. Repeat until every ticket is merged.
6. Verify `spec/<feature>` against the base with the other family ([verify-by-other-family.md](verify-by-other-family.md)). Both families wrote tickets: the family that didn't write the riskiest ones verifies, and the report says which tickets had a same-family check. All reproduced findings go to one fresh worker.
7. Open the PR from `spec/<feature>` with the `pr` skill, closing the spec and its tickets. Report to the user with the change table.
8. Remove the ticket worktrees and branches (`git branch -D`: they're merged into the integration branch, not main). The integration branch and its worktree go when the PR merges.
