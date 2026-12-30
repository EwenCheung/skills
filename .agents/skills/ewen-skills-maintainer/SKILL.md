---
name: ewen-skills-maintainer
description: How to change the ewen-skills marketplace in this repo (EwenCheung/skills). Covers adding, creating, editing, renaming or removing a skill; bringing in someone else's skill; moving a third-party pin; adding a domain router (ui-design, later backend-design); and changing the opening setup (core.md), the check-full-setup doctor or the README. It explains the one-plugin design and its layers, how to tell our skills from other people's, which files must change together (plugin version, catalog, pins and review record, SECURITY.md, the delivery command table, the doctor's lists, README, tests and ADRs), the rule that everything ships in both Claude Code and Codex, and how to prove it. Use it for every skill or plugin change in this repo, even a one-line SKILL.md edit, and whenever someone asks how this marketplace is put together or where to add something.
metadata:
  internal: true
---

# Maintaining the ewen-skills marketplace

This repo is a plugin marketplace that gives Claude Code and Codex the same setup. A change has to reach both tools, stay pinned and reviewed, and keep the docs honest, so even a small skill change touches several files. This skill says which, and in what order.

## How the project is designed

- **One catalog for both tools:** `.claude-plugin/marketplace.json` (marketplace `ewen-skills`).
- **One plugin of ours, `ewen-skills`** (`plugins/ewen-skills/`), the only native bundle to install (ADR 0008):
  - `core.md` and `routing.md` are shared by the startup hook and the optional Ewen Flow packages. The manual command table lives in `skills/orchestration/references/delivery.md`.
  - our skills in `skills/`; `.mcp.json` (Context7);
  - `dependencies` on every third-party plugin, so one Claude line installs all. Codex ignores `dependencies`; there the doctor (`check-full-setup`) installs the rest.
- **Third-party plugins** are catalog entries whose `source` is an object (`url` or `git-subdir`) pinned to a full `sha`. We never copy or edit their files. `strict: false` plus a `skills` list picks which of their skills ship.
- **Two kinds of skills (Ewen, 2026-12-18).** Both serve one goal, building with the user:
  - **Workflow** skills lead the project: core.md, `routing.md`, `setup-a-project`, `orchestration`, `reporting`, `check-full-setup`. They are **fixed**: change them only when Ewen specifies how. A grader or a reviewer finding a gap is a proposal for Ewen, not a licence to edit.
  - **Add-on** skills add a capability: design, browser, knowledge, animation, coding practice, teaching. They **keep growing**. A new request defaults to an add-on.
- **Layers, so it grows without sprawl:**
  1. `core.md` holds principles. `routing.md` chooses standalone help or project work by intent, visible context and available tools.
  2. Use our entry skills for ordinary requests. Specialist plugins and manual shortcuts support them when relevant. A skill's description is how the agent finds it: make it say when to use it.
  3. Domain routers (`ui-design` and `coding-style` now; `backend-design` next): one front door per domain that routes each step to the right skill and sets the order.
  4. Depth: a skill's `references/`, one file per topic, listed in the skill with when to read it. The lead's how-to lives in `orchestration`, not in core.md.

  New detail goes in the lowest layer that fits. Model names live only in `orchestration`'s model table, and every `/skill` command we name must exist at its pin: `tests/policy.py` checks both.
- **Both tools, always.** Approved Claude-only exception: `codex` (for `/codex:transfer`). Anything else one-sided: stop and ask Ewen.
- **Trust is shown, not claimed:** SECURITY.md says what each part runs, reads, writes and sends; CI runs shellcheck, `claude plugin validate .`, `tests/policy.py`, the hook and doctor tests, and gitleaks on every PR; a pin moves only after a review in `docs/security/third-party-review.md`.
- **Where things stand:** inspect current changes, tests and the relevant PR. Decisions: `docs/adr/`. **The files are the truth:** if a path here no longer exists, find where it moved and fix this skill in the same PR.
- **Ewen's latest message is the rule.** ADRs and older messages are reference; mark an overturned ADR superseded.

## Step 1: place the need

Search before writing anything; Ewen doesn't want duplicates, and prefers proven outside skills.

```bash
ls plugins/ewen-skills/skills/                     # ours
python3 -I -c 'import json; [print(p["name"], p["source"] if isinstance(p["source"], str) else (p["source"]["url"], p["source"].get("path",""), p["source"]["sha"][:12])) for p in json.load(open(".claude-plugin/marketplace.json"))["plugins"]]'
gh api "repos/<owner>/<repo>/git/trees/<sha>?recursive=1" --jq '.tree[].path' | grep SKILL.md   # skills in a pinned plugin
```

Installed copies are in `~/.claude/plugins/cache/ewen-skills/` and `~/.codex/plugins/cache/ewen-skills/`: read them, never edit them.

| What you found | What to do |
|---|---|
| An outside skill (listed or not) already covers it | **Tell Ewen first** and let Ewen compare; don't build ours on top |
| Ours, close to the need | Edit it (2A). Two of ours overlapping: propose merging them |
| In a listed third-party plugin, shipped | Nothing to add when its description covers the moment; a router line, or a delivery reference row if only a person can start it. Never edit their copy |
| In a listed plugin, filtered out by our `skills` list | Add it to the list, review it (2B) |
| A third-party skill that needs changing | Don't fork or copy. Options for Ewen: ask upstream, or write ours and drop theirs |
| In someone else's repo, not listed | A pinned catalog entry (2B) |
| Part of a domain that has a router | Add it to the router's route table or `references/` (2C) |
| A new domain with 3+ skills or recurring decisions | Propose a router to Ewen (2C) |
| Nothing exists | Create ours (2C) |
| Works in only one tool | Stop and ask Ewen |

## Step 2: change every place that must change

`references/where-things-live.md` maps every file and when it changes. In short:

**A. Edit one of our skills or core.md**
1. Use the **skill-creator** skill, always (Ewen's rule): edit, update `evals/`, run them against the old version, review. It is a maintainer tool, not part of the user install: get it from Anthropic's `claude-plugins-official` marketplace. Keep the workspace at the repo root as `<name>-workspace/` (git-ignored): the session scratchpad is wiped after a few days.
2. Raise `version` in `plugins/ewen-skills/.claude-plugin/plugin.json`: Claude ignores a changed plugin with the same version. CI checks it.
3. Purpose or trigger changed: its description, the router's line, and the examples in docs/guide.md.
4. What runs changed (a script, a command, a file it writes): its SECURITY.md row.
5. Keep code setup on the Marketplace. Run `python3 -I flow/build.py`, update the release identifier in docs/flow.md and run `python3 -I tests/test-flow.py`. Commit the two files in flow/packages/. Link them only in the optional Chat + Code section at the end of the README.
6. core.md or a hook changed: tell Ewen Codex asks to approve the hook again after the update.

**B. Add or widen a third-party plugin**
1. Licence allows reuse (note it); take the latest commit.
2. Catalog entry: `git-subdir` (`url` + `path`) or `url`, a full 40-character `sha`, never the `github` type (Codex can't read it). To ship some skills: `strict: false` + `skills`, and point `path` at a folder **without** a `plugin.json`, such as their `skills/` folder. Tested 2026-12-09 with pstack: a folder with a manifest makes Claude report conflicting manifests, and Codex either refuses a different name or ignores the `skills` list and loads every skill. Raise `metadata.version`.
3. Review at that commit (method in `docs/security/third-party-review.md`): read every hook, script and command line by line; skim each SKILL.md for network calls, writes outside the project, or requests for secrets.
4. Record: a pins row and a section in the review record; a row in SECURITY.md's third-party table. CI fails without both.
5. Bundle and doctor: add it to `ewen-skills`' `dependencies`, and to `ALL` in `check.sh` (`CLAUDE_ONLY` only for an approved exception). Policy fails if they disagree with the catalog.
6. The plugin table in docs/guide.md and totals in README.md and docs/setup.md. A delivery reference row only if a person must start it.
7. Prove it in both tools through the catalog (Step 3). Running the skill directly proves nothing about installing it.

**C. Create a skill or a router of ours**
1. skill-creator, in `plugins/ewen-skills/skills/<name>/`, with `evals/`.
2. Make it reachable: a description that says when to use it (a user-only skill: a delivery reference row too).
3. A SECURITY.md row (every skill of ours has one), the examples in docs/guide.md, the plugin version.
4. A router: a route table (the ask → the steps, naming existing skills), a few cross-cutting rules, and a `## Deeper guidance` list of `references/` files. It routes; it doesn't repeat what the routed skills say.

**D. Remove a skill or plugin**
- Remove a skill inside `ewen-skills` and raise the version: the removal reaches both tools.
- Dropping a catalog plugin leaves users' old installs behind. Remove it from the dependencies and `ALL`/`CLAUDE_ONLY`, add it to `RETIRED` in `check.sh` (the doctor offers to remove the leftover), update every place in the map, and tell Ewen what users run.

**E. Move a pin:** "Updating a pin" in the review record. One PR: new `sha`, the review row and notes, `metadata.version`.

**Always:**
- A mistake that repeats becomes a check (`tests/policy.py`, a test, a type), not another line of prose.
- Write for agents: leading words, positive instructions, one source of truth per fact, completion criteria, no lines the model already follows (Matt Pocock's writing-for-agents).
- A decision made or overturned: an ADR. Provide handovers only on request. Save only when asked.

## Step 3: prove it on both tools

What CI runs:

```bash
claude plugin validate . && python3 tests/policy.py && bash tests/test-hook.sh && bash tests/test-check.sh
```

Then install through the catalog in throwaway config folders, never Ewen's real setup:

```bash
T=$(mktemp -d); mkdir -p "$T/x" "$T/c" "$T/w"
CODEX_HOME=$T/x codex plugin marketplace add "$PWD"
CODEX_HOME=$T/x codex plugin add <plugin>@ewen-skills
(cd "$T/w" && CODEX_HOME=$T/x codex debug prompt-input hi) | grep -o "<plugin>:[a-z0-9-]*" | sort -u   # exactly the skills you meant
CLAUDE_CONFIG_DIR=$T/c claude plugin marketplace add "$PWD"
CLAUDE_CONFIG_DIR=$T/c claude plugin install <plugin>@ewen-skills
CLAUDE_CONFIG_DIR=$T/c claude plugin list --json        # enabled, and "errors" empty
rm -rf "$T"
```

A whole install as new users, in Docker: `bash tests/e2e/run.sh` (serves the working tree; needs Docker and the network).

**Secrets:** never run `claude mcp list` or `codex mcp list` on the real setup, and never print `~/.codex/config.toml` or `~/.claude.json`.

## Step 4: ship

1. Use task-only branch, worktree and PR names. Verify the user’s Git author and committer before publishing. No assistant or vendor branding or credit. Use commits `type(scope): what`, with a body saying why. No AI attribution: no `Co-Authored-By`, no "Generated with".
2. The PR description follows Matt Pocock's `pr` skill. The change table (change (file) | where to see it | before | after | rationale) goes to Ewen in the chat. Ewen merges.
3. Tell Ewen in plain words: what changes for users, the update command, and whether Codex asks to approve hooks again.
