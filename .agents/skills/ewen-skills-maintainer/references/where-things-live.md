# Where things live, and when each file must change

Paths are as of this writing. If one has moved, `git log --follow` or a search finds it; then fix this file in the same PR.

## Catalog and plugins

| File | Holds | Change it when |
|---|---|---|
| `.claude-plugin/marketplace.json` | The catalog: every plugin, its source, and for third-party plugins the pinned `sha`. `metadata.version` is the catalog version | Adding or removing a plugin, moving a pin, changing which third-party skills ship (`strict: false` + `skills`). Raise `metadata.version` |
| `plugins/<ours>/.claude-plugin/plugin.json` | Our plugin's name, `version`, description | **Every** change to anything inside that plugin: raise `version` |
| `plugins/working-with-agent/core.md` | The opening setup injected at each session start: Ewen's rules and the "When → Use" skill table (rule 10) | A skill should be used in a new situation, a rule changes, or a skill the table names is renamed or removed |
| `plugins/working-with-agent/hooks/` | `hooks.json` (with `statusMessage` + `timeout`) and `session-start.sh` | Changing what the start-up hook does. Also update SECURITY.md and the hook test |
| `plugins/<ours>/skills/<name>/` | Our skills: `SKILL.md`, `evals/` (test cases), optional `scripts/`, `references/` | Always through skill-creator |

## The entry plugin (`ewen-setup`) and its doctor (`check-full-setup`)

Paths below are under `plugins/ewen-setup/`.

| File | Holds | Change it when |
|---|---|---|
| `.claude-plugin/plugin.json` | `dependencies`: every other plugin in the catalog, so `claude plugin install ewen-setup` installs all of them (Codex ignores this list) | A plugin is added or removed. Raise `ewen-setup`'s version. Policy checks it matches the catalog |
| `.mcp.json` | The MCP servers we ship: Context7 (hosted, OAuth login) and Playwright MCP (`npx -y @playwright/mcp@<exact version>`) | Adding a server or moving a version (exact versions only: policy). Also update `OUR_PW_PKG` in `check.sh`, `fixes.md` (the `deniedMcpServers` entry) and SECURITY.md |
| `skills/check-full-setup/scripts/check.sh` | The facts. `ALL` (both tools) and `CLAUDE_ONLY` (approved exceptions) list the plugins; `RETIRED` lists dropped plugins to clean up; `PW_CLI_VERSION` is the Playwright CLI version the `playwright-cli` skill is written for. Every check prints `STATUS\tAREA\tID\tDETAIL` | A plugin is added or removed, a pin moves the Playwright CLI version, or a new thing must be checked. Python calls use `python3 -I`; no here-documents (policy) |
| `skills/check-full-setup/scripts/reset-agents.sh` | "Start fresh": dry run by default; `--apply` moves the old setup into `~/agent-setup-backup-<date-time>/` with a `restore.sh` | What "start fresh" covers changes |
| `skills/check-full-setup/references/fixes.md` | The fix command for each check ID | A new check ID, or a fix changed |
| `skills/check-full-setup/SKILL.md` | The flow: run → keep or start fresh → one table → fix one at a time after yes → setup marker | The flow changes (through skill-creator) |
| `tests/test-check.sh`, `tests/fixtures/` | The doctor run against a fake home with fake tokens; fake `claude`/`codex` commands that print plugin and MCP lists | Expected output changes, e.g. a new check ID |

The opening setup (`plugins/working-with-agent/hooks/session-start.sh`) reminds the agent to suggest `/check-full-setup` until the doctor writes `~/.config/ewen-skills/setup-ok`.

## Trust and checks

| File | Holds | Change it when |
|---|---|---|
| `SECURITY.md` | What each part runs, reads, writes, sends. Tables for our parts and for third-party plugins | Any new or changed hook, script or skill of ours, or any third-party plugin added, removed or re-pinned. `tests/policy.py` requires every third-party plugin name and every hook script to appear here |
| `docs/security/third-party-review.md` | The pins table (`\| name \| \`sha\` \| version \| runs code? \| reviewed \|`), how we review, what each plugin does, how to update a pin | Every new pin or moved pin. CI fails if a pinned `sha` has no row |
| `tests/policy.py` | Repo rules CI enforces: pins and review rows; named, time-limited hooks; SECURITY.md coverage; `python3 -I`; no here-documents; the catalog, `ewen-setup`'s dependencies and `check.sh` agree; only approved Claude-only plugins; exact versions (no `@latest`); a changed plugin of ours has a raised version (compared with `origin/main`) | A new rule we want enforced forever |
| `.github/workflows/checks.yml` | The PR checks | A new kind of check |
| `scripts/upstream-watch.py` + `.github/workflows/upstream-watch.yml` | Monthly issue listing upstream changes since each pin. Reads the catalog, so new pins are covered automatically | Rarely |

## Docs for people

| File | Holds | Change it when |
|---|---|---|
| `README.md` | Install lines, first steps, the "typical day" table, the plugin table ("What's in the marketplace"), update, troubleshooting, maintainer notes | Any plugin added or removed, a new skill users should know about, an install or update step changing |
| `docs/adr/NNNN-*.md` | Decisions: context, decision, alternatives, consequences | A decision is made or overturned (mark the old one superseded) |
| `docs/specs/*.md` | Designs, including ones in progress | Before building something structural |
| `docs/session-notes/*.md` | Handoff for the next session: state, open items | Work spans sessions |

## Project-level (this skill)

| Path | Holds |
|---|---|
| `.agents/skills/ewen-skills-maintainer/` | This skill. Codex reads project skills here |
| `.claude/skills/ewen-skills-maintainer` | A link to the folder above, so Claude Code reads the same copy |

It's marked `metadata.internal: true` so `npx skills add EwenCheung/skills` doesn't hand it to users. It's for maintaining this repo only.
