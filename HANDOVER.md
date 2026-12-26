# Handover

## Goal now

Validate ewen-skills 0.6.1 using only the [README](README.md#install). Keep the owner’s existing Codex installation available for a migration test after merge.

## Done

- PR #5 merged. Both the local project workflow and standalone capabilities are in [0.6.0](docs/adr/0014-first-project.md).
- The README distinguishes new installs, regular updates and the old Codex branch. Plugin counts and the release version are checked against the catalog.
- The Codex doctor reuses one scoped plugin list, bounds slow calls and reports incomplete checks. Existing personal skills stay in place.
- [ADR 0015](docs/adr/0015-lead-review.md) assigns review to the lead and leaves the PR merge with the user even under a deadline.

## Verification

- A plain marketplace upgrade stayed on the old branch. The README migration in a disposable Codex home reached main and enabled all eight plugins after cleanup. New installations in both tools reported 0.6.1.
- The doctor detected the old branch in a read-only run. Tests cover slow and malformed plugin responses, secret redaction and continuation of independent checks.
- Compared four simulated scenarios against the previous instructions. No live Herdr session, interactive hook approval or OAuth login was performed.

## In progress

Review `codex/onboarding-fixes` against main.

## Next

1. After merge, use [Existing Codex install](README.md#existing-codex-install) if applicable, approve trusted hooks and check the shopping list from a fresh session.
2. Remaining workflow questions include Herdr permission waits, keeping the lead responsive during `hc wait`, cleaning up untracked specs after integration and reusing contrast measurement across UI checks.

## Open decisions

None for this patch.

## Ideas
- A `backend-design` router.
- Two-turn test cases, so steps after the user's yes get tested.
- An honesty assertion per case (no claimed result without output).
- Sharper assertions for the cases that score the same in both setups.
- Prune core.md further by blinded ablation: drop one rule at a time and re-run its cases.
- Codex workers without Herdr, once Codex subagents get their own worktree inside the project.

## Links

[README](README.md) · [Security](SECURITY.md) · [Review record](docs/security/third-party-review.md) · [Maintainer skill](.agents/skills/ewen-skills-maintainer/SKILL.md)
