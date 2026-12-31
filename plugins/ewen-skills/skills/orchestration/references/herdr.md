# Workers in the Herdr App

The Herdr App shows every worker as a terminal the user can watch. You stay in the `lead` tab; workers run in a `workers` tab.

Syntax: `hc --help`, `hc run --help`, `herdr-app commands`. IDs come from JSON output; never guess them. Terminal Herdr (`HERDR_ENV=1`, no `HC_TERMINAL_ID`): the same steps with the herdr skill's commands.

Before starting, tell the user in one line what is running and how it will be checked. Probe `hc` and `herdr-app` within current permissions. If either fails, request only missing access where supported or build sequentially without Herdr. Include a safe dependency preflight in the brief. Check the lockfile and install only missing, approved dependencies before running checks.

## Layout

- Your place: `hc get "$HC_TERMINAL_ID" --json` → `labels["herdr.space"]`, `labels["herdr.tab"]`.
- **Lead tab**, once: `herdr-app do tab.rename --id <your tab> --name lead`, then `herdr-app do terminal.pin --terminal $HC_TERMINAL_ID --pinned true`.
- **Workers tab**, at most 2×2: the first worker started with `--label herdr.space=<space>` opens it; read its tab from `hc get <worker> --json` and rename it `workers`. Later workers, verifiers included, join with `--label herdr.tab=<workers tab>`.
- **A 5th live worker:** start it without a `herdr.*` label (it still runs as your child). When a pane frees up, `herdr-app do terminal.park --terminal <done>` and `herdr-app do terminal.keep --terminal <waiting>`.
- Workers never take the user's selected tab.

## Start a worker

Read [workers](workers.md) first. Use the parent directory from the worktree recipe. The lead starts each worker in its own prepared tree. Use the narrowest per-task scratch directory. Never grant access to other worktrees or unrelated evidence.

Use the recorded integration tip for a spec ticket. Its brief ends the report with `hc send <lead-id> "<report>"` (a Codex worker: commit nothing; the report is its last message). Start each worker with the brief alone. The lead handles review and approved commits.

```bash
hc run --bg --name billing-ui --cwd "$parent/trees/billing-ui" --label herdr.space=<space> -- \
  env CLAUDE_CODE_RETRY_WATCHDOG_MAX_USAGE_LIMIT_WAIT_MS=60000 \
  <Claude worker command, from the model table> --effort medium "Read $B and do what it says."
hc run --bg --name export-api --cwd "$parent/trees/export-api" --label herdr.tab=<workers tab> -- \
  <Codex worker command, from the model table> -c model_reasoning_effort=medium \
    -s workspace-write \
    -c "sandbox_workspace_write.writable_roots=[\"$parent/export-api\"]" "Read $B and do what it says."
```

`hc run` has no `--env` flag: use `-- env VAR=value <command>`.

**Codex workers** are sandboxed too, and nobody watches their approval prompts. Start them with `-s workspace-write` and the task's evidence directory as an extra writable folder (`-c 'sandbox_workspace_write.writable_roots=["<parent>/<task>"]'`): enable network access only for a check that needs it and when the host and user allow it. Otherwise keep the sandbox defaults and report any blocked check. `.git` stays read-only, so their brief says: leave the work uncommitted, and end with the report as the last message instead of `hc send`. When `hc wait` returns, read it with `hc read <t>`, check it, then handle authorized commits yourself. Only create or move a verification skill on explicit request.

## Watch

- Wait with `hc wait --children all` or `hc wait <t>`, run in the background (Claude: a background command, so you stay free for the user and hear when it returns); read with `hc read <t>`. A Claude worker's `hc send` report may arrive first; a Codex worker sends none, so `hc wait` is how you learn it finished.
- Redirect: `hc send <t> "<change>" --if idle`, or `hc interrupt <t>` first when it's heading the wrong way.
- Stop a worker (quota fallback): `hc kill <t>`, `hc rm <t>`.
- Finished: `hc rm <t>` after it exits. The empty workers tab closes by itself.
