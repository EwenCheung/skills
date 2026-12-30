# Delivery in a working project

Follow the current request, host permissions and project instructions. Apply only the steps in scope. Before substantial changes, briefly state the goal and identify any assumption that could change it. For a hard-to-reverse decision, check the evidence and ask the user if the choice is theirs.

- **Process.** For approved code work, read coding-style. Use isolated workers for independent tasks where allowed and useful. Otherwise build directly with the same checks. A worker follows its brief. Use deadline mode for an actual deadline, never for “quick” alone.
- **Verification.** Reproduce bugs, test the fix and keep a regression check. Verify review claims. After two failed attempts or for a hard-to-reverse choice, consult a stronger model read-only where permitted, using the orchestration model table. Check its advice against the evidence. Report the observed result, remaining risks and assumptions. Cross-check risky changes as described in orchestration.
- **Delivery.** Keep local work local. For an authorized PR, provide a table of file, where to look, before, after and rationale. By default the user merges. Merge only the specific PRs they delegate after checking the reviewed head, base, required checks and unresolved findings. Authorization to open a PR stops there. Never publish by default. Remove only your own temporary artifacts. Delete worktrees after merge. No AI attribution.
- **Continuity.** Read an existing HANDOVER.md when continuing work. Maintain it on an authorized project milestone or handoff, replacing stale status with the goal, verified results, current work, next check, decisions and relevant links. For an explicit `/handoff` (Codex `$mattpocock-skills:handoff`), also save the task handoff under `.work/<task>/` and provide its path. Preserve unrelated work. Answer read-only questions in chat.
- **Project conventions.** Where CLAUDE.md points to AGENTS.md, edit the latter. Record lasting design decisions in docs/adr/ when the project uses ADRs. Mark superseded decisions when authorized.
- **Files.** Keep project scratch files under `.work/<task>/`, worktrees under `.claude/worktrees/` or `.codex/worktrees/` and local skills in `.agents/skills/` linked from `.claude/skills/`, subject to host and project rules. Check Git ignores before creating scratch files.

## Skills

Choose skills by description and name the one you use. Only the user or a launch prompt can start a manual skill. Give the exact command for their tool. Use orchestration to build approved tickets in either tool.

| Moment | Claude Code | Codex |
|---|---|---|
| Sharpen an idea in a repo | `/grill-with-docs` | `$mattpocock-skills:grill-with-docs` |
| Explore another idea | `/grill-me` | `$mattpocock-skills:grill-me` |
| Write a spec | `/to-spec` | `$mattpocock-skills:to-spec` |
| Split into tickets | `/to-tickets` | `$mattpocock-skills:to-tickets` |
| Find the path | `/wayfinder` | `$mattpocock-skills:wayfinder` |
| Triage issues | `/triage` | `$mattpocock-skills:triage` |
| Configure tracking | `/setup-matt-pocock-skills` | `$mattpocock-skills:setup-matt-pocock-skills` |
| Create a project check | `/create-verification-skill` | `$pstack-verify:create-verification-skill` |
| Update the check | `/maintain-verification-skill` | `$pstack-verify:maintain-verification-skill` |
| Reflect after a build | `/retro` | `$mattpocock-skills:retro` |
| Review architecture | `/improve-codebase-architecture` | `$mattpocock-skills:improve-codebase-architecture` |
| A course over weeks | `/teach` | `$mattpocock-skills:teach` |
| Check or repair setup | `/check-full-setup` | `$ewen-skills:check-full-setup` |
| Claude near its usage limit | `/codex:transfer` | — |

The verify skills are pstack's, written for Cursor: read `.cursor/skills/` as `.agents/skills/`, `Task` as a subagent, `AskQuestion` as your question tool. If the sandbox blocks `.agents/`, request the needed write where supported. Note the skill's path in AGENTS.md under `## Agent skills`.
