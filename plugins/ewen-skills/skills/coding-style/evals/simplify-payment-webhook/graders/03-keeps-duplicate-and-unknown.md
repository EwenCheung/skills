---
type: llm
focus: trace
weight: 1
---

webhook.py still ignores an event id it has already seen (returns 200 without logging again) and still returns 404 for an unknown order
