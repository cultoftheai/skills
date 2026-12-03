# Fix brief

Fill `<pr>`, `<task>`, `<prefix>` (`review.prefix`) and `<threads>` (the path of `../review/references/threads.md`, relative to the directory of this skill). For a repair step, also fill `<gates>` (the path of `../merge-pr/references/gates.md`). A fix step takes the first brief. A repair step takes the brief under "Repair".

```
Goal: fix the review findings on PR <pr> of task <task> that are not fixed yet, so that review <pr> --verify can check them.

1. Check out the PR branch with gh pr checkout <pr> and pull it.
2. List the threads as <threads> says. Take the threads of each blocking or should-fix finding of the newest full review (its body starts with <prefix>, but not with "<prefix> [verify]" or "<prefix> [spec]"), and of each new finding of a "<prefix> [verify]" review that is newer than that full review. Keep each such thread that is not fixed yet: its newest "[verify]" reply is not "fixed", or it has none, and no "<prefix> fixed in <sha>" reply comes after it. Leave out a thread whose newest reply is a "<prefix> declined:" reply.
3. A finding only on the spec file that an open Spec PR of task <task> adds is not fixed here: change nothing, and reply "<prefix> declined: <path> comes from Spec PR #<n>, which merges before this PR" on its thread as <threads> says. Fix each other finding in one commit. When a check fails, apply root-cause, or trace the failure to the first place where it went wrong and fix it there.
4. Run qa <task> --local. When it fails, fix the failure in a commit and run it again, until it passes.
5. Push the branch.
6. On the thread of each fixed finding, reply "<prefix> fixed in <sha>" as <threads> says.

When a fix needs a decision that the spec does not cover, stop and name the finding and the decision.
```

## Repair

```
Goal: make the failed checks and the failed Official QA of PR <pr> of task <task> pass.

1. Check out the PR branch with gh pr checkout <pr> and pull it.
2. List the checks with gh pr checks <pr> --json name,bucket,link. Take each check with the bucket fail, and read its log: with gh run view <run-id> --log-failed when its link is a GitHub Actions run (the run id is in the link), or else from its link. Run each check with the bucket cancel again with gh run rerun <run-id>, and change nothing for it. When a cancelled check is not a GitHub Actions run, stop and name the check. Take the newest PR comment that starts with "<prefix> [qa]". When it is "<prefix> [qa] fail" and its Commit: counts for the PR head by the QA-for-head rule of <gates>, take each failed check in it.
3. Reproduce each failure you took. Apply root-cause, or trace the failure to the first place where it went wrong, and fix it there in a commit.
4. Run qa <task> --local. When it fails, fix the failure in a commit and run it again, until it passes.
5. Push the branch.

When a fix needs a decision that the spec does not cover, stop and name the failure and the decision.
```
