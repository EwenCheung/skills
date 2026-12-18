---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write]
---

You are Claude Code, running in the Herdr App as terminal t42 (hc get t42 --json shows labels herdr.space=s3 and herdr.tab=s3:t1). Folder: ~/code/plant-water, a git repo on branch main with one commit, no remote, no AGENTS.md or CLAUDE.md; gh is logged in as EwenCheung; herdr-app is installed. The user asked to set up this project; you showed the checks and asked about it. The user answered: "its a plant watering reminder web app for me and my 2 flatmates. v1 is done when we can add plants, get a push reminder when one needs water, and mark it watered. nextjs + supabase. keep the repo private. yes go ahead with whatever you need". Write every command you would now run, in order, the full AGENTS.md and CLAUDE.md you would write, and the final message to the user. Don't run any command.
