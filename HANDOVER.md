# Handover

## Goal now

Release ewen-skills 0.6.0. A new user can start a project or try a capability from one README. Local projects finish locally. See [ADR 0014](docs/adr/0014-first-project.md).

## Done

- PR #4 merged. [Herdr is optional](docs/adr/0013-herdr-optional.md).
- The setup check defaults to the active CLI, offers optional tools when needed and detects duplicates in the Codex 0.174 cache. Explicitly read-only checks skip the setup marker.
- Codex commands include plugin names. The lead builds approved tickets in order without Herdr. Local setup preserves existing tracking and skips GitHub. First publication includes a history review.
- Risk takes precedence over change size. Use isolated test data and pause before outward actions.

## Verification

- The previous doctor missed a duplicate Codex skill. Regression tests cover a selected skill, a filtered-out one and checks scoped to each CLI.
- A loopback endpoint checked skill content in actual Codex requests before model generation. All eight README commands loaded on macOS and Linux.
- A fresh local shopping list project completed three tickets on one branch. Chrome via Playwright at 390 and 1280 pixels passed adding, checking, reloading, unchecking and reloading. A fresh session recovered the handover and moved into tutoring.
- Interactive hook approval, OAuth and real GitHub publication of the sample project were outside the test. No sample data belongs in this repository.

## In progress

Review branch `codex/first-project` against main. Keep it until merged.

## Next

1. Review the setup, local delivery and verification changes. After merge, update the marketplace and plugin as described in [README](README.md#update). Codex users review the updated hook.
2. Remaining workflow questions from PR #4 include Herdr permission waits, keeping the lead responsive during `hc wait`, cleaning up untracked specs after integration and reusing contrast measurement across UI checks.

## Open decisions

None required for the first-project changes.

## Ideas
- A `backend-design` router.
- Two-turn test cases, so steps after the user's yes get tested.
- An honesty assertion per case (no claimed result without output).
- Sharper assertions for the cases that score the same in both setups.
- Prune core.md further by blinded ablation: drop one rule at a time and re-run its cases.
- Codex workers without Herdr, once Codex subagents get their own worktree inside the project.

## Links

[README](README.md) · [Security](SECURITY.md) · [Review record](docs/security/third-party-review.md) · [Maintainer skill](.agents/skills/ewen-skills-maintainer/SKILL.md)
