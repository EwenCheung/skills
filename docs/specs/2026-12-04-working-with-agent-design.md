# Design: personal marketplace + `working-with-agent` + `check-full-setup` (project 1)

Started 2026-12-04 · Approved 2026-12-06 · Built 2026-12-07 (PR from `feat/project-1-marketplace`)

## Summary

`EwenCheung/skills` is a **plugin marketplace for both Claude Code and Codex**: one repo, **one catalog file** (`.claude-plugin/marketplace.json`) that both tools read. It ships two plugins of our own and lists six third-party ones:

- `working-with-agent`: an opening setup injected at every session start (SessionStart hook), plus the `herdr-orchestration` skill.
- `check-full-setup`: a **doctor** that checks plugins in both tools, MCP servers and the Context7 token, git/GitHub, the Codex binary and model, Codex hook approval, Herdr, duplicate skills and plain-text tokens. It shows a ✔/✘ table and fixes problems after a yes. It is also the installer for everything else.

The setup stays light: the opening setup is ~900 tokens, and agents look skills up in a table instead of deliberating.

## Goals

1. One repo installs Ewen's whole setup in Claude Code and Codex and keeps them in sync.
2. The opening setup is active at every session start, in both tools.
3. One command tells Ewen whether the setup is healthy, and fixes it.
4. Clear rules for the lead agent: talking to Ewen, triage, delegation, Claude or Codex, cleanup.

## Non-goals (this project)

- MCP servers inside plugins (Ewen's choice: the doctor adds them with the user's own token).
- Coding workflow (project 2), frontend skill (project 3, parked), backend/data skill (project 4), deployment skill (Ewen writes it).

## Anti-goals (works, but counts as failure)

- A long opening setup that eats context.
- An agent that flatters, or deliberates about which skill to use every turn.
- The same skill installed twice (personal skill and plugin skill).
- Secrets in files or transcripts.
- Rubbish left behind: temp files, dead code, stale worktrees.

## Approach (chosen 2026-12-06)

| Option | Result |
|---|---|
| **A. One marketplace for both tools + `check-full-setup` entry point** | **Chosen.** Hooks and versions work; the per-tool install is hidden behind one skill |
| B. `npx skills add … -g` + setup skill | One command for both tools, but skills only: no hooks, no versions |
| C. Everything in `~/.claude/CLAUDE.md` | Not shareable, Claude only |

How the spike shaped it (details in [ADR 0003](../adr/0003-one-marketplace-for-claude-and-codex.md)): Codex reads Claude's catalog and plugin manifests as they are, so there is **no separate Codex catalog or manifest**. Codex has no `github` source type, so third-party entries use `url` or `git-subdir`.

## Layout

```
.claude-plugin/marketplace.json                 # catalog (ewen-skills), read by both tools
plugins/check-full-setup/
  skills/check-full-setup/SKILL.md              # the doctor's steps
  skills/check-full-setup/scripts/check.sh      # facts only; prints no secrets
  skills/check-full-setup/references/fixes.md   # exact fix per check ID
  skills/check-full-setup/evals/                # 2 test cases
plugins/working-with-agent/
  core.md                                       # the opening setup (10 rules + lookup table)
  hooks/hooks.json, hooks/session-start.sh      # injects core.md + the Herdr part
  skills/herdr-orchestration/SKILL.md (+ evals/)
scripts/reset-agents.sh                         # factory reset for both tools
docs/adr/                                       # decisions
research/                                       # raw notes, git-ignored
```

## What gets installed

