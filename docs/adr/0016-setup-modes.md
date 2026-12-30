# 0016. Guide setup by intent

2026-12-29 · Default entry point superseded by [0017](0017-marketplace-first.md). The three-mode limit is superseded by [0021](0021-reset-setup.md). · Partly supersedes [0006](0006-one-line-install.md) and [0008](0008-one-plugin.md).

## Context

A returning user copied the first install commands, hit a marketplace source conflict and could not tell which of two similarly named plugins to keep. The skill that can explain this is unavailable until its parent plugin loads.

## Decision

Use a single optional Terminal guide for Claude Code and Codex. It detects the existing installation, explains the proposed operation, checks the installed version and carries the chosen mode into chat. Keep the native commands available.

Fresh fills missing essentials. Keep preserves existing preferences. Clean first previews plugin overlaps and retired rules. Compare fully qualified IDs, get approval for exact removals, save selected registrations and cached code privately, then use native commands and recheck. Source removal is a separate decision. No mode means the agent helps the user choose. Diagnostics remain read-only when requested.

## Consequences

The guide needs a temporary checkout and the selected CLI. Manual installation remains possible. Backups can contain plugin settings, so keep them local. A full reset would affect unrelated tools and credentials. A same-name match alone cannot establish that two plugins are interchangeable.
