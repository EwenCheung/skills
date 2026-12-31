# Handover

## Goal now

Keep the [native install](README.md#install) short. Give users direct access to individual skills and a project workflow with explicit delivery limits.

## In progress

Version 0.8.0 on main combines [coding style](docs/adr/0018-coding-style.md) and [Reset](docs/adr/0021-reset-setup.md). The [open workflow proposal](https://github.com/EwenCheung/skills/pull/11) covers [technical partnership and ownership](docs/adr/0022-project-partnership.md) and optional [Chat + Code guidance](docs/flow.md). This file is a historical snapshot. Check the PR and plugin manifest for current status. Test the latest package before changing any existing account installation.

- [Setup help](docs/setup.md) covers Keep, Clean, Reset, updates and migration from the old Codex branch.
- [User guide](docs/guide.md) covers the workflow, individual skills and plugin inventory.
- [Contributor notes](CONTRIBUTING.md) cover repository maintenance.

## Verification

Run the policy, hook, doctor, launcher, cleanup and optional package tests. Run `bash tests/e2e/run.sh claude codex migrate reset` for disposable installs and migration. Docker prompt checks stop before generation. Use the context-switch case to check model behavior separately. A person still needs to review hooks, complete browser sign-in and try the first project in a live chat.

## Next

Remaining workflow questions include Herdr permission waits, keeping the lead responsive during `hc wait`, cleaning up untracked specs after integration and reusing contrast measurement across UI checks.

## Ideas
- A `backend-design` router.
- Two-turn test cases, so steps after the user's yes get tested.
- An honesty assertion per case (no claimed result without output).
- Sharper assertions for the cases that score the same in both setups.
- Prune core.md further by blinded ablation: drop one rule at a time and re-run its cases.
- Codex workers without Herdr, once Codex subagents get their own worktree inside the project.

## Links

[README](README.md) · [Security](SECURITY.md) · [Review record](docs/security/third-party-review.md) · [Maintainer skill](.agents/skills/ewen-skills-maintainer/SKILL.md)
