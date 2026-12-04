# 52. A task is proven only when the local review and local QA pass for the same head

## Status

Accepted

## Context

A fix after a failed local QA moves the head. A local QA pass for the new head then says nothing about a review of the fix. Story #267 asks that the run calls the task proven only when both pass for the same head commit.

## Decision

After a fix for a failed local QA, `implement_spec.md` goes back to the local review. The last step calls the task proven only when `self-review.md` has `Status: passed` with HEAD as its `Verified` commit (its `Reviewed` commit when no fix was verified), and the newest `self-qa.md` run is a pass with HEAD as its `Commit`.

## Rejected alternatives

- Proven on a local QA pass for the head alone, as `open-pr` reads it. A fix after a failed QA would then reach the PR with no review.
- Store a proven marker. ADR 45 stores no state; both files are read again.

## Consequences

- Each failed local QA costs one more local review round.
- The `proven` state of `produce` still reads only `self-qa.md`. This playbook makes sure a review ran for that head.
