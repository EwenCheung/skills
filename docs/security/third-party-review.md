# Third-party plugins: review record

Every third-party plugin in the catalog is pinned to one commit (`source.sha` in `.claude-plugin/marketplace.json`). Claude Code and Codex both install exactly that commit, for `url` and `git-subdir` sources alike (tested 2026-12-07: pinned to an older commit, both tools installed the older files).

A pin changes only in a pull request that also updates this file. The CI policy check (`tests/policy.py`) fails if a pinned commit has no row here.

## Pins

| Plugin | Pinned commit | Upstream version | Runs code by itself? | Reviewed |
|---|---|---|---|---|
| mattpocock-skills | `c31e1691f9d22911b0819d8bf8e4624fdf190a9f` | 1.3.2 | No: skills only | 2026-12-07 |
| superpowers-picks | `22f0b463e7a5e579904dd6211a520321035526f7` | n/a (2 skills) | No: skills only | 2026-12-07 |
| herdr | `fc0f99a5c54e40e60270c4f91c20ebaef03bb924` | n/a (1 skill) | No: skill only | 2026-12-07 |
| ponytail | `ebd8654c2c627f721eb8f9c0d1bd4090a29f9e10` | 5.3.3 | **Yes: 3 hooks + a Claude Code band** | 2026-12-07 |
| frontend-design | `669039194fe272fe458c3c112cb6441b6dcc25a2` | 1.1.1 | No: skill only | 2026-12-07 |
| playwright-cli | `c872a33cec77fa03c28fa7c6d1ad99d15d04ce42` | 0.1.25 (release tag) | No: skill only (pre-approves its own CLI commands in Claude) | 2026-12-07 |
| socratic-tutor | `45a7e47ad18b692e0df94df5619bc38b482f3d51` | n/a (1 skill) | No: skill only | 2026-12-07 |
| codex | `db52e28f4d9ded852ab3942cea316258ae4ef346` | 1.0.6 | **Yes: 3 hooks** (Claude Code only) | 2026-12-07 |
| pstack-verify | `ecaecf2a4bcdf75d2e0ebfcd3a20dcdbcb2320a8` | 0.15.51 (2 of its skills) | No: skills only | 2026-12-08 |
| skill-creator | `c089d18a459b7dbe7f9bef0b72051eff412c5f80` | n/a (1 skill) | No hooks. Its scripts run only when you run its tests (Claude Code only) | 2026-12-08 |

## How we review

For each pinned commit we read the plugin manifest (`plugin.json`: hooks, MCP servers, options), every hook definition, and every script a hook runs. We search those scripts for network calls, process launches and file writes, then read each hit. A skill is text the agent reads. Scripts that ship inside a skill run only when the agent runs them during a task, and they go through the agent's normal permission prompts, so they are listed but not audited line by line. We do not audit the upstream projects' own dependencies.

## What each plugin does

### Skills only: mattpocock-skills, superpowers-picks, herdr, frontend-design, playwright-cli, socratic-tutor

- **mattpocock-skills**: 27 skills (tdd, to-spec, to-tickets, implement-spec, diagnosing-bugs, research, grill-me, …). No hooks, no MCP servers. Two skills carry template scripts (`diagnosing-bugs/scripts/hitl-loop.template.sh`, `wizard/template.sh`) that the agent copies or runs only while doing that task.
- **superpowers-picks**: only `verification-before-completion` and `receiving-code-review` from obra/superpowers (Markdown only).
- **herdr**: only the `herdr` skill from herdrdev/herdr (Markdown only).
- **frontend-design**: one skill (Markdown only), from Anthropic's official plugin repo.

### playwright-cli (microsoft/playwright-cli, Apache-2.0)

Pinned at the `v0.1.25` release, the same version `/check-full-setup` installs for the CLI, so the skill and the program match. We ship only `skills/playwright-cli` (`SKILL.md` + 10 reference files); no hooks, scripts or MCP servers. Read in full at the pin. Worth knowing:
- **Pre-approved commands.** Its header (`allowed-tools: Bash(playwright-cli:*) Bash(npx playwright:*) Bash(npx --no-install playwright:*)`) lets Claude run those commands without asking while the skill is active. They drive a browser; they don't touch other files.
- **Unpinned install fallback.** If the CLI is missing, it suggests `npm install -g @playwright/cli@latest`. Our doctor installs `@0.1.25` first, so that path isn't normally reached.
- **Your real browser.** It can attach to your own Chrome (`attach --extension` / `--cdp`) only if you set that up; by default the profile is in memory and snapshots go to the project's `.playwright-cli/` folder.
- **PR attachments.** It shows how to upload screenshots and videos with `gh pr comment --attach`. Our opening setup asks before anything outward-facing.

### socratic-tutor (janestreet/agent_skills, MIT)

