# 65. The document playbook commits in the worktree of the PR branch or a temporary one

## Status

Accepted

## Context

`document` commits on the checked-out HEAD. `produce` can run from the main worktree, or on a PR whose branch has no worktree on this machine. Story #268 asks `produce` to push one docs-only commit to the branch of the Code PR.

## Decision

`playbooks/document.md` reads the PR head from `gh pr view`. When a worktree has the PR branch checked out, it commits there, but only when that worktree has no tracked change and is at the PR head. Otherwise it stops and says to commit, push or pull first. With no such worktree, it adds a detached worktree at the PR head in a temporary folder, commits there, pushes with `git push origin HEAD:<headRefName>` and removes the worktree.

## Rejected alternatives

- Commit on the checked-out HEAD as `document` does. From the main worktree, it would commit to the default branch or the wrong task.
- Check out the PR branch in the current worktree. Git refuses a branch that another worktree has checked out, and the person's checkout would change.
- Always use a temporary worktree. The worktree of the task branch would then be behind `origin`, and its next push would be refused.

## Consequences

- A local commit that is not pushed yet, or a change that is not committed, stops the step. A docs commit never carries code the review did not see.
