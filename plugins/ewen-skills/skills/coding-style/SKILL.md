---
name: coding-style
description: Read this before you write, change or review any code, scripts and notebooks included. Holds the user's own coding rules and says which other coding skill to use when. Also use it when the user calls code hard to follow, over-engineered, over-wrapped or too defensive.
---

# Coding style

Write for a person reading line by line from the top. Cut their reading time, not the line count. The project's written standards come first, then these rules, then the skills below.

## Rules

1. **Linear first.** Prefer steps in execution order. Inline single-use wrappers that add no meaning. Extract a reusable operation or a meaningful boundary such as a transaction, a permission check or a complex algorithm, even for one caller. Use names that explain the decision.
2. **Check only what can really go wrong.** Keep checks for outside input, security, data loss, failures the data or a person has shown, and anything that could make a result silently wrong (duplicate join keys, missing values, mixed units): stop, or report what was affected. Skip guards for imagined cases, and `try/except` or defaults that hide an error: let it crash.
3. **Easy to read beats short.** Return or `continue` early, use a lookup instead of an inner loop, and name intermediate results instead of nesting or chaining them.
4. **No more code than the fix needs, and no unused code left behind.** Agents copy what they see. Outside the task, mention a problem instead of fixing it.

Before removing a check, find out what it protects.

## Architecture and tests

For a new skeleton, folder layout or module boundary, read [structure](references/structure.md). Follow the existing project. Build the smallest runnable path first, then one observable feature at a time.

Write expectations from the user's example or an independent source before seeing the implementation result. Run one failing behaviour test, check the cause, make it pass with the smallest readable change, repeat. Exercise a credible failure at the public boundary. Never copy the implementation into expected values, weaken a failing check to fit the code or treat a build as proof. For risky logic, challenge the check with a known wrong result in an isolated copy and verify it fails.

## Other skills

| When | Skill |
|---|---|
| Any code: what not to build | ponytail, unless its rules are already loaded |
| New behaviour or a bug fix that deserves a test | tdd |
| A bug with an unclear cause | diagnosing-bugs |
| A module's interface or boundaries | codebase-design |
| Reviewing a branch or PR | code-review, with these rules as a standard |
