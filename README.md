# ewen-skills

Build a project or use one skill in **Claude Code** or **Codex**. You decide the product direction. The agent recommends a path, handles technical choices and shows what it verified.

## Install

Paste **one block** into Terminal. Your tool installs from the `EwenCheung/skills` community marketplace. [Requirements](docs/setup.md#requirements) · [What runs on your machine](SECURITY.md)

**Claude Code** installs all 9 plugins. Startup hooks run automatically.

```bash
claude plugin install ewen-skills --marketplace EwenCheung/skills
```

**Codex** installs the core plugin. The setup check asks before adding the other 7.

```bash
codex plugin marketplace add EwenCheung/skills &&
codex plugin add ewen-skills@ewen-skills
```

<a name="existing-codex-install"></a>

Already installed? [Update](docs/setup.md#update) · [Fix a Codex “different source” error](docs/setup.md#existing-codex-install)

## Check your setup

Open a **new chat in your coding tool** and send one command. In Codex, review the startup hook when prompted.

| Mode | Claude Code | Codex |
|---|---|---|
| Fresh | `/check-full-setup fresh` | `$ewen-skills:check-full-setup fresh` |
| Keep | `/check-full-setup keep` | `$ewen-skills:check-full-setup keep` |
| Clean | `/check-full-setup clean` | `$ewen-skills:check-full-setup clean` |
| Reset | `/check-full-setup reset` | `$ewen-skills:check-full-setup reset` |

Choose **Fresh** for a first install, **Keep** to preserve preferences or **Clean** to review duplicates.

**Starting over?** [Reset](docs/setup.md#reset-your-plugins) previews a full bundle reinstall. You choose which other plugins to remove. Nothing changes until you approve.

After a restart, run the check without a mode. Look for **9/9** in Claude Code or **8/8** in Codex and active working rules.

## Try it

No skill names to remember. Ask in your own words.

**Existing project** · “Get familiar with this project. Keep my setup and recommend the next step.”

**New project** · “Build a shopping list locally. Check that Milk stays checked after refresh. Show me the result.”

**A report** · “Give my VP a three-sentence update on what changed and what is still unverified.”

[Start a project](docs/guide.md#build-a-project) · [Explore skills](docs/guide.md#explore-capabilities) · [Control the workflow](docs/guide.md#how-it-works) · [Setup help](docs/setup.md) · [All plugins](docs/guide.md#whats-inside) · [Contributing](CONTRIBUTING.md)

<details>
<summary><strong>Optional · Chat + Code</strong> — Use Ewen Flow in both</summary>

Only using Claude Code or Codex? You’re done. To also use the same planning, tutoring and review guidance in chat, download **one ZIP per provider** and upload it unchanged.

| Use it in | Download | Add to your account |
|---|---|---|
| Claude Chat + Claude Code | [Claude ZIP](flow/packages/ewen-flow-claude.zip?raw=true) | [Plugins](https://claude.ai/plugins) → Add → Upload plugin → Upload |
| ChatGPT + Codex | [ChatGPT ZIP](flow/packages/ewen-flow-chatgpt.zip?raw=true) | [Plugins](https://chatgpt.com/plugins) → Add → Upload plugin archive → Add plugin → Connect |

Select **Ewen Flow** in chat. Open a new coding session with the same account and ask *“Use Ewen Flow to plan a small shopping list app.”*

Where account sync is available, only the text skill is shared within each provider. Project history, files, hooks and companion plugins stay separate. [Check sync or move a plan](docs/flow.md)

</details>
