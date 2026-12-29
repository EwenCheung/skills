# 0017. Start with the native marketplace commands

2026-12-29 · Accepted · Partly supersedes [0016](0016-setup-modes.md).

## Context

The previous quick start asked people to download and run a Python program before they could try a skill. New users also had to choose a setup mode before they knew what each mode changed.

## Decision

Show one copyable Terminal block per tool in the [README](../../README.md#install). Claude Code can add the source and install its dependencies in one command. Codex needs the source registered first. Chain its commands so a source conflict stops installation.

Recommend Fresh for new users. Put Keep, Clean, migration and updates in [setup help](../setup.md). The optional launcher still supports users who want an interactive preflight check.

## Trade-offs

Using the built-in installer makes the source visible. The community plugins and their [hooks](../../SECURITY.md) still require trust. Native installation gives up the launcher's automatic branch diagnosis. Codex users review hooks and approve the companion plugins in chat.
