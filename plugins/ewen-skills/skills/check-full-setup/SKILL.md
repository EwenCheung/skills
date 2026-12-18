---
name: check-full-setup
description: Doctor and installer for the whole ewen-skills setup in Claude Code and Codex. Checks every ewen-skills plugin in both tools (and installs the rest in Codex, which can't install them by itself), the Context7 and Playwright MCP servers and the Context7 login, the Playwright CLI and browser, git and GitHub login, Codex hook approval, Herdr, duplicate skills, leftovers, clashes with your own setup, tokens left in plain text and newer versions; shows a ✔/✘ table; then fixes each problem only after the user says yes. On a machine with an existing setup it asks once whether to keep it or start fresh (with a backup). Use it whenever the user runs /check-full-setup or says "run check-full-setup", sets up a new computer, has just installed ewen-skills, asks to install or update their skills, plugins or MCP servers, or says a skill, plugin, hook or MCP server is missing or "not working", even if they don't name this skill.
---

# Check full setup

A doctor that can also install. It looks first, shows everything in one table, and changes nothing until the user says yes, because this is their machine and some fixes touch logins.

## 1. Collect the facts

Run the script in this skill's folder:

```bash
bash <this-skill-dir>/scripts/check.sh          # full: also checks MCP logins and GitHub for newer versions (up to ~1 min)
bash <this-skill-dir>/scripts/check.sh --quick  # skip the network checks
```

It checks **both** tools, whichever one you are. Inside the Codex sandbox (no network) it skips the network checks and says so. Request to run it outside the sandbox for the full check.

**If you are Codex, check the hook yourself.** The script can only see that the `ewen-skills` hook was approved at some point. Codex asks again after every plugin update, and until then the hook doesn't run. If the opening setup ("Working with the user") isn't in your context, treat `codex-hook-trust` as ✘ even when the script says ok.

Each line is `STATUS<TAB>AREA<TAB>ID<TAB>DETAIL`, where STATUS is `ok`, `fix` (missing or broken) or `warn` (works, but not as planned). The script prints no secrets. Keep it that way:
- don't `cat` or `grep` config files that may hold tokens (`~/.claude.json`, `~/.codex/config.toml`);
- don't print environment variables;
- don't run `claude mcp list` or `codex mcp list` raw: they print server arguments, and an old setup may have a token there.

## 2. Keep or start fresh (first run on a machine with an existing setup)

If the check shows a setup that isn't ours (personal skills, the user's own MCP servers, other marketplaces), ask once, before the first fix. If the user came about one problem ("Context7 is weird in Codex"), fix that first and ask after.

| Choice | What happens |
|---|---|
| **Keep my setup** (default) | We add only our parts. On a clash, **theirs wins**: a duplicate skill keeps their copy; for their own Context7 or Playwright server, switch ours off (fixes.md, "clashes"). One exception: a Context7 token in plain text is a leak, so that server goes and ours (browser login) takes over |
| **Start fresh** | Show the dry run first: `bash <this-skill-dir>/scripts/reset-agents.sh`. On yes, run it with `--apply`. It moves everything into `~/agent-setup-backup-<date-time>/` (nothing is deleted) and writes a `restore.sh` there. Then carry on as on a new machine |

A new machine has nothing to keep: skip the question.

## 3. Show one table

Summary line first: `N to fix, M warnings, K ok`. Then one table, in the script's order (it groups rows by area):

| | Area | Check | Detail |
|---|---|---|---|
| ✘ | Codex | plugins-missing | playwright-cli socratic-tutor |
| ✔ | Tools | gh-auth | logged in to GitHub |

✔ = ok, ✘ = fix, ⚠ = warn. On a healthy machine, collapse the ✔ rows into one line per area ("Tools: 9/9 ✔"), so the problems stand out.

## 4. Offer fixes one at a time

Go through the ✘ rows, then the ⚠ rows, in table order. For each one:
1. Say in one line what's wrong and why it matters.
2. Show the exact command(s) from `references/fixes.md` (read it now: it has the command for every ID) and what they will change.
3. Ask yes / no. On yes, run it, then re-run the check (`--quick` is enough unless it was a login or MCP fix) and confirm it's ✔. On no, move on.

Batch what belongs together, so a new machine isn't 20 questions. For example, "install the 9 missing Codex plugins" is one question.

**Order on a new machine:**
1. Tools: git, gh, the Playwright CLI and browser.
2. Claude plugins.
3. Codex plugins. Codex ignores `ewen-skills`'s companions, so this is where they get installed.
4. Context7 login: once per tool, in the browser.
5. Herdr.
6. Codex hook approval, last, because it needs the plugins installed first.

**If the user has only one of the two tools,** check that one. Offer to set up the other only if it's installed.

**The user must do some fixes themselves:**
- logins: `gh auth login`, and the Context7 browser login;
- approving the Codex hook.

Give them the exact line to run in their own terminal and wait. Never ask for a token: Context7 runs on the browser login only. If the user pastes a Context7 key into the chat anyway, don't use or repeat it; say it isn't needed and that they should rotate it at https://context7.com/dashboard, since it is now in the chat log. Don't write Codex hook-trust entries yourself: approving a hook is a person's decision by design.

## 5. Newer versions: report only

`updates` rows say when GitHub has a newer catalog or a plugin has a newer version. Show the update commands from `references/fixes.md` and let the user decide when. Don't update on your own. After a Claude update, update each listed plugin by name: updating `ewen-skills` alone doesn't update its companions.

## 6. Finish

- A short "before → after" table of what changed, and anything still ✘ with the reason (skipped by the user, needs a restart, failed with the error).
- When no ✘ is left in the plugin, MCP and always-on areas, mark the setup as done, so the opening setup stops reminding: `mkdir -p ~/.config/ewen-skills && touch ~/.config/ewen-skills/setup-ok`.
- If plugins, hooks or MCP servers changed: tell the user to restart Claude Code and Codex, then run `/check-full-setup` again to confirm all ✔.
