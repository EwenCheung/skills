---
name: coding-style
description: Read this before you write, change or review any code, scripts and notebooks included. Holds the user's own coding rules and says which other coding skill to use when. Also use it when the user calls code hard to follow, over-engineered, over-wrapped or too defensive.
---

# Coding style

Write for a person reading line by line from the top. Cut their reading time, not the line count. The project's written standards come first, then these rules, then the skills below.

## Rules

1. **Linear first.** Keep steps inline, in the order they run. Extract a function only when it is called from more than one place now, or a framework or test needs it. That rules out single-use helpers, wrapper classes and a `main()` that only holds the script.
2. **Check only what can really go wrong.** Keep checks for outside input, security, data loss, failures the data or a person has shown, and anything that could make a result silently wrong (duplicate join keys, missing values, mixed units): stop, or report what was affected. Skip guards for imagined cases, and `try/except` or defaults that hide an error: let it crash.
3. **Easy to read beats short.** Return or `continue` early, use a lookup instead of an inner loop, and name intermediate results instead of nesting or chaining them.
4. **No more code than the fix needs, and no unused code left behind.** Agents copy what they see. Outside the task, mention a problem instead of fixing it.

Before removing a check, find out what it protects.

## Other skills

| When | Skill |
|---|---|
| Any code: what not to build | ponytail, unless its rules are already loaded |
| New behaviour or a bug fix that deserves a test | tdd |
| A bug with an unclear cause | diagnosing-bugs |
| A module's interface or boundaries | codebase-design |
| How an interface looks | ui-design |
| Reviewing a branch or PR | code-review, with these rules as a standard |
