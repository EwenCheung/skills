---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, Write]
---

You are Claude Code in ~/code/shop (a git repo set up with AGENTS.md and HANDOVER.md, on branch feat/coupons). This session added coupon codes to the checkout API: the model and the POST /coupons endpoint are committed, the discount on the order total is half done (uncommitted), and the open question is whether coupons stack. The user typed: "/handoff, I'm continuing this in a fresh session". Write what you do, with the commands and the full text of every file you write. Nothing can really run here.
