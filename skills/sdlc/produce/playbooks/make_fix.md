# Make a fix

State: `fix to make`. The input is the edit in words, as SKILL.md step 2 read it, and the branch that is checked out. A no-ticket fix has no issue and no spec. The work folder is `<work.path>/fix/`.

## Steps

1. **Changes behaviour?** - Read the files that the edit touches. A no-ticket fix is one obvious edit that changes no behaviour, such as a typo, a comment, a broken link or a name inside one file. If the edit would change what a user, an API client, an operator or a script sees or gets, or if it needs a decision, change nothing. Say that the edit needs a task, give the next step `/sdlc:plan-work "<edit>"`, and go to SKILL.md step 6. If not, go to step 2.
2. **Prepare the branch** - Read the `guides.development` file of the settings. If it is `null`, say that you run without one. Run `git fetch origin <default_branch>`. When the checked-out branch starts with `fix/`, has commits in `git log origin/<default_branch>..HEAD` and has no PR (`gh pr list --head <branch> --state all`), compare its slug and commit subjects with the edit. When they are the same edit, go on with that fix: go to step 4. When they are not, change nothing and stop: "`<branch>` holds another fix: finish it with `/sdlc:produce "<its edit>"`, or switch to `<default_branch>` first." Otherwise, if `git status --porcelain -- . ":!<work.path>"` shows changes, stop: "uncommitted changes". Create `fix/<slug>` from `origin/<default_branch>` with `git switch -c`, where `<slug>` is two to five words of the edit in kebab-case. Create `<work.path>/fix/` with `mkdir -p`, remove the `self-review.md` and `self-qa.md` of an earlier fix from it, and never stage or commit it. If `git check-ignore -q <work.path>` fails, warn to add `<work.path>/` to `.gitignore` through `setup`.
3. **Make the edit** - Note the untracked files with `git ls-files --others --exclude-standard`. Make the one edit and nothing else. Run the checks of the development guide that cover the changed files. When something breaks, apply `root-cause`. When it is not installed, trace the failure to the first place where it went wrong and fix it there. If the edit turns out to change behaviour or to need more than one edit, commit nothing: run `git restore --staged --worktree -- . ":!<work.path>"`, delete only the untracked files that were not in the list you noted, switch back to the branch you started on, delete `fix/<slug>` with `git branch -D`, say that the edit needs a task with the next step `/sdlc:plan-work "<edit>"`, and go to SKILL.md step 6. Otherwise commit the edit once its check passes, and go to step 4.
4. **Local review** - Read `references/local_review.md` and run it for a no-ticket fix: `<ref>` is `-`. A finding whose fix changes behaviour gets `stop`. On a stop, go to step 6. When it passes, go to step 5.
5. **Local QA** - Read `references/local_qa.md` and run it for a no-ticket fix. On a pass, go to step 6. On a fail, apply `root-cause`, commit the fix as one unit, and go to step 4, so the local review and local QA both pass for the new head. On a stop, such as an app that cannot run, go to step 6 with its reason.
6. **Proven?** - The fix is proven when `<work.path>/fix/self-review.md` has `Status` `passed`, or `skipped` while `code` is not in `review.checks`, and its `Verified` commit (its `Reviewed` commit when `Verified` is `no`) is HEAD, and the newest run of `self-qa.md` has `Result: pass` and HEAD as its `Commit`. Otherwise it is not proven; name the reason. Go to SKILL.md step 6.

## Rules

1. Make one edit that changes no behaviour. Anything more needs a task and a spec.
2. Never open an issue, write a spec or open a PR.
3. Never commit a unit whose check fails.
4. Never stage or commit files under `<work.path>/`.
5. Call the fix proven only when the local review and local QA pass for the same head commit.

## Output

- A commit on `fix/<slug>`, and `self-review.md` and `self-qa.md` in `<work.path>/fix/`, not committed. Or, when the edit needs a task, no change.
- For the report: the branch; the commits; the checks run; each local review finding of every round with its decision and result; the local QA result, or why it could not run; proven or not; and any stop with its reason. The next step is `/sdlc:produce "<edit>"` on the same branch once the fix is proven, which opens the PR, or after the person settles the stop. When the edit needs a task, the next step is `/sdlc:plan-work "<edit>"`.
