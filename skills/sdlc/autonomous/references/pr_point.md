# PR point

Find the point that `<pr>`, the Code PR to continue, has reached. `<prefix>` is `review.prefix`.

## Check the PR

Run `gh pr view <pr> --json author,closingIssuesReferences` and `gh api user --jq .login`. Take the first line that applies:

1. `closingIssuesReferences` is empty: stop with the cause "the PR closes no task" and the target `<pr>`.
2. It has more than one issue: stop with the cause "the PR closes more than one task" and the target `<pr>`.
3. The author is not the `gh` user: stop with the cause "PR of another author" and the target `<pr>`.
4. Otherwise: `<task>` becomes the one issue in `closingIssuesReferences`.

## Read the PR

- The PR: `git fetch origin pull/<pr>/head`, then `gh pr view <pr> --json headRefOid,reviews,comments,commits`.
- The threads: list all threads as `../review/references/threads.md` says.
- The checks: `gh pr checks <pr> --json name,bucket,link`.
- A full review is a review whose body starts with `<prefix>`, but not with `<prefix> [verify]` or `<prefix> [spec]`. The finding threads are the threads of each `blocking` or `should-fix` finding of the newest full review, and of each new finding of a `<prefix> [verify]` review that is newer than it.
- A fix reply is a thread reply that starts with `<prefix> fixed in <sha>`.

## Start step

Take the first row that matches.

| # | Found | Start step |
| --- | --- | --- |
| 1 | An unresolved thread with `needs_reply` true | `review <pr>` |
| 2 | No full review | `review <pr>` |
| 3 | A PR commit after the commit of the newest full review is named in no fix reply, has no trailer `SDLC-Docs-Only: true`, and changes files outside `<specs.path>/` | `review <pr>` |
| 4 | The newest full review, or a newer `<prefix> [verify]` review, has a `blocking` or `should-fix` finding only in its body, with no thread | none: stop with the cause "finding with no thread" and the target `<pr>` |
| 5 | A finding thread is not fixed: its newest `[verify]` reply is not `fixed`, or it has none, no fix reply comes after it, and its newest reply is not a `<prefix> declined:` reply | the fix step, then `review <pr> --verify` |
| 6 | The newest reply of a finding thread is a fix reply | `review <pr> --verify` |
| 7 | No PR commit has the trailer `SDLC-Docs-Only: true` | `document <task>` |
| 8 | A check has the bucket `fail` or `cancel`, or the newest comment that starts with `<prefix> [qa]` is `<prefix> [qa] fail` and its `Commit:` counts for the head by the QA-for-head rule of `../merge-pr/references/gates.md` | the repair step |
| 9 | The newest comment that starts with `<prefix> [qa]` is not a pass that counts for the head by the same rule, or there is none | `qa <pr>` |
| 10 | None of these | step 7 of SKILL.md |
