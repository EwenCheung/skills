---
name: check-full-setup
description: Guide Fresh Setup, Keep Existing Setup, Clean Setup or Reset Setup for ewen-skills in Claude Code and Codex. Use for /check-full-setup, first install, updates, starting over, reinstalling the bundle, missing plugins, hooks, skills or MCP servers, and reviewing duplicate plugins or old working rules. Diagnose the current tool, get approval for fixes and back up selected cleanup items before removal.
---

# Check full setup

Use the user's language. Start with the tool, the goal and what will happen next. Run checks quietly. Keep raw logs, tables of healthy components and optional tools out of the main path. Ask one decision at a time. No changes without approval.

## Choose the path

Use the mode already supplied in the launch message, command arguments or conversation. Never ask twice. A status question, a specific diagnosis or a read-only request goes straight to the check. For an unspecified setup, inspect first and offer these four choices with a recommendation. Use a choice dialog when available or let the user reply with a number.

| Choice | Action |
|---|---|
| 1 · Fresh Setup (`fresh`) | For a first install. Offer the required missing pieces together. If you find existing custom tools, preserve them and explain the Keep option. Fresh never resets anything. |
| 2 · Keep Existing Setup (`keep`) | Prefer the user's working equivalents. Fill gaps in the bundle. Explain conflicts, keep duplicates and retired plugins, and leave intentionally disabled components alone unless the user chooses to enable them. |
| 3 · Clean Setup (`clean`) | Look for duplicate installations and old rules. Follow [Clean Setup](references/clean.md) for the preview, approval, backup, removal and recovery. Choosing Clean authorizes inspection only. |
| 4 · Reset Setup (`reset`) | Start over with a fresh copy of the bundle. Preview other user plugins for optional removal. Follow [Reset Setup](references/reset.md). No changes until the exact plan is approved. |

Recommend Fresh for a new setup and Keep when uncertain. Offer Clean for users who want to consolidate. Always preserve explicit read-only limits, including with a mode. A request to restore a backup goes directly to the recovery section of [Clean Setup](references/clean.md).

## 1. Collect the facts

Run the script in this skill's folder:

```bash
bash <this-skill-dir>/scripts/check.sh --claude
bash <this-skill-dir>/scripts/check.sh --codex
```

Check the active tool by default. Omit the tool flag when the user asks for both. Keep the same scope for rechecks. Add `--quick` to skip slow network checks. Inside the Codex sandbox (no network) it skips the network checks and says so. If a network check is needed, request that access where supported.

**If you are Codex, check the hook yourself.** The script can only see that the `ewen-skills` hook was approved at some point. Codex asks again after every plugin update, and until then the hook doesn't run. If the opening setup ("Working with the user") isn't in your context, treat `codex-hook-trust` as ✘ even when the script says ok.

Each line is `STATUS<TAB>AREA<TAB>ID<TAB>DETAIL`, where STATUS is `ok`, `fix` (missing or broken) or `warn` (works, but not as planned). The script prints no secrets. Keep it that way:
- don't `cat` or `grep` config files that may hold tokens (`~/.claude.json`, `~/.codex/config.toml`);
- don't print environment variables;
- don't run `claude mcp list` or `codex mcp list` raw: they print server arguments, and an old setup may have a token there.

## 2. Protect existing work

Keep personal skills and existing MCP servers. When Context7 is already configured, offer to switch off our duplicate only if the fix leaves the user’s server reachable. Never deny a shared URL. A plain-text token needs separate security remediation and user consent in every mode (see [fixes](references/fixes.md)). Never treat it as a cleanup item. Handle the user's specific problem first.

For Reset, follow [Reset Setup](references/reset.md) now, including for preview-only requests. Stop on cancellation or incomplete checks. After a successful reinstall, recheck before offering remaining fixes. Never repeat Reset automatically.

## 3. Show progress

Use a short status and one next action. For example:

> **Codex · Keep Existing Setup**
> 5 of 8 plugins are ready. Your own tools will stay in place.
> **Next** — Install the 3 missing plugins together?

Show the names and commands in a compact block before approval. If the user asks for diagnostics, give counts and one table grouped by area. Distinguish incomplete checks, essential fixes and optional features. A pending Context7 login affects library docs. GitHub, browser tooling and Herdr can wait. Report remaining old hooks if they might still affect the session.

For a read-only check, stop after reporting findings and recommendations. Never apply fixes, start logins, create backups or write the setup marker.

## 4. Fix the essentials

Handle `legacy-branch` before plugin changes. Recheck after migration. Only Clean and Reset can propose removals. Follow the chosen mode’s approval and backup steps. For `marketplace-list`, `plugin-list` or `codex:inventory`, report the incomplete checks and keep independent findings. Do not infer missing plugins, offer a reinstall or write the setup marker from an incomplete result.

Fix blockers in the order below. Group optional tools in one short note and offer only those needed for the chosen task. Git identity is needed for commits, gh for GitHub and Playwright for browser work. Multiple Codex binaries alone need no action. For each one:
1. Say in one line what's wrong and why it matters.
2. Show the exact command(s) from `references/fixes.md` (read it now: it has the command for every ID) and what they will change.
3. Ask yes / no. On yes, run it, then re-run the check (`--quick` is enough unless it was a login or MCP fix) and confirm it's ✔. On no, move on.

Batch what belongs together, so a new machine isn't 20 questions. For example, "install the missing Codex plugins" is one question.

**Order on a new machine:**
1. Required tools for the chosen task.
2. Claude plugins.
3. Codex plugins. Codex ignores `ewen-skills`'s companions, so this is where they get installed.
4. Context7 login: once per tool, in the browser.
5. Herdr, only when the user has it: it's optional.
6. Codex hook approval, last, because it needs the plugins installed first.

Skip the other CLI unless requested. Never suggest installing it to finish this setup.

**The user must do some fixes themselves:**
- logins: `gh auth login`, and the Context7 browser login;
- approving the Codex hook.

Give them the exact line to run in their own terminal and wait. Never ask for a token: Context7 runs on the browser login only. If the user pastes a Context7 key into the chat anyway, don't use or repeat it; say it isn't needed and that they should rotate it at https://context7.com/dashboard, since it is now in the chat log. Don't write Codex hook-trust entries yourself: approving a hook is a person's decision by design.

## 5. Newer versions: report only

`updates` rows say when GitHub has a newer catalog or a plugin has a newer version. Show the update commands from `references/fixes.md` and let the user decide when. Don't update on your own. After a Claude update, update each listed plugin by name: updating `ewen-skills` alone doesn't update its companions.

## 6. Finish

- Summarize what changed, what was kept, any backup path and any unresolved blockers. Report the verified main plugin version and enabled count out of 9 for Claude Code or 8 for Codex. Give one next action. If a restart is needed, prioritize that over a first task.
- After an approved setup, when the inventory is complete and no ✘ is left in the plugin, MCP and always-on areas, mark the setup as done, so the opening setup stops reminding: `mkdir -p ~/.config/ewen-skills && touch ~/.config/ewen-skills/setup-ok`.
- If plugins, hooks or MCP servers changed: tell the user to restart the affected tool, then run `/check-full-setup` (Codex `$ewen-skills:check-full-setup`) again to confirm required checks pass.

Only after a successful recheck with the opening rules loaded, offer one first task. For a new project suggest `/setup-a-project` (Codex `$ewen-skills:setup-a-project`). For a single capability, ask for the task directly.
