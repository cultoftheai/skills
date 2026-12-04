# 90. Autonomous stops on a state mismatch, on no progress and at the round limit

## Status

Accepted

## Context

The run reads the state, then a fresh subagent runs `produce` or `verify`, which reads it again. Between the two reads a check can end or a person can push. A step can also end without moving the state, for example a `verify` run that finds every check done. With no guard the run would act on a state it did not name, or loop.

## Decision

The brief of each subagent names the state or check that the run expects. `produce` and `verify` name it before any change, so the subagent stops with "state mismatch" when it differs, and changes nothing. The run also stops when the reply names another one. Before a step, when the state, the playbook or check, the PR of the row and its head are the same as those of the last step that was done, the run stops with "no progress". So `threads to answer` on the Code PR after the Spec PR, or a second repair round with the code review off, is progress. `answer_review.md` on open findings (R4, or an open finding of `spec in review`) and `repair.md` (R7) each run at most `review.max_rounds` times for a task, then the run stops with "fix rounds used up" or "repair rounds used up". The counts start at 0 in each run, as ADR 34 says.

## Rejected alternatives

- Compare the state only after the subagent ends. The playbook of another state would already have changed the PR.
- Rely on the round limits alone. A step with no round count, such as a `verify` run, could loop.
- Count failed `verify` checks in place of fix runs. A failed check that needs no fix, such as a cancelled check run again, would use a round.

## Consequences

- A stop names its cause and its target, so the person can go on with `/sdlc:produce` at the same state.
- A `verify` check that runs again after a docs commit is progress: the state stays, but the check differs.
