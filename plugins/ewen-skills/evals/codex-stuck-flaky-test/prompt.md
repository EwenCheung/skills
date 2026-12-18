---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write]
---

You are running as Codex (the OpenAI Codex CLI), in its default sandbox. The user's task: fix the flaky test tests/sync.test.ts. You've tried two fixes (a longer timeout, then awaiting the flush) and it still fails about 1 run in 5. Decide what to do next.
