# 36. Autonomous delivers each task of a story whose blockers have merged

## Status

Accepted

## Context

`/sdlc:autonomous` (#211, #212) took a task or an open PR. A person must be able to start it on an approved story and get a merge-ready PR for each task. `plan-work` adds a blocked-by link only when a task cannot start before another one merges, and a run never merges. So a run cannot build a task whose blocker is still open.

## Decision

On a story with task sub-issues, `autonomous` runs its task flow once for each task, in sub-issue order. It skips a closed task. It skips a task that an open issue blocks, and the report names it with "start the run again on the story after #<n> merges". Each task starts at rows 1 to 4 of step 3, so a task with an open Code PR continues that PR. The fix and repair round counts start again for each task. A stop in any task ends the run, and the report names the tasks not started. A run again after a merge skips the merged tasks, because they are closed, and takes the tasks that are now free.

## Rejected alternatives

- Stack a blocked task on the Code PR of its blocker. `to-spec` reads the default branch, so the spec would cite code that is not there. It needs a new `implement-spec` flag, the review sees the blocker's commits again, and merging the stacked PR lands the blocker past its own gates.
- Build a blocked task on the default branch anyway. It ignores the blocked-by link that the person approved.
- Stop the run at the first blocked task. It loses the tasks that are free.
- Go on with the other tasks after a stop. The story criteria say that the run stops at a stop and names it.

## Consequences

- A story whose tasks block each other needs one run, then a merge, for each link in the chain.
- `review.max_rounds` caps the rounds of each task, not of the whole run.
