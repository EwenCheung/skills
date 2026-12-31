# Verify by the other family

The cross-check is empirical. An independent verifier drives the real app the way a user would and reports **findings**: what it did, what happened, what should have happened, and the evidence. Reading the diff and listing opinions spends tokens without proving anything, so a point without a repro is dropped, or kept only as a question marked unverified.

Use it for risky work (auth, payments, personal data, deleting data, migrations, public APIs), a large PR, or when the user asks for a cross-check. Only small, low-risk changes with evidence can skip this check.

1. **Pick the verifier.** Use the other family only when authorized to share the relevant material. Otherwise use a permitted independent session or verify directly and report the limitation. Check it can answer: `command -v codex` / `command -v claude`; `codex login status` / `claude auth status`. Use only quota information visible in the current session. If unavailable, handle an actual limit using the usage limits section in [workers](workers.md). On a failure, use a fresh session of the family that wrote the change and tell the user which family verified and why.
2. **Give it a checkout** of the exact commit, away from the user's files: `git worktree add --detach ".work/$run/$task" "$branch"`, with `task` such as `discount-check`, inside a run folder that ignores itself (see “Work in parallel” in the skill). Use only isolated test settings. Without Git use a copy of the project.
3. **Brief** it with the [workers](workers.md) template:
   - Task: verify `<branch>` against `<base>` and the behaviour the user asked for. Use the project's verify skill in `.agents/skills/verify-<app>/` if there is one. Creating one is separate work.
   - Drive every flow the change touches, plus the unhappy paths: bad input, empty state, a repeat, values on both sides of a limit. Existing tests may share the author's mistake, so run them and add probes of its own.
   - Prove each finding with its steps, actual result, expected result and the output. No finding: say what was driven and show the evidence.
   - Limits: change no product code. Only a disposable database or copy and test accounts. For a shared or production target, stop and ask for an isolated one.
4. **Start it.** Within Claude Code the Agent tool is enough: a fresh agent with the absolute checkout path. For the other family or a separate process use the start command in [workers](workers.md) with the verifier model. Grant one new probe test that the project's test command picks up, plus that command, and nothing else:

   `grants=("Edit(/$tree/test/verify-probe.test.js)" "Bash($check)")`

   Its reply lands in the report file. For Codex run `codex exec` with the model table and permitted sandbox options, in Herdr the [worker launch](herdr.md). An empty report, a refused test command or “inconclusive” proves nothing: fix the access and start again, or run the checks yourself and say so.
5. **If it can't answer** (the usage limit patterns in [workers](workers.md), or it exits before answering): remove it and start an authorized fallback once with the same brief, its family lines switched. Don't wait for a limit to reset. If the fallback fails too, tell the user both reasons.
6. **Use the findings:** re-run each repro yourself. A finding that reproduces goes to the worker that wrote the code while it's alive; if the user wrote it, or that worker is gone, to a fresh worker with a brief. Report to the user: who verified, a table (finding | evidence | reproduced by you? | fix), and what changes. Keep a useful probe by moving it into the change as a regression test. Afterwards the verifier's checkout should contain only that probe. Remove the probe and then the checkout without force. Keep anything unexpected and report it.
