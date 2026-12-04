# Evidence

Find the task branch, its code commits and its local proof. Run each command from the repo root.

## Task branch

- The task branch is a local or `origin` branch `<task>-*`. When there is more than one, take the one with the newest commit.
- A code commit is a commit in `git log origin/<default_branch>..<branch>` that changes a file outside `<specs.path>/` (`git diff --name-only <sha>^1 <sha>`). A spec merged in from a Spec PR is no code commit.
- The head is the newest commit of the local branch, else of the `origin` branch.

## Work folder

Run `git worktree list --porcelain`. When a worktree has `branch refs/heads/<task-branch>`, the work folder is `<that worktree>/<work.path>/<task>/`. Otherwise it is `<work.path>/<task>/` in this worktree. With no work folder, there is no evidence.

## Counts for the head

Read the newest `## Run` in `<work-folder>/self-qa.md` (or the legacy `QA.md` when only it exists). It is a pass that counts for the head when its `Result` is `pass`, and its `Commit` is the head, or an ancestor of the head (`git merge-base --is-ancestor <commit> <head>`) where each commit in `git rev-list <commit>..<head>` touches only files under `<work-folder>/` or `<specs.path>/` (`git diff --name-only <sha>^1 <sha>`), or carries the trailer `SDLC-Docs-Only: true` or `SDLC-Spec-Archive: true` (`git log -1 --format='%(trailers:key=SDLC-Docs-Only,key=SDLC-Spec-Archive,valueonly)' <sha>`).

The same rule holds for the `Verified` commit of `<work-folder>/self-review.md` (its `Reviewed` commit when `Verified` is `no`) when its `Status` is `passed`.
