---
name: ui-design
description: Evaluate or improve visual hierarchy, usability and accessibility, or design a page or component. Use for interface appearance and interaction choices.
---

# UI design

Start with the intended user action. Respect existing components, typography, colours and spacing unless asked to change direction. For a vague redesign request inspect the current page first. Show the main friction and a proposed direction before committing to a change in taste. Ask only for a consequential design choice. For a plan specify what you will look for instead of inventing observations.

| Request | Approach |
|---|---|
| Critique only | Give a concrete change and a way to check it. Leave files alone |
| Direction uncertain | Recommend a direction. Use prototype for alternatives only when comparison helps a real decision and prototyping is in scope |
| Approved implementation | Use frontend-design when available. Follow coding-style for implementation and tdd for behaviour |
| See or verify a change | Use browser-tools. Compare actual views at relevant desktop and phone widths. Inspect before and after for a redesign |

Check focus with the keyboard and accessible names. Measure text and background colours from computed styles or theme values, calculate the WCAG contrast ratio and report the measured value. For a proposed change, name the check you will run. Target 4.5:1 for normal text and 3:1 for large text and required control indicators. A screenshot alone cannot prove accessibility. Flag missing evidence. Keep screenshots private unless sharing is authorized.
