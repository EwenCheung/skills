# Handover

## Goal now

Release ewen-skills 0.7.0. Users should reach their first working chat through [one guided path](README.md#install), including from an old Codex install.

## Done

- PR #6 merged. The scoped doctor and branch migration remain available.
- [ADR 0016](docs/adr/0016-setup-modes.md) defines Fresh, Keep and Clean. The guide asks once, the chat takes over and the user chooses any removals.
- Clean previews user-level plugin overlap and retired rules. Backups are private and scoped to selected IDs. Keep protects shared Context7 URLs.

## Verification

- Run `python3 -I tests/test-setup.py` and `python3 -I tests/test-clean.py` with the hook, doctor and policy checks.
- Docker scenarios `guide` and `migrate` exercise the launcher and recovery in disposable homes. CLI prompt capture stops before model generation.
- Live approval of hooks, OAuth and the full conversational setup remain interactive checks.

## In progress

Review `codex/setup-modes` against main. No user installations were modified during development.

## Next

1. After merge, test from the README in a new Terminal. For an existing setup confirm that the user can decline every cleanup action.
2. Remaining workflow questions include Herdr permission waits, keeping the lead responsive during `hc wait`, cleaning up untracked specs after integration and reusing contrast measurement across UI checks.

## Open decisions

None for this release.

## Ideas
- A `backend-design` router.
- Two-turn test cases, so steps after the user's yes get tested.
- An honesty assertion per case (no claimed result without output).
- Sharper assertions for the cases that score the same in both setups.
- Prune core.md further by blinded ablation: drop one rule at a time and re-run its cases.
- Codex workers without Herdr, once Codex subagents get their own worktree inside the project.

## Links

[README](README.md) · [Security](SECURITY.md) · [Review record](docs/security/third-party-review.md) · [Maintainer skill](.agents/skills/ewen-skills-maintainer/SKILL.md)
