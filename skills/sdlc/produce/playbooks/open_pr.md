# Open the PR

State: `proven`. The input is a task branch with no PR whose newest `self-qa.md` run is a pass that counts for its head, or the branch of a no-ticket fix.

## Steps

1. **Load context** - The branch is the task branch of SKILL.md step 2, or for a no-ticket fix the branch that is checked out. The work folder is the one `references/evidence.md` finds, or `<work.path>/fix/` for a no-ticket fix. Find the merged spec at `<specs.path>/<task>-*.md` (excluding `<specs.archive_path>/`, fallback `<task.path>/<task>/SPEC.md`). Read the issue as the tracker reference says, and inspect `git log origin/<default_branch>..<branch>` and `git diff --name-only origin/<default_branch>...<branch>`, plus `git status --porcelain` in the worktree of the branch. When the branch is only on `origin`, it has no worktree: skip `git status`.
2. **Work files committed?** - If any file under `<work.path>/`, or a `self-review.md` or `self-qa.md`, appears in that diff or is staged, open no PR, say to remove those files from git and run `produce` again, and go to SKILL.md step 6. If not, go to step 3.
3. **Evidence for head?** - Read the newest `## Run` in `<work-folder>/self-qa.md` as `## Counts for the head` of `references/evidence.md` says. If it is not a pass that counts for the head, open no PR, say why, and go to SKILL.md step 6. If it is, go to step 4.
4. **Write body** - Fill `assets/pr_body.md` in a temporary file outside the repository (never commit it). Take the evidence from the newest run in `<work-folder>/self-qa.md`. Keep the `Local review: ran before QA.` line only when `<work-folder>/self-review.md` has `Status` `passed` and its `Verified` commit (its `Reviewed` commit when `Verified` is `no`) counts for the head, as `references/evidence.md` says; remove it in every other case. Include `Spec: <spec-path>` when a spec file exists, and leave out `Closes #<task>` for a no-ticket fix.
5. **Open PR** - Run `git push -u origin <branch>`, or skip the push when there is no local branch. Run `gh pr create --base <default_branch> --head <branch> --title "<imperative title>" --body-file <tmp-file>`. Give the PR link. Go to SKILL.md step 6.

## Rules

1. Never open a PR when the newest run in `self-qa.md` is not a pass for the head, or when files under `<work.path>/` are tracked or committed in the branch diff. Do not run QA, edit `self-qa.md`, or move the head to get past the check.
2. Open at most one PR.
3. Claim only checks that the newest run in `self-qa.md` holds.
4. Call a change hard to reverse when it transforms or drops data. Do the same when it has an effect outside the system, such as an email, a payment or a call to a third party.
5. A text visual goes in the body. `gh` cannot attach a screenshot, so name the screen a person must add.
6. Write each assumption under the `## Assumptions` heading of the body.

## Output

- The pushed branch and the open PR, and for the report: the PR link, the spec path or none, the self-QA run the evidence came from, and the next step `/sdlc:produce <pr>`. After a stop: the cause, no PR, and what the person must do first.
