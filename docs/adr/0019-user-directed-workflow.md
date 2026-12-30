# 0019. Let the user choose the outcome and stopping point

Partly superseded by [0022](0022-project-partnership.md) for required progress records and entry-point routing.

Accepted for the proposed 0.9.0 release, 2026-12-30. Updates [0007](0007-lead-workflow-is-always-on.md), [0009](0009-workflow-v3.md), [0012](0012-slim-down.md), [0013](0013-herdr-optional.md) and [0015](0015-lead-review.md).

## Context

The same person may ask for a lesson, a plan and a tested change in one chat. Previously an empty folder could start setup, every small repository change could trigger delegation and a connected remote could trigger publication. At the same time, a user who explicitly asked for a merge could be told to do it themselves.

## Decision

The user owns the goal, limits and consequential decisions. The agent chooses implementation details, checks user-visible results and continues to the agreed stopping point. Keep the startup instructions short. Route each request by intent and available tools. Keep commands and delivery procedures in the [delivery reference](../../plugins/ewen-skills/skills/orchestration/references/delivery.md).

- Give focused help directly. Project context adds constraints. Initialization needs a request.
- For substantial work, agree on an outcome and a concrete test. Keep a checkpoint for the next session. Do small changes directly. Use isolated workers where independent work benefits from them and the host permits it.
- Planning, local changes, publishing and merging have different boundaries. A deadline grants no permissions. The user merges by default and may explicitly delegate specific PRs. A worker inherits the same limits.
- Keep [coding style](0018-coding-style.md) in the coding hook and worker briefs. Keep [Reset](0021-reset-setup.md) behind a separate preview and confirmation. [Chat packages](0020-optional-chat-sync.md) share the general guidance only.

## Alternatives and evidence

A fixed workflow is predictable for repeated tasks, but adds cost to one-off requests. Unrestricted autonomy can lead to unwanted publication or claims that untested features work. [Lauren Tan's pstack](https://github.com/cursor/plugins/blob/main/pstack/README.md) offers both direct skills and coordinated work. [OpenAI's harness engineering account](https://openai.com/index/harness-engineering/) describes short entry points and automated checks. [Anthropic's long-running agent experiments](https://www.anthropic.com/research/effective-harnesses-for-long-running-agents) document premature completion and the value of user-level tests and progress records.

Instructions guide model behavior. Host permissions and branch protections enforce access. Exercise the [context-switch case](../../plugins/ewen-skills/evals/context-switch/prompt.md) in both coding tools and run the Docker installation tests separately.
