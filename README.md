# ewen-skills

[![checks](https://github.com/EwenCheung/skills/actions/workflows/checks.yml/badge.svg)](https://github.com/EwenCheung/skills/actions/workflows/checks.yml) · [Security](SECURITY.md) · [Guide](docs/guide.md)

One plugin that gives **Claude Code and Codex the same setup**: how the agent works with you, a doctor that installs and checks everything, and hand-picked skills from Matt Pocock, Anthropic, Microsoft, Jane Street, Lauren Tan (poteto) and others.

## Install

You need Claude Code or Codex, logged in, and Node 20+.

```bash
# Claude Code: one line
claude plugin install ewen-skills --marketplace EwenCheung/skills

# Codex: two lines (the doctor installs the rest)
codex plugin marketplace add EwenCheung/skills
codex plugin add ewen-skills@ewen-skills
```

Then start a new session and run **`/check-full-setup`** (Codex: "run check-full-setup"). It shows a ✔/✘ table of both tools and fixes what's missing, one item at a time, after you say yes. Context7 asks for a browser login once; there's no token to copy. Your own setup wins on any clash.

Check it worked: ask *"What does rule 3 of your opening setup say?"* The answer is "Be empirical".

## Use it

Every session starts with the same working rules: you're the product owner; the agent restates your goal, proves every "works" with evidence, fixes root causes, and in a repo inside the [Herdr App](https://herdr.dev) leads workers instead of coding itself. Most skills start by themselves when the task fits. These you type (Codex: `$` instead of `/`):

| You want to | Type |
|---|---|
| Start a project | `/setup-a-project`, then `/setup-matt-pocock-skills` |
| Sharpen an idea | `/grill-me` (`/grill-with-docs` in a repo) |
| Plan a feature | `/to-spec` → `/to-tickets`; the lead builds it with workers |
| Prove the app works | `/create-verification-skill` once; the agent runs it after that |
| Learn something properly | `/socratic-tutor` |
| Fix the setup | `/check-full-setup` |

Agents keep their files in your project, where you can see them: `.work/` (temp files), `.claude/worktrees/` and `.codex/worktrees/` (worker checkouts), `.agents/skills/` (project skills).

**More:** [what's inside and how it works](docs/guide.md) · [update](docs/guide.md#update) · [troubleshooting](docs/guide.md#troubleshooting) · [manual setup](docs/manual-setup.md) · [what runs on your machine](SECURITY.md)
