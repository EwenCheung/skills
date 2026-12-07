# 0005. Pin third-party plugins to reviewed commits; check every pull request

Date: 2026-12-07 · Status: accepted

## Context
Ewen wants people to trust the marketplace, and to see why rather than take our word for it. Two risks were real:
- The six third-party plugins followed their upstream default branch. Claude Code runs a plugin's hooks without asking, and two of them ship hooks (ponytail, codex). An upstream change, or a compromised upstream, would reach every user at the next update.
- Nothing checked a change before it merged.

## Decision
- **Pin** every third-party catalog entry with `source.sha` (a full commit). Record the review in `docs/security/third-party-review.md`. A pin moves only in a pull request that updates that record.
- **Check every pull request** (`.github/workflows/checks.yml`): shellcheck, `claude plugin validate .`, a policy script (pins have review rows, hooks are named and time-limited, SECURITY.md is complete), behaviour tests for the hook (strace: no network, no writes) and the doctor (fake tokens never printed, no file changed), and a gitleaks scan of the whole history.
- **Watch upstream** monthly (`upstream-watch.yml`): one issue lists the commits and changed files since each pin, with files that run code marked.
- Everything CI downloads is pinned to a version and checksum. Actions are pinned to commits and kept current by Dependabot. Workflows get read-only access; only upstream-watch may write issues.
- `SECURITY.md` says what each part reads, writes and sends, and how to report a problem privately (GitHub private vulnerability reporting).

## Verified (2026-12-07)
- `sha` works in both tools for both source types. With a `url` source pinned to an older mattpocock commit, Claude and Codex both installed version 1.3.1 (upstream: 1.3.2). With a `git-subdir` source pinned to an older superpowers commit, both installed the older `SKILL.md` (same hash).
- The baseline security review found that the start-up hook's Python could import a `json.py` from the project folder. That means code execution in any folder, because Codex runs an approved plugin hook even in untrusted projects. Fixed with `python3 -I`, a trap-file test and a policy rule (working-with-agent 0.1.3). See `docs/security/baseline-review-2026-12-07.md`.
- The doctor test found a real bug at once. Under macOS's own Python 3.9 (no `tomllib`), every Codex config check vanished, including plain-text-token detection. Fixed in check-full-setup 0.1.2.

## Alternatives
- **Follow upstream (before):** no upkeep, but unreviewed code reaches users.
- **Vendor copies into this repo:** full control, but we would carry other people's code and licences, and lose their history.
- **Fork each upstream:** pinning gives the same control with less to maintain.

## Consequences
Third-party updates now need a review and a small PR, prompted by the monthly issue. The checks need about two minutes per PR. The MCP servers (`npx` from npm) are still unpinned; SECURITY.md says so.
