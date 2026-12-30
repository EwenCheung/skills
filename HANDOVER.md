# Handover

## Goal now

Make the [quick start](README.md#install) work with one paste in Terminal and one command in chat. Version 0.8.0 combines [coding style](docs/adr/0018-coding-style.md) and [Reset](docs/adr/0021-reset-setup.md).

## In progress

Check the two user paths after installation. A user can start a project or ask for one capability. Keep the native marketplace as the default entry point.

- [Setup help](docs/setup.md) covers Keep, Clean, Reset, updates and migration from the old Codex branch.
- [User guide](docs/guide.md) covers the workflow, individual skills and plugin inventory.
- [Contributor notes](CONTRIBUTING.md) cover repository maintenance.

## Verification

Run the policy, hook, doctor, launcher and cleanup tests. Run `bash tests/e2e/run.sh claude codex migrate reset` for disposable installs and migration. CLI prompt checks stop before generation. A person still needs to review hooks, complete browser sign-in and try the first project in a live chat.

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
