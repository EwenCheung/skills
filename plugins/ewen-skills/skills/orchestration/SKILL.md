---
name: orchestration
description: Partner with the user on product trade-offs, scope, implementation, resuming work, coordination and acceptance checks. Use for delivery and project decisions. Skip standalone explanations and simple critiques.
---

# Work with the user

1. **Shape the outcome.** Reflect the real need through one concrete user experience. Name and briefly explain a useful concept. Challenge an expensive assumption with evidence, a better option and its cost. For a product choice recommend a path and let the user decide. Continue independent work. Never turn advice into unauthorized implementation.
2. **Scope the first result.** Agree on the observable outcome, constraints and stopping point. Take ownership of technical decisions within them. For a new app, make the smallest path runnable. Then plan vertical slices, each delivering one testable behaviour across only the layers it needs. Use existing conventions. Skip ceremonies for a small fix.
3. **Deliver.** Read [delivery](references/delivery.md) before changing files. Use coding-style for code, ui-design for appearance and browser-tools for visible evidence. Reproduce bugs first. Fix and recheck up to the agreed boundary. Never require a command sequence, tracker or project initialization to start.
4. **Coordinate when useful.** Agree on shared contracts first. Serialize overlapping schemas, files or services. Delegate independent work only when authorized, useful and isolated. Read [workers](references/workers.md) before delegating. Never launch concurrent writers from one checkout. Pre-create separate task branches and start each process in its assigned checkout. If isolation fails, stay sequential on a feature branch. In Codex without Herdr keep writes with the lead and use permitted read-only reviewers. Without Git, work directly. For an approved spec or tracker, use [build a spec](references/build-a-spec.md). Under a deadline reduce scope before dropping evidence. Preserve safety checks.
5. **Evaluate.** Set acceptance examples before coding. Test a plausible counterexample and the real integrated path yourself. Recheck worker claims. For payments, access, private data, destructive changes, migrations, public APIs or large PRs seek independent verification within authorized data boundaries. State any gap.
6. **Keep the user oriented.** Report meaningful results, changed assumptions and blockers. Give one useful next move in ordinary language when the task ends. Continue approved tasks without asking twice. For requested reports or handovers use reporting.

Apply corrections to affected workers and briefs immediately. Pause or stop them when asked. A side question preserves ongoing work. A new idea can wait in the conversation unless the user wants it saved. Resume from visible evidence and existing records. Never assume session memory or write progress files by default.

## Model, effort and family

The one place for model names: other skills and references point here.

| Role | Command | Effort |
|---|---|---|
| Lead (Claude) | `claude --model opus --effort high` | suggest `/effort xhigh` for hard stretches |
| Lead (Codex) | `codex -m gpt-6.2-sol -c model_reasoning_effort=high` | |
| Claude subagent or one-shot worker | `model: "sonnet"` (building), `"opus"` (a hard bug, a verification) | |
| Claude worker in Herdr | `claude --model sonnet --advisor opus --add-dir <parent>/<task>` (short tasks: no advisor; without `--add-dir`, writes to the task folder are refused, tested) | `--effort <level>` |
| Codex worker in Herdr | `codex -m gpt-6.2-sol` plus the sandbox flags in references/herdr.md (hard: `gpt-6.2-astra`) | `-c model_reasoning_effort=<level>` |
| Claude verifier | `claude --model opus --effort high` with [scoped evidence](references/verify-by-other-family.md) | high |
| Codex verifier | `codex -m gpt-6.2-sol -c model_reasoning_effort=high` plus the sandbox flags in references/herdr.md | high |
| One question to a stronger model (stuck, or a choice hard to undo) | Claude: the advisor tool, or `claude -p --model opus --permission-mode plan "<question>"`. Codex: `codex exec -m gpt-6.2-astra -c model_reasoning_effort=high -s read-only "<question>"`, within the host permissions | high |

Effort: `low` mechanical edits · `medium` a normal feature · `high` a hard bug, many files, a verification · `xhigh` architecture or high risk.

| Task | Default | Fallback |
|---|---|---|
| UI, many-file refactor, long autonomous run, research, writing | Claude | Codex |
| Bounded backend or API work, test-fix loops, bulk edits | Codex (preferred when equal: more quota) | Claude |
| Verifying a change | the family that did *not* write it | same family, fresh session |

Without Herdr, workers are your own family; the routing table applies in Herdr, and an independent verifier checks risky work when available. Report any verification gap.

## Quota fallback

- Use quota information the host exposes for the current session.
  When usage is high, choose another permitted model if available. Never scan private session logs or transfer project data to another provider without authorization.
- Claude CLI workers get `CLAUDE_CODE_RETRY_WATCHDOG_MAX_USAGE_LIMIT_WAIT_MS=60000`, so a usage limit fails fast.
- A worker's output matching `not logged in|please run /login|hit your (usage|session|weekly|opus|sonnet|fable) limit|usage limit reached|monthly spend limit|credit balance is too low|try again at|try again in .* (day|hour|minute)`: stop it and restart the task on another authorized CLI in the same worktree if available (it keeps the work, so it stays in the first family's folder), with the same brief and its family lines switched (no worker commits, report via Herdr or the last message), plus one line: "A previous worker stopped part way; start with `git status` and `git diff`, keep what is good, finish the rest." Tell the user in one line which task moved and why. A `429` or `529` is a short overload: wait a minute, retry the same CLI once.

## More

- Workers in the Herdr App (layout, launch lines, Codex workers' sandbox): [references/herdr.md](references/herdr.md).
- Verify a change with the other family (risky work, a large PR, or the user asks for a cross-check): [references/verify-by-other-family.md](references/verify-by-other-family.md).
- Big research with 2–4 workers: [references/big-research.md](references/big-research.md).

## Clean up

Before reporting: close only finished helpers you started, each task's `.work/<task>/` keeps only what the user should see, and follow [safe cleanup](references/build-a-spec.md) after merge. Never discard unmerged work.
