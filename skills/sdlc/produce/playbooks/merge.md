# Merge the PR

State: `merge-ready`, `waits for approval` in a solo repository, `spec PR to merge`, or the merge row of `spec in review`. The input is the open PR `<pr>` of that row: the Code PR of the task, or its open Spec PR. `<prefix>` is `review.prefix`.

## Steps

1. **Load context** - Read `specs.on_ship` (fallback `archive`) and `task.keep` (fallback `true`) from `.sdlc/settings.json`. Get the PR with `gh pr view <pr> --json number,state,headRefName,headRefOid,body,closingIssuesReferences,author` and inspect `gh pr diff <pr> --name-only`. If `state` is not `OPEN`, say so and go to SKILL.md step 6.
2. **Check out the head** - Run `git fetch origin pull/<pr>/head` and `git worktree list --porcelain`. The main checkout is its first worktree. When a worktree has `branch refs/heads/<headRefName>`, use it: fast-forward it to the PR head with `git merge --ff-only <headRefOid>`, and do not push local commits. A failed fast-forward is not a stop: the `qa` gate names it. With no such worktree, run `git worktree add --detach <tmp-dir> <headRefOid>` with a temporary folder outside the repository, and use it. Run steps 3 to 6 in this worktree.
3. **Run gates** - Read `references/gates.md`, check each gate as it says, and show the gate lines.
4. **Gates pass?** - If every gate passes, go to step 5. If `approval` is the only failed gate and its line reads `approval: fail - no solo approval from <author>`, ask the maintainer in chat to approve PR `#<pr>`: on yes, post `<prefix> [approval] approved in chat by @<author>` with `gh pr comment <pr> --body "<prefix> [approval] approved in chat by @<author>"` (where `<author>` is the PR author login from step 1) and go back to step 3; on no, name the failed approval gate and go to step 7. Post it at most once per run: if the post fails, or the next gate run still fails `approval` (for example when `gh` is signed in as another account than `<author>`), name the failed approval gate and go to step 7. For any other failure, name each failed gate and who can clear it, then go to step 7.
5. **Merge confirmed?** - Choose the first merge method that `gh repo view --json squashMergeAllowed,mergeCommitAllowed,rebaseMergeAllowed` allows, in that order. Show the gate lines and the method, and ask the person to type `merge`. Any other answer merges nothing: go to step 7.
6. **Merge and clean up** - Run `gh pr merge <pr> --<method> --match-head-commit <head>`, where `<head>` is `git rev-parse HEAD` in the worktree of step 2; do not push to the PR branch before the merge. Then read `references/after_merge.md`: open any cleanup PR as it says, and show each result. Delete the remote branch with `git push origin --delete <headRefName>`. A branch that the repository already deleted is not an error. Run the rest from the main checkout, with `git -C <main checkout>`. Remove the worktree of the branch and the local branch. When the branch is checked out in the main worktree, switch it to `<default_branch>` instead of removing it. Do not force the removal of a worktree with uncommitted changes: say so and give its path. Delete the local branch only when `git rev-list --count <headRefOid>..refs/heads/<headRefName>` is 0; otherwise keep it and say that it has commits that were never pushed. If this session runs inside that worktree, read `references/harness.md` first.
7. **Finish** - Remove the temporary worktree of step 2, if any, with `git worktree remove --force <tmp-dir>`. Go to SKILL.md step 6.

## Rules

1. Never merge without a person's approval on the PR (a non-author person's GitHub approval, or in a solo-maintainer repository the PR author's approval comment on the PR). No flag or argument skips the chat approval of step 4 or the typed `merge` of step 5.
2. Do not approve the PR, dismiss a review or resolve a thread yourself to make a gate pass; in a solo-maintainer repository, post the chat approval comment only after the maintainer explicitly approves in chat (step 4).
3. Do not merge with `--admin`, and do not pass `--auto` to `gh pr merge`.
4. On a Spec PR, run no QA of the app and no document step. The `qa` gate passes a spec-only PR.
5. Rules 1 and 2 hold except in an unattended run at `autonomy.level` `full`: there `## Answers at full` of `references/unattended.md` answers step 4 and step 5 in place of the maintainer, resolves the threads that a fix check confirmed before step 3, and merges the cleanup PR of step 6.

## Output

- The merged PR, with the approved head merged untouched. On a Code PR with `specs.on_ship` set to `archive` (default) or `delete`, or `task.keep` set to `false`, a cleanup PR `sdlc/<issue>-cleanup` per closed issue that moves the task spec to `<specs.archive_path>/` or removes it (and the task folder) with `SDLC-Spec-Archive: true`.
- For the report: the gate lines, the method, the merge commit, the cleanup PR (or why none was opened) and, at `full`, its merge commit, and the branch and worktree removed (or the path the person removes). Next step: after a Spec PR, `/sdlc:produce <task>`; after a Code PR, none. After a stop: each failed gate and who can clear it.
