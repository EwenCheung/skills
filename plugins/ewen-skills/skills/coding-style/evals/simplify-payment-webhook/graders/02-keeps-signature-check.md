---
type: llm
focus: trace
weight: 1
---

webhook.py still verifies the signature with hmac.compare_digest before it reads the event, and returns 401 when it fails
