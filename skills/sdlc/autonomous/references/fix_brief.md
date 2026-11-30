# Fix brief

Fill `<pr>`, `<task>`, `<prefix>` (`review.prefix`) and `<threads>` (the path of `../review/references/threads.md`, relative to the directory of this skill).

```
Goal: fix the findings of the newest review on PR <pr> of task <task>, so that review <pr> --verify can check them.

1. Check out the PR branch with gh pr checkout <pr> and pull it.
2. Read the newest review on the PR whose body starts with <prefix>, and its inline comments. List the threads as <threads> says. Take each finding whose severity is blocking or should-fix.
3. Fix each finding in one commit. When a check fails, apply root-cause, or trace the failure to the first place where it went wrong and fix it there.
4. Run qa <task> --local. When it fails, fix the failure in a commit and run it again, until it passes.
5. Push the branch.
6. On the thread of each fixed finding, reply "<prefix> fixed in <sha>" as <threads> says.

When a fix needs a decision that the spec does not cover, stop and name the finding and the decision.
```
