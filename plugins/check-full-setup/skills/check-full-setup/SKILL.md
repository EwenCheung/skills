---
name: check-full-setup
description: Doctor and installer for the whole agent setup in Claude Code and Codex. Checks the ewen-skills marketplace and its plugins in both tools, the Playwright and Context7 MCP servers (and the Context7 token), git and GitHub login, the Codex binary and default model, Codex hook approval, Herdr, duplicate skills and tokens left in plain text; shows a ✔/✘ table; then fixes each problem only after the user says yes. Use it whenever the user runs /check-full-setup, sets up a new computer, reinstalls after a factory reset, asks to install or update their skills/plugins/MCP servers, or says a skill, plugin, hook or MCP server is missing or "not working" — even if they don't name this skill.
---

# Check full setup

A doctor that can also install. It looks first, shows everything in one table, and changes nothing until the user says yes, because this is their machine and some fixes touch logins and tokens.

## 1. Collect the facts

Run the script in this skill's folder:

```bash
bash <this-skill-dir>/scripts/check.sh          # full: also tests MCP connections (up to ~1 min)
bash <this-skill-dir>/scripts/check.sh --quick  # skip the connection test
```

Inside the Codex sandbox (no network) the script skips the GitHub login and MCP connection tests and says so; run it outside the sandbox for the full check.

**If you are Codex, check the hook yourself.** The script can only see that the `working-with-agent` hook was approved at some point. Codex asks again after every plugin update, and until then the hook doesn't run. So look at your own context: if the opening setup ("Working with Ewen") is not there, the hook is not running. Treat `codex-hook-trust` as ✘ even when the script says ok.

Each line is `STATUS<TAB>AREA<TAB>ID<TAB>DETAIL`, where STATUS is `ok`, `fix` (missing or broken) or `warn` (works, but not as planned). The script prints no secrets. Keep it that way: don't `cat` or `grep` config files that hold tokens, don't print environment variables or Keychain values, and don't run `codex mcp list` or `claude mcp list` raw — they print each server's arguments, and an old setup may have a token there. Tokens in a transcript are a leak.

## 2. Show one table

Summary line first: `N to fix, M warnings, K ok`. Then one table, grouped by area in the script's order:

| | Area | Check | Detail |
|---|---|---|---|
| ✘ | Claude Code | marketplace | ewen-skills not added |
| ✔ | Tools | gh-auth | logged in to GitHub |

✔ = ok, ✘ = fix, ⚠ = warn. On a healthy machine, collapse the ✔ rows into one line per area ("Tools: 7/7 ✔") so the problems stand out.

## 3. Offer fixes one at a time

Go through the ✘ rows, then the ⚠ rows, in table order. For each one:

1. Say in one line what's wrong and why it matters.
2. Show the exact command(s) from `references/fixes.md` (read it now; it has the right command for every ID) and what they will change.
3. Ask yes / no. On yes, run it, then re-run the check (`--quick` is enough unless it was an MCP fix) and confirm it is ✔. On no, move on.

Batch what belongs together, so a fresh machine isn't 20 questions: "install the 6 missing Codex plugins" is one question, and so is "add playwright and context7 to Claude".

**Order on a fresh machine:** tools → Claude marketplace and plugins → Codex marketplace and plugins → Context7 token (Keychain, then `~/.zshrc`) → MCP servers → Herdr → Codex hook approval last, because it needs the plugins installed first.

**The user must do some fixes themselves:** logins (`gh auth login`), typing the Context7 token into the Keychain prompt, and approving the Codex hook. Give them the exact line to run in their own terminal and wait. Don't ask them to paste a token into the chat. Don't write Codex hook-trust entries yourself either: approving a hook is a person's decision by design.

## 4. Finish

- A short "before → after" table of what changed, and anything still ✘ with the reason (skipped by the user, needs a restart, failed with the error).
- If plugins, hooks, MCP servers or `~/.zshrc` changed: tell the user to open a new terminal and restart Claude Code and Codex, then run `/check-full-setup` again to confirm all ✔.

## Updating

When the user asks to update, use the "Update everything" lines in `references/fixes.md` for both tools, then run the full check.
