# After the merge

Run from the repository root. A second run is safe: it skips a cleanup PR that is open.

## Cleanup PR

Read the PR with `gh pr view <pr> --json state,baseRefName,body,closingIssuesReferences,files`. Stop when `state` is not `MERGED`.

Open cleanup PRs only for a Code PR that closes issues (`closingIssuesReferences`), and when the PR changes a file outside `.sdlc/specs/`. Run `git fetch origin <base>`, where `<base>` is `baseRefName`. Then, for each closed issue:

1. Find the specs on `origin/<base>`: the files `.sdlc/specs/<issue>-*.md` that `git ls-tree --name-only origin/<base> -- .sdlc/specs/` lists, without files in a subfolder such as `.sdlc/specs/archived/`.
2. Skip the issue when no spec is found, or when `gh pr list --head sdlc/<issue>-cleanup --base <base> --state open` lists a PR.
3. Make a temporary worktree: `git worktree add --detach <tmp> origin/<base>`.
4. In it, move each spec with `git mv <spec> .sdlc/specs/archived/` (create the folder first).
5. Commit with `git commit -m "Clean up spec for #<issue>" -m "SDLC-Spec-Archive: true"`, and push with `git push --force origin HEAD:refs/heads/sdlc/<issue>-cleanup`.
6. Open the PR: `gh pr create --base <base> --head sdlc/<issue>-cleanup --title "Clean up spec for #<issue>" --body "Cleanup for PR #<pr>: moves the spec of #<issue> to .sdlc/specs/archived/ after the merge."`
7. Remove the temporary worktree with `git worktree remove --force <tmp>`.
