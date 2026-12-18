# Verify by the other family

The cross-check is empirical. A verifier from the model family that did *not* write the change drives the real app the way a user would and reports **findings**: what it did, what happened, what should have happened, and the evidence. Reading the diff and listing opinions spends tokens without proving anything, so a point without a repro is dropped, or kept only as a question marked unverified.

Use it for risky work (auth, payments, deleting data, migrations, public APIs), a large PR, or when the user asks for a cross-check. A small change already proven by its own evidence doesn't need it.

1. **Pick the verifier:** the other family. Check it can answer: `command -v codex` / `command -v claude`; `codex login status` / `claude auth status`; for Codex, the quota check in SKILL.md. On a failure, use a fresh session of the same family and tell the user which family verified and why.
2. **Give it a checkout** in the verifier's family folder: `git worktree add --detach .codex/worktrees/verify <branch>` (a Claude verifier: `.claude/worktrees/verify`), plus the `.env*` files copied in when they exist.
3. **Brief** (the SKILL.md template), with:
   - Task: verify `<branch>` against `<base>`. Use the project's verify skill in `.agents/skills/verify-<app>/`. If there is none, create it first: the launch prompt starts with `/create-verification-skill` (Claude) or `\$create-verification-skill` (Codex, escaped inside double quotes), stored as the opening setup says, and keep it: the next verifier reuses it.
   - Drive every flow the change touches, plus the unhappy paths: bad input, empty state, a repeat, the error path. Run the test suite too.
   - Prove it empirically: each finding with its steps, actual result, expected result, and the artifact (command output, response body, screenshot, log line). No finding: say what was driven and show the evidence.
   - Limits: change no product code; write only evidence (in `<project>/.work/verify/`), the verify skill, and scratch data the verify skill names. Data: a local or throwaway database and test accounts only. Before the brief, read the copied `.env*`: if it points at a shared or production service, ask the user first. A Codex verifier saves a new verify skill as `verify-<app>/` at the checkout root (its sandbox keeps `.agents/` read-only) and ends with its report as its last message.
4. **Start it** in the workers tab (no workers tab yet: `--label herdr.space=<space>` instead, as in SKILL.md's Layout):
   ```bash
   hc run --bg --name verify --cwd "$PWD/.codex/worktrees/verify" --label herdr.tab=<workers tab> -- \
     codex -m gpt-6.2-sol -c model_reasoning_effort=high -s workspace-write -c sandbox_workspace_write.network_access=true \
       -c "sandbox_workspace_write.writable_roots=[\"$PWD/.work\"]" "Read $B and do what it says."
   hc run --bg --name verify --cwd "$PWD/.claude/worktrees/verify" --label herdr.tab=<workers tab> -- \
     env CLAUDE_CODE_RETRY_WATCHDOG_MAX_USAGE_LIMIT_WAIT_MS=60000 \
     claude --model opus --effort high --permission-mode acceptEdits --add-dir "$PWD/.work" "Read $B and do what it says."
   ```
   Without Herdr, one shot, run in the verify checkout: the same `codex` command as `codex exec`, or `claude -p` with the same flags.
5. **If it can't answer** (the quota patterns in SKILL.md, or it exits before answering): remove it and start the fallback once with the same brief, its family lines switched (SKILL.md, quota fallback). Don't wait for a limit to reset. If the fallback fails too, tell the user both reasons.
6. **Use the findings:** re-run each repro yourself. A finding that reproduces goes to the worker that wrote the code (`hc send` while it's alive); if the user wrote it, or that worker is gone, to a fresh worker with a brief. Report to the user: who verified, a table (finding | evidence | reproduced by you? | fix), and what changes. Afterwards, `git -C <verify worktree> status` shows nothing but a verify skill the verifier saved. A verify skill made in this run (moved into `.agents/skills/` with its link, if a Codex verifier saved it at the root) goes to main through its own small PR. Then remove the verifier and its worktree; `.work/verify/` keeps the evidence until the PR merges.
