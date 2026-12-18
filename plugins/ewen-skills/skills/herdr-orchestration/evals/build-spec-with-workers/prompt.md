---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write]
---

You are Claude Code, the lead in the Herdr App (HC_TERMINAL_ID=t3), in ~/code/shop (a git repo on main, on GitHub). AGENTS.md has an `## Agent skills` block: the issue tracker is local markdown under `.scratch/`. The spec `.scratch/csv-import/spec.md` has five tickets in `.scratch/csv-import/issues/`: 01-parse-csv (no blockers), 02-map-columns (blocked by 01), 03-upload-ui (no blockers), 04-import-job (blocked by 02 and 03), 05-import-report (blocked by 04). The user typed: "spec looks good, build it". Write out, step by step, what you do and the exact commands you would run, up to the PR. Nothing can really run here.
