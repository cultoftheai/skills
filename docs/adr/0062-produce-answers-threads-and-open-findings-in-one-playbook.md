# 62. produce answers threads and open findings in one playbook

## Status

Accepted

## Context

Today two steps answer a review. The `feedback` playbook of `review` answers threads where someone else spoke last. The fix step of `autonomous` fixes `blocking` and `should-fix` findings that are not fixed yet. A code review that `verify` posts from the person's own account leaves threads where the `gh` user spoke last, so `feedback` skips them. Story #268 asks that both get the same step. `references/pr_state.md` reads the fix and decline replies by their start (R4, R5).

## Decision

`playbooks/answer_review.md` runs for R1 `threads to answer`, R4 `findings open` and the answer rows of `spec in review`. It keeps each thread with `needs_reply` and each finding thread that is not fixed by the R4 test, shows one triage table, and waits for the person. A fix reply starts with `<prefix> fixed in <sha>`, and a decline reply with `<prefix> declined:`. A thread is `needs-you` when its `rounds` reach `review.max_rounds`. The first comment of a thread that the `gh` user started does not count, and neither does a `<prefix> [verify]` reply, so R4 can run `review.max_rounds` fix rounds.

## Rejected alternatives

- Two playbooks, one for threads and one for findings. A PR with both would need two runs and two triage tables for one review.
- Free text replies as in `feedback`. `pr_state.md` could not tell a fixed thread from an open one, and R4 would match again.
- Keep the fixed limit of 2 rounds. DESIGN §4 makes `review.max_rounds` the threshold.

## Consequences

- After a run with fixes, `produce` names R5 `fixes to check`, and `verify` checks the fixes.
- `feedback` and the fix step of `autonomous` still work until #272 and #288.