One `SKILL.md` (854 words), read in full at the pin. Text only: no files written, no network, no secrets. "save state" prints a block in the chat for you to keep.

### ponytail (hooks run in Claude Code and, after you approve them, in Codex)

| Hook | When | What it reads | What it writes | Network |
|---|---|---|---|---|
| `ponytail-activate.js` | SessionStart | its config (`~/.config/ponytail/config.json`); the project's file list (`git ls-files`) and the start of source files, to build a short "what already exists" map | the mode flag (below). Claude Code only: a copy of its status-line script in `~/.claude/` and a one-time "already offered" flag there. It never edits your settings file: it asks the agent to offer the status-line change | none |
| `ponytail-mode-tracker.js` | every prompt you send | your prompt, to spot `/ponytail …` commands | the mode flag: `~/.claude/.ponytail-active` and `~/.claude/ponytail-modes/<project hash>` (in Codex: the plugin's data folder); `~/.config/ponytail/config.json` only when you change the default mode | none |
| `ponytail-subagent.js` | SubagentStart | the current mode flag | nothing | none |

- `/ponytail band import` (only when you type it) reads your Claude Code transcripts in `~/.claude/projects/` and adds cost, time and token rows to CSV files in `~/.config/ponytail/band/`.
- **The band** (a panel above the Claude Code prompt) writes one CSV row per turn to `~/.config/ponytail/band/` (option `ledger`, on by default). It sends that row to a web address **only if you set the `webhookUrl` option**, which is empty by default.

### codex (Claude Code only; Codex does not install it)

| Hook | When | What it does | Network |
|---|---|---|---|
| `session-lifecycle-hook.mjs` SessionStart | each session | adds the session id, transcript path and plugin data path to Claude Code's session environment file (`CLAUDE_ENV_FILE`) | none |
| `session-lifecycle-hook.mjs` SessionEnd | each session end | stops the plugin's own background Codex jobs and broker for that session, and updates its state file | none (local socket to its own broker) |
| `stop-review-gate-hook.mjs` Stop | each time Claude stops | **off by default.** Only after you run `/codex:setup --enable-review-gate` does it run a Codex review of the turn (up to 15 minutes), which calls OpenAI | only when enabled |

The plugin's commands (`/codex:review`, `/codex:adversarial-review`, `/codex:transfer`, …) run the Codex CLI, which talks to OpenAI, only when you use them.

### pstack-verify (cursor/plugins, `pstack/skills`, MIT, by Lauren Tan)

We ship two of pstack's ~50 skills, `create-verification-skill` and `maintain-verification-skill`, both text only (no scripts, hooks or MCP servers in those folders; the plugin's other skills and its two agents aren't listed, so they don't load). Both are user-invoked: a person types them, or the lead starts a worker with one as its first message. They tell the agent to write a project-local verify skill, launch the app, drive it and keep evidence files; `maintain-verification-skill` may open one PR that changes only that verify skill. We pin the `pstack/skills` folder, not a plugin folder: tested 2026-12-09, a folder with pstack's `plugin.json` makes Claude report conflicting manifests, and makes Codex either refuse the name or load all ~60 skills (including its own `tdd` and `teach`). The `harness/pstack/claude-code` copies differ only by a line pointing to a Cursor-to-Claude name table; core.md carries the one mapping that matters (`.cursor/skills/` → `.agents/skills/`). Tested in Codex 2026-12-08 on a sample CLI: it generated the skill and drove 14 actions with evidence; Codex's sandbox protects `.agents/`, so saving the generated skill there needs one approval.

### skill-creator (anthropics/claude-plugins-official, Apache-2.0; Claude Code only)

One skill, no hooks, no MCP server. Codex doesn't get it: Codex ships its own built-in `skill-creator` (a writing guide, a scaffold script and a validator, without the test loop). Its Python scripts (about 2,400 lines, read at the pin) run only when you run a skill test with it:
- `scripts/run_eval.py`, `run_loop.py`, `improve_description.py`: start `claude -p` as a subprocess, with your Claude Code login (plan usage, no API key). `run_eval.py` writes a temporary command file into the project's `.claude/commands/` and deletes it afterwards.
- `eval-viewer/generate_review.py`: a review page served on `127.0.0.1` only, opened in your browser. **Before it starts, it stops whatever process is listening on that port** (default 3117, via `lsof` and SIGTERM). Pick a free port with `--port` if 3117 is in use.
- `aggregate_benchmark.py`, `package_skill.py`, `quick_validate.py`: read and write files in the test workspace only.
No other network calls.

## Updating a pin

1. The monthly `upstream-watch` workflow opens an issue listing the commits and changed files since each pin.
2. Review the changes with the method above, paying most attention to hooks, scripts and `plugin.json`.
3. In one pull request, change `source.sha` in `.claude-plugin/marketplace.json`, update the row and notes here, and bump `metadata.version` in the catalog.
