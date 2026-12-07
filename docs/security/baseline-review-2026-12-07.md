# Baseline security review: 2026-12-07

Scope: the whole repository as of branch `feat/project-1-marketplace` (PR #1), which adds everything in it.
Method: Claude Code's `security-review` process. One reviewer agent read the full diff and the repository for exploitable problems. Then a separate agent re-checked each finding for false positives against fixed exclusion rules. Findings below 8/10 confidence are not reported as vulnerabilities. Every reported finding was then reproduced by hand before it was fixed.

## Summary

| # | Finding | Severity | Confidence | Status |
|---|---|---|---|---|
| 1 | The start-up hook could run Python code from the project folder | High | 8/10, reproduced | **Fixed** in working-with-agent 0.1.3, guarded by a test and a policy rule |
| 2 | The doctor broke in Codex's sandbox on macOS, and the hook's "no writes" was not true there | Medium (found by testing, not by the review) | reproduced | **Fixed** in 0.1.4, guarded by a macOS CI job and a policy rule |

Below the reporting bar but fixed anyway: the same pattern in the doctor (`check.sh`, 4/10: it runs only when you ask) and the reset script (2/10: run by hand).

## Finding 1: code execution through Python module shadowing (`plugins/working-with-agent/hooks/session-start.sh`)

- **What was wrong:** the hook turned its text into JSON with `python3 -c 'import json, …'`. For `-c`, Python searches the current folder first. Hooks run in the session's folder, which is the user's project. So a `json.py` at a project's root ran as the user, before the real `json` module.
- **Why it mattered:** Codex runs an approved plugin hook in every folder, including projects you chose not to trust. Opening a hostile repository in Codex would run its code with no prompt, at every start, resume, clear and compact. The payload could hand over to the real module, so the hook's output stayed valid and nothing looked wrong. In Claude Code the extra risk was small: a folder you trust can already define its own hooks.
- **Reproduced:** in a scratch folder, a harmless `json.py` that only writes a marker file ran when the hook started, and the hook's output stayed valid.
- **Fix:** `python3 -I` (isolated mode) for every Python call in the hook, the doctor (14 calls) and the reset script (8 calls). Isolated mode never searches the current folder and ignores `PYTHON*` environment variables.
- **Guards against a repeat:**
  - `tests/test-hook.sh` and `tests/test-check.sh` now run from a folder with trap `json.py` and `tomllib.py` files that leave a marker if imported. They fail if a marker appears.
  - `tests/policy.py` fails if any Python call in a shipped shell script lacks `-I`. Tested by putting the old line back: the check failed as it should.
- **Note on Codex approval:** Codex resets a plugin hook's approval on every plugin update, even when only the script changed ("4 hooks are new or changed", tested 2026-12-07). Users must re-approve after updating. The README and the doctor say so.

## Finding 2: temp files from here-documents (`session-start.sh`, `check.sh`)

- **What was wrong:** the hook passed its text to Python with a here-string (`<<<`), and the doctor ran four Python blocks from here-documents (`<<'PY'`). macOS's own bash 3.2 stores both in a temp file.
  - The doctor runs inside Codex's sandbox, which forbids that write, so it silently dropped four sections there, including **both plain-text-token checks**.
  - The hook kept working in Codex, because Codex runs approved hooks outside its sandbox. But it wrote a temp file on every run, so its promise "no writes" was untrue on macOS. Where the temp folder is not writable, bash 3.2 falls back to the current folder, which is the user's project.
- **How it was found:** the opening setup stopped loading in Codex after the 0.1.3 update. Running the hook and the doctor with `codex sandbox` gave `cannot create temp file for here document: Operation not permitted`. The update problem itself had another cause: Codex had reset the hook approval (see the note above). The Linux strace test could not see the temp file, because newer bash uses a pipe there.
- **Fix:** a pipe (`printf … | python3 -I -c …`) in the hook, and `-c '…'` arguments instead of here-documents in the doctor. Both now run cleanly inside `codex sandbox`, with every section present.
- **Guards against a repeat:** a macOS CI job runs both behaviour tests under `/bin/bash` 3.2 in a sandbox that forbids all writes and network. `tests/policy.py` fails on any here-document in a shipped script. Both guards fail on the 0.1.3 code (checked).

## Also found while building the checks

Bugs, not reported vulnerabilities, but both weakened a security promise:

1. **Token check silently skipped on a fresh Mac** (`check.sh`, fixed in check-full-setup 0.1.2). macOS's own Python 3.9 can't read TOML, so every Codex config check vanished without a word, including the plain-text-token check. The doctor now finds Python 3.11+ or says the checks were skipped (`python3-toml`).
2. **The doctor caused a file write and telemetry through `gh`** (fixed in 0.1.3). On a machine where `gh` had never run, `gh auth status` created `~/.local/state/gh/device-id` and sent telemetry. The CI test caught the write. The doctor now calls `gh` with `GH_TELEMETRY=false`.

## Examined, no finding

- **`check.sh` output:** prints only status words, server names, model and effort, and binary paths. `claude mcp list` output is captured, never echoed. Tested with planted fake tokens.
- **`session-start.sh` output:** `HC_TERMINAL_ID` is encoded by `json.dumps`. Environment variables are trusted input.
- **`scripts/upstream-watch.py`:** calls `gh` with an argument list (no shell). `repo` and `sha` come from the reviewed catalog. Upstream file names reach only an issue body.
- **`checks.yml`:** `pull_request` (not `pull_request_target`), read-only contents, `persist-credentials: false`, no secrets, actions pinned by commit, downloads checked by checksum.
- **`upstream-watch.yml`:** runs only on schedule or by hand, so it runs code from the default branch only. Its `issues: write` token never meets untrusted input.
- **`.claude-plugin/marketplace.json`:** every third-party plugin is pinned to a full commit with a review row (enforced by `tests/policy.py`).
- **`scripts/reset-agents.sh`:** dry run unless `--apply`. It removes only user-owned paths under `$HOME`.

Not in scope: the third-party plugins' code (see [third-party-review.md](third-party-review.md)) and the MCP servers.
