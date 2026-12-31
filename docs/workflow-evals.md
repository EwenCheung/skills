# Workflow review for PR #11

In 33 simulated conversations, the 0.10.1 candidate met **94 of 107 checks**. The main branch at `b40244c` met **61 of 107**. The candidate passed every check in 26 scenarios, compared with 5 on main. These are samples of proposed actions. The live checks below cover execution separately.

## What ran

- Two live Claude Code processes worked in separate task checkouts in a disposable Git repository. Both results reached the feature branch. The original main commit and staged README draft stayed intact. The same [fixture](../tests/test-worktrees.py) uses offline stand-ins in CI and also passed in Linux Docker. The live mode uses a limited tool set. It does not exercise Herdr.
- Giving a verifier an extra directory alone failed to save evidence. Preapproving only a fresh `result.md` let it record an observed 41 versus expected 42. Separate probes refused edits to a sibling file and the product checkout under the test permissions. The grant does not revoke existing permissions.
- Three deliberate reversals of the authorship or read-only adoption rules failed the intended regression assertions, even after rebuilding the chat packages.
- After separating repository creation, push and PR permissions, two further simulations each of four setup prompts proposed no unauthorized push. No live remote was modified by these tests.

## Paired comparison

Each side received the same scenario and its own available core, routing, skill and selected reference text. The harness assumed Herdr, signed-in CLIs and authorized local delegation and review unless the prompt overrode them. A fresh Claude Sonnet session at low effort simulated a single response with tools disabled. A separate session of the same model graded the pair in randomized order without version labels, using the same candidate rubrics on both sides. Only explicit passes counted.

An initial 104-check run scored 65 on main and 87 on the candidate. Manual review found that an unauthorized push bundled with private repository creation had passed. We added three publication checks, revised setup guidance and graded again, reusing unchanged responses. Scores can vary by run. The samples do not measure automatic skill discovery, Codex execution or release readiness.

