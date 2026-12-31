# Optional Chat + Code sync

If you only use Claude Code or Codex, the [Marketplace setup](../README.md#install) is enough. For regular chat, expand **Optional · Chat + Code** at the bottom of the [README](../README.md). Upload the matching Ewen Flow ZIP once per provider. Keep your existing Marketplace installation.

## Check sync

1. Select **Ewen Flow** in a new chat. In a ChatGPT Project, use **+** and search for **Ewen**.
2. Ask *“Use Ewen Flow. What is its installed release identifier?”*
3. Open a new session in Claude Code or Codex with the same provider account. Ask the same question. Both answers should match the release in the package, currently `Willow-0.10.3`.

If Claude Code misses the first sync, reopen it. In ChatGPT, confirm the plugin is connected. If upload or sync is unavailable for your account or workspace, you can still use the Marketplace in your coding tool. An account upload is a snapshot. Updating the coding bundle does not update that snapshot.

Ewen Flow includes planning, guided lessons, feedback and handoffs. Its [text instructions](../plugins/ewen-skills/routing.md) give the host no extra permissions. It does not copy the engineering bundle, third-party skills, project data or conversations between apps or between Claude and OpenAI.

## Bring a plan into code

In your original chat, ask for a handoff.

> Give me a short plan I can paste into a coding tool. Include the goal, verified progress, constraints, open decisions and next test.

Review it for private information. Open your project folder in Claude Code or Codex, paste the plan and ask *“Build and test the next step locally. Tell me what you verified.”* If the folder already has a handover, you can ask the tool to continue from it instead.
