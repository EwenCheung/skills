# 0009. Workflow v3: Matt Pocock's chain, sized process, empirical verification

Partly superseded by [0022](0022-project-partnership.md) for project setup, delegation and progress files.

Partly superseded by [0019](0019-user-directed-workflow.md) for startup routing, delegation and worker permissions.

Date: 2026-12-08 · Status: deadline merge authority superseded by [0015](0015-lead-review.md) · partially superseded by [0014](0014-first-project.md) for project tracking and local delivery · Partly supersedes [0007](0007-lead-workflow-is-always-on.md) (the lead for every task in every folder) and [0002](0002-claude-vs-codex-routing.md) (cross-check by review)

## Context
An audit of all skills (14 issues) and Ewen's answers, plus ideas from Lauren Tan (poteto, pstack): restate the goal before working, be empirical, fix root causes, verification over adversarial review ("I saw a problem here", not "I think this is bad"). The old setup made the lead hand even a photo-renaming script to a worker, and reviewed work by reading diffs.

## Decision
- **Matt Pocock's main chain is the backbone:** grill → prototype → to-spec → to-tickets → implement (tdd + code-review) → pr → retro. Skills only a person can start: the agent gives Ewen the exact command, or the lead starts a worker whose launch prompt begins with it (tested in both tools).
- **Principles in core.md:** latest message wins; restate first (wait for a yes only on guesses); be empirical ("prove empirically", a finding needs evidence); root-cause fixes ("the real fix, with no more code than it needs", never "the smallest change": a band-aid becomes the pattern the next agent copies).
- **The process fits the job:** an answer for a question; a one-off outside a repo is done directly with a dry run; code in a repo goes through the lead; **deadline mode** (AGENTS.md or Ewen names a deadline; "quick" alone does not) starts clear tasks at once, swaps full test-first for one smoke test, verifies only risky work, and lets the lead merge.
- **For anyone** (Ewen, 2026-12-18): core.md and the skills address "the user", so anyone who installs ewen-skills gets the same working rules.
- **The lead is a coordinator** (pstack's way): it restates, plans, briefs, watches, verifies and reports. Each worker gets a full brief: goal, background and what is decided, task, done-when check, evidence to return, limits. Codex workers can't commit (Codex keeps `.git` read-only, tested), so the lead commits their work after checking it. They run with network access in the sandbox (`sandbox_workspace_write.network_access=true`): without it they can't install packages or reach the app on localhost (tested); writes stay in their worktree.
- **Verification replaces the second-opinion review:** each project gets its own verify skill from pstack's `create-verification-skill` (stored in `.agents/skills/verify-<app>/`, linked from `.claude/skills/`), which drives the real app like a user and keeps evidence. Risky work is verified by the other model family running it; findings without a repro are dropped. The `second-opinion` and `advisor` skills are removed; "ask a stronger model" is a core.md row.
- **Project files:** AGENTS.md is the single source (CLAUDE.md is `@AGENTS.md` plus one line); `setup-a-project` writes Matt Pocock's `## Agent skills` block (local markdown tracker by default, GitHub Issues for teams) and a `HANDOVER.md` that is rewritten, never appended.
- **Extendable by layers:** core.md (map) → entry skills → domain routers (`ui-design`; `backend-design` next) → their `references/`.

## Consequences
- Small asks get small process; code changes always arrive with evidence from the running app.
- A project's first risky change costs one extra step: creating its verify skill. Later verifiers reuse it.
