# Big research

For a research question that is hard to undo, multi-day, unfamiliar, or that the user calls important:

1. Split it into 2–4 angles, e.g. "how others built it", "failures and complaints", "official docs and limits", "alternatives".
2. One worker per angle (a Claude or Codex subagent, or a Herdr terminal; Codex searches with its own web search, on by default, even when its sandbox has no network), with the research skill, in the repo itself and changing no code. Each writes `.work/research/<topic>-<angle>.md`, cites its sources, and answers: did someone do this better? did something similar fail? what is the evidence against?
3. Merge the notes into `.work/research/<topic>.md`, separating what the sources show from what they claim.
4. Bring the user a summary with a recommendation. Once the user decides, the decision becomes an ADR; the raw notes stay git-ignored and go after the merge.
