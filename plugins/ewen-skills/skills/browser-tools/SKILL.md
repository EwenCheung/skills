---
name: browser-tools
description: Pick the right browser tool and run it where the user can watch. playwright-cli for checks, screenshots and flows, short or long (a named session keeps one browser and its login across steps); Claude's or Codex's own built-in browser for the user's real browser and logins or watching together; Computer Use for apps outside the browser. Use it before any browser work, whenever you are about to open a page, check a UI change in a real browser, click through a flow, take a screenshot, test a login, scrape a page or drive a desktop app, even if the user only says "check it in the browser" or "see if the page works".
---

# Browser tools

Several tools can drive a browser, and the wrong one wastes tokens or loses a login. Pick by the task, and let the user see what the agent does.

## Pick

| Task | Tool | Why |
|---|---|---|
| Quick check, screenshot, read a page, a short flow | **playwright-cli** + its skill | Fewest tokens: short commands, snapshots saved to files in `.playwright-cli/` of the current folder (tested), so run it from the project's `.work/<task>/` (`mkdir -p .work/<task> && cd .work/<task>`; a worker: the path its brief gives), never the repo root. Outside a project: a temp folder |
| Long test run, logging in, keeping state across many steps | **playwright-cli** with a named session and a profile, from `.work/<task>/` as above: `playwright-cli -s=<task> open <url> --headed --profile ./profile`, then `-s=<task>` on every command | The session keeps one browser open between commands; the profile keeps the login (`state-save` / `state-load` reuse it) |
| The user's real browser and logins, or watching together | **The tool's built-in browser**: Claude in Chrome or the Claude app's browser pane; Codex's own browser tool if your Codex has one | Uses the browser the user already has open and signed in |
| An app outside the browser | **Computer Use**, if it's connected | The only tool that reaches desktop apps |

If the tool you picked isn't available (not installed, not connected), use the next one that fits and say so in one line. `/check-full-setup` installs the missing ones.

## Let the user watch

Run the browser **visibly**, next to the chat, so the user sees what the agent does:
- **playwright-cli:** add `--headed` to `open` (it hides the browser by default), e.g. `playwright-cli open http://localhost:3000 --headed`.
- **Built-in browsers:** visible already.
- **Headless only** for CI, or when the user asks for it.

## Be careful

- Ask before anything outward-facing: submitting forms, posting, buying, sending messages, uploading screenshots to a PR. Staging too: a test order can still send emails or fire webhooks. When you ask, say whether payments look like test mode (test keys, a test-card notice).
- Never type passwords or tokens yourself, a test account's included. For a login, open the page first: already signed in, carry on; if not, let the user sign in, or use a profile where the user is already signed in.
- Close what you opened (`playwright-cli -s=<task> close`) and delete throwaway profiles before reporting.
