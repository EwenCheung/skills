# Maintaining ewen-skills

Use task-based branch, worktree and PR names. Verify Git identity and exclude assistant signatures, contributor credit and attribution trailers.

Start with the [maintainer guide](.agents/skills/ewen-skills-maintainer/SKILL.md).

```
.claude-plugin/marketplace.json   # the catalog, read by Claude Code and Codex
plugins/ewen-skills/              # native plugin with core.md, routing.md, hooks/, .mcp.json, skills/, evals/
flow/                             # optional text-only account packages and their builder
tests/                            # policy.py, test-hook.sh, test-check.sh, e2e/ (Docker)
docs/adr/                         # decisions;  docs/security/: third-party reviews
.agents/skills/ewen-skills-maintainer   # how to change this repo (for agents)
```

- **Distribution.** Keep Marketplace setup first. After changing the version, shared instructions or packaging, regenerate both optional downloads with `python3 -I flow/build.py`. Update the release identifier in docs/flow.md and run `python3 -I tests/test-flow.py`. Commit both files in flow/packages/ with their source. See [ADR 0020](docs/adr/0020-optional-chat-sync.md).
- **Two kinds of skills.** Workflow skills (`core.md`, `routing.md`, `setup-a-project`, `orchestration`, `reporting`, `check-full-setup`) change only when Ewen specifies how. Add-on skills (design, browser, teaching…) keep growing.
- **Change a skill** with Anthropic's `skill-creator` (`claude plugin install skill-creator@claude-plugins-official`), test cases in its `evals/`, and raise `version` in `plugins/ewen-skills/.claude-plugin/plugin.json`: Claude ignores a change without a new version.
- **Both tools:** everything ships to Claude and Codex; `codex` is the one approved exception.
- **CI checks** every PR: pins reviewed, hooks named, model names only in `orchestration`'s model table, every skill command we name exists at its pin, no secrets. Run it locally: `claude plugin validate . && python3 tests/policy.py && bash tests/test-hook.sh && bash tests/test-check.sh`.
- **Test a branch:** `claude plugin marketplace add EwenCheung/skills#<branch>` or `codex plugin marketplace add EwenCheung/skills --ref <branch>`.
