# 59. The open PR playbook names the task branch and checks out nothing

## Status

Accepted

## Context

`open-pr` pushes the checked-out HEAD. `produce` can run from the main worktree while the task branch lives in its own worktree (`references/evidence.md`). Story #268 asks `produce` to push the proven branch and open its PR.

## Decision

`playbooks/open_pr.md` takes the task branch that SKILL.md step 2 found. It reads the diff with `origin/<default_branch>...<branch>`, pushes with `git push -u origin <branch>` and opens the PR with `gh pr create --head <branch>`. It checks out nothing. A no-ticket fix uses the branch that is checked out.

## Rejected alternatives

- Push HEAD as `open-pr` does. From the main worktree, it would push the default branch or the wrong task.
- Check out the task branch first. Git refuses a branch that another worktree has checked out, and the person's checkout would change.

## Consequences

- The staged-files check runs in the worktree of the branch, as `references/evidence.md` finds it.
