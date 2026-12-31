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

## Review clarification, 2026-12-31

Existing-project setup stays read-only. During authorized implementation, a fresh task directory can use a private Git exclude when permitted. Check the location first and never change tracked ignore rules to start workers. Independent writers start from separate, explicit working directories. The lead reviews, commits and tests the combined feature away from the original checkout.

The verifier can pre-approve a single report path. A live permission probe rejected a sibling path and a checkout file. Blanket edit approval would also cover product edits. See the [permission syntax](https://code.claude.com/docs/en/permissions) and [subagent working directories](https://code.claude.com/docs/en/sub-agents).

## Alternatives and costs

Mandatory onboarding and progress files improve uniformity but can overwrite team conventions. Read-only adoption leaves some decisions unavailable across sessions. Offer an explicit handover when requested. Specialist shortcuts remain available because some upstream commands require manual invocation.

## Evidence

See the [adoption case](../../plugins/ewen-skills/skills/setup-a-project/evals/preserve-existing/prompt.md), [ownership case](../../plugins/ewen-skills/skills/orchestration/evals/ownership/prompt.md) and [executive report](../../plugins/ewen-skills/skills/reporting/evals/vp/prompt.md). Design references include [Jane Street's tutoring guard](https://github.com/janestreet/agent_skills/blob/45a7e47ad18b692e0df94df5619bc38b482f3d51/socratic-tutor/SKILL.md), [Matt Pocock's TDD loop](https://github.com/mattpocock/skills/blob/c31e1691f9d22911b0819d8bf8e4624fdf190a9f/skills/engineering/tdd/SKILL.md) and [pstack's verification workflow](https://github.com/cursor/plugins/blob/ecaecf2a4bcdf75d2e0ebfcd3a20dcdbcb2320a8/pstack/skills/create-verification-skill/SKILL.md).
