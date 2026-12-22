# Handover

Where the work stands. Rewritten on every significant change, never appended; history is in git, decisions in [docs/adr/](docs/adr/).

## Goal now
Ship "Herdr optional" (`feat/herdr-optional`, [ADR 0013](docs/adr/0013-herdr-optional.md)): the lead and workers without installing the Herdr App, and one README.md that teaches everything. Keep the setup, the workflow and the files simple.

## Done
- PR #2 merged (2026-12-18): one plugin, `ewen-skills`, for Claude Code and Codex; workflow v3; everything agents make stays in the project ([ADR 0011](docs/adr/0011-everything-stays-in-the-project.md)).
- PR #3 merged (2026-12-22): the slim-down ([ADR 0012](docs/adr/0012-slim-down.md)). core.md ~1,400 tokens; Playwright MCP, superpowers-picks, skill-creator and reset-agents.sh removed; ideas live here; model names in one table.
- On `feat/herdr-optional` (ADR 0013):
  - `herdr-orchestration` → **`orchestration`**. Where you work decides the workers: Claude Code starts background subagents in their own worktree (`.claude/worktrees/`); the Herdr App shows Claude or Codex workers in tabs (details in `references/herdr.md`); Codex without Herdr builds on a branch itself and gives subagents only read-only jobs.
  - A subagent can't type `/implement`, so its brief says: test-first with `tdd`, then `code-review`, then commit.
  - Cross-checks without Herdr: one background `codex exec` or `claude -p` in the verify checkout.
  - The doctor shows a missing Herdr App as ✔ optional; `setup-a-project` doesn't ask for it. A doctor test proves it.
  - README.md teaches everything, Matt Pocock style (install, how it works, a typical day, what's inside, update, troubleshooting; by-hand setup and maintainer notes in folds). `docs/guide.md`, `docs/manual-setup.md` and `docs/specs/` removed.
  - 3 new test cases (Claude without Herdr builds a feature; Codex without Herdr fixes a bug; setup without Herdr) and one new doctor assertion.
- Decided (Ewen):
  - the setup is for anyone ("the user"); agents never type passwords; Context7 by browser login only ([ADR 0010](docs/adr/0010-context7-browser-login-only.md));
  - two kinds of skills: **workflow** skills stay fixed (changed only when Ewen specifies how); **add-on** skills keep growing;
  - keep it simple: one README teaches everything (2026-12-22); Herdr optional (2026-12-22).
- Facts proved by real runs:
  - a Claude Code subagent with worktree isolation works in `.claude/worktrees/agent-<id>` on its own branch, removed by itself when unchanged; subagents see the plugin skills;
  - Codex 0.174 subagents (`spawn_agent`, 4 at once) all share the lead's folder; `codex exec --worktree` puts the checkout in `~/.codex/worktrees/`, outside the project;
  - Codex keeps `.git`, `.codex/` and `.agents/` read-only in its sandbox, so the lead commits for Codex workers; a Codex worker needs network access to install packages or reach localhost, and `.work/` as an extra writable root; a Claude worker needs `--add-dir <project>/.work`;
  - in Codex, a server of yours named `context7` replaces the plugin's; Claude drops a server listed in `deniedMcpServers`;
  - `playwright-cli` writes its files to `.playwright-cli/` in the current folder;
  - Claude Code doesn't load AGENTS.md without a CLAUDE.md (`@AGENTS.md` is required);
  - `$name` inside double quotes vanishes in the shell;
  - a git-subdir entry pointing at a folder with a `plugin.json` breaks subset installs in both tools.

## Tested
- Old setup (main) against this branch, 13 test cases (the 4 about Herdr being optional, plus 9 that go through the restructured skill), one run each, both graded on the same assertions: **new 89/89, old 79/89**. The new setup wins all 4 Herdr-optional cases (a Claude Code feature: 5/5 vs 0/5; setup without Herdr: 4/4 vs 1/4) and ties the 9 others. It costs ~6% more tokens per run.
- The graders found 3 slips of this branch, fixed: the quota fallback lost `hc send`; the Codex sandbox note was only in references/herdr.md, which a Codex lead without Herdr never reads (a run after the fix asks for every branch, commit, push, `gh` and `claude` step outside the sandbox, with a reason; before, once); setup-a-project's guide promised a `workers` tab without Herdr.
- Two test prompts couldn't reach their later assertions in one turn (an open product decision; the setup's follow-up questions); fixed, and both setups re-run.
- Codex's own web search is on by default (cached results) and works with the sandbox's network off, so Codex research subagents can search ([Codex docs](https://developers.openai.com/codex/config-basic)).
- CI checks run locally: plugin validate, policy, hook test, doctor test (new: a missing Herdr is nothing to fix, shown to fail on the old behaviour), shellcheck 0.12.0: all pass.
- Docker end-to-end, 36 checks: all pass. Two test fixes: the update scenario now installs the last release that still had the removed plugins (main no longer has them); a damaged cached image (both CLIs zero-filled, "Exec format error") needed `docker build --no-cache`.

## In progress
Nothing running.

## Next
1. Ewen reviews the Herdr-optional PR and merges. Users: update; in Codex, approve the changed hook.
2. Gaps the graders found (workflow: Ewen decides):
   - during a spec build, HANDOVER.md is rewritten only on the integration branch, so main's copy doesn't show the build;
   - build-a-spec says "re-run its check" without saying whether the lead re-drives the running app or accepts the worker's screenshots;
   - a Codex lead in Herdr has no background wait, so it blocks on `hc wait` while telling the user they can type;
   - ui-design asks for measured contrast but ships no script: every run writes its own;
   - setup-a-project, existing repo: the `.gitignore` step leaves out `.env*` (only the `git init` path has it) and doesn't check what is already committed;
   - risky work (payments) "is verified by the other family", but verify-by-other-family skips "a small change already proven by its own evidence": a payments one-liner hits both, and runs split;
   - the lead's "ask first" list (scope, product behaviour, anything public or costly) doesn't name personal data: a Claude Code lead started a CSV export with customers' emails, phones and addresses without asking (the old setup, building it alone, asked);
   - Claude workers in Herdr start without a permission mode for shell commands, so a command can wait for approval in a tab nobody watches (Codex workers are covered);
   - setup-a-project: a task given with the setup ("then fix the login bug") isn't passed in the new lead's `--task`, so it reaches the lead only through HANDOVER.md;
   - setup-a-project commits the project files (step 4) before the lead is set up (step 5), so HANDOVER.md can say the lead tab is pinned before it is;
   - check-full-setup says "fix in table order" but its "Order on a new machine" list puts the Codex hook approval last;
   - verify-by-other-family: "a point you can't reproduce is not a finding" is only in the intro, not in the brief checklist; and "Data: a local or throwaway database" lets a destructive migration run on the user's local dev data (a fresh copy is safer);
   - the worker brief has no way to pause for the user's OK before an outward step (test payments, emails), so browser-tools' "ask first" can't hold inside a worker;
   - deadline mode: the lead merges, but the change table is asked for only at "work ready for a PR", so the final report after the merge can lack it;
   - build-a-spec commits the untracked spec on the integration branch but doesn't say what happens to the copy left in the main checkout.

## Ideas
- A `backend-design` router.
- Two-turn test cases, so steps after the user's yes get tested.
- An honesty assertion per case (no claimed result without output).
- Sharper assertions for the cases that score the same in both setups.
- Prune core.md further by blinded ablation: drop one rule at a time and re-run its cases.
- Codex workers without Herdr, once Codex subagents get their own worktree inside the project.

## Open decisions
None.

## Links
[README](README.md) · [SECURITY.md](SECURITY.md) · [review record](docs/security/third-party-review.md) · [maintainer skill](.agents/skills/ewen-skills-maintainer/SKILL.md) · [ADR 0013](docs/adr/0013-herdr-optional.md)
