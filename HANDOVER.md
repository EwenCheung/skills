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
- Tested:
  - CI checks pass locally, shellcheck 0.12.0 included; Docker end-to-end test 47/47.
  - Test runs (skill-creator): iteration 2, 22 cases, 124/129 assertions (96%); iteration 3 re-ran the 8 cases the fixes touched. Results in `ewen-skills-workspace/` (git-ignored), viewer `ewen-skills-workspace/review.html`.
- Facts proved by real runs:
  - Codex keeps `.git` read-only in its sandbox, so the lead commits for Codex workers;
  - a Codex worker needs `-c sandbox_workspace_write.network_access=true` to install packages or reach the app on localhost;
  - in Codex, a server of yours named `context7` or `playwright` replaces the plugin's;
  - Claude drops a server listed in `deniedMcpServers` from `claude mcp list`;
  - `playwright-cli` writes its files to `.playwright-cli/` in the current folder;
  - `$name` inside double quotes vanishes in the shell;
  - a git-subdir entry pointing at a folder with a `plugin.json` breaks subset installs in both tools.

## In progress
Nothing running.

## Next
1. Ewen reviews the test results (viewer), then the PR; Ewen merges.
2. After merging: users run the install line once more. In Codex, approve the `ewen-skills` hook (new key). Switch Ewen's Codex marketplace back to main.
3. Rotate the old Context7 key at https://context7.com/dashboard, then delete `~/.codex/config.toml.backup-*` (it still holds the old key). Codex has no Context7 until `ewen-skills` is installed there and `codex mcp login context7` is run.
4. Candidates: a `backend-design` router; pruning core.md by blinded ablation (poteto's method); two-turn test cases, so steps after Ewen's yes get tested; an honesty assertion per case (no claimed result without output).

## Open decisions
None waiting on Ewen.

## Links
PR #2 https://github.com/EwenCheung/skills/pull/2 · [README](README.md) · [SECURITY.md](SECURITY.md) · [review record](docs/security/third-party-review.md) · [maintainer skill](.agents/skills/ewen-skills-maintainer/SKILL.md)
