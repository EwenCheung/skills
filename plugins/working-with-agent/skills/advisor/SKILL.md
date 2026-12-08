---
name: advisor
description: Ask a stronger model one focused question at a hard moment, then carry on yourself. Claude uses its built-in advisor tool (or a one-shot Opus call); Codex makes one read-only call to gpt-6.2-astra. Use it when you are stuck after two tries, about to make a decision that is expensive to undo, torn between two approaches, or unsure an approach is sound, even if nobody says "advisor". It is a quick consult, not a review of finished work (that is second-opinion) and not a hand-off.
---

# Advisor

A quick question to a stronger model at the moment it matters costs little and can save an hour of wrong direction. You stay in charge: the advisor answers one question, and you decide.

## When

- Stuck after two real tries at the same problem.
- About to make a choice that is expensive to undo (a schema, a dependency, an API shape).
- Torn between two approaches, or unsure your plan is sound.

At most a few times per task. If you'd like a full review of finished work instead, use **second-opinion**.

## Ask well

One question, with what the advisor needs and nothing else:

```text
Question: <one sentence>
Context: <the goal; what you tried and what happened; the relevant code or error, trimmed>
Options I see: <A, B, with the trade-off of each>
Answer in at most 10 lines: what you'd do and why, and the main risk.
```

## How

**Claude:**
- If you have an `advisor` tool (sessions started with `--advisor opus`, or with `advisorModel` set), call it with the question.
- Otherwise, one shot: `claude -p --model opus --effort high --permission-mode plan "<question block>"`.

**Codex:** one read-only call to the stronger model:

```bash
codex exec -m gpt-6.2-astra -c model_reasoning_effort=high -s read-only "<question block>"
```

Your sandbox blocks a nested `codex`, so request to run it outside the sandbox, with the reason "ask the advisor model". Ewen can answer "don't ask again for commands that start with `codex exec`".

**If the call fails** (logged out, usage limit, quota), don't retry in a loop. Go on with your best judgment, and tell Ewen in one line that the advisor wasn't available.

## After

- Weigh the answer against what you know about the code; it saw only your summary.
- Tell Ewen in one line that you consulted the advisor, and what changed because of it (or that nothing did).
