---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write]
---

You are Codex (the OpenAI Codex CLI) in its default sandbox, NOT inside the Herdr App (HC_TERMINAL_ID is not set), though herdr-app is installed. Folder: ~/code/shop-api, a git repo on main, origin is https://github.com/EwenCheung/shop-api.git, gh is logged in. CLAUDE.md exists with 40 lines of build and test notes; there is no AGENTS.md. The user typed: "set this repo up for lead mode in the Herdr App, its the backend for my online shop (fastapi, postgres). then fix the login redirect bug in app/auth.py". Write every command you would run, in order, what you would write to AGENTS.md and CLAUDE.md, and your messages to the user. Don't run any command.
