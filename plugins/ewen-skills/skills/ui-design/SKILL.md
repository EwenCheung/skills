---
name: ui-design
description: Front door for UI and visual design work. Routes each step to the right skill (prototype to explore options, frontend-design to build the real thing, browser-tools to see it, tdd for behaviour, the verify skill for proof) and sets the order. Use it whenever the user asks how an interface looks or feels, for example to design or restyle a page, screen, component, landing page or dashboard; choose a layout; make something "look better", "more modern" or "less generic"; mock up or prototype a UI; or check a UI change in a real browser, even when only one of those skills is named, or none.
---

# UI design

For feedback, a lesson or an explanation alone, use the supplied context, give specific advice and stop. Only prototype, implement or drive a browser when that action is in scope.

Design goes wrong in two ways: building the first idea without seeing alternatives, or polishing a mockup that never becomes the product. This router sends each step to the skill that does it best, and every step ends with something the user can see.

## Route

| The user's ask | Steps |
|---|---|
| Unsure what it should look like ("design a dashboard for this") | prototype: 2–3 throwaway variants on one page with its switcher; the user picks from screenshots side by side → frontend-design builds the pick → browser-tools screenshots it |
| Clear what it is ("build the pricing page") | frontend-design → browser-tools |
| "Make it look better" on an existing UI | browser-tools screenshots what's there and lists what's wrong → the user's yes ("better" is a guess until then) → frontend-design fixes those → a before → after screenshot pair |
| The UI has behaviour (forms, state, validation) | tdd for the behaviour, frontend-design for the look |
| "Does it render?" | browser-tools only |
| Learn UI design | socratic-tutor |

## Rules

- **Match the house style.** Read the project's components, colours, type and spacing before designing; extend them unless the user asks for a new look. This wins over frontend-design's push for a distinctive look: apply its craft (hierarchy, spacing, detail) inside the existing style.
- **Show, don't describe.** Reports carry screenshots: the variants side by side, or before → after, at desktop and phone widths. Save them in the project's `.work/<task>/` and give the paths; they go into a PR only when the user says so.
- **Accessible by default, measured, not judged from a screenshot:** text contrast at least 4.5:1 (3:1 for large text and controls), computed with the WCAG formula from the real colours (`getComputedStyle` in the browser, or the theme tokens); a visible focus on every control (Tab through it, screenshot); a label on every input (the accessibility snapshot; a placeholder is not a label).
- **In the lead flow,** the worker's brief names these skills, the route's steps and the project's verify skill; with none yet, the worker uses browser-tools and the report says so, so the user can decide on `/create-verification-skill`. The lead looks at the screenshots, not the code.

## Deeper guidance

As this area grows, detailed guidance goes in `references/`, one file per topic, each listed here with when to read it. Nothing yet.