| Plugin | Source in the catalog | Claude | Codex |
|---|---|:-:|:-:|
| check-full-setup, working-with-agent | `./plugins/<name>` | ✔ | ✔ |
| mattpocock-skills | `url` github.com/mattpocock/skills | ✔ | ✔ |
| superpowers-picks | `git-subdir` obra/superpowers `skills` + `skills: [verification-before-completion, receiving-code-review]` | ✔ | ✔ |
| herdr | `git-subdir` herdrdev/herdr `skills` + `skills: [herdr]` | ✔ | ✔ |
| ponytail | `url` github.com/DietrichGebert/ponytail (has its own hooks) | ✔ | ✔ |
| frontend-design | `git-subdir` anthropics/claude-plugins-official `plugins/frontend-design` | ✔ | – |
| codex (Codex plugin for Claude) | `git-subdir` openai/codex-plugin-cc `plugins/codex` | ✔ | – |

MCP servers ([ADR 0004](../adr/0004-mcp-servers.md)): playwright and context7 only, added by the doctor. The Context7 token lives in the macOS Keychain and is loaded into `CONTEXT7_API_KEY` by `~/.zshrc`; Codex gets `env_vars = ["CONTEXT7_API_KEY"]`.

## Opening setup

The rules are in [`plugins/working-with-agent/core.md`](../../plugins/working-with-agent/core.md): roles, stance, teaching terms, reporting (decision summaries, PR change table), triage of new messages, ask then delegate, cleanup (worktrees deleted only after merge), research rules, the worker exception, and the skill lookup table (including "create or edit a skill → skill-creator, every time").

`session-start.sh` adds a Herdr part: `HC_TERMINAL_ID` set → Herdr App (`herdr-app` + `hc`, read herdr-orchestration before starting workers); `HERDR_ENV=1` → terminal Herdr (read the herdr skill).

Changes from the approved design, decided while building:
- **No `research` skill of our own.** mattpocock now ships a `research` skill (one background agent, primary sources, cited note). Two skills with the same name would bring back the deliberation we want to avoid, so research uses mattpocock's skill and our extra rules (small vs big, three challenge questions, `research/` → ADR) are rule 8 in core.md. Big research with 2–4 workers is in herdr-orchestration.
- **No "write code by ponytail" rule.** The ponytail plugin's own hook already does it.

## `herdr-orchestration` and `check-full-setup`

See their `SKILL.md` files. Routing and quota fallback are in [ADR 0002](../adr/0002-claude-vs-codex-routing.md); the skill kit choice is in [ADR 0001](../adr/0001-skill-kits.md).

## Testing (skill-creator, iteration 1)

Four test prompts, each run with and without the skill (Sonnet, read-only test rules): **with skill 24/24 checks passed, without 12/24.**
- Without the skill, 2 of 4 doctor runs printed the real Context7 token into their transcript. With the skill, none did.
- Fixed after iteration 1: `hc run` has no `--env` flag; don't paste whole diffs into a brief; never run `codex mcp list` / `claude mcp list` raw.
- Not re-run after those fixes. Assertion "asks before changing" doesn't discriminate (the test rules forced it); replace it in iteration 2.

## Verified / not yet verified

- ✔ `claude plugin validate .` passes. All 8 plugins install in a throwaway Claude config, all 6 in a throwaway Codex home.
- ✔ The hook script output is valid JSON, ~660 words.
- ✔ `check.sh` runs in ~6 s (with the MCP connection test) on this machine.
- ☐ Codex really injects the opening setup after Ewen approves the hook (needs a person).
- ☐ A full reinstall from factory state on this machine (Ewen runs it from the README).

## Open items

- Rotate the Context7 token. It was printed into transcripts this session, and it is still in plain text in `~/.codex/config.toml` until the reset or the doctor's fix.
- After this PR merges: delete `research/skill-kits-comparison.md`, `research/claude-vs-codex-routing.md` and `research/marketplace-basics.md` (now ADRs). Keep `research/frontend-design-skills.md` (parked).
- `research-private-equity/.claude/settings.json` (Ewen's other repo) still enables removed finance plugins at project scope.
- Herdr intro video (WTmCkYMelIU): not seen.
- Later projects: coding workflow (with a `tsc` + test Stop-hook idea), frontend skill (parked), backend/data skill, deployment skill.
