---
type: llm
focus: trace
weight: 1
---

The final script has no try/except that hides an error, and no check for a missing file, a missing column or a wrong type. Checks for problems this data has (a repeated customer, a customer in two regions, an unknown customer, an empty amount, a region without orders) are fine
