# 34. Autonomous continues an open PR from the point it has reached

## Status

Accepted

## Context

`/sdlc:autonomous` (#211) stopped on an open PR. A person must be able to start it on an open PR, or on a task that has one, and get that PR merge-ready with no questions. The run must find how far the PR got from what GitHub holds, because it keeps no state between runs.

## Decision

`autonomous` takes an open PR as its target. A Spec PR stands for its task. A Code PR, or the open PR that closes the task, is checked first: a PR that closes no task, closes more than one, or has another author stops the run. Then `references/pr_point.md` gives the start step from the first row that matches, read from the threads, the reviews, the commits, the checks and the Official QA comments of the PR. The rows go in the order of the step list: answer threads, review, verify or fix, document, repair, QA, merge gates. A commit after the newest full review that no fix reply names sends the run back to review. The docs point is a commit with the trailer `SDLC-Docs-Only: true`. Fix and repair rounds count from 0 in each run.

## Rejected alternatives

- A marker comment on the PR for the docs point. It is one more thing to write and read, and the trailer already exists.
- Count the fix rounds of earlier runs from the PR. A person starts each run, so a cap for each run is enough.
- Continue a PR of another author, or a PR that closes no task. The run pushes commits and replies on threads, so it works only on its own PRs for approved tasks.

## Consequences

- A `document` run that changed nothing leaves no trailer, so a later run starts `document` again, and it skips again.
- A run on a task that has an open Code PR continues that PR and opens no new one.
