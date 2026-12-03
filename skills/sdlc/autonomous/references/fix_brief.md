# Fix brief

Fill `<pr>`, `<task>`, `<prefix>` (`review.prefix`) and `<threads>` (the path of `../review/references/threads.md`, relative to the directory of this skill).

```
Goal: fix the review findings on PR <pr> of task <task> that are not fixed yet, so that review <pr> --verify can check them.

1. Check out the PR branch with gh pr checkout <pr> and pull it.
2. List the threads as <threads> says. Take the threads of each blocking or should-fix finding of the newest full review (its body starts with <prefix>, but not with "<prefix> [verify]" or "<prefix> [spec]"), and of each new finding of a "<prefix> [verify]" review that is newer than that full review. Keep each such thread that is not fixed yet: it has no "[verify]" reply, or its newest "[verify]" reply is not "fixed". Leave out a thread whose newest reply is a "<prefix> declined:" reply.
3. A finding only on the spec file that an open Spec PR of task <task> adds is not fixed here: change nothing, and reply "<prefix> declined: <path> comes from Spec PR #<n>, which merges before this PR" on its thread as <threads> says. Fix each other finding in one commit. When a check fails, apply root-cause, or trace the failure to the first place where it went wrong and fix it there.
4. Run qa <task> --local. When it fails, fix the failure in a commit and run it again, until it passes.
5. Push the branch.
6. On the thread of each fixed finding, reply "<prefix> fixed in <sha>" as <threads> says.

When a fix needs a decision that the spec does not cover, stop and name the finding and the decision.
```
