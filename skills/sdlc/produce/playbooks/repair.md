# Repair

State: `checks failed`. The input is the Code PR `<pr>` of the task with a failed or cancelled check, or a failed Official QA that counts for its head. `<prefix>` is `review.prefix`.

## Steps

1. **Load context** - The branch is the head branch of `<pr>`. When `git worktree list --porcelain` shows that branch in a worktree, work in that worktree. Otherwise run `gh pr checkout <pr>`. Pull the branch.
2. **Read the failures** - List the checks with `gh pr checks <pr> --json name,bucket,link`. Take each check with the bucket `fail`, and read its log: with `gh run view <run-id> --log-failed` when its link is a GitHub Actions run (the run id is in the link), or else from its link. Run each check with the bucket `cancel` again with `gh run rerun <run-id>`, and change nothing for it. When a cancelled check is not a GitHub Actions run, stop, name the check and go to SKILL.md step 6. Take the newest PR comment that starts with `<prefix> [qa]`. When it is `<prefix> [qa] fail` and its `Commit:` counts for the head by the QA-for-head rule of `references/gates.md`, take each failed check in it.
3. **Anything to fix?** - If step 2 took a failure, go to step 4. If not, push nothing and go to SKILL.md step 6.
4. **Fix** - Reproduce each failure you took. Apply `root-cause`, or when it is not installed, trace the failure to the first place where it went wrong. Fix it there in one commit for each failure. When a fix needs a decision that the spec does not cover, stop, name the failure and the decision, and go to SKILL.md step 6.
5. **Local QA** - Read `references/local_qa.md` and run it. On a fail, fix the failure in a commit and run it again, until it passes. On a stop, such as an app that cannot run, push nothing and go to SKILL.md step 6 with its reason.
6. **Push** - Push the branch. Go to SKILL.md step 6.

## Rules

1. Change nothing for a cancelled check. Run it again.
2. Never push a commit before local QA passes for it.
3. Never stage or commit files under `<work.path>/`.

## Output

- Commits on the PR branch, `self-qa.md` (not committed), and the checks run again.
- For the report: each failure with its commit, each check run again, the local QA result, and any stop with its cause. The next step is `/sdlc:produce <pr>`.
