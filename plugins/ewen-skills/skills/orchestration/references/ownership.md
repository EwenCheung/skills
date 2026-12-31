# Check project ownership before delivery

Apply the Project ownership rule from the shared core. Product references to tools are fine. These are the checks that make the rule observable.

1. **Name the change.** Use the feature or fix, for example branch `fix/item-selection`, worktree `item-selection`, PR “Keep duplicate items independent”. Inspect the target branch and checkout before creating them. If a default adds assistant branding, choose an explicit name. If that is impossible, work directly where permitted. Never rename a user's existing remote or replace a PR without approval.
2. **Check identity.** Run `git var GIT_AUTHOR_IDENT` and `git var GIT_COMMITTER_IDENT` privately. Check both against the user's configured identity. Stop before committing if missing or unexpected. Do not invent identities or change global settings. Preserve other people's existing commits.
3. **Commit deliberately.** Review `git diff --cached`, including file headers. Use plain Git with an explicit message. Omit assistant signatures, contributor lines, generated-by footers and co-author trailers. Never bypass required checks, signing or hooks.
4. **Inspect before sharing.** Review the actual new commits with `git log --format=fuller <base>..HEAD` and `git diff <base>...HEAD`. For a first push review all outgoing commits. Inspect the branch, authenticated publishing account, title, body, template and any automatic footer. Use a publishing path that preserves the user's identity. If an integration forces tool credit, stop before publication and explain the limitation. Do not rewrite published history.
5. **Confirm.** Check the resulting PR author, title, body and commits. Report any unexpected attribution without claiming it was removed. Correct only within the authorized scope.
