# After the merge

Run from the repository root. A second run is safe: it skips a stage that is set and a cleanup PR that is open.

## Stage

Read the PR with `gh pr view <pr> --json state,baseRefName,body,closingIssuesReferences,files`. Stop when `state` is not `MERGED`.

- A Code PR closes issues (`closingIssuesReferences`): set `done` on each of them.
- Otherwise, a Spec or Design PR names issues with `Spec for #<n>` or `Design for #<n>` in its body, in any case: set `shaped` on each of them.
- Otherwise there is nothing to do.

Set a stage with `gh issue edit <n> --add-label <stage> --remove-label <other stage labels on the issue>`. The stage labels are `ready`, `shaped`, `in-progress`, `review`, `done` and `blocked`. Read the labels of the issue with `gh issue view <n> --json labels`, and leave out `--remove-label` when it has no other stage label.

## Cleanup PR

Open cleanup PRs only for a Code PR that set `done`, when `.sdlc/settings.json` exists, when `specs.on_ship` is `archive` or `delete` or `task.keep` is `false`, and when the PR changes a file outside `<specs.path>/`. Run `git fetch origin <base>`, where `<base>` is `baseRefName`. Then, for each closed issue:

1. Find the paths on `origin/<base>`:
   - When `specs.on_ship` is `archive` or `delete`: the files `<specs.path>/<issue>-*.md` that `git ls-tree --name-only origin/<base> -- <specs.path>/` lists, without `*-design.md` and without files in a subfolder such as `<specs.archive_path>/`.
   - When `task.keep` is `false`: `<task.path>/<issue>/`, if `git ls-tree origin/<base> -- <task.path>/<issue>` lists it.
2. Skip the issue when no path is found, or when `gh pr list --head sdlc/<issue>-cleanup --base <base> --state open` lists a PR.
3. Make a temporary worktree: `git worktree add --detach <tmp> origin/<base>`.
4. In it, on `archive`, move each spec with `git mv <spec> <specs.archive_path>/` (create the folder first). On `delete`, remove it with `git rm`. Remove the task folder with `git rm -r`.
5. Commit with `git commit -m "Clean up spec for #<issue>" -m "SDLC-Spec-Archive: true"`, and push with `git push --force origin HEAD:refs/heads/sdlc/<issue>-cleanup`.
6. Open the PR: `gh pr create --base <base> --head sdlc/<issue>-cleanup --title "Clean up spec for #<issue>" --body "Cleanup for PR #<pr>: applies specs.on_ship (<on_ship>) and task.keep (<keep>) to #<issue> after the merge."`
7. Remove the temporary worktree with `git worktree remove --force <tmp>`.
