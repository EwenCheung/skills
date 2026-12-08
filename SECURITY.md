# Security

- **What runs on your machine:** one hook of ours (reads one file, no network, no writes), a doctor script that runs only when you ask, and the hooks of two third-party plugins (ponytail, codex), each pinned to a commit we reviewed.
- **How we check it:** every pull request runs automatic checks (script lint, plugin validation, a secret scan, tests that prove the hook's and the doctor's behaviour). A monthly job reports upstream changes before any pin moves.
- **Found a problem?** Report it privately: [Report a vulnerability](https://github.com/EwenCheung/skills/security/advisories/new). Please don't open a public issue for it.

Claude Code runs a plugin's hooks as soon as the plugin is installed. Codex asks you to approve each hook, and asks again after every update of its plugin (tested 2026-12-07). Each of our hooks has a name that says what it does, and Codex shows that name on its approval screen.

## What runs on your machine

### Our plugins

| Part | When it runs | Reads | Writes | Network | Secrets |
|---|---|---|---|---|---|
| working-with-agent: `hooks/session-start.sh` | Start of every session (Codex: after you approve it) | `core.md`; two environment variables (`HC_TERMINAL_ID`, `HERDR_ENV`) to pick the Herdr part; whether `~/.config/ewen-skills/setup-ok` exists, to remind the agent to suggest `/check-full-setup` until the setup is done | Nothing. It prints the opening setup for the agent to read. Its Python runs isolated (`-I`), so code in the project you open can't run through it | None | None |
| working-with-agent: `herdr-orchestration`, `browser-tools` skills | When the agent reads them | Text only | — | — | — |
| working-with-agent: `setup-a-project` skill | When you start a project | Text only. It tells the agent to check git, the GitHub link and Herdr, and ask you. Only **if you pick yes**: `git init`, and `gh repo create --private` (or `git remote add` for a repo you name). Then it writes what the project is into `AGENTS.md` and `CLAUDE.md` (adding to them if they exist, never overwriting), commits, pushes if there's a GitHub remote, and sets up the lead (`herdr-app` / `hc`) | Your project's `AGENTS.md`, `CLAUDE.md`, `.gitignore` and one commit | GitHub, through your `gh` login | None. Logins are yours to do |
| working-with-agent: `second-opinion` skill | When the agent cross-checks work | Text only. It tells the agent to start the other tool (`codex` or `claude`) **read-only** (Codex `-s read-only`, Claude plan mode) in a Herdr tab, with a brief in a temporary file | The brief file, deleted afterwards | The reviewer uses its own account | None. Inside Codex's sandbox it asks you before running outside it |
| working-with-agent: `advisor` skill | At a hard moment, a few times per task at most | Text only. Codex: one `codex exec -s read-only` call to a stronger model; Claude: its built-in advisor or one `claude -p` in plan mode | Nothing | The model call | None. Inside Codex's sandbox it asks you first |
| ewen-setup: `.mcp.json` | When Claude Code or Codex starts | — | — | **context7**: Context7's hosted server (`https://mcp.context7.com/mcp/oauth`), with a browser login you do once per tool. **playwright**: `npx -y @playwright/mcp@0.0.86`, an exact version, runs locally and opens a visible browser | No token in any file: Context7 uses its own OAuth login, which each tool stores |
| ewen-setup: `check-full-setup` `scripts/check.sh` | Only when you run `/check-full-setup` | Tool versions; plugin and MCP lists from the `claude` and `codex` commands (as JSON, never printed raw); `~/.claude.json`, `~/.claude/settings.json` and `~/.codex/config.toml` (server names, whether a token sits there in plain text, whether ours is switched off); whether the setup marker exists | Nothing. Its Python runs isolated (`-I`) | `gh auth status` (gh's telemetry off). Without `--quick`: `claude mcp list` (tests the servers) and `git ls-remote` against GitHub (is a newer catalog there?) | Never printed: it says only that a token is there |
| ewen-setup: fixes (`references/fixes.md`) | Only after you say yes, one fix at a time, with the command shown first | — | What the fix says (install a plugin, switch off one of our MCP servers, write the setup marker) | As the install needs | You do logins yourself. The agent never asks for a token and never writes Codex hook approvals |
| ewen-setup: `scripts/reset-agents.sh` ("start fresh") | Only after you say yes, and as a dry run first | Plugin and marketplace lists, skill folders, MCP settings | With `--apply`: **moves** personal skills, agents, commands and old plugin caches into `~/agent-setup-backup-<date-time>/`, copies the config files there, then uninstalls user-added plugins, marketplaces and MCP servers. It writes a `restore.sh` there that puts everything back | None (local `claude` / `codex` commands) | The copies of your config files stay in your home folder only |

### Third-party plugins

Each is pinned to one commit. Claude Code and Codex install exactly that commit; we tested both.

| Plugin | Runs code by itself? | In short |
|---|---|---|
| mattpocock-skills | No | 27 skills (text) |
| superpowers-picks | No | 2 skills (text) |
| herdr | No | 1 skill (text) |
| frontend-design | No | 1 skill (text) |
| playwright-cli | No | 1 skill (text) for the Playwright CLI, which `/check-full-setup` installs at the matching version (0.1.25). Its header lets Claude run `playwright-cli` and `npx playwright` commands without asking while the skill is active |
| socratic-tutor | No | 1 skill (text). Its "save state" prints a block in the chat; it writes no files |
| ponytail | **Yes**: 3 hooks + a panel in Claude Code | Reads your prompts and project file names. Writes mode flags and per-turn cost rows under `~/.claude/` and `~/.config/ponytail/`. Sends nothing over the network unless you set its `webhookUrl` option |
| codex (Claude Code only) | **Yes**: 3 hooks | Saves session ids for its own commands and stops its background jobs when a session ends. Its Stop-time review is **off** unless you turn it on with `/codex:setup --enable-review-gate`. Only then does it call OpenAI after each turn |

Full details, file by file: [docs/security/third-party-review.md](docs/security/third-party-review.md).

## How we check

On every pull request and every push to `main`, the [checks workflow](.github/workflows/checks.yml) runs these on Linux, and the two behaviour tests on macOS too:

| Check | What it proves |
|---|---|
| shellcheck | The shell scripts have none of the common mistakes shellcheck finds (unquoted variables, broken tests, …) |
| `claude plugin validate .` | The catalog and plugin manifests are valid |
| `tests/policy.py` | Every third-party plugin is pinned to a commit with a row in the review record; every hook we ship has a name and a time limit; this file names every hook and plugin; every Python call in our scripts runs isolated (`-I`); our scripts use no here-documents (macOS's bash writes those to temp files) |
| `tests/test-hook.sh` | The hook prints the right opening setup, even when run from a folder with trap `json.py` / `tomllib.py` files, and never imports them. On macOS it runs under `/bin/bash` 3.2 in a sandbox that forbids all writes and network, like Codex's. On Linux, `strace` records every system call it makes, and the test fails on any network socket, file write, delete or rename. The test first checks itself on a planted bad command |
| `tests/test-check.sh` | The doctor runs against a fake home folder with fake tokens, from a folder with trap Python files (on macOS also in the no-write sandbox): it flags the plain-text tokens, never prints one, changes no file and never imports the traps |
| gitleaks (whole git history) | No token or key was ever committed |

Every tool the checks download is pinned to a version and a checksum, and every GitHub Action is pinned to a commit. The workflows have read-only access. The monthly [upstream-watch](.github/workflows/upstream-watch.yml) job may also open issues. Dependabot proposes updates to the pinned Actions.

A baseline security review of the whole repository found one high-severity problem, and testing in Codex's sandbox found a second problem. Both are fixed, with tests that guard them: [docs/security/baseline-review-2026-12-07.md](docs/security/baseline-review-2026-12-07.md).

## What we don't promise

- Our reviews of third-party plugins cover their manifests, hooks and hook scripts at the pinned commit. They are not a full audit, and they don't cover those projects' own dependencies or the MCP servers.
- A test proves behaviour in the cases it runs. It is evidence, not a guarantee.

## Reporting a problem

1. Go to [Report a vulnerability](https://github.com/EwenCheung/skills/security/advisories/new) (Security tab → Advisories). Only the maintainer can see it.
2. Say what is wrong, which file, how to reproduce it, and what an attacker could do with it.
3. We reply in the advisory. When it's fixed, we publish the advisory with credit if you want it.

If the problem is in a third-party plugin, please report it to that project as well. Here we move the pin to a fixed commit, or remove the plugin.

Only the latest version on `main` gets fixes.
