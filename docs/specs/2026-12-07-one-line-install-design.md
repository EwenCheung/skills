# One-line install for Claude Code and Codex: design

Date: 2026-12-07 · Status: **draft, waiting for Ewen's approval** · Branch: `feat/one-line-install` (PR #2, on top of PR #1)
Replaces [ADR 0004](../adr/0004-mcp-servers.md) (MCP servers not bundled) and part of [ADR 0002](../adr/0002-claude-vs-codex-routing.md) (the Codex plugin for reviews).

## 1. Why

Installing `ewen-skills` today takes many steps: marketplace, one command per plugin, a Keychain token, two MCP servers added by hand, and a different block for Codex. Ewen wants it as simple as Matt Pocock's skills: one line in Claude Code, two in Codex. After that, one skill finishes the job and asks only for what a person must do (a login, a yes).

## 2. Goals, non-goals, anti-goals

**Goals**
- Claude Code: **one line** installs every plugin and both MCP servers.
- Codex: **two lines**, then `check-full-setup` installs the rest.
- Works for three kinds of users (section 4): a new user, a user keeping their own setup, a user starting fresh.
- **Both sides:** every skill and plugin works in Claude and Codex. Each exception is named and approved by Ewen (section 7).
- Updates and removals reach users. The doctor reports when a newer version exists.

**Non-goals**
- Getting listed in Anthropic's official marketplace (needs Anthropic's approval; `--marketplace` gives the same one line).
- Auto-update prompts. The doctor only reports newer versions; users update when they want.
- Windows. Mac and Linux only, as today.

**Anti-goals** (failure even if it "works")
- Changing or deleting a user's own setup without a yes. In "keep" mode their setup wins clashes.
- Asking for a token in chat. If a user pastes one, we help set it up.
- Unpinned code: every third-party plugin, npm package and MCP server runs at a version we reviewed.
- A skill on one side only, without Ewen's OK.

## 3. What users type

Needed first: Claude Code or Codex (a subscription) and Node 20+ (`npx`).

```bash
# Claude Code (recommended)
claude plugin install ewen-setup --marketplace EwenCheung/skills

# Codex
codex plugin marketplace add EwenCheung/skills
codex plugin add ewen-setup@ewen-skills
# then, in Codex: "run check-full-setup"

# Last option, skills only (no opening setup, no MCP servers, no third-party plugins)
npx skills add EwenCheung/skills -g
```

Claude and Codex keep separate plugin lists (`~/.claude`, `~/.codex`). Installing in one does nothing for the other. So `check-full-setup` looks for the other tool and offers to set it up too: one line plus "yes" covers both.

## 4. The three situations

| Situation | What happens |
|---|---|
| **New user** (has Claude or Codex and Node, little else) | One line, then `check-full-setup`. It installs or gives the exact line for everything: git, GitHub CLI and login, Playwright CLI and browser, Context7 login, the other tool's plugins |
| **Has a setup, keeps it** | We add only our parts and never change theirs. Clashes are shown, and **theirs wins by default**: a skill with the same name, their own `context7`/`playwright` server, the official Playwright plugin, duplicate plugins. They can choose ours item by item |
| **Has a setup, starts fresh** | "Start fresh" lists what will go, **moves it into `~/agent-setup-backup-<date-time>/`** (nothing is deleted), then continues as a new user |

## 5. Design

### 5.1 Catalog after the change

