# Implement a spec

State: `spec ready`. The input is the task and its ready spec, as SKILL.md step 2 read them: a merged spec, a spec delivered direct, a spec path, or an open Spec PR `<spr>` that is ready.

## Steps

1. **Prepare the branch** - Read the `guides.development` file of the settings. If it is `null`, say that you run without one. Run `git fetch origin <default_branch>`. Switch to the task branch `<task>-*` when it exists. When `git worktree list --porcelain` shows that branch in another worktree, work in that worktree. Otherwise create `<task>-<slug>` from `origin/<default_branch>`, where `<slug>` is the spec file name without `<task>-` and `.md`. When the spec is on an open Spec PR, fetch its head branch and merge it with `git merge --no-edit origin/<head-branch>`. Do the same with a branch `spec/<task>-*` of a spec delivered direct. When the target is a spec path and the task branch does not hold that file as it is, copy the file to the same path in the worktree of the task branch and commit it alone, with the message `Add the spec for #<task>`, before any unit. Create `<work.path>/<task>/` with `mkdir -p` and never stage or commit it. If `git check-ignore -q <work.path>` fails, warn to add `<work.path>/` to `.gitignore` through `setup`.
2. **Name the data shape** - Before any logic, write the types, records or messages that the change adds or changes, as the spec says. Show them to the person and wait for a yes. If the person corrects them, show them again.
3. **Build one unit** - Take the next item of the spec's test plan. Where a seam exists, write the test first and see it fail. A bug fix starts with a failing test that shows the bug. When something breaks, apply `root-cause`. When it is not installed, trace the failure to the first place where it went wrong and fix it there. End the unit with a passing check and commit it.
4. **Covered by the spec?** - If the next unit needs a decision that the spec does not cover, make no decision, name it, and go to step 8. If not, go to step 5.
5. **Units left?** - If the test plan has an item that is not built, go to step 3. If not, go to step 6.
6. **Local review** - Read `references/local_review.md` and run it. On a stop, go to step 8. When it passes, go to step 7.
7. **Local QA** - Read `references/local_qa.md` and run it. On a pass, go to step 8. On a fail, apply `root-cause`, commit the fix as one unit, and go to step 6, so the local review and local QA both pass for the new head. On a stop, such as an app that cannot run, go to step 8 with its reason.
8. **Proven?** - The task is proven when `<work.path>/<task>/self-review.md` has `Status` `passed`, or `skipped` while `code` is not in `review.checks`, and its `Verified` commit (its `Reviewed` commit when `Verified` is `no`) is HEAD, and the newest run of `self-qa.md` has `Result: pass` and HEAD as its `Commit`. Otherwise it is not proven; name the reason. Go to SKILL.md step 6.

## Rules

1. Never make a decision that the spec does not cover. Stop and name it.
2. Never commit a unit whose check fails.
3. Never stage or commit files under `<work.path>/`.
4. Call the task proven only when the local review and local QA pass for the same head commit.

## Output

- Commits on the task branch, and `self-review.md` and `self-qa.md` in `<work.path>/<task>/`, not committed.
- For the report: the task branch; the spec commit of a spec path; the open Spec PR merged in, with "merge Spec PR #<spr> before the Code PR"; the commits; the checks run; each local review finding of every round with its decision and result; the local QA result, or why it could not run; proven or not; and any stop with its reason. The next step is `/sdlc:produce <task>` once the task is proven, or after the person settles the stop.
