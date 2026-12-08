---
name: second-opinion
description: Cross-check finished or risky work with a reviewer from the other model family (Claude asks Codex, Codex asks Claude), in a new Herdr tab Ewen can watch, with a fallback to a fresh session of the same tool when the other one is missing, logged out or at its usage limit. Use it after a risky or hard-to-undo change, an architecture or data-model choice, before opening a PR, when stuck after two tries, or whenever Ewen says "second opinion", "cross-check", "have Codex/Claude look at this", "review this with the other model" or "double-check this", even if he doesn't name the skill. Not for small edits.
---

# Second opinion

Two model families miss different things. A reviewer who didn't write the work, and who starts from a clean context, finds holes the author can't see. This skill gets that review cheaply, shows Ewen what happens, and keeps the author in charge of what to accept.

## When it's worth it

- **Yes:** a risky or hard-to-undo change (migrations, auth, deleting data, public APIs); an architecture or data-model choice; before a PR; stuck after two tries; Ewen asks.
- **No:** small edits, typo fixes, anything a test already proves. A review costs time and quota; say in one line why this one is worth it.

## 1. Pick the reviewer

Default: the **other** family. You are Claude → ask Codex. You are Codex → ask Claude.

Check, in this order, and fall back on the first failure:

| Check | Codex as reviewer | Claude as reviewer |
|---|---|---|
| Installed | `command -v codex` | `command -v claude` |
| Logged in | `codex login status` | `claude auth status` (look for `"loggedIn": true`) |
| Quota | Newest `~/.codex/sessions/**/*.jsonl`: latest `rate_limits.used_percent` above ~85% counts as at the limit. Unreadable → just try | Can't be read in advance → just try |

**Fallback: a fresh session of the same tool you are**, with the same brief. Claude → a new Claude (`opus`, plan mode). Codex → a new Codex (`gpt-6.2-sol`, read-only). It starts with nothing but the brief, so it's still a real second look, but the same family shares more blind spots. Tell Ewen which one reviewed and why.

## 2. Write the brief

Write it to a file, so a long brief doesn't break the command line: `B="$(mktemp -d)/brief.md"`. Use this template:

```markdown
# Second opinion: <one-line topic>
**Goal:** <what the work is for>
**What was done:** <branch>, <changed files>. See the diff with `git diff <base>...<branch>` in <repo path>.
**The decision:** <what was chosen>. **Alternatives considered:** <each, and why it was rejected>.
**The ask:** <review: "find the holes: bugs, risks, missing cases"> or <challenge: "argue for the strongest alternative">.
**Rules:** read-only; don't change files. Report in at most 15 lines: each point with file:line, how sure you are, and what would prove it.
```

## 3. Start the reviewer

**In Herdr** (`HC_TERMINAL_ID` or `HERDR_ENV` is set), so Ewen can watch and the tab can carry on afterwards:

```bash
# Codex reviews
hc run --bg --name second-opinion --cwd "$PWD" -- \
  codex -m gpt-6.2-sol -c model_reasoning_effort=high -s read-only "Read $B and do what it says."
# Claude reviews
hc run --bg --name second-opinion --cwd "$PWD" -- \
  env CLAUDE_CODE_RETRY_WATCHDOG_MAX_USAGE_LIMIT_WAIT_MS=60000 \
  claude --model opus --effort high --permission-mode plan "Read $B and do what it says."
```

Then `hc wait second-opinion` and `hc read second-opinion`.

**Without Herdr**, one-shot:
- Codex: `codex exec -m gpt-6.2-sol -c model_reasoning_effort=high -s read-only "Read $B and do what it says."` For a diff-only check: `codex review "<what to focus on>"`.
- Claude: `claude -p --model opus --permission-mode plan "Read $B and do what it says."`

**If you are Codex:** your sandbox blocks `hc`, `claude` and a nested `codex` (they write outside the project or need the network). Request to run the command outside the sandbox, with the reason "second opinion from <reviewer>". Ewen can answer "don't ask again for commands that start with `hc run`".

## 4. If it fails, fall back once

- **Signs the reviewer can't answer:** the output matches `not logged in|please run /login|hit your (usage|session|weekly|opus|sonnet|fable) limit|usage limit reached|rate limit|quota|monthly spend limit|credit balance is too low|try again at|try again in`, or it exits with an error before answering.
- **Then:** close that tab (`hc kill second-opinion; hc rm second-opinion`) and start the fallback reviewer from step 1 with the same brief. **One try, then fall back:** don't wait for a limit to reset, and don't retry in a loop.
- A `429` or `529` is a short overload: wait a minute and try once more before falling back.
- **If the fallback can't answer either:** tell Ewen both reasons and stop. Don't wait silently.

## 5. Use the answer

- Check each point yourself against the code. Never apply a point because the reviewer said so.
- Report to Ewen:
  - who reviewed, and whether it was the fallback and why;
  - a short table: point | reviewer says | you checked | agree?;
  - what you will change.
- If Ewen wants the reviewer to carry on, keep its tab and send it the next instruction (`hc send`). Otherwise remove the tab (`hc kill`, `hc rm`) and the brief's folder (`rm -r "$(dirname "$B")"`) before reporting.
