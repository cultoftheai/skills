# Prove a built branch

State: `built`. The input is the task and its task branch with code commits, no PR, and no `self-qa.md` pass that counts for its head, as SKILL.md step 2 read them.

## Steps

1. **Prepare the branch** - Read the `guides.development` file of the settings. If it is `null`, say that you run without one. When `git worktree list --porcelain` shows the task branch in another worktree, work in that worktree. Otherwise switch to the task branch; when it is only on `origin`, `git switch <branch>` creates the local branch from it. Create the work folder of `references/evidence.md` with `mkdir -p` and never stage or commit it. If `git check-ignore -q <work.path>` fails, warn to add `<work.path>/` to `.gitignore` through `setup`. Ask for no data shape and build no unit.
2. **Review passed for head?** - When `<work-folder>/self-review.md` has `Status` `passed`, or `skipped` while `code` is not in `review.checks`, and its `Verified` commit (its `Reviewed` commit when `Verified` is `no`) is HEAD, go to step 4. If not, go to step 3.
3. **Local review** - Read `references/local_review.md` and run it. It goes on from a `self-review.md` that the person settled after a stop. On a stop, go to step 5. When it passes, go to step 4.
4. **Local QA** - Read `references/local_qa.md` and run it. On a pass, go to step 5. On a fail, apply `root-cause`; when it is not installed, trace the failure to the first place where it went wrong and fix it there. Commit the fix as one unit, and go to step 3, so the local review and local QA both pass for the new head. On a stop, such as an app that cannot run, go to step 5 with its reason.
5. **Proven?** - The task is proven when `<work-folder>/self-review.md` has `Status` `passed`, or `skipped` while `code` is not in `review.checks`, and its `Verified` commit (its `Reviewed` commit when `Verified` is `no`) is HEAD, and the newest run of `self-qa.md` has `Result: pass` and HEAD as its `Commit`. Otherwise it is not proven; name the reason. Go to SKILL.md step 6.

## Rules

1. Never build a unit of the test plan again. Code changes come only from a local review fix or a local QA fix.
2. Never start a new review on a `self-review.md` that the person settled after a stop.
3. Never make a decision that the spec does not cover. Stop and name it.
4. Never commit a unit whose check fails.
5. Never stage or commit files under `<work.path>/`.
6. Call the task proven only when the local review and local QA pass for the same head commit.

## Output

- Fix commits on the task branch, and `self-review.md` and `self-qa.md` in the work folder, not committed.
- For the report: the task branch; with an open Spec PR as the spec, "merge Spec PR #<spr> before the Code PR"; whether the local review was settled, run again or skipped as passed for HEAD; the fix commits; the checks run; each local review finding of every round with its decision and result; the local QA result, or why it could not run; proven or not; and any stop with its reason. The next step is `/sdlc:produce <task>` once the task is proven, or after the person settles the stop.
