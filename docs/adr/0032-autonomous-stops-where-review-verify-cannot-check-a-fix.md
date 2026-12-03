# 32. Autonomous stops where review --verify cannot check a fix

## Status

Accepted

## Context

After a failed `code` review, `autonomous` runs a fix subagent and then `review <pr> --verify`. With one `gh` account, no review thread needs a reply, so the `feedback` playbook does not run. `review --verify` checks only threads that name a fix commit.

## Decision

The fix subagent fixes each `blocking` or `should-fix` finding that has a thread, one commit each, runs `qa <task> --local`, pushes, and replies `<review.prefix> fixed in <sha>` on the thread. Fix and verify repeat at most `review.max_rounds` times. A `code` review or a verify with a `blocking` or `should-fix` finding only in the review body stops the run with the cause "finding with no thread". A `code` review that fails only on nits goes on to `document`. A finding only on the spec file that `--spec-pr` merged in is skipped in local review (a `stop` recommendation still stops) and declined on its thread by the fix step, because the Spec PR merges first. A failed check or a failed Official QA stops the run.

## Rejected alternatives

- Stop on every review finding. Most findings are small, and the run would rarely reach a merge-ready PR.
- Fix body findings and go on. `review --verify` would pass without checking them, and the run would call the PR merge-ready with the finding open.
- Fix failed checks and failed Official QA in this run. That is the continue-a-PR path of #212.

## Consequences

- A run that stops on a body finding leaves the PR for a person or for a later run.
- `review.max_rounds` caps fix rounds in `autonomous`, and full review rounds in `review`.
