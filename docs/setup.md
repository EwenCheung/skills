# Setup help

[Quick start](../README.md#install) · [Update](#update) · [Older Codex installs](#existing-codex-install) · [Troubleshooting](#troubleshooting)

## Requirements

On macOS or Linux, use a signed-in Claude Code or Codex CLI, Git, Node 20+ and Python 3. Codex configuration checks need Python 3.11 or newer. You can start a local project without a GitHub account, browser testing tools or Herdr.

## Choose a mode in chat

In a new chat, send `/check-full-setup` in Claude Code or `$ewen-skills:check-full-setup` in Codex for a recommendation. Add “check only” for a read-only report.

| Mode | Claude Code | Codex |
|---|---|---|
| Fresh | `/check-full-setup fresh` | `$ewen-skills:check-full-setup fresh` |
| Keep | `/check-full-setup keep` | `$ewen-skills:check-full-setup keep` |
| Clean | `/check-full-setup clean` | `$ewen-skills:check-full-setup clean` |
| Reset | `/check-full-setup reset` | `$ewen-skills:check-full-setup reset` |

Choose **Fresh** for a first install, **Keep** to preserve preferences or **Clean** to review duplicates.

**Starting over?** [Reset](#reset-your-plugins) previews a full bundle reinstall. You choose which other plugins to remove. Nothing changes until you approve.

Claude Code installs the bundle together. On a new Codex installation the agent asks to add seven companion plugins. Review new hooks after restarting. For Context7 library docs, sign in through the browser. Never paste a key.

## Verify your setup

**Ready to build** — Look for `ewen-skills` version `0.10.3`, the enabled total for your tool, **Claude Code (9)** or **Codex (8)**, and active working rules. The agent explains anything still blocking you.

In a fresh session ask *“Summarize the working rules that loaded and suggest a first task for this folder. Don’t change files yet.”* Look for the **Working with people** principles in the answer, such as choosing technical details, keeping your approval boundaries and verifying results. The answer may summarize them without the heading. If the rules are missing, see [Troubleshooting](#troubleshooting). To prove the setup can deliver something, try the [shopping list project](guide.md#build-a-project).

## Reset your plugins

Already installed an older version? [Update](#update) and restart first. Run Reset in the tool you want to change. Run it separately in the other tool if needed.

1. **Preview** what will be reinstalled and what will stay. Choose the bundle alone or select other user plugins to remove. Cancel here to leave everything untouched.
2. **Approve the exact list.** Reset backs up those plugins, removes the installed bundle and reinstalls it from the registered marketplace. It verifies the bundle before removing selected extras. Removing an empty marketplace requires separate approval.
3. **Restart** and run `/check-full-setup` or `$ewen-skills:check-full-setup` without `reset`. Review the Codex hook if prompted. [Verify your setup](#verify-your-setup).

Personal skills, project plugins, synced and built-in tools, independent MCP servers, logins and chats stay in place. Native tools may retain inactive caches and plugin data. Claude can still list a cached marketplace after you remove its user registration.

**Interrupted?** Keep the private backup under `~/.config/ewen-skills/backups/`. If the setup command disappeared, [install the main plugin](../README.md#install) again using the registered marketplace (`codex plugin add ewen-skills@ewen-skills` in Codex). Restart and ask “Restore the missing plugins from this backup” with the folder path. Review the proposed restore before approving it.

## What Clean Setup keeps

Your current ewen-skills bundle, personal skills, project plugins, platform tools and unrelated software stay in place. For example, `mattpocock-skills@ewen-skills` belongs to the bundle. A separate Matt Pocock install appears for comparison. You can keep it if it provides something extra.

**Preview → choose → back up → remove → verify.** Choosing Clean starts a review. You can decline every removal. Approved plugins are backed up locally under `~/.config/ewen-skills/backups/` before removal. Keep that private folder. To undo a removal, tell the agent “Restore the plugins from this Clean Setup backup” and give the folder path. Removing an unused marketplace takes a separate decision.

If you have your own Context7 server, the agent offers to turn off the duplicate. A token stored in plain text gets a separate warning and a browser sign-in option.

## Existing Codex install

In **Terminal**, check which marketplace you have.

```bash
codex plugin marketplace list
```

- No `ewen-skills` row? Use the [two Codex install lines](../README.md#install).
- If you use a fork or a custom checkout, keep it and follow its maintainer’s instructions.
- For the standard GitHub install, check the branch in **Terminal**. If your row shows a different folder, use that folder after `-C`.

```bash
git -C "${CODEX_HOME:-$HOME/.codex}/.tmp/marketplaces/ewen-skills" branch --show-current
```

**On `main`** — Go to [Update](#update). If you only registered the marketplace, also run `codex plugin add ewen-skills@ewen-skills` after the update.

**On `feat/project-1-marketplace`** — A regular upgrade stays on that old branch. For this repository only, run the block below in **Terminal** to replace the marketplace registration with the default branch. Installed plugins stay in place. If the download fails after removal, retry the two manual Codex install lines. For any other branch or an empty result, confirm the source before changing it.

```bash
codex plugin marketplace remove ewen-skills &&
codex plugin marketplace add EwenCheung/skills &&
codex plugin add ewen-skills@ewen-skills
```

Run the branch check again. Expect `main`. Continue to [the setup check](#choose-a-mode-in-chat). Review removal of `working-with-agent`, the standalone `check-full-setup` and `superpowers-picks` if listed. Old hooks can keep loading until you remove their plugins and restart. Keep any personal skills.

## Update

The [setup check](#choose-a-mode-in-chat) reports available updates. If you installed from an older Codex branch, [check the branch first](#existing-codex-install). For a regular update, run only your tool’s block in **Terminal**.

**Claude Code**

```bash
claude plugin marketplace update ewen-skills
claude plugin update ewen-skills@ewen-skills
```

Repeat the second command with each companion name the check lists in place of the first `ewen-skills`.

**Codex**

```bash
codex plugin marketplace upgrade ewen-skills
```

Restart and [repeat the setup check](#choose-a-mode-in-chat). In Codex, approve the hook again. Codex asks after every update. A retired plugin stays installed until you remove it. Choose Clean Setup to review it.

## Troubleshooting

If you already have a local copy of this repository and want an interactive check before installing, review the optional [Terminal guide](../setup.py) and run `python3 -I setup.py` from its root. It checks your marketplace source and asks before making changes.

| Problem | Fix |
|---|---|
| Codex reports a different source or cannot find `ewen-skills` | [Check the installed branch](#existing-codex-install) before retrying. Upgrading a pinned branch keeps the pin |
| Plugin inventory unavailable or timed out | Ask the agent to repeat the check. If it still fails, check `codex plugin list --marketplace ewen-skills` in Terminal. An incomplete check cannot tell which plugins are missing |
| Claude cannot find a plugin | [Update the marketplace](#update) and retry |
| Codex ignores the working rules | The hook isn't approved yet: run `codex` and approve it, or type `/hooks` |
| Context7 asks to log in | Claude: `/mcp` → `plugin:ewen-skills:context7` → Authenticate. Codex: `codex mcp login context7` |
| No browser for Playwright | `/check-full-setup` installs it, or `playwright-cli install-browser chromium` |
| A skill shows up twice | You have it from another source too; `/check-full-setup` names both |
| Claude bills the API instead of your plan | `ANTHROPIC_API_KEY` is set in your shell; remove it |

<details>
<summary><strong>Set it up by hand</strong></summary>

Use only the steps for your tool. For guided setup, follow the [Marketplace quick start](../README.md#install) and review the [proposed fixes](../plugins/ewen-skills/skills/check-full-setup/references/fixes.md) in chat.

1. **Tools:** Git, Node 20+ and Python 3.11+. For GitHub, install gh and run `gh auth login`. For browser checks run `npm install -g @playwright/cli@0.1.25` and `playwright-cli install-browser chromium`.
2. **Claude Code:**
   ```bash
   claude plugin marketplace add EwenCheung/skills
   for p in ewen-skills mattpocock-skills herdr ponytail frontend-design playwright-cli socratic-tutor pstack-verify codex; do claude plugin install "$p@ewen-skills"; done
   ```
3. **Codex:**
   ```bash
   codex plugin marketplace add EwenCheung/skills
   for p in ewen-skills mattpocock-skills herdr ponytail frontend-design playwright-cli socratic-tutor pstack-verify; do codex plugin add "$p@ewen-skills"; done
   ```
   Set `hooks = true` under `[features]` in `~/.codex/config.toml`, start `codex`, choose **Review hooks** and approve the `ewen-skills` hook.
4. **Context7:** Claude: `/mcp` → `plugin:ewen-skills:context7` → Authenticate. Codex: `codex mcp login context7`. Your own Context7 server instead? If it uses the same OAuth URL, keep both and skip the URL deny rule. For a different URL in Claude, add `{"serverUrl": "https://mcp.context7.com/mcp/oauth"}` to `deniedMcpServers` in `~/.claude/settings.json`. Codex: a server of yours named `context7` already replaces ours.
5. **Herdr App** (optional): install it from [herdr.dev](https://herdr.dev), then `herdr integration install claude` and `herdr integration install codex`.
6. Restart your tool and [check your setup](#choose-a-mode-in-chat). The agent marks setup complete after the required checks pass.

</details>

<details>
<summary><strong>Any other agent</strong>: our skills only</summary>

```bash
npx skills add EwenCheung/skills -g
```

Copies our own skills without working rules, the MCP server or third-party plugins. The three guided modes require Claude Code or Codex.

</details>
