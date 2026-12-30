# 0020. Keep code setup first and offer account packages separately

2026-12-30. Extends [0017](0017-marketplace-first.md) with an optional account path.

Use native Marketplace installation for Claude Code and Codex. Only people who also want the shared planning, learning and handoff instructions in chat need the optional downloads at the bottom of the README. Keep the text skill distinct from the coding plugin so both can coexist.

Build both archives from the same shared instructions and version. CI checks the exact file list and compares each download with a fresh build. An upload is a snapshot. The host controls account availability and sync. Local hooks, companion plugins and project history stay separate. See [sync checks and handoff](../flow.md).

A required upload adds friction for people who only use code. A remote service to copy project state would require its own permissions and privacy controls. Let the user review a short handoff before transferring it instead.
