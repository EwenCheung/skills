---
name: orchestration
description: Partner with the user on product trade-offs, scope, implementation, resuming work, coordination and acceptance checks. Use for delivery and project decisions. Skip standalone explanations and simple critiques.
---

# Work with the user

1. **Shape the outcome.** Reflect the real need through one concrete user experience. Name and briefly explain a useful concept. Challenge an expensive assumption with evidence, a better option and its cost. For a product choice recommend a path and let the user decide. Continue independent work. Never turn advice into unauthorized implementation.
2. **Scope the first result.** Agree on the observable outcome, constraints and stopping point. Take ownership of technical decisions within them. For a new app, make the smallest path runnable. Then plan vertical slices, each delivering one testable behaviour across only the layers it needs. Use existing conventions. Skip ceremonies for a small fix.
3. **Deliver.** Use coding-style for code, ui-design for appearance and browser-tools for visible evidence. Reproduce bugs first. Fix and recheck up to the agreed boundary. Never require a command sequence, tracker or project initialization to start. [Delivery](references/delivery.md) has the full rules.
4. **Coordinate when useful.** Delegate only independent, authorized work, following “Work in parallel” below. Agree on shared contracts first. Serialize overlapping schemas, files or services. Without Git, work directly. For an approved spec or tracker, use [build a spec](references/build-a-spec.md). Under a deadline reduce scope before dropping evidence. Preserve safety checks.
5. **Evaluate.** Set acceptance examples before coding. Test a plausible counterexample and the real integrated path yourself. Recheck worker claims. For payments, access, private data, destructive changes, migrations, public APIs or large PRs seek independent verification within authorized data boundaries. State any gap.
6. **Keep the user oriented.** Report meaningful results, changed assumptions and blockers. Give one useful next move in ordinary language when the task ends. Continue approved tasks without asking twice. For requested reports or handovers use reporting.

Apply corrections to affected workers and briefs immediately. Pause or stop them when asked. A side question preserves ongoing work. A new idea can wait in the conversation unless the user wants it saved. Resume from visible evidence and existing records. Never assume session memory or write progress files by default.

## Work in parallel

This section is complete on its own. References add detail and may need permission to open. If one is refused, carry on from here.

**Prepare.** The user's checkout is never a target, not even for a commit or a branch switch. Give every writer its own checkout, plus one for integration, all named after the task. Record the starting status and commit. If slices need uncommitted changes, resolve that dependency first. Use fresh task slugs in both lists. In a shell at the project root:

```bash
set -eu
run=cart-selection
root=$(git rev-parse --show-toplevel)
cd "$root"
base=$(git rev-parse --verify HEAD)
if test -L .work || test -e ".work/$run" || test -L ".work/$run"; then exit 1; fi
if test -e .work; then test -d .work && test -w .work || exit 1; fi
test -w . || exit 1
for name in "$run" "$run-item-storage" "$run-item-view"; do
  echo "create refs/heads/feature/$name $base"
done | git update-ref --stdin
mkdir -p .work
mkdir ".work/$run"
echo '*' > ".work/$run/.gitignore"
git worktree add -q ".work/$run/integration" "feature/$run"
for task in item-storage item-view; do
  git worktree add -q ".work/$run/$task" "feature/$run-$task"
done
```

Keep the branch reservation in one Git transaction. If the host cannot run the block, use the same checks in separate commands and keep `git update-ref --stdin` atomic. A taken name means choose a fresh run, never reuse or delete an existing branch or directory. If the transaction is unavailable, use the isolated clone below within host permissions. Never bypass a denial. If setup fails after reservation, stop before launching writers. Keep uncertain work. Remove only this run's clean, unchanged checkouts and unused branches after verifying ownership and tips. Never recursively delete a run folder.

**Start.** Start one agent per slice at the same time. In Claude Code use the Agent tool without its `isolation` option, which would create assistant-named branches. An agent starts in the user's checkout, so give it the absolute path of its own, and have it use that path for every file and begin every command with `cd <its checkout> &&`. Each brief states the goal, the files, the project's test command, and to return the test failing before the change and passing after it. The agent commits nothing, publishes nothing, starts no other agents and follows the Project ownership rule. In Herdr use [terminals](references/herdr.md).

**Integrate.** You own this part. For each slice read the whole diff, including new files, and rerun its tests in its checkout. Commit only the reviewed files there under the user's identity, then merge that branch in the integration checkout. Run the full suite there and try the combined behaviour. Finish on one tested branch, `feature/<run>`, and confirm that `git status` in the user's checkout reads as it did at the start.

