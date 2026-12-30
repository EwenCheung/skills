# Build a spec

Read the approved spec and tickets from the tracker in AGENTS.md. Start only tickets whose blockers are complete. Use the actual base branch, including an unmerged setup branch. Keep HANDOVER.md current in the checkout the user will reopen. For local projects or work without permission to publish, replace every PR or remote step with a local summary and leave the tested branch available for review. Change remote ticket status only when authorized.

## Codex without Herdr, or any folder without Git

Implement the tickets yourself one at a time. The upstream implement-spec skill requires isolated writing agents, so skip it here. Use one integration branch if Git is available, otherwise work in place. Keep the spec and tickets accessible. For each ready ticket use tdd, run its check and review the diff. In deadline mode use the main-path smoke test instead. With Git commit only the ticket’s changes. Mark it complete in the tracker and recompute readiness. If unfinished work has no ready ticket, report the blockers. Subagents may only research or review. Run the full suite and drive the real flow, then follow the lead’s risk checks. Report evidence, remaining limits and the branch or files. Open a PR with the pr skill only when requested or already authorized.

## Claude Code or Herdr with Git

1. Read the spec and its tickets (AGENTS.md, `## Agent skills`, names the issue tracker). The frontier is the set of unblocked tickets.
2. Create the **integration branch** in a worktree of its own: `git worktree add .claude/worktrees/spec-<feature> -b spec/<feature> <base>` (a Codex lead: `.codex/worktrees/spec-<feature>`). Your own checkout stays on the base; merges and ticket status changes happen in that worktree. A local tracker's spec and tickets (`.scratch/<feature>/`) are committed there first, so every ticket worktree has them.
3. Start up to four ready tickets on isolated branches from the integration tip. Record the base commit for each as described under “Building code”. Claude subagents branch from that commit first. Codex workers leave Git operations to the lead.
4. Follow “Building code” for review and commits. Bring the current integration tip into the ticket branch, re-run its check and drive the changed flow. Resolve conflicts with the worker and recheck before merging into the integration branch. Close the ticket in the tracker.
5. Start the tickets that just became unblocked. Repeat until every ticket is merged.
6. Verify `spec/<feature>` against the base with the other family (in deadline mode only for risky work) ([verify-by-other-family.md](verify-by-other-family.md)). Both families wrote tickets: the family that didn't write the riskiest ones verifies, and the report says which tickets had a same-family check. All reproduced findings go to one fresh worker.
7. With approval to publish, open the PR from `spec/<feature>` with the `pr` skill, closing the spec and its tickets. Otherwise keep the tested branch local. Report to the user with the change table.
8. Remove the ticket worktrees and branches (`git branch -D`: they're merged into the integration branch, not main). The integration branch and its worktree go when the PR merges.
