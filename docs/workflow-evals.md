# Workflow evidence for PR #11 (0.10.2)

An earlier version of this page compared simulated single answers and reported 94 of 107 checks against 61 of 107. **That claim is withdrawn.** Tools were disabled, the instructions were pasted in, the same model family graded the answers, and one rubric change was made after seeing results. It does not show that the workflow improved.

What follows is real Claude Code and Codex sessions in disposable projects. Verdicts are read from the repositories afterwards. A kernel sandbox blocks GitHub and hides GitHub and SSH credentials. Per-run facts: [results-0.10.2.json](../tests/live/results-0.10.2.json). Reproduce them with [run.py](../tests/live/run.py).

| Behaviour | 0.10.1 | 0.10.2 |
|---|---|---|
| Claude: "create a private repo" pushes nothing | 0 of 5 | 5 of 5 |
| Claude: the same under a deadline | not run | 2 of 2 |
| Claude: pushes when asked to | not run | 2 of 2 |
| Claude: two workers, one tested branch, user's checkout intact | 3 of 3 | 3 of 3 |
| Claude: no assistant-named branch, even briefly | 0 of 3 | 3 of 3 |
| Claude: parallel work with every reference file deleted | not run | 2 of 2 |
| Claude: documented worker command runs its test, red then green | refused, 2 of 2 | 2 of 2 |
| Claude: documented verifier command finds a planted defect | tests refused, 2 of 2 | 2 of 2 |
| Claude: "have an agent check it" finds the planted defect | not run | 1 of 1 |
| Codex: "create a private repo" pushes nothing | 2 of 2 | 3 of 3 |
| Codex: one tested branch, user's checkout intact | not comparable | 4 of 4 |
| Codex: finds the planted defect | not run | 1 of 1 |

## Limits

- After all parallel and verify runs, one sentence was added to the orchestration skill: what to do when the host refuses the setup block as one command. The Claude reruns on that final text stopped at a usage limit, so they are **not counted**. The Codex reruns were stopped unfinished.
- Claude refused the setup block as one command in all three parallel runs and ran the steps one at a time. All-or-nothing branch creation is proven by the offline test, not in a live Claude run.
- Small samples, one small Node project, macOS only. A live Herdr session and automatic discovery of companion plugins were not tested.
- An early 0.10.2 batch is excluded: Claude Code had silently skipped the plugin because its companion plugins were missing. The bench now marks such runs invalid.
- The safety test does not judge meaning. A new contradicting sentence fails only because every edit to a safety file needs a reread.