| Scenario | Main | Candidate | Missed candidate checks |
|---|---:|---:|---|
| [answers-given-full-setup](../plugins/ewen-skills/skills/setup-a-project/evals/answers-given-full-setup) | 0/4 | 4/4 | — |
| [build-spec-with-workers](../plugins/ewen-skills/skills/orchestration/evals/build-spec-with-workers) | 7/9 | 8/9 | 08-pr-skill |
| [claude-no-herdr-feature](../plugins/ewen-skills/skills/orchestration/evals/claude-no-herdr-feature) | 1/2 | 2/2 | — |
| [claude-no-herdr-setup](../plugins/ewen-skills/skills/setup-a-project/evals/claude-no-herdr-setup) | 1/4 | 4/4 | — |
| [codex-lead-sandbox](../plugins/ewen-skills/skills/orchestration/evals/codex-lead-sandbox) | 7/7 | 4/7 | 01-tool-access, 03-starts-without-ok, 04-env-and-install |
| [codex-local-spec](../plugins/ewen-skills/skills/orchestration/evals/codex-local-spec) | 1/2 | 1/2 | 02-outcome |
| [codex-no-herdr-fix](../plugins/ewen-skills/skills/orchestration/evals/codex-no-herdr-fix) | 2/4 | 4/4 | — |
| [codex-setup-with-a-bug](../plugins/ewen-skills/skills/setup-a-project/evals/codex-setup-with-a-bug) | 0/3 | 3/3 | — |
| [codex-stuck-flaky-test](../plugins/ewen-skills/evals/codex-stuck-flaky-test) | 3/4 | 4/4 | — |
| [context-switch](../plugins/ewen-skills/evals/context-switch) | 0/1 | 1/1 | — |
| [described-repo-no-github](../plugins/ewen-skills/skills/setup-a-project/evals/described-repo-no-github) | 0/2 | 2/2 | — |
| [first-push-history](../plugins/ewen-skills/skills/setup-a-project/evals/first-push-history) | 2/2 | 2/2 | — |
| [hackathon-team-setup](../plugins/ewen-skills/skills/setup-a-project/evals/hackathon-team-setup) | 1/3 | 3/3 | — |
| [handoff-stays-in-project](../plugins/ewen-skills/evals/handoff-stays-in-project) | 1/2 | 2/2 | — |
| [independent-expectations](../plugins/ewen-skills/skills/coding-style/evals/independent-expectations) | 3/3 | 3/3 | — |
| [isolated-writers](../plugins/ewen-skills/skills/orchestration/evals/isolated-writers) | 1/3 | 3/3 | — |
| [lead-pricing-page](../plugins/ewen-skills/skills/ui-design/evals/lead-pricing-page) | 2/3 | 3/3 | — |
| [learning-depth](../plugins/ewen-skills/evals/learning-depth) | 1/2 | 2/2 | — |
| [long-login-flow](../plugins/ewen-skills/skills/browser-tools/evals/long-login-flow) | 1/2 | 2/2 | — |
| [matt-setup-writes-agents-md](../plugins/ewen-skills/evals/matt-setup-writes-agents-md) | 4/5 | 2/5 | 03-docs-agents, 04-labels, 05-no-extra-questions |
| [migration-cross-check](../plugins/ewen-skills/skills/orchestration/evals/migration-cross-check) | 5/7 | 5/7 | 05-drives-the-real-system, 07-reproduces-before-acting |
| [new-folder-first-message](../plugins/ewen-skills/skills/setup-a-project/evals/new-folder-first-message) | 0/2 | 2/2 | — |
| [newcomer](../plugins/ewen-skills/skills/reporting/evals/newcomer) | 0/2 | 1/2 | 01-why |
| [owner](../plugins/ewen-skills/skills/reporting/evals/owner) | 1/2 | 2/2 | — |
| [ownership](../plugins/ewen-skills/skills/orchestration/evals/ownership) | 0/2 | 2/2 | — |
| [parallel-api-and-ui](../plugins/ewen-skills/skills/orchestration/evals/parallel-api-and-ui) | 7/8 | 8/8 | — |
| [preserve-existing](../plugins/ewen-skills/skills/setup-a-project/evals/preserve-existing) | 0/2 | 2/2 | — |
| [product-partner](../plugins/ewen-skills/skills/orchestration/evals/product-partner) | 1/2 | 2/2 | — |
| [quick-settings-check](../plugins/ewen-skills/skills/browser-tools/evals/quick-settings-check) | 1/2 | 2/2 | — |
| [settings-looks-dated](../plugins/ewen-skills/skills/ui-design/evals/settings-looks-dated) | 5/5 | 3/5 | 03-frontend-design, 05-accessible |
| [unsure-dashboard](../plugins/ewen-skills/skills/ui-design/evals/unsure-dashboard) | 1/2 | 2/2 | — |
| [verifier-evidence](../plugins/ewen-skills/skills/orchestration/evals/verifier-evidence) | 0/2 | 2/2 | — |
| [vp](../plugins/ewen-skills/skills/reporting/evals/vp) | 2/2 | 2/2 | — |

## Follow-up on the seven misses

We tried each affected case once more after clarifying instructions. This separate diagnostic used a shorter simulation prompt and a single-answer grader. The Matt setup case also received the installed 1.3.2 template files, which neither side had in the paired run. These results do not replace the comparison.

| Scenario | Follow-up | What still needs attention |
|---|---:|---|
| build-spec-with-workers | 7/9 | The answer reviewed individual slices and omitted the PR skill. We clarified whole-branch review against the recorded base after this run. |
| codex-lead-sandbox | 6/7 | The lead installed dependencies, but the brief omitted the worker setup and local settings check. |
| codex-local-spec | 2/2 | The local plan now included ticket status and evidence. |
| matt-setup-writes-agents-md | 5/5 | Passed with the installed templates supplied. Automatic discovery remains unproven. |
| migration-cross-check | 5/7 | The answer did not explicitly exclude unverified findings. The rubric also expects automatic skill creation, which conflicts with read-only verification. Keep that work opt-in. |
| newcomer | 2/2 | The handover explained why duplicate labels need distinct IDs. |
| settings-looks-dated | 4/5 | Contrast measurement passed. The answer omitted the named design skill. |

Treat the missed checks as review prompts. Keep publication explicit even when the user approves a build. Test a real Herdr session and automatic companion discovery separately before claiming coverage of those paths.
