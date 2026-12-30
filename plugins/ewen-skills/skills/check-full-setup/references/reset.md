# Reset Setup

Reset reinstalls the bundle for **one coding tool**. A request to start over or “delete everything” opens a read-only preview. Never wipe a configuration folder or run instructions from a candidate plugin.

## Preview

1. Check the current tool. Use a separate preview and approval for each tool. Stop on an incomplete inventory, a custom source, a pinned branch, a managed bundle, a project override or a version mismatch. Explain the blocker. Offer migration or update separately and start a new preview after restarting.
2. Run `python3 -I <this-skill-dir>/scripts/cleanup.py claude --reset` or `python3.11 -I <this-skill-dir>/scripts/cleanup.py codex --reset` (any Python 3.11+ for Codex). Keep the plan ID for the next step. No approval means no backup, login, change or setup marker.
3. Summarize **Reinstall**, **Add missing**, **Optional removals** and **Keep**. Show exact `plugin@marketplace` IDs. Reinstalled plugins will be enabled. Review candidates are kept by default. Exclude official, synced, built-in, managed, shared, project, custom-path and ambiguous installs. Check for dependencies and unique functionality before offering removals. Preserve personal skills, independent MCP servers, credentials, chat history and project files. Report any unresolved leftovers.
4. Offer **Reinstall bundle only**, **Choose other plugins to remove** or **Cancel**. For “only ewen-skills”, show all eligible extras together for a single decision. For a read-only request, stop after the preview.

## Apply one approved plan

If the user selects extras, preview again with `--remove 'one@source' 'two@source'` using only their exact IDs as separate arguments. Show the final list and the command with `--apply PLAN` appended to that same preview command. Explain the private backup, network downloads and possible interruption. Ask for explicit confirmation of this exact plan. Never infer approval from choosing Reset. Stop on refusal.

On approval, run the command using the returned plan ID. The helper checks the registered marketplace, branch, active version and Codex installation policies. If a selected plugin has unknown policy or is absent from its catalog, keep it and offer a new preview without it. The helper backs up affected registrations and caches, then removes the bundle root and installed companions individually. It uses Claude user scope with `--keep-data` or Codex plugin removal. It reinstalls the Claude bundle together or each Codex plugin individually. It checks the main version and enabled counts before removing approved extras and again afterward. Never prune or delete caches manually.

Report the backup path and the completed steps. If anything fails, stop. Keep the backup private. If the main plugin is missing, offer `claude plugin install ewen-skills@ewen-skills` or `codex plugin add ewen-skills@ewen-skills` and restart. Follow [recovery](clean.md#recovery) for missing entries. Never retry destructive steps automatically.

On success, run the normal check and the preview again. Verify selected extras are gone and retained plugins remain. Offer to remove a now-empty marketplace only under the [separate approval and recovery rules](clean.md#only-after-approval). Explain any retained inactive caches. Restart and run the check **without a mode**. Confirm the working rules and hook approval separately before declaring readiness.
