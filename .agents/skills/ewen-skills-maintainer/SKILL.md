---
name: ewen-skills-maintainer
description: How to change the ewen-skills marketplace in this repo (EwenCheung/skills). Covers adding, creating, editing, renaming or removing a skill or plugin; bringing in someone else's skill; moving a third-party pin; and changing the opening setup (core.md), the check-full-setup doctor or the README. It explains how to tell our own skills from other people's plugins, which files must change together (plugin versions, catalog, pins and review record, SECURITY.md, the core.md skill table, the doctor's plugin lists, README tables, tests, ADRs), the rule that everything ships in both Claude Code and Codex, and how the project is designed. Use it for every skill or plugin change in this repo, even a one-line SKILL.md edit, and whenever someone asks how this marketplace is put together or where to add something.
metadata:
  internal: true
---

# Maintaining the ewen-skills marketplace

This repo is a plugin marketplace that gives Claude Code and Codex the same setup. A change here has to:
- reach both tools;
- stay pinned and reviewed;
- keep the docs honest.

That's why even a small skill change usually touches several files. This skill tells you which, and in what order.

## How the project is designed

- **One catalog for both tools:** `.claude-plugin/marketplace.json` (marketplace `ewen-skills`). Claude Code and Codex both read it.
- **Two kinds of plugins.** Read each catalog entry's `source`:
  - **Ours:** the source is a path string (`"./plugins/<name>"`). We write and edit these.
  - **Third-party:** the source is an object (`url` or `git-subdir`) pointing at someone else's repo, pinned to a full commit in `sha`. We never copy or edit their files. We choose the commit, and with `strict: false` plus a `skills` list, which of their skills ship.
- **Our plugins:**
  - `working-with-agent`: a start-up hook injects `core.md`, which holds Ewen's working rules and the "which skill when" table, plus our own skills;
  - `ewen-setup`: the entry plugin users install. Its `dependencies` list every other plugin (so one Claude line installs all), its `.mcp.json` ships the Context7 and Playwright MCP servers, and it holds the setup doctor, the `check-full-setup` skill: `scripts/check.sh` collects facts, `references/fixes.md` holds the fix for each check id, `scripts/reset-agents.sh` is "start fresh" (backup first), and `SKILL.md` runs the check → table → fix-after-yes flow. Codex ignores `dependencies`, so in Codex the doctor installs the rest.
- **Both tools, always.** Every skill and plugin must work in Claude and Codex. The only approved exception is the `codex` plugin (Claude only, kept for `/codex:transfer`). If something can only exist on one side, stop and ask Ewen before shipping it.
- **Trust is shown, not claimed:**
  - `SECURITY.md` says what each part runs, reads, writes and sends;
  - CI (`.github/workflows/checks.yml`) runs on every PR: shellcheck, `claude plugin validate .`, `tests/policy.py`, the hook and doctor behaviour tests, and gitleaks;
  - a third-party pin moves only after a review recorded in `docs/security/third-party-review.md`.
- **Where the reasoning lives:**
  - decisions: `docs/adr/`;
  - designs, including ones being built: `docs/specs/`;
  - session handoffs: `docs/session-notes/`.
  Read the newest spec before a structural change: the layout may be mid-redesign, and **the files are the truth**. If a path in this skill no longer exists, find where it moved and fix this skill in the same PR.
- **Ewen's latest message is the rule.** ADRs and older messages are reference. If a change overturns a decision, mark that ADR superseded.

## Step 1: find out whether it exists, and whose it is

Search before writing anything. The right move depends on who owns the skill, and Ewen doesn't want duplicates.

```bash
# ours
ls plugins/*/skills/
grep -rh "^name:" plugins/*/skills/*/SKILL.md
# third-party plugins we list (name, repo, pinned commit)
python3 -I -c 'import json; [print(p["name"], p["source"] if isinstance(p["source"], str) else (p["source"]["url"], p["source"].get("path",""), p["source"]["sha"][:12])) for p in json.load(open(".claude-plugin/marketplace.json"))["plugins"]]'
# skills inside a third-party plugin, at its pinned commit
gh api "repos/<owner>/<repo>/git/trees/<sha>?recursive=1" --jq '.tree[].path' | grep SKILL.md
```

Installed copies are also in `~/.claude/plugins/cache/ewen-skills/` and `~/.codex/plugins/cache/ewen-skills/`. Read them, never edit them.

| What you found | What to do |
|---|---|
| **Ours** (in `plugins/<our plugin>/skills/`) | Edit it with the **skill-creator** skill. Always, even for a small edit (Ewen's rule): it keeps test cases and catches regressions. Then Step 2A |
| In a third-party plugin we list, and already shipped | Nothing to install. At most, route to it (core.md table, README "typical day"). Never edit the cached copy |
| In a listed third-party plugin, but filtered out by our `skills` list | Add it to that list. It's new code for users, so review it and note it in the review record (Step 2B) |
| A third-party skill that needs changing | Don't edit their copy, and don't fork or copy it into our repo. Tell Ewen the options: ask upstream for the change, or write our own skill with skill-creator and drop theirs from our list |
| In someone else's repo, not in our catalog | Reuse, don't copy: add a pinned catalog entry (Step 2B) |
| Nothing like it exists | Create ours with skill-creator (Step 2C). Put it in an existing plugin of ours: how-to-work skills go in `working-with-agent`; setup goes in `ewen-setup`. A new plugin is for a new theme only, and costs more (a catalog entry, `ewen-setup`'s dependencies, the doctor's list, the README tables, one more thing to install), so propose it to Ewen with the reason before making one |
| It works in only one of the two tools | Stop and ask Ewen (both-tools rule) |

## Step 2: change every place that must change

`references/where-things-live.md` maps every file, what it holds, and when it must change. Read it before you edit. In short:

**A. Edit one of our skills**
1. Use skill-creator: edit, update its test cases in `evals/`, run them, review.
2. Raise `version` in that plugin's `.claude-plugin/plugin.json`. Claude **ignores** a changed plugin whose version didn't change, so users would never get the edit.
3. If the skill's purpose or trigger changed: update the core.md table (that's a `working-with-agent` change, so raise its version too) and the README tables.
4. If it changes what runs (a script, a command, a file it writes): update its SECURITY.md row.

**B. Add or widen a third-party plugin**
1. **Licence** allows reuse (note it). Find the latest commit.
2. **Catalog entry:**
   - `url` source for a whole repo, or `git-subdir` (`url` + `path`) for a folder;
   - always a full 40-character `sha`;
   - `strict: false` + `skills: ["./<folder>"]` to ship only some skills;
   - never the `github` source type: Codex can't read it.
   - Raise `metadata.version` in the catalog.
3. **Review** at that commit, using the method in `docs/security/third-party-review.md`:
   - read everything that runs code (hooks, scripts, commands) line by line;
   - skim each SKILL.md for anything surprising (network calls, writing outside the project, asking for secrets).
4. **Record:**
   - a pins row `| <name> | \`<sha>\` | <version> | <runs code?> | <date> |` plus a short section in `docs/security/third-party-review.md`;
   - a row in SECURITY.md's third-party table.
   CI fails without both.
5. **Bundle and doctor:**
   - add the name to `ewen-setup`'s `dependencies` in `plugins/ewen-setup/.claude-plugin/plugin.json`, and raise `ewen-setup`'s version;
   - add it to `ALL` in `check.sh` (to `CLAUDE_ONLY` only for an approved Claude-only exception);
   - check `references/fixes.md` and the test fixtures (Step 2 map). `tests/policy.py` fails if the catalog, the dependencies and `check.sh` disagree.
6. **README:** the plugin table, and the "typical day" table if users should know when to use it.
7. **core.md table:** if the agent should reach for it in a situation (raise the `working-with-agent` version).
8. **Both tools:** confirm each one loads it (Step 3). If one can't, stop and ask Ewen.

**C. Create a new skill of ours**
1. Use skill-creator. Put it in `plugins/<plugin>/skills/<name>/SKILL.md`, with its `evals/`.
2. Raise that plugin's version.
3. Add a SECURITY.md "Our plugins" row (every skill of ours has one), README tables, and a core.md row if it's a "when X, use Y" skill.
4. Both tools (Step 3).

**D. Remove a skill or plugin**
- Remove a skill *inside* its plugin and raise the version. That removal reaches users in both tools.
- Avoid dropping a whole plugin from the catalog. Users keep the old install (Claude shows "failed to load"; Codex keeps loading its skills without listing them). If you must drop one:
  - remove it from `ewen-setup`'s `dependencies` and from `ALL` / `CLAUDE_ONLY`, and add it to `RETIRED` in `check.sh`, so the doctor offers to uninstall the leftover;
  - remove it from every place in the map;
  - tell Ewen what users must run.

**E. Move a third-party pin:** follow "Updating a pin" in `docs/security/third-party-review.md`. One PR with the new `sha`, the review row and notes, and the catalog `metadata.version`.

**F. Change the opening setup (`core.md`) or a hook**
1. Raise the `working-with-agent` version.
2. Every hook needs a `statusMessage` that says what it does (Codex shows it as the hook's name) and a `timeout`. Every hook script is named in SECURITY.md. `tests/policy.py` enforces all three.
3. Tell Ewen that Codex will ask to approve the hooks again after the update.

**Always:**
- **New decision or changed decision:** write a new ADR (`docs/adr/NNNN-title.md`), or mark the old one superseded.
- **Work spanning sessions:** update the session notes.

## Step 3: verify on both tools

Run what CI runs first:

```bash
claude plugin validate . && python3 tests/policy.py && bash tests/test-hook.sh && bash tests/test-check.sh
```

Then prove each tool loads the change, without touching Ewen's real setup. Use throwaway config folders:

```bash
T=$(mktemp -d)
# Codex: count the skill in what the model sees (no login needed)
CODEX_HOME=$T/x codex plugin marketplace add "$PWD"
CODEX_HOME=$T/x codex plugin add <plugin>@ewen-skills
(cd "$T" && CODEX_HOME=$T/x codex debug prompt-input hi) | grep -c "<skill-name>"
# Claude: install, then check it's enabled with no errors
CLAUDE_CONFIG_DIR=$T/c claude plugin marketplace add "$PWD"
CLAUDE_CONFIG_DIR=$T/c claude plugin install <plugin>@ewen-skills
CLAUDE_CONFIG_DIR=$T/c claude plugin list --json
# Claude, our own plugin, real model: does it see the skill?
claude --plugin-dir plugins/<plugin> -p "Is a skill named <skill-name> available? Answer YES or NO."
rm -rf "$T"
```

If a throwaway Claude config stored a plugin secret, it left a Keychain entry named `Claude Code-credentials-<hash>`. Delete it.

**Secrets:**
- Never run `claude mcp list` or `codex mcp list` raw;
- never print `~/.codex/config.toml` or `~/.claude.json`: they can hold tokens.

## Step 4: ship

1. Work on a branch. Commit as `type(scope): what`, with a body saying why.
2. **No AI attribution** anywhere: no `Co-Authored-By`, no "Generated with" line.
3. The PR description has a change table: change (file) | where to see it | before | after | rationale. Ewen merges.
4. Tell Ewen, in plain words:
   - what changes for users;
   - the update command;
   - whether Codex users must re-approve hooks.
