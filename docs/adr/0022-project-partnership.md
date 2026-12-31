# 0022. Technical partnership and project ownership

Accepted 2026-12-30 for 0.10.0. Replaces conflicting parts of 0009, 0011–0015, 0018 and 0019.

## Context

An existing project could trigger file migration, GitHub questions and recurring progress files. Users also had to choose between specialist commands before seeing what those choices meant. A technical partner should show the likely result, explain important trade-offs and carry out the technical work within the user's decisions.

## Decision

- Keep five shared principles. Distinguish a quick answer, a walkthrough and a practice session. Ask about depth only when it changes the response. Show one meaningful next action.
- Adopt existing projects read-only. New work starts with the smallest runnable path and grows one independently testable behaviour at a time. Keep coding conventions separate from design taste. Scope workers by dependencies, scratch permissions and user authorization. The lead owns review, commits and integrated proof.
- The user's identity applies everywhere. Name checkouts, branches and PRs after the task. Exclude assistant credit from outputs, commits, co-authors, contributors, signatures and publication metadata. Preserve human credit and required licenses. If tooling forces attribution, pause before publishing.
- One reporting skill serves owners, executives and new teammates. Handovers require a request. Saving and sending are separate actions. Preserve existing notes. Use visible evidence to resume.
- Local hooks and optional account packages share the ownership and decision rules. Host permissions, attribution defaults and skill discovery still depend on the host. Instructions alone cannot override them.

## Review clarification, 2026-12-31 (0.10.2)

A second review found rules that were written down but did not reach the agent, or could not be followed.

- **Separate approvals live in the always-loaded core.** The rule against pushing while creating a repository sat in a setup skill that did not load for that request.
- **Parallel work is complete inside the orchestration skill.** Claude Code may refuse to open a plugin's reference files. Skill frontmatter could not pre-approve them in our test. Without them agents fell back to `isolation: worktree`, whose branches carry an assistant's name. References now add detail only.
- **Task-named checkouts come first, then ordinary agents.** Branches are created in one Git transaction, so a taken name leaves nothing behind. The run folder ignores itself, which replaces the private Git exclude. If agents cannot run, the lead does the slices in the integration checkout. Codex uses that route by default, in a clone when Git metadata is read-only.
- **Workers and verifiers may run the project's test command.** A grant for files alone made evidence impossible. The approval names exact files and the exact command. It limits prompts and is not a sandbox, because a test command runs project code. The verifier's reply is the report, so it needs no write access beyond one probe test.

See the [permission syntax](https://code.claude.com/docs/en/permissions) and [subagent working directories](https://code.claude.com/docs/en/sub-agents).

## Read-only delivery, 2026-12-31 (0.10.3)

A direct fetch into a local branch can advance an existing branch created during a test run. Fetch the tested tip, compare it with the recorded commit and create a new branch without force. Preserve the clone if the name is taken. If the host refuses a compound command, keep branch reservation atomic or use an authorized isolated clone.

## Alternatives and costs

Mandatory onboarding and progress files improve uniformity but can overwrite team conventions. Read-only adoption leaves some decisions unavailable across sessions. Offer an explicit handover when requested. Specialist shortcuts remain available because some upstream commands require manual invocation.

## Evidence

See the [adoption case](../../plugins/ewen-skills/skills/setup-a-project/evals/preserve-existing/prompt.md), [ownership case](../../plugins/ewen-skills/skills/orchestration/evals/ownership/prompt.md) and [executive report](../../plugins/ewen-skills/skills/reporting/evals/vp/prompt.md). Design references include [Jane Street's tutoring guard](https://github.com/janestreet/agent_skills/blob/45a7e47ad18b692e0df94df5619bc38b482f3d51/socratic-tutor/SKILL.md), [Matt Pocock's TDD loop](https://github.com/mattpocock/skills/blob/c31e1691f9d22911b0819d8bf8e4624fdf190a9f/skills/engineering/tdd/SKILL.md) and [pstack's verification workflow](https://github.com/cursor/plugins/blob/ecaecf2a4bcdf75d2e0ebfcd3a20dcdbcb2320a8/pstack/skills/create-verification-skill/SKILL.md).
