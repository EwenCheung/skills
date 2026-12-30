# Verify by the other family

The cross-check is empirical. An independent verifier drives the real app the way a user would and reports **findings**: what it did, what happened, what should have happened, and the evidence. Reading the diff and listing opinions spends tokens without proving anything, so a point without a repro is dropped, or kept only as a question marked unverified.

Follow [worker isolation](workers.md) and [delivery limits](delivery.md). Keep product files read-only. Return findings in the response if no scoped evidence path is writable. Use it for risky work (auth, payments, personal data, deleting data, migrations, public APIs), a large PR, or when the user asks for a cross-check. Only small, low-risk changes with evidence can skip this check.

1. **Pick the verifier.** Use the other family only when authorized to share the relevant material. Otherwise use a permitted independent session or verify directly and report the limitation. Check it can answer: `command -v codex` / `command -v claude`; `codex login status` / `claude auth status`; for Codex, the quota check in SKILL.md. On a failure, use a fresh session of the family that wrote the change and tell the user which family verified and why.
2. **Give it a checkout** with a unique task slug. Substitute that same slug in the evidence path and launch command. Example: `git worktree add --detach .work/trees/<task>-verify <branch>`, using only isolated test settings. Without Git use an isolated copy of the project.
3. **Brief** (the workers.md template), with:
   - Task: verify `<branch>` against `<base>`. Use the project's verify skill in `.agents/skills/verify-<app>/`. If there is none, run the relevant checks directly. Creating a new verification skill is a separate task for the lead on request.
   - Drive every flow the change touches, plus the unhappy paths: bad input, empty state, a repeat, the error path. Run the test suite too.
   - Prove it empirically: each finding with its steps, actual result, expected result, and the artifact (command output, response body, screenshot, log line). No finding: say what was driven and show the evidence.
   - Limits: change no product code; write only evidence (in `<project>/.work/<task>/`), and isolated scratch data the verify skill names. Data: only a disposable database or isolated copy and test accounts. Never run destructive checks against the user’s working data. Check targets before copying settings. For a shared or production target, stop and request an isolated test environment. Let the lead handle separately requested reusable skills after verification.
4. **Start it** with the verifier command from SKILL.md's model table. Without Herdr, one shot, run in the verify checkout in the background: the Codex command as `codex exec` with its sandbox flags, or `claude -p` with the Claude flags. In the Herdr App, in the workers tab (no workers tab yet: `--label herdr.space=<space>`, as in references/herdr.md), launched like a worker:
   ```bash
   hc run --bg --name "<task>-verify" --cwd "$PWD/.work/trees/<task>-verify" --label herdr.tab=<workers tab> -- \
     <Codex verifier command> "Read $B and do what it says."
   hc run --bg --name "<task>-verify" --cwd "$PWD/.work/trees/<task>-verify" --label herdr.tab=<workers tab> -- \
     env CLAUDE_CODE_RETRY_WATCHDOG_MAX_USAGE_LIMIT_WAIT_MS=60000 <Claude verifier command> "Read $B and do what it says."
   ```
5. **If it can't answer** (the quota patterns in SKILL.md, or it exits before answering): remove it and start an authorized fallback once with the same brief, its family lines switched (SKILL.md, quota fallback). Don't wait for a limit to reset. If the fallback fails too, tell the user both reasons.
6. **Use the findings:** re-run each repro yourself. A finding that reproduces goes to the worker that wrote the code while it's alive; if the user wrote it, or that worker is gone, to a fresh worker with a brief. Report to the user: who verified, a table (finding | evidence | reproduced by you? | fix), and what changes. Afterwards, `git -C <verify worktree> status` should be clean. Preserve unexpected changes and stop cleanup if it is dirty. Move or publish a requested verification skill only within the agreed scope. Then remove the verifier and its worktree; `.work/<task>/` keeps the evidence until the PR merges.
