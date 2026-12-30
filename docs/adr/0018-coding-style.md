# 0018: One entry skill for coding style

Partly superseded by [0022](0022-project-partnership.md) for single-use boundaries, architecture and visual design.

Date: 2026-12-29. Status: accepted.

## Context

Coding rules were spread over `core.md`, ponytail and Matt Pocock's skills. None of them said: extract a function only for a second caller, skip guards for imagined cases, prefer flat code. Some advice pulls the other way (ponytail's shortest diff, code-review's small types).

## Decision

`coding-style` is read before any code is written or reviewed. It holds Ewen's own rules and points to the other coding skills. Order: the project's written standards, then these rules, then the other skills. `core.md` keeps one line that points to it, and its two pure coding rules (no more code than needed, no unused code) moved there.

## Alternatives

- Change ponytail: we don't fork third-party skills.
- Put the rules in `core.md`: every session would pay for them, coding or not.

## Consequences

New coding rules go in `coding-style`. A subagent doesn't get `core.md`, so the lead names the skill in its brief.
