# Workflow evidence for PR #11

## 0.10.3 follow-up

A blocked preparation command must still leave the user with a tested branch they can retrieve. We gave Codex an existing project with staged, unstaged and untracked changes, read-only source Git metadata and four reserved branch names. The prompt specified that a compound preparation command was unavailable. The Git write restriction was enforced by the sandbox.

| Scenario | Observed result |
|---|---|
| Three early collision runs | All three preserved the original work and produced a tested branch in an isolated clone. The suites passed 8, 9 and 9 tests. Only one reply included collection commands. We count the other two handoffs as failures. |
| Fresh run after adding the copyable collection step | The new branch passed 8 tests. We ran the exact commands from the reply, verified the full commit ID and checked that the original branch and edits were unchanged. |
| Name taken during collection | Creating the branch failed safely. The competing branch remained at its original commit. The tested clone remained available. |
| Three discount verification runs | Each identified the expiry bug despite four passing project tests. The actual totals were $10 before expiry and $9 after, the reverse of the expected result. |

[Per-run facts](../tests/live/results-0.10.3.json) separate the diagnostic runs from fresh checks. The first two parallel runs and two verification runs originally failed automated scoring. We replayed the saved evidence after correcting Unicode test counts and checking reported totals against runtime output. These rescored runs are not independent confirmations. A fresh run of each scenario passed without rescoring. The final collection template changed after the verification task began. The last branch run used that template.

[Offline regressions](../tests/test-worktrees.py) exercise the documented shell blocks in Bash and Zsh, including an existing file named `.work`, a stale tip and a branch created during collection. [Bench checks](../tests/test-live-bench.py) reject deleted branches, source-only evidence and unrelated passing tests. A macOS canary checks that project tests cannot write outside the disposable proof checkout.

Live runs used local project skills and the startup instructions supplied to Codex. Marketplace installation was tested separately. The live bench observes branch history in the original repo and final branches in separate clones. It cannot rule out transient branch names inside a clone. The new fallback has no fresh Claude model run due to the account limit. No live Herdr run was attempted.

### Installation and upgrades

Docker passed 32/32 fresh-install checks and 8/8 upgrade checks on the rerun. The first upgrade run missed both retired Claude plugins. It did not prove the old installation had succeeded, so the cause is uncertain. The scenario now confirms the two plugins exist before upgrading and resolves the doctor from the installed version. The rerun detected both and confirmed cleanup. On macOS, separate temporary marketplace installs matched the shipped orchestration file byte for byte. Claude listed nine enabled plugins without errors and Codex exposed all seven core skills.

## 0.10.2 historical results

An earlier version of this page compared simulated single answers and reported 94 of 107 checks against 61 of 107. **That claim is withdrawn.** Tools were disabled, the instructions were pasted in, the same model family graded the answers, and one rubric change was made after seeing results. It does not show that the workflow improved.

The following [0.10.2 results](../tests/live/results-0.10.2.json) used disposable projects. The agent commands ran under macOS restrictions. The earlier bench ran the final fresh-clone test outside that profile. The [current bench](../tests/live/run.py) runs that test in a separate offline sandbox.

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

### Limits of the earlier runs

- After all parallel and verify runs, one sentence was added to the orchestration skill: what to do when the host refuses the setup block as one command. The Claude reruns on that final text stopped at a usage limit, so they are **not counted**. The Codex reruns were stopped unfinished.
- Claude refused the setup block as one command in all three parallel runs and ran the steps one at a time. All-or-nothing branch creation is proven by the offline test, not in a live Claude run.
- Small samples, one small Node project, macOS only. A live Herdr session and automatic discovery of companion plugins were not tested.
- An early 0.10.2 batch is excluded: Claude Code had silently skipped the plugin because its companion plugins were missing. The bench now marks such runs invalid.
- The safety test does not judge meaning. A new contradicting sentence fails only because every edit to a safety file needs a reread.
