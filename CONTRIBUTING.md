# Maintaining ewen-skills

Start with the [maintainer guide](.agents/skills/ewen-skills-maintainer/SKILL.md) and [handover](HANDOVER.md).

```
.claude-plugin/marketplace.json   # the catalog, read by Claude Code and Codex
plugins/ewen-skills/              # our one plugin: core.md (the working rules), hooks/, .mcp.json, skills/, evals/
tests/                            # policy.py, test-hook.sh, test-check.sh, e2e/ (Docker)
docs/adr/                         # decisions;  docs/security/: third-party reviews
HANDOVER.md                       # where the work stands now
.agents/skills/ewen-skills-maintainer   # how to change this repo (for agents)
```

- **Two kinds of skills.** Workflow skills (core.md, Matt Pocock's chain, `setup-a-project`, `orchestration`, `check-full-setup`) change only when Ewen specifies how. Add-on skills (design, browser, teaching…) keep growing.
- **Change a skill** with Anthropic's `skill-creator` (`claude plugin install skill-creator@claude-plugins-official`), test cases in its `evals/`, and raise `version` in `plugins/ewen-skills/.claude-plugin/plugin.json`: Claude ignores a change without a new version.
- **Both tools:** everything ships to Claude and Codex; `codex` is the one approved exception.
- **CI checks** every PR: pins reviewed, hooks named, model names only in `orchestration`'s model table, every skill command we name exists at its pin, no secrets. Run it locally: `claude plugin validate . && python3 tests/policy.py && bash tests/test-hook.sh && bash tests/test-check.sh`.
- **Test a branch:** `claude plugin marketplace add EwenCheung/skills#<branch>` or `codex plugin marketplace add EwenCheung/skills --ref <branch>`.
