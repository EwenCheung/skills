# ewen-skills

Turn an idea into a tested project with **Claude Code** or **Codex**. Already building? Ask for a design review, help debugging, or a lesson on your code.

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

Open a **new chat** and send one command. In Codex, review the startup hook when prompted.

| Mode | Claude Code | Codex |
|---|---|---|
| Fresh | `/check-full-setup fresh` | `$ewen-skills:check-full-setup fresh` |
| Keep | `/check-full-setup keep` | `$ewen-skills:check-full-setup keep` |
| Clean | `/check-full-setup clean` | `$ewen-skills:check-full-setup clean` |

Choose **Fresh** for a first install, **Keep** to preserve your preferences, or **Clean** to [review duplicates before removal](docs/setup.md#what-clean-setup-keeps).

Restart and repeat the check if prompted. Look for **9/9** in Claude Code or **8/8** in Codex and active working rules.

## Try it

[Start a project](docs/guide.md#build-a-project) in an empty folder.

> Build a shopping list that remembers checked items after refresh. Keep it local and test it.

[Try a skill](docs/guide.md#explore-capabilities) in an existing project.

> Teach me how this code works, one question at a time.

[Setup help](docs/setup.md) · [All plugins](docs/guide.md#whats-inside) · [Contributing](CONTRIBUTING.md)