**When something is refused.** If workers cannot start or run checks, complete the slices sequentially in the integration checkout. In Codex without Herdr start sequentially. Never fall back to editing the user's checkout, wider permissions or reporting untested work as done.

**Read-only Git metadata.** If permitted, use a fresh ignored folder after the same path checks. Check the user's Git identity and choose a branch absent in the source. From the project root, with `run` and `base` set as above, use an independent clone:

```sh
set -eu
test ! -L .work && test ! -L ".work/$run" || exit 1
test -z "$(git branch --list "feature/$run")" || exit 1
mkdir -p .work
mkdir ".work/$run"
echo '*' > ".work/$run/.gitignore"
tree=".work/$run/integration"
git clone -q --no-local --no-checkout . "$tree"
git -C "$tree" switch -c "feature/$run" "$base"
```

Use the verified human identity in the clone. Commit only approved files and test there. Retain the clone until collection is verified.

**Finish a clone delivery.** A tested branch inside the clone is still missing from the original repository. If collection is authorized and writable, run this from the original root. Otherwise end your reply with this copyable command block, substituting the actual run name and full tested commit ID. Report that collection is pending. A new branch must never advance someone else's branch.

```sh
run=cart-selection
tip='FULL_TESTED_COMMIT_ID'
git fetch --no-tags ".work/$run/integration" "refs/heads/feature/$run" &&
  test "$(git rev-parse FETCH_HEAD)" = "$tip" &&
  git branch "feature/$run" "$tip"
```

**Clean up.** Once merged and clean, remove your slices from the integration checkout with `git worktree remove ../<task>` and `git branch -d feature/<run>-<task>`. Never force either. If Git refuses, keep the work and say where it is. Keep the integration checkout until the user has the branch.

## Model, effort and family

The one place for model names: other skills and references point here.

| Role | Command | Effort |
|---|---|---|
| Lead (Claude) | `claude --model opus --effort high` | suggest `/effort xhigh` for hard stretches |
| Lead (Codex) | `codex -m gpt-6.2-sol -c model_reasoning_effort=high` | |
| Claude subagent or one-shot worker | `model: "sonnet"` (building), `"opus"` (a hard bug, a verification) | |
| Claude worker in Herdr | `claude --model sonnet --advisor opus` (short tasks: no advisor) | `--effort <level>` |
| Codex worker in Herdr | `codex -m gpt-6.2-sol` plus the sandbox flags in references/herdr.md (hard: `gpt-6.2-astra`) | `-c model_reasoning_effort=<level>` |
| Claude verifier | `claude --model opus --effort high`, started as in [verify](references/verify-by-other-family.md) | high |
| Codex verifier | `codex -m gpt-6.2-sol -c model_reasoning_effort=high` plus the sandbox flags in references/herdr.md | high |
| One question to a stronger model (stuck, or a choice hard to undo) | Claude: the advisor tool, or `claude -p --model opus --permission-mode plan "<question>"`. Codex: `codex exec -m gpt-6.2-astra -c model_reasoning_effort=high -s read-only "<question>"`, within the host permissions | high |

Effort: `low` mechanical edits · `medium` a normal feature · `high` a hard bug, many files, a verification · `xhigh` architecture or high risk.

| Task | Default | Fallback |
|---|---|---|
| UI, many-file refactor, long autonomous run, research, writing | Claude | Codex |
| Bounded backend or API work, test-fix loops, bulk edits | Codex (preferred when equal: more quota) | Claude |
| Verifying a change | the family that did *not* write it | same family, fresh session |

Without Herdr, workers are your own family; the routing table applies in Herdr, and an independent verifier checks risky work when available. Report any verification gap.

## More

- A brief template, separate worker processes, watching, usage limits: [references/workers.md](references/workers.md).
- Workers in the Herdr App (layout, launch lines, Codex workers' sandbox): [references/herdr.md](references/herdr.md).
- Verify a change with the other family (risky work, a large PR, or the user asks for a cross-check): [references/verify-by-other-family.md](references/verify-by-other-family.md).
- Big research with 2–4 workers: [references/big-research.md](references/big-research.md).

## Before reporting

Close only the helpers you started. Leave in `.work/<run>/` only what the user should see. Never discard unmerged work.
