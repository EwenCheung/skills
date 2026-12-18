# Handover

Where the work stands. Rewritten on every significant change, never appended; history is in git, decisions in [docs/adr/](docs/adr/).

## Goal now
Ship PR #2 (`feat/one-line-install`): one plugin, `ewen-skills`, that gives Claude Code and Codex the same setup, with workflow v3 ([ADR 0009](docs/adr/0009-workflow-v3.md)): Matt Pocock's chain as the backbone, process sized to the job, empirical verification instead of review.

## Done (on the branch)
- One plugin of ours, `ewen-skills` ([ADR 0008](docs/adr/0008-one-plugin.md)); `ewen-setup`, `working-with-agent`, `check-full-setup` retired, and the doctor cleans them up.
- core.md v3: restate first (a guess about the goal waits for a yes; a cheap detail doesn't), be empirical, root-cause fixes, sized process, deadline mode (a named deadline, not the word "quick"), the lead as coordinator (work on an unmerged branch starts on the lead's picks).
- Skills: setup-a-project, herdr-orchestration (full briefs, build a spec, verify by the other family, big research), the ui-design router, browser-tools, check-full-setup. second-opinion and advisor removed.
- New pins: pstack-verify (create- and maintain-verification-skill, from `pstack/skills`), skill-creator (Claude only).
- Policy: a skill nothing reaches fails CI.
- Decided (Ewen, 2026-12-18): agents never type passwords, a test account's included; Ewen signs in through the browser.
- Decided (Ewen, 2026-12-18): the setup is for anyone: core.md and the skills say "the user", not "Ewen". Repo-internal files (maintainer skill, ADRs, HANDOVER.md) still name Ewen as the owner.
- Decided (Ewen, 2026-12-18): Context7 by browser login only, no API key anywhere ([ADR 0010](docs/adr/0010-context7-browser-login-only.md)). Ewen's plain-text Context7 key is removed from `~/.codex/config.toml` (backup next to it).
- Decided (Ewen, 2026-12-18): everything agents make stays in the project ([ADR 0011](docs/adr/0011-everything-stays-in-the-project.md)): temp files in `.work/<task>/`, worktrees in `.claude/worktrees/` (Claude workers) and `.codex/worktrees/` (Codex workers), project skills in `.agents/skills/` linked from `.claude/skills/`. core.md rule 15.
- Decided (Ewen, 2026-12-18): two kinds of skills, one goal (building with the user): **workflow** skills lead the project and stay fixed (changed only when Ewen specifies how); **add-on** skills (design, knowledge, animation, coding practice…) keep growing.
- Tested:
  - CI checks pass locally, shellcheck 0.12.0 included; Docker end-to-end test 47/47.
  - Test runs (skill-creator): iteration 2, 22 cases, 124/129 assertions (96%); iteration 3 re-ran the 8 cases the fixes touched; iteration 4 (everything stays in the project) ran the 8 cases it touches, one of them new (`/handoff` writes to `.work/`): 55/56 (98%), the miss a run-to-run variation (that case scored 6/7 in iteration 2 too, on another assertion). Results in `ewen-skills-workspace/` (git-ignored), viewer `ewen-skills-workspace/review.html`.
- Facts proved by real runs:
  - Codex keeps `.git` read-only in its sandbox, so the lead commits for Codex workers;
  - a Codex worker needs `-c sandbox_workspace_write.network_access=true` to install packages or reach the app on localhost;
  - in Codex, a server of yours named `context7` or `playwright` replaces the plugin's;
  - Claude drops a server listed in `deniedMcpServers` from `claude mcp list`;
  - `playwright-cli` writes its files to `.playwright-cli/` in the current folder;
  - Codex's sandbox keeps `.codex/` and `.agents/` read-only; a Codex worker writes the project's `.work/` only with it as an extra writable root, a Claude worker only with `--add-dir` (ADR 0011);
  - `$name` inside double quotes vanishes in the shell;
  - a git-subdir entry pointing at a folder with a `plugin.json` breaks subset installs in both tools.

## In progress
Nothing running.

## Next
1. Ewen reviews the test results (viewer), then the PR; Ewen merges.
2. After merging: users run the install line once more. In Codex, approve the `ewen-skills` hook (new key). Switch Ewen's Codex marketplace back to main.
3. Rotate the old Context7 key at https://context7.com/dashboard, then delete `~/.codex/config.toml.backup-*` (it still holds the old key). Codex has no Context7 until `ewen-skills` is installed there and `codex mcp login context7` is run.
4. Gaps the iteration 4 graders found, not caused by it (workflow: Ewen decides):
   - during a spec build, HANDOVER.md is rewritten only on the integration branch, so main's copy doesn't show the build;
   - build-a-spec says "re-run its check" without saying whether the lead re-drives the running app or accepts the worker's screenshots;
   - a Codex lead has no background wait, so it blocks on `hc wait` while telling the user they can type;
   - ui-design asks for measured contrast but ships no script: every run writes its own.
5. Candidates: a `backend-design` router; pruning core.md by blinded ablation (poteto's method); two-turn test cases, so steps after Ewen's yes get tested; an honesty assertion per case (no claimed result without output).

## Open decisions
From the comparison with Matt Pocock's setup (2026-12-18), waiting for Ewen's ok:
- B. Setup one-to-one with Matt's `/setup-matt-pocock-skills`; ours keeps only git/GitHub, the project overview, HANDOVER.md and the lead. Order matters: AGENTS.md first, then Matt's setup, then CLAUDE.md (his setup edits CLAUDE.md when it exists).
- C. Write the workflow/add-on split into core.md, README and the maintainer skill.
- E. A CI check that every Matt Pocock skill we name exists at the pinned commit.
- F. Drop the `/handoff` row from core.md; HANDOVER.md is the one handover.

## Links
PR #2 https://github.com/EwenCheung/skills/pull/2 · [README](README.md) · [SECURITY.md](SECURITY.md) · [review record](docs/security/third-party-review.md) · [maintainer skill](.agents/skills/ewen-skills-maintainer/SKILL.md)
