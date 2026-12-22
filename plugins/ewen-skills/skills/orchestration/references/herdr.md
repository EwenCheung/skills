# Workers in the Herdr App

The Herdr App shows every worker as a terminal the user can watch. You stay in the `lead` tab; workers run in a `workers` tab.

Syntax: `hc --help`, `hc run --help`, `herdr-app commands`. IDs come from JSON output; never guess them. Terminal Herdr (`HERDR_ENV=1`, no `HC_TERMINAL_ID`): the same steps with the herdr skill's commands.

**If you are Codex:** besides what SKILL.md lists, your sandbox blocks `hc` and `herdr-app`. Request them outside the sandbox too; the first time, suggest the user answers "don't ask again" for commands starting with `hc`.

## Layout

- Your place: `hc get "$HC_TERMINAL_ID" --json` → `labels["herdr.space"]`, `labels["herdr.tab"]`.
- **Lead tab**, once: `herdr-app do tab.rename --id <your tab> --name lead`, then `herdr-app do terminal.pin --terminal $HC_TERMINAL_ID --pinned true`.
- **Workers tab**, at most 2×2: the first worker started with `--label herdr.space=<space>` opens it; read its tab from `hc get <worker> --json` and rename it `workers`. Later workers, verifiers included, join with `--label herdr.tab=<workers tab>`.
- **A 5th live worker:** start it without a `herdr.*` label (it still runs as your child). When a pane frees up, `herdr-app do terminal.park --terminal <done>` and `herdr-app do terminal.keep --terminal <waiting>`.
- Workers never take the user's selected tab.

## Start a worker

A coding worker gets its own worktree inside the project, in its family's folder: `git worktree add .claude/worktrees/<task> -b <branch>` (Claude) or `.codex/worktrees/<task>` (Codex). Its brief ends the report with `hc send <lead-id> "<report>"` (a Codex worker: commit nothing; the report is its last message). A coding worker's prompt starts with `/implement` or `$implement` (SKILL.md); a launch prompt counts as the user typing, so it works for skills only a person can start. Inside a double-quoted shell string write `\$implement`: a bare `$implement` is a shell variable and vanishes. A read-only worker's prompt is "Read $B and do what it says."

```bash
hc run --bg --name billing-ui --cwd "$PWD/.claude/worktrees/billing-ui" --label herdr.space=<space> -- \
  env CLAUDE_CODE_RETRY_WATCHDOG_MAX_USAGE_LIMIT_WAIT_MS=60000 \
  <Claude worker command, from the model table> --effort medium "/implement the billing settings page. Read $B first."
hc run --bg --name export-api --cwd "$PWD/.codex/worktrees/export-api" --label herdr.tab=<workers tab> -- \
  <Codex worker command, from the model table> -c model_reasoning_effort=medium \
    -s workspace-write -c sandbox_workspace_write.network_access=true \
    -c "sandbox_workspace_write.writable_roots=[\"$PWD/.work\"]" "\$implement the export API. Read $B first."
```

`hc run` has no `--env` flag: use `-- env VAR=value <command>`.

**Codex workers** are sandboxed too, and nobody watches their approval prompts. Start them with `-s workspace-write -c sandbox_workspace_write.network_access=true` and the project's `.work/` as an extra writable folder (`-c 'sandbox_workspace_write.writable_roots=["<project>/.work"]'`): without network they can't install packages or reach the app on localhost, and without the extra folder they can't save evidence (both tested). `.git` stays read-only, so their brief says: leave the work uncommitted, save a new verify skill as `verify-<app>/` at the worktree root, and end with the report as the last message instead of `hc send`. When `hc wait` returns, read it with `hc read <t>`, check it, then commit on the worker's branch yourself (and move a verify skill into `.agents/skills/`).

## Watch

- Wait with `hc wait --children all` or `hc wait <t>`, run in the background (Claude: a background command, so you stay free for the user and hear when it returns); read with `hc read <t>`. A Claude worker's `hc send` report may arrive first; a Codex worker sends none, so `hc wait` is how you learn it finished.
- Redirect: `hc send <t> "<change>" --if idle`, or `hc interrupt <t>` first when it's heading the wrong way.
- Stop a worker (quota fallback): `hc kill <t>`, `hc rm <t>`.
- Finished: `hc rm <t>` after it exits. The empty workers tab closes by itself.