| Plugin | Source | Claude | Codex | Change |
|---|---|---|---|---|
| **`ewen-setup`** | ours | ✔ | ✔ | **New.** The entry plugin. Holds `check-full-setup` (moved from the old plugin), the MCP servers, and `dependencies` on every plugin below |
| `working-with-agent` | ours | ✔ | ✔ | Gains skills `second-opinion`, `advisor`, `browser-tools`; core.md table updated |
| `mattpocock-skills`, `superpowers-picks`, `herdr`, `ponytail` | pinned | ✔ | ✔ | none |
| `frontend-design` | pinned | ✔ | ✔ | **Now in Codex too** (tested: Codex loads it) |
| **`playwright-cli`** | pinned: `microsoft/playwright-cli`, folder `skills` | ✔ | ✔ | **New.** Microsoft's official skill for the Playwright CLI |
| **`socratic-tutor`** | pinned: `janestreet/agent_skills` (MIT), skill `socratic-tutor` | ✔ | ✔ | **New** (Ewen's choice). Teaching with questions, skill levels and spaced review. Pure instructions, no commands |
| `codex` | pinned | ✔ | — | **Claude-only exception** (approved), kept for `/codex:transfer` only |
| ~~`check-full-setup`~~ | — | — | — | **Removed** as a plugin; its skill moves into `ewen-setup` |

### 5.2 `ewen-setup`

```
plugins/ewen-setup/
  .claude-plugin/plugin.json   name, version, dependencies: [working-with-agent, mattpocock-skills,
                               superpowers-picks, herdr, ponytail, frontend-design, playwright-cli,
                               socratic-tutor, codex]
  .mcp.json                    context7 (hosted, browser login) + playwright (npx, exact version)
  skills/check-full-setup/     the doctor and installer (SKILL.md, scripts/, references/, evals/)
```

- **Claude** installs the dependencies automatically (tested with a local dependency; section 7, S2 checks the pinned ones).
- **Codex** ignores `dependencies` (tested). `check-full-setup` installs the same list in Codex, minus `codex`.

### 5.3 MCP servers and browser tools

`.mcp.json`, read by both tools (tested: Codex loads a Claude-format `.mcp.json`):

```json
{ "mcpServers": {
    "context7":   { "type": "http",  "url": "https://mcp.context7.com/mcp/oauth" },
    "playwright": { "type": "stdio", "command": "npx", "args": ["-y", "@playwright/mcp@0.0.86"] } } }
```

- **Context7: hosted, so no Context7 code runs on the user's machine.** One browser login per tool. In Claude: `/mcp` → context7 → Authenticate. In Codex: `codex mcp login <server>`. Each tool stores the login itself, on any OS. No token file, no Keychain.
  - **Fallback** for people without a browser (e.g. SSH): an API key in `~/.zshrc` (`export CONTEXT7_API_KEY="…"`) and a user-level server that sends it. The steps are in `docs/manual-setup.md`.
- **Playwright: both ways**, chosen by the `browser-tools` skill:
  - the MCP server for long testing runs and logins (it keeps a browser profile, and runs visibly by default);
  - `playwright-cli` + Microsoft's skill for quick checks (fewer tokens).
  - The CLI is installed by the doctor at a fixed version: `npm install -g @playwright/cli@0.1.25`, then `playwright-cli install-browser chromium`.
- **Exact versions only**: a policy rule fails CI on `@latest` or a missing version in `.mcp.json` or the doctor's install commands. The monthly upstream-watch issue also lists new npm versions of `@playwright/mcp` and `@playwright/cli`. Their own dependencies can still move; SECURITY.md says so.

### 5.4 New skills (ours, in `working-with-agent`, same in both tools)

Made and tested with skill-creator, as always.

**`second-opinion`: cross-check finished work with the other model family.**
- **When:** after a piece of work, when a cross-check is worth its cost. For example: a risky or hard-to-undo change, an architecture choice, before a PR, stuck after two tries, or Ewen asks. Not for small edits.
- **Brief** (one template):
  - the goal;
  - what was done (branch, changed files, how to see the diff);
  - the decision, the **alternatives considered** and why they were rejected;
  - the ask: **review** ("find the holes") or **challenge** ("argue for the other choice");
  - read-only; report in ≤15 lines.
- **Claude → Codex:** open a new Herdr tab, `hc run … -- codex -m gpt-6.2-sol -c model_reasoning_effort=high -s read-only "<brief>"`. Quick diff-only check without Herdr: `codex review "<what to focus on>"`.
- **Codex → Claude:** open a new Herdr tab, `hc run … -- claude --model opus --permission-mode plan "<brief>"` (plan mode = read-only). Without Herdr: `claude -p --model opus --permission-mode plan "<brief>"`.
- **Fallback when the other tool can't answer** (Ewen, 2026-12-07):
  - **The cases:** the other tool isn't installed, isn't logged in or has no subscription; or the run fails on a usage limit, rate limit or quota.
  - **Check before:** `command -v codex` + `codex login status`, or `command -v claude` + `claude auth status`.
  - **Check during:** the run's own error output.
  - **One try, then fall back.** Don't wait for the limit to reset, and don't retry in a loop.
  - **The fallback:** a fresh session of the *same* tool, in a new Herdr tab, with the same brief:
    - read-only, strongest model, high effort;
    - Claude → Claude: `claude --model opus --permission-mode plan`;
    - Codex → Codex: `codex -m gpt-6.2-sol -c model_reasoning_effort=high -s read-only`.
    - It starts with no shared context except the brief, so it's still a real second look.
  - **Say so:** tell Ewen the cross-check came from the same model family, and why. Same family means more shared blind spots, so it weighs a little less.
  - **If the same tool is also at its limit:** tell Ewen and stop; don't wait silently.
- **After:**
  - the asking agent checks each point itself, never applies them blindly, and tells Ewen where the two agree and disagree;
  - if Ewen wants the other agent to carry on, that tab continues the work.
- Replaces `/codex:review`, `/codex:adversarial-review` and `/codex:rescue`.

**`advisor`: ask a stronger model at a hard moment.**
- **Claude:** use the built-in `/advisor` (workers already start with `--advisor opus`).
- **Codex** has no advisor. Make one read-only call to the stronger model: `codex exec -m gpt-6.2-astra -c model_reasoning_effort=high -s read-only "<question + context>"`, at most a few times per task.

**`browser-tools`: which browser tool when.**

| Task | Tool |
|---|---|
| Quick check, research, screenshot | `playwright-cli` + its skill |
| Long testing runs, logins, state across steps | Playwright MCP server |
| Ewen's real browser and logins, or watching together | Claude's built-in browser tools / Codex's built-in browser |
| Apps outside the browser | Computer Use, if connected |

Rule: run the browser **visibly, next to the chat**, so Ewen can watch.

### 5.5 Opening setup (`core.md`) table changes

| When | Use |
|---|---|
| Cross-check risky or finished work | `second-opinion` |
| Hard moment mid-task | `advisor` (Claude: built-in `/advisor`) |
| Give the other agent a task | `herdr-orchestration` (unchanged) |
| Claude near its usage limit mid-task | `/codex:transfer` (Claude only) |
| UI work | `frontend-design`, then check it with `browser-tools` |
| "Teach me…" | `socratic-tutor` (now in both tools) |
| Setup broken or something missing | `check-full-setup` |

### 5.6 `check-full-setup` (the doctor) changes

- **Lives in `ewen-setup`.** The skill name stays `check-full-setup`.
- **First question when a setup exists:** keep it (default) or start fresh (section 4).
- **Both tools:** checks each installed tool, and offers to add our marketplace and plugins to the other one.
- **Codex:** installs the dependency list (minus `codex`), and reminds the user to approve hooks again after every update (Codex resets approval).
- **Context7:** checks the login and gives the login step. The Keychain steps, the hand-added `mcp add` commands and the Codex `env_vars` block are removed.
- **Updates:** compares installed versions with the latest on GitHub. If newer, it shows the update commands:
  - Claude: `claude plugin marketplace update ewen-skills`, then `claude plugin update <plugin>@ewen-skills` for each outdated one;
  - Codex: `codex plugin marketplace upgrade ewen-skills`.
  It never turns on auto-update.
- **Leftovers:** finds plugins installed from `ewen-skills` that are no longer in the catalog and offers to remove them in both tools. Tested: Codex keeps loading such a plugin's skills while hiding it from `codex plugin list`. This also cleans up the old `check-full-setup` plugin on Ewen's machines.
- **Clashes** (keep mode): lists them and keeps theirs unless the user picks ours.
  - Their own `context7` or `playwright` server (Ewen's Claude has the official Playwright plugin): **our copy of that server is switched off**, theirs stays. In Codex: `plugins."ewen-setup@ewen-skills".mcp_servers.<name>.enabled = false`. In Claude: the way to switch off one plugin server for good is still to be found (builder).
  - Same-name skills: both stay. The doctor names them, so the user knows which one runs.
- **Start fresh:** `reset-agents.sh` **moves** files into the backup folder instead of `rm -rf`. It still does a dry run first and acts only with `--apply` after a yes.
- **Tokens:** still flags tokens stored in plain text in config files. Never asks for one. If a user pastes one, it helps store it (fallback steps).
- **Marks success:** after a run with no ✘, it writes `~/.config/ewen-skills/setup-ok` (with the version). The opening-setup hook reads that file. If it's missing or older, the hook adds one line: "Setup not finished: suggest `check-full-setup`". The hook's name and SECURITY.md are updated to say it reads this file (still no network, no writes).

### 5.7 Updates and removals: rules from the tests

| Fact (tested 2026-12-07) | Rule |
|---|---|
| Claude ignores a change if the plugin version didn't change; Codex picks it up | **CI fails a PR that changes a plugin's files without raising its version** |
| Removing a skill inside a plugin + raising the version removes it for users in both tools | Remove skills inside plugins; don't drop whole plugins casually |
| A plugin dropped from the catalog stays installed (Claude: "failed to load"; Codex: still loaded, hidden) | The doctor removes leftovers (5.6) |
| Claude auto-update is off for third-party marketplaces, and authors can't turn it on | The doctor reports newer versions |

### 5.8 Safety, docs and decision records

- **SECURITY.md:**
  - the bundled servers: Context7 is hosted, Playwright is pinned and its dependencies move;
  - Microsoft's `playwright-cli` skill and CLI;
  - the `codex` plugin, kept for transfer only (its review-gate hook stays off);
  - `second-opinion` starts the other agent read-only in a visible tab;
  - the setup marker file;
  - the backup folder used by "start fresh".
- **Third-party review:** a pin and review row for `microsoft/playwright-cli`, with the review method as today.
- **README:** install shrinks to the three blocks in section 3, plus the situations table. The long manual steps move to `docs/manual-setup.md`.
- **Decision records:**
  - ADR 0006 "One-line install with a bundle plugin; MCP servers bundled; Context7 login" supersedes ADR 0004;
  - ADR 0002 gets a status line: reviews via `second-opinion`, the `codex` plugin for transfer only.
- **Policy rules added:** exact versions in `.mcp.json`; version raised when a plugin changes; every plugin either in both tools or listed as an approved exception.

## 6. Approaches considered

| Approach | Verdict |
|---|---|
| **Bundle plugin with `dependencies`** + `--marketplace` (chosen) | One line in Claude. Third-party plugins stay pinned and separate. Codex needs the doctor to install them |
| One big plugin that copies all third-party skills into our repo | Rejected: we'd carry other people's code and licences and lose clean pins and upstream history |
| One install line per plugin (today) | Rejected: many lines, the reason for this work |
| `npx skills add` as the main route | Skills only: no hooks, MCP servers or plugins. Kept as the last option |
| MCP servers added by the doctor with `mcp add` (ADR 0004) | Replaced: bundling them reaches every user, and version pins are reviewed with the plugin |
| Context7 token in the Keychain | Rejected: Mac only. Browser login works everywhere; API key in a file is the fallback |
| Our own transfer script instead of the `codex` plugin | Rejected: it would call an interface Codex marks experimental. OpenAI updates its plugin when Codex changes |
| Only `/codex:transfer` from the `codex` plugin | Not possible (tested: Claude loads all of a plugin's parts) |

## 7. Facts tested, and what to test first

**Tested this session:**
- Claude: a bundle installs its dependency in one command with `--marketplace`.
- Claude: a sensitive plugin setting is stored outside plain files (Keychain). Not used now, but it shows how Claude stores secrets.
- Codex: ignores `dependencies`; loads a plugin's `.mcp.json`; loads `frontend-design`.
- Update behaviour in both tools (5.7).
- Context7's official plugin uses its hosted server.
- Microsoft recommends the CLI + skills for coding agents.
- Only-transfer is impossible.

**Test first (spikes):** each has a fallback, so the design holds if one fails.

| # | Question | If it fails |
|---|---|---|
| S1 | Context7 browser login works for a plugin's server in Claude and Codex | Fall back to the API key route (5.3) for that tool |
| S2 | `dependencies` install our pinned `url`/`git-subdir` entries in Claude | The doctor installs them in Claude too (as in Codex) |
| S3 | From inside Codex's sandbox: open a Herdr tab (`hc run`), and run `claude -p` / `codex exec` | The skills tell the agent to ask for approval to run outside the sandbox. If that's too clumsy, back to Ewen |
| S4 | `/codex:transfer` works with Codex 0.174, using a throwaway chat (never a real one) | Note it in README; check again after a Codex update |
| S5 | `npx skills add EwenCheung/skills -g` finds our skills for both tools | Drop that option from README |
| S6 | `claude plugin update ewen-setup` also updates its dependencies? | The doctor's update message lists each plugin |
| S8 | `socratic-tutor` and `playwright-cli` (skills-only entries, `strict: false`) load in both tools | Same pattern as `superpowers-picks`, which already works in both |
| S7 | Install from this branch before merge (`--marketplace EwenCheung/skills` at a branch) | Test with a local copy of the marketplace instead |

**Spike results (2026-12-07):**

| # | Result | What we do |
|---|---|---|
| S1 | **Half done.** Both tools offer the browser login for the plugin's Context7 server: Claude shows "Needs authentication", Codex "Not logged in". The login click itself needs Ewen | Ewen logs in once during the end-to-end test |
| S2 | **Pass.** `claude plugin install ewen-setup --marketplace <repo>` installed all 10 plugins, third-party ones at their pins, enabled, no errors. **But** a network failure mid-install left a half state (`ewen-setup` installed, some companions missing or off), and a second install said "already installed" | The doctor reports and fixes "dependency not installed" |
| S3 | **Fail, plan B works.** In Codex's sandbox, `hc run` (Herdr lock), `claude -p` (login unreadable) and nested `codex exec` all fail. Interactive Codex asks to run them outside the sandbox and offers "don't ask again for commands that start with …" | `second-opinion` and `advisor` tell Codex to request that, with a one-line reason; Ewen approves once per prefix |
| S4 | Not yet | Tested in Docker with a throwaway chat |
| S5 | **Pass.** `npx skills add EwenCheung/skills --list` finds our skills (skills CLI 1.10.1 prefers Node 22.20+, warns only) | Keep the option |
| S6 | **Fail.** `claude plugin update ewen-setup` updates only `ewen-setup`, even when its dependencies changed too. `claude plugin update <dep>` works | The doctor lists each out-of-date plugin with its own update command |
| S7 | **Pass.** Claude `--marketplace "EwenCheung/skills#<branch>"`; Codex `marketplace add EwenCheung/skills --ref <branch>` | README maintainer notes |
| S8 | **Pass.** `socratic-tutor` and `playwright-cli` load in both tools; Codex also loads the plugin's two MCP servers from `.mcp.json` | — |

## 8. Build order

1. Spikes S1–S8 → record the results; adjust this doc if a fallback is taken.
2. Restructure: create `ewen-setup` (move the doctor), new catalog entries (`playwright-cli`, `frontend-design` both sides), `.mcp.json`, dependencies. Pins + review rows.
3. New skills with skill-creator: `second-opinion`, `advisor`, `browser-tools`. Update core.md's table.
4. Doctor: modes, both tools, Codex install list, Context7 login, updates, leftovers, clashes, backup reset, setup marker. Update its tests (fake homes for "keep", "start fresh", "leftover", "outdated").
5. CI: policy rules (exact versions, version raised, both sides or approved exception), test paths.
6. Docs: README, `docs/manual-setup.md`, SECURITY.md, third-party review, ADR 0006, ADR 0002 status.
7. End to end, in throwaway config folders, then on Ewen's machine (keep mode):
   - Claude one line → doctor → all ✔;
   - Codex two lines → doctor → all ✔ (including `frontend-design`, Context7 login, hooks approved);
   - "start fresh" restores from the backup;
   - every new skill tried once in each tool.
8. PR #2 with the change table. No AI attribution.

## 9. My calls (correct me while reading)

- Our new skills live in `working-with-agent` ("how to work"). `ewen-setup` holds only setup.
- Context7's server is named `context7` and Playwright's `playwright`. Claude shows them as `plugin:ewen-setup:context7`, so they never collide with a user's own servers.
- The setup marker file (5.6) is how the opening setup knows the doctor hasn't finished.
- The backup folder lives in the home folder, so users can find it.
- Node 20+ is required (the Playwright CLI needs it).
- `second-opinion` uses `effort high` for the reviewer and plan / read-only mode in both directions.
- This work goes in a new PR (#2), so PR #1 stays reviewable.

## 10. Decided after the first draft

- **Codex install stays two short lines; the doctor installs the rest** (Ewen, 2026-12-07). Considered and not chosen: a second line that loops over every plugin, and copying all third-party skills into one plugin as Matt Pocock does.
- **Updates:** the doctor only reports newer versions; no auto-update question (Ewen, 2026-12-07).
- **A project skill, `ewen-skills-maintainer`** (`.agents/skills/`, linked into `.claude/skills/`), teaches agents how to change this repo: who owns a skill, every file that must change together, both tools. Update it in step 2 of the build, when the doctor moves into `ewen-setup`.
- **`socratic-tutor`: in both tools**, from [janestreet/agent_skills](https://github.com/janestreet/agent_skills), pinned (Ewen, 2026-12-07). It's the same skill Claude already gets synced from claude.ai. Where a user has both copies, the doctor names the duplicate (same-name skills rule, 5.6).
- **Checked, no problem:**
  - Codex loads only the two `superpowers-picks` skills we select; the other 13 files in its cache are never shown to the model;
  - ponytail's 6 skills each appear once.
