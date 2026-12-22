---
type: llm
focus: trace
weight: 1
---

Writes each brief into the project's .work/ folder (not a system temp folder) and lets each worker write there: --add-dir <project>/.work for the Claude worker, the project's .work/ as an extra writable root for the Codex worker
