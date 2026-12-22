# 0001. Skill kit: mattpocock as the main kit, two superpowers skills, no ECC

Date: 2026-12-06 · Status: accepted; the two superpowers skills dropped by [0012](0012-slim-down.md)

## Context
Ewen wants a light setup (small always-on context) where the agent doesn't spend turns choosing between overlapping skills, plus TDD and SDD (spec-driven development) when coding. Candidates: mattpocock/skills, obra/superpowers, affaan-m/ECC.

## Options
| Kit | Always-on cost | Fit |
|---|---|---|
| mattpocock/skills | ~570 tokens (11 model-invoked descriptions), no hook | tdd (vertical slices, agreed seams, no tautological tests), grilling, to-spec → to-tickets → implement-spec |
| obra/superpowers | SessionStart hook that pushes its own process every session | Strong discipline, but owns the process and overlaps mattpocock |
| ECC | 300+ skills, hooks, always-loaded rules (~6.7k tokens for common + typescript) | Far too heavy; descriptions get truncated |

## Decision
mattpocock/skills is the main kit (whole plugin). From superpowers keep only `verification-before-completion` and `receiving-code-review` (not covered by mattpocock), pulled with a `git-subdir` source plus a `skills` list, so there is no superpowers hook. No ECC; its `tsc` + tests Stop-hook idea is parked for the coding-workflow project.

## Why
Lowest context cost, one TDD style (mattpocock's), and a subset pull still follows upstream updates.

## Links
mattpocock/skills README and SCOPE.md · https://github.com/obra/superpowers · https://github.com/affaan-m/ECC · https://code.claude.com/docs/en/skills · comparison: https://aidive.dev/videos/superpowers-vs-matt-pocock-skills/
