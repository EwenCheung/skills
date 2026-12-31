# Where things live, and when each file must change

Paths are as of this writing. If one has moved, `git log --follow` or a search finds it; then fix this file in the same PR.

## Catalog and plugins

| File | Holds | Change it when |
|---|---|---|
| `.claude-plugin/marketplace.json` | The catalog: every plugin, its source, and for third-party plugins the pinned `sha`. `metadata.version` is the catalog version | Adding or removing a plugin, moving a pin, changing which third-party skills ship (`strict: false` + `skills`). Raise `metadata.version` |
| `plugins/ewen-skills/.claude-plugin/plugin.json` | Our one plugin: name, `version`, description, and `dependencies` (every third-party plugin, so `claude plugin install ewen-skills` installs all; Codex ignores the list) | **Every** change inside the plugin: raise `version`. A plugin added or removed: the dependencies (policy checks they match the catalog) |
| `plugins/ewen-skills/core.md`, `routing.md` | Shared guidance for the startup hook and optional Ewen Flow packages | Change on Ewen’s spec. Update evals, rebuild with `python3 -I flow/build.py` and run `python3 -I tests/test-flow.py` |
| `plugins/ewen-skills/hooks/` | `hooks.json` (with `statusMessage` + `timeout`) and `session-start.sh` | Changing what the start-up hook does. Also update SECURITY.md and the hook test |
| `plugins/ewen-skills/skills/<name>/` | Our skills: `SKILL.md`, `evals/` (test cases), optional `scripts/`, `references/`. A router (`ui-design`) keeps its depth in `references/`. Ewen's own coding rules go in `coding-style`, nowhere else | Always through skill-creator. Policy fails on a skill that core.md (or a router core.md names) doesn't reach |
| `plugins/ewen-skills/.mcp.json` | The MCP server we ship: Context7 (hosted, OAuth login, no key) | Adding a server (exact versions only: policy). Also update `check.sh`, `fixes.md` (the `deniedMcpServers` entry) and SECURITY.md |

## The doctor (`check-full-setup`)

Paths below are under `plugins/ewen-skills/`.

| File | Holds | Change it when |
|---|---|---|
| `skills/check-full-setup/scripts/check.sh` | The facts. `ALL` (both tools) and `CLAUDE_ONLY` (approved exceptions) list the plugins; `RETIRED` lists dropped plugins to clean up; `PW_CLI_VERSION` is the Playwright CLI version the `playwright-cli` skill is written for. Every check prints `STATUS\tAREA\tID\tDETAIL` | A plugin is added or removed, a pin moves the Playwright CLI version, or a new thing must be checked. Python calls use `python3 -I`; no here-documents (policy) |
| `skills/check-full-setup/scripts/cleanup.py` | Clean and Reset previews, private backups and approved Reset actions | Keep references/clean.md, references/reset.md, SECURITY.md and Docker reset tests in sync |
| `skills/check-full-setup/references/fixes.md` | The fix command for each check ID | A new check ID, or a fix changed |
| `skills/check-full-setup/SKILL.md` | The flow: run → one table (the user's own setup wins on a clash) → fix one at a time after yes → setup marker | The flow changes (through skill-creator) |
| `tests/test-safety.py`, `tests/safety.json` | Safety rules that must stay word for word, and a fingerprint per safety file | Any edit to core.md, routing.md, the hook, setup-a-project or orchestration. Reread the diff for its meaning, then `python3 -I tests/test-safety.py --accept` |
| `tests/live/` | Real Claude Code and Codex runs in an isolated bench, with sanitized results | After a behaviour change: run the affected cases and save the results |
| `tests/test-check.sh`, `tests/fixtures/` | The doctor run against a fake home with fake tokens; fake `claude`/`codex` commands that print plugin and MCP lists | Expected output changes, e.g. a new check ID |

The doctor records a completed setup in `~/.config/ewen-skills/setup-ok`. The startup hook ignores that marker.

## Trust and checks

| File | Holds | Change it when |
|---|---|---|
| `SECURITY.md` | What each part runs, reads, writes, sends. Tables for our parts and for third-party plugins | Any new or changed hook, script or skill of ours, or any third-party plugin added, removed or re-pinned. `tests/policy.py` requires every third-party plugin name and every hook script to appear here |
| `docs/security/third-party-review.md` | The pins table (`\| name \| \`sha\` \| version \| runs code? \| reviewed \|`), how we review, what each plugin does, how to update a pin | Every new pin or moved pin. CI fails if a pinned `sha` has no row |
| `tests/policy.py` | Repo rules CI enforces: pins and review rows; named, time-limited hooks; SECURITY.md coverage; `python3 -I`; no here-documents; the catalog, `ewen-skills`' dependencies and `check.sh` agree; only approved Claude-only plugins; no orphan skills (reachable from core.md, a SECURITY.md row, evals); exact versions (no `@latest`); a changed plugin of ours has a raised version (compared with `origin/main`) | A new rule we want enforced forever |
| `.github/workflows/checks.yml` | The PR checks | A new kind of check |
| `scripts/upstream-watch.py` + `.github/workflows/upstream-watch.yml` | Monthly issue listing upstream changes since each pin. Reads the catalog, so new pins are covered automatically | Rarely |

## Docs for people

| File | Holds | Change it when |
|---|---|---|
| `README.md` | Native marketplace install, first check and two example prompts | First-run steps or plugin totals change |
| `docs/setup.md` | Setup modes, version, verification, updates, migration and troubleshooting | Setup behaviour, plugin version or totals change |
| `docs/guide.md` | Project walkthrough, capabilities and plugin inventory | Workflow, skill, plugin or command changes |
| `CONTRIBUTING.md` | Contributor notes | Maintainer workflow changes |
| `docs/adr/NNNN-*.md` | Decisions: context, decision, alternatives, consequences | A decision is made or overturned (mark the old one superseded) |
| `tests/e2e/` | Docker scenarios acting as new users (`run.sh` serves the working tree) | Install lines, plugin lists or doctor output change |

## Project-level (this skill)

| Path | Holds |
|---|---|
| `.agents/skills/ewen-skills-maintainer/` | This skill. Codex reads project skills here |
| `.claude/skills/ewen-skills-maintainer` | A link to the folder above, so Claude Code reads the same copy |

It's marked `metadata.internal: true` so `npx skills add EwenCheung/skills` doesn't hand it to users. It's for maintaining this repo only.
