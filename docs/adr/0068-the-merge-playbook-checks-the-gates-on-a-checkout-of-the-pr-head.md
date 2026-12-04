# 68. The merge playbook checks the gates on a checkout of the PR head

## Status

Accepted

## Context

`merge-pr` runs on the PR branch in the current checkout. It fast-forwards the branch to the PR head, checks the gates, merges with `--match-head-commit` and removes the worktree of the branch. `produce` may start from the main checkout with a task number, so the PR branch may sit in another worktree or in none. ADR 49 says the merge playbook checks the gates again on a checkout before it merges.

## Decision

`playbooks/merge.md` finds the worktree of the PR branch with `git worktree list --porcelain`. When there is one, it fast-forwards it to the PR head, pushes nothing and checks the gates there. When there is none, it checks them in a temporary detached worktree at the head, which it removes at the end. It merges with `--match-head-commit` set to the HEAD of that worktree. It fetches `pull/<pr>/head`, so the head of a PR from a fork is there too. It removes the worktree and the branch from the main checkout. A branch in the main worktree is switched to the default branch, a worktree with uncommitted changes is not force-removed, and a local branch ahead of the PR head is kept.

## Rejected alternatives

- Check out the PR branch in the current checkout, as `merge-pr` does. It changes the person's working tree, and fails when another worktree holds the branch.
- Check the gates on the fetched head with no checkout, as `pr_state.md` does. Line 1 of the `qa` gate would then not run, and local commits that were never pushed would be lost when the worktree is removed.

## Consequences

- Unpushed commits in the worktree of the branch fail the `qa` gate, so nothing is merged or removed until the person pushes or drops them.
- A run from the main checkout on another branch leaves it on that branch.
- A local branch with no worktree and unpushed commits passes the gates, because they run at the PR head, but it is kept after the merge.
