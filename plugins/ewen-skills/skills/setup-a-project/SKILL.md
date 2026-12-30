---
name: setup-a-project
description: Prepare a new project or adopt an existing one when explicitly asked to set up, onboard or fit this workflow to a folder. A feature request alone skips setup.
---

# Set up a project

Use only when asked to prepare a new folder or adopt an existing project. A request to fix a bug or build a feature can start directly.

1. **Read first.** Establish the project root, applicable instructions, working changes, stack, scripts and one way to check the next task. Use available evidence. Never ask the user to repeat what the project tells you.
2. **Adopt existing work.** Preserve the original instructions, ignore rules, uncommitted work and repository settings. No setup writes. Identify a conflict only if it affects the requested outcome. Ask about a specific fix only for a real blocker. Missing notes, a remote or a clean baseline are not blockers by themselves. Inspect scripts before considering execution. A read-only request never runs project code.
3. **Start new work.** Offer one first result and one observable check. Agree on needed setup writes before creating anything. Do not assume Git, a remote, a framework, workers or publishing. Add structure only when that first result needs it.
4. **Finish.** In two or three short sentences state what is ready, what changed and one useful next move. Label proposed checks as unrun. If the user already gave a task, continue it within scope instead of asking again. Do not list commands or recommend a handover unless requested.

## When setup needs changes

- Confirm the root inside a parent repository. Separate user edits from the proposed paths. Leave existing AGENTS.md, CLAUDE.md, ignore rules, remotes, framework and history intact. Never consolidate instructions automatically. Flag a material conflict with your recommended resolution. If a change is specifically requested, preview only the affected lines and respect existing exceptions.
- New project with no goal yet? Ask what one person should be able to do first. Offer the lightest runnable example. Local files, local Git, connecting a remote and publishing are separate choices. Skip choices already made. No Git means no GitHub prompts, commits or worktrees.
- For approved local Git, check identity before committing. Use explicit paths and review the staged diff for unrelated files, tracked secrets and real environment files. Check ignore behaviour before creating scratch files. Avoid changing global settings.
- For a requested remote, confirm destination and visibility before creation. Check login only then. Never replace an existing remote. Before an authorized push inspect all outgoing history including deleted paths and scan for credentials and private data. Stop on suspect paths or incomplete review. Report paths only. Never rewrite history automatically. Confirm recipients before invitations. A link grants no push, PR or merge authority.
- Stay in this session unless a move was requested. For a requested visible team, consult orchestration and its Herdr reference. Pass the goal, limits, working state and first check directly. Confirm the new lead is available before leaving.
