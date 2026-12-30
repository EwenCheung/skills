# 0021. Offer a scoped plugin reset

2026-12-30 · Accepted · Extends the three choices in [0016](0016-setup-modes.md).

## Context

Returning users want a clean copy of the bundle and a way to retire old plugins. Clean deliberately preserves the bundle and unrelated tools. Removing the main Claude plugin alone leaves its dependencies installed.

## Decision

Keep Clean narrow. Add a distinct Reset preview for one coding tool. Bind approval to an exact list, back up registrations and plugin caches privately, use native commands to reinstall the bundle and verify it before removing selected extras. Review empty marketplaces separately. Keep [native installation](0017-marketplace-first.md) as the entry point.

## Trade-offs

Deleting entire configuration directories would lose personal data. Native commands can leave inactive caches and require network access. A failed reinstall can leave a partial setup. Retain the backup and provide [recovery instructions](../setup.md#reset-your-plugins).
