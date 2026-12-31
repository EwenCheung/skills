# Delivery in a working project

Follow the current request, host permissions and project instructions. Apply only the steps in scope. Before substantial changes, briefly state the goal and identify any assumption that could change it. For a hard-to-reverse decision, check the evidence and ask the user if the choice is theirs.

- **Process.** For approved code work, read coding-style. Use isolated workers for independent tasks where allowed and useful. Check their actual permissions, shared services and locations. Otherwise build directly with the same checks. A worker follows its brief. Use deadline mode for an actual deadline, never for “quick” alone.
- **Verification.** Reproduce bugs, test the fix and keep a regression check. Report the actual failing and passing command with results. For a plan give the proposed command or how you will discover it. Verify review claims. After two failed attempts or for a hard-to-reverse choice, consult a stronger model read-only where permitted, using the orchestration model table. Send one focused question with the repro, failed attempts and competing explanations. Check its advice against the evidence. Report the observed result, remaining risks and assumptions. Cross-check risky changes as described in orchestration.
- **Delivery.** Keep local work local. For an authorized PR, provide a table of file, where to look, before, after and rationale. By default the user merges. Merge only the specific PRs they delegate after checking the reviewed head, base, required checks and unresolved findings. Authorization to open a PR stops there. Never publish by default. Remove only your own disposable artifacts after confirming clean, integrated work.
- **Ownership.** Before naming work, committing or publishing, follow the [ownership checks](ownership.md). Apply the shared Project ownership rule to every delivery.
- **Continuity.** Use existing instructions, issues, changes and test results. If the last verified result is missing, ask for it. For requested handover use reporting. Save only when requested. Preserve existing project files and user edits.
- **Files.** Check ignores before using `.work/<task>/` or `.work/<run>/trees/<task>`. For authorized isolated implementation follow the [worktree recipe](workers.md). For other scratch data use an allowed temporary directory if needed. Keep credentials and browser profiles outside the repo. Use the project's decision log only when applicable and authorized.

## Skills

Use available skills by description. If a specialist is missing or manual-only, deliver the outcome directly when possible. Offer just the relevant command if the user needs the specific tool. Never claim a command ran without evidence. The following shortcuts are optional.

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

The verify skills are pstack's, written for Cursor: read `.cursor/skills/` as `.agents/skills/`, `Task` as a subagent, `AskQuestion` as your question tool. If the sandbox blocks `.agents/`, request the needed write where supported. Only record the location in project instructions on request.
