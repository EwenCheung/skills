# Handover

## Goal now

Give Ewen one place for coding rules: the `coding-style` skill (0.8.0). [ADR 0018](docs/adr/0018-coding-style.md) has the decision.

## In progress

Review `claude/upbeat-darwin-5qqj56`: `coding-style` holds Ewen's rules and points to ponytail, tdd, diagnosing-bugs, codebase-design, ui-design and code-review. `core.md` points to it and gave up its two pure coding rules.

- [Setup help](docs/setup.md) covers Keep, Clean, updates and migration from the old Codex branch.
- [User guide](docs/guide.md) covers the workflow, individual skills and plugin inventory.
- [Contributor notes](CONTRIBUTING.md) cover repository maintenance.

## Verification

Run the policy, hook, doctor, launcher and cleanup tests. Run `bash tests/e2e/run.sh claude codex migrate` for disposable installs and migration. CLI prompt checks stop before generation. A person still needs to review hooks, complete browser sign-in and try the first project in a live chat.

## Next

Remaining workflow questions include Herdr permission waits, keeping the lead responsive during `hc wait`, cleaning up untracked specs after integration and reusing contrast measurement across UI checks.

## Ideas
- Shorten the longest skills of ours (`orchestration`, `setup-a-project`, `check-full-setup`), proving each cut with its test cases.
- A `backend-design` router.
- Two-turn test cases, so steps after the user's yes get tested.
- An honesty assertion per case (no claimed result without output).
- Sharper assertions for the cases that score the same in both setups.
- Prune core.md further by blinded ablation: drop one rule at a time and re-run its cases.
- Codex workers without Herdr, once Codex subagents get their own worktree inside the project.

## Links

[README](README.md) · [Security](SECURITY.md) · [Review record](docs/security/third-party-review.md) · [Maintainer skill](.agents/skills/ewen-skills-maintainer/SKILL.md)
