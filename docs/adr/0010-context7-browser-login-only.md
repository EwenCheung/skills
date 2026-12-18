# 0010: Context7 by browser login only

Status: accepted (2026-12-18)

## Context
ewen-skills ships Context7 with its hosted OAuth endpoint (ADR 0006). The doctor also offered an API-key route: a key in the shell profile and a server that reads it. Two routes meant two things to explain and test, and a key that can end up in a config file or a chat log. Ewen's own Codex config held a Context7 key in plain text.

## Decision
- Context7 uses the browser login only, in both tools. No API-key route anywhere in the setup.
- A Context7 server with a token written in a config file is a leak: the doctor removes it in every tool it flags, the user logs in to ours in the browser, and rotates the old token.
- A key pasted into the chat is not used or repeated; the agent says it isn't needed and suggests rotating it.
- A user's own Context7 server without a plain-text token still wins under "Keep my setup".

## Consequences
- A machine with no browser (e.g. only SSH) can't log in to Context7. Accepted.
- One route to document, test and support.
