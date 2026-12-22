# Handover

Where the work stands. Rewritten on every significant change, never appended; history is in git, decisions in [docs/adr/](docs/adr/).

## Goal now
Ship the slim-down (`feat/slim-down`, [ADR 0012](docs/adr/0012-slim-down.md)): the same setup, lighter and simpler. Then make Herdr optional.

## Done
- PR #2 merged (2026-12-18): one plugin, `ewen-skills`, for Claude Code and Codex; workflow v3; everything agents make stays in the project ([ADR 0011](docs/adr/0011-everything-stays-in-the-project.md)).
- On `feat/slim-down` (ADR 0012):
  - core.md ~2,600 → ~1,400 tokens: principles, plus only the skills a person must start. The lead, worker, triage and deadline-mode rules moved into herdr-orchestration; the opening setup's Herdr part points the lead there.
  - Removed: the Playwright MCP server (playwright-cli named sessions and profiles cover long, logged-in runs), superpowers-picks, skill-creator (maintainer tool), reset-agents.sh and the "keep or start fresh" question. The doctor lists a removed plugin still installed as a leftover.
  - Ideas live under `## Ideas` here; HANDOVER.md is the standing handover (no `/handoff` row; a typed `/handoff` still writes its note, in `.work/`).
  - setup-a-project hands Matt's configuration to `/setup-matt-pocock-skills`; its CLAUDE.md edit lands in AGENTS.md (core rule 10). New test case for that.
  - Model names only in herdr-orchestration's model table. README one screen; the rest in `docs/guide.md`.
  - Policy rules 13 (model names in one place) and 14 (every `/skill` command we name exists at its pin); rule 11 counts a skill reachable by its description.
  - Two kinds of skills written into core.md, the guide and the maintainer skill.
- Decided (Ewen, 2026-12-18):
  - the setup is for anyone ("the user"); agents never type passwords; Context7 by browser login only ([ADR 0010](docs/adr/0010-context7-browser-login-only.md));
  - two kinds of skills: **workflow** skills stay fixed (changed only when Ewen specifies how); **add-on** skills keep growing;
  - all of the slim-down plan (2026-12-18).
- Facts proved by real runs:
  - Codex keeps `.git`, `.codex/` and `.agents/` read-only in its sandbox, so the lead commits for Codex workers; a Codex worker needs network access to install packages or reach localhost, and `.work/` as an extra writable root to save evidence; a Claude worker needs `--add-dir <project>/.work`;
  - in Codex, a server of yours named `context7` replaces the plugin's; Claude drops a server listed in `deniedMcpServers`;
  - `playwright-cli` writes its files to `.playwright-cli/` in the current folder;
  - Claude Code doesn't load AGENTS.md without a CLAUDE.md (`@AGENTS.md` is required);
  - `$name` inside double quotes vanishes in the shell;
  - a git-subdir entry pointing at a folder with a `plugin.json` breaks subset installs in both tools.

## Tested
- Old setup (main) against the slim-down, 24 test cases, one run each, both graded on the same assertions: **new 143/145, old 136/145**. The new setup wins where the plan meant it to (ideas in HANDOVER.md, Matt's setup by its own skill, playwright-cli for long runs) and loses nowhere.
- The first pass found 4 regressions the slim-down caused, now fixed and re-run: a typed `/handoff` was folded into HANDOVER.md; a feature outside a spec lost `/implement` (so no code review); setup dropped the tracker pick and the teammate invite; a wrong profile path in browser-tools.
- 19 of 24 cases score the same in both setups, so they can't show a regression there (see Ideas).
- CI checks run locally: plugin validate, policy (rules 13 and 14 shown to fail on a made-up skill name and a stray model name), hook test, doctor test, shellcheck 0.12.0: all pass.
- Docker end-to-end, 36 checks: all pass. One Codex step (herdr not installed after the doctor's fix) failed once and passed on a re-run with no change: a flaky install to watch.

## In progress
Nothing running.

## Next
1. Ewen reviews the slim-down PR and merges. Users: update, then remove the leftovers the doctor lists; in Codex, approve the changed hook.
2. Herdr optional (separate PR): native Claude Code subagents with worktree isolation when Herdr is absent; find the Codex equivalent first.
3. Gaps the graders found (workflow: Ewen decides):
   - during a spec build, HANDOVER.md is rewritten only on the integration branch, so main's copy doesn't show the build;
   - build-a-spec says "re-run its check" without saying whether the lead re-drives the running app or accepts the worker's screenshots;
   - a Codex lead has no background wait, so it blocks on `hc wait` while telling the user they can type;
   - ui-design asks for measured contrast but ships no script: every run writes its own;
   - setup-a-project, existing repo: the `.gitignore` step leaves out `.env*` (only the `git init` path has it) and doesn't check what is already committed;
   - check-full-setup says "fix in table order" but its "Order on a new machine" list puts the Codex hook approval last;
   - verify-by-other-family: "a point you can't reproduce is not a finding" is only in the intro, not in the brief checklist, so it may not reach the verifier;
   - the worker brief has no way to pause for the user's OK before an outward step (test payments, emails), so browser-tools' "ask first" can't hold inside a worker;
   - deadline mode: the lead merges, but the change table is asked for only at "work ready for a PR", so the final report after the merge can lack it;
   - build-a-spec commits the untracked spec on the integration branch but doesn't say what happens to the copy left in the main checkout (it blocks `git pull` after the merge; one run deleted it without asking).

## Ideas
- A `backend-design` router.
- Two-turn test cases, so steps after the user's yes get tested.
- An honesty assertion per case (no claimed result without output).
- Sharper assertions for the 19 cases that score the same in both setups (each grader suggested some).
- Prune core.md further by blinded ablation: drop one rule at a time and re-run its cases.

## Open decisions
None.

## Links
[README](README.md) · [guide](docs/guide.md) · [SECURITY.md](SECURITY.md) · [review record](docs/security/third-party-review.md) · [maintainer skill](.agents/skills/ewen-skills-maintainer/SKILL.md) · [ADR 0012](docs/adr/0012-slim-down.md)
