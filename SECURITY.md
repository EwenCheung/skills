# Security

- **What runs on your machine:** one hook of ours (reads two bundled text files; no network, no writes), an optional setup guide, a doctor and a Clean and Reset helper that run only when you ask, and the hooks of two third-party plugins (ponytail, codex), each pinned to a commit we reviewed.
- **How we check it:** every pull request runs automatic checks (script lint, plugin validation, a secret scan, tests that prove the hook's and the doctor's behaviour). A monthly job reports upstream changes before any pin moves.
- **Found a problem?** Report it privately: [Report a vulnerability](https://github.com/EwenCheung/skills/security/advisories/new). Please don't open a public issue for it.

Claude Code runs a plugin's hooks as soon as the plugin is installed. Codex asks you to approve each hook, and asks again after every update of its plugin (tested 2026-12-07). Each of our hooks has a name that says what it does, and Codex shows that name on its approval screen.

## Optional Chat + Code packages

Each [Ewen Flow package](flow/packages/) contains a plugin manifest, a README and one text skill. The skill uses the host’s existing permissions. It adds no scripts, hooks, dependencies or external services. CI rebuilds both archives and compares each download byte for byte with its [source build](flow/build.py). Inspect the files before uploading them to your chosen account.

## What runs on your machine

### Our plugin (`ewen-skills`)

| Part | When it runs | Reads | Writes | Network | Secrets |
|---|---|---|---|---|---|
| `hooks/session-start.sh` | Start of every session (Codex: after you approve it) | `core.md`, `routing.md` and two Herdr environment variables (`HC_TERMINAL_ID`, `HERDR_ENV`) | Nothing. It prints the opening setup for the agent to read. Its Python runs isolated (`-I`), so code in the project you open can't run through it | None | None |
| `coding-style`, `orchestration`, `ui-design`, `browser-tools` skills | During authorized work | Text guidance. Optional isolated workers or independent checks via Claude Code, Codex or Herdr. Follow host limits and verify project ignores first | For authorized parallel implementation only, task branches and worktrees in a new `.work/<run>/` folder that ignores itself. With read-only Git metadata, a permitted local clone holds the tested branch until its tip is collected. The original Git settings and tracked ignore files stay unchanged. A separate worker or verifier process gets only named files and the project's own test command. That command runs project code, so grants are not a sandbox and do not restrict existing permissions. Browser profiles outside the repository | Workers use permitted accounts only. User handles login | Disposable data, no production credentials, no cross-provider sharing without permission |
| `setup-a-project` skill | Explicit setup | Existing projects default to read-only inspection | Only approved changes, Git operations and destinations. Check outgoing history before authorized pushes | Local work requires no GitHub login | Report suspect paths without values |
| `reporting` skill | Requested report or handover | Uses visible evidence | Chat by default. Save only on request | No automatic sending or provider transfer | Redact private data |
| `.mcp.json` | When Claude Code or Codex starts | — | — | **context7**: Context7's hosted server (`https://mcp.context7.com/mcp/oauth`), with a browser login you do once per tool | No token in any file: Context7 uses its own OAuth login, which each tool stores |
| `setup.py` | When you run the Terminal guide | CLI inventory, checkout branch and installed version for the selected tool | After confirmation, registers, migrates or updates the marketplace and installs or enables the plugin. Opens the requested CLI with the chosen mode only if you agree | GitHub for installs and updates. The Marketplace quick start skips this optional script | Suppresses raw CLI listings and errors. Never requests keys |
| `check-full-setup` `scripts/cleanup.py` | Clean or Reset preview, approved backup or Reset plan | Local user plugin registration records, cache and skill folder names for one tool | Preview writes nothing. `--backup` copies selected plugin caches and registration records into a private directory under `~/.config/ewen-skills/backups/`. `--reset --apply` checks the plan and source, backs up affected plugins, reinstalls the bundle via the native CLI and removes approved extras after verification | Reinstall contacts the marketplace and plugin hosts | Plugin-specific settings or cache files can contain private data. Keep the folder private. No full settings files, login stores or hook trust records are copied |
| `check-full-setup` `scripts/check.sh` | Only when you run `/check-full-setup` | For the selected CLI or both on request, tool versions, enabled plugin manifests, personal skill names, the local marketplace branch, plugin and MCP lists from the `claude` and `codex` commands (as JSON, never printed raw. Codex plugin inventory is scoped to ewen-skills with an eight-second timeout); `~/.claude.json`, `~/.claude/settings.json` and `~/.codex/config.toml` (server names, whether a token sits there in plain text, whether ours is switched off); whether the setup marker exists | Nothing. Its Python runs isolated (`-I`) | Without `--quick`, `gh auth status` (telemetry off), `claude mcp list` (tests the servers) and `git ls-remote` against GitHub (is a newer catalog there?) | Never printed: it says only that a token is there |
| Clean and Reset removal and recovery | Only after reviewing the exact selection and verifying the backup | Selected plugin IDs and versions | Native uninstall commands scoped to the selected tool. Claude keeps plugin data. Removing an unused source or restoring selected records needs separate approval | Reinstalling a plugin may contact its original host | Restoring old rules may reactivate hooks. Review them again |
| `check-full-setup` fixes (`references/fixes.md`) | Only after you say yes, one fix at a time, with the command shown first | — | What the fix says (install a plugin, switch off our Context7 server, write the setup marker) | As the install needs | You do logins yourself. The agent never asks for a token and never writes Codex hook approvals |

### Third-party plugins

Each is pinned to one commit. Claude Code and Codex install exactly that commit; we tested both.

| Plugin | Runs code by itself? | In short |
|---|---|---|
| mattpocock-skills | No | 27 skills (text) |
| herdr | No | 1 skill (text) |
| frontend-design | No | 1 skill (text) |
| playwright-cli | No | 1 skill (text) for the Playwright CLI, which `/check-full-setup` installs at the matching version (0.1.25). Its header lets Claude run `playwright-cli` and `npx playwright` commands without asking while the skill is active |
| socratic-tutor | No | 1 skill (text). Its "save state" prints a block in the chat; it writes no files |
| pstack-verify | No | 2 skills (text) from Lauren Tan's pstack. When you start them, the agent writes a verify skill into your project (`.agents/skills/verify-<app>/`), runs your app and keeps evidence files; the upkeep skill may open one PR that changes only that verify skill |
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
| `tests/test-worktrees.py` | Runs the documented worktree and start commands word for word in throwaway Git repositories, in bash and zsh, with an offline stand-in for the CLI. Taken names and folders must create nothing. The user's branch, staged work and Git settings must stay the same |
| `tests/test-safety.py` | Requires the safety rules word for word, and fails on any edit to a safety file until a person has reread it and updated its fingerprint in `tests/safety.json`. It proves itself on reversed rules and added contradictions at every run. It does not judge meaning and cannot guarantee model behaviour |
| `tests/live/run.py` (by hand, not in CI) | Disposable projects use local GitHub stand-ins and the user’s model login and quota. The macOS profiles restrict direct network and selected credential paths. A separate offline sandbox runs the generated branch tests with a fresh home and write access only in the proof checkout. Use trusted fixtures. Raw session logs stay private |
| `tests/test-flow.py` | Checks that files named in the instructions exist, that parallel work needs no reference file, and that both account archives match their source |
| gitleaks (whole git history) | No finding from the configured scanner in the scanned history |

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
