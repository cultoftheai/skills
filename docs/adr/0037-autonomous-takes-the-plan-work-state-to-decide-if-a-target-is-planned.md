# 37. Autonomous takes the plan-work state to decide if a target is planned

## Status

Accepted

## Context

`/sdlc:autonomous` must change nothing on a story without acceptance criteria, or on anything that is not a story, a task or an open PR, and say that the person must plan and approve it with `plan-work` first. `plan-work` already reads the kind of an issue and names its state.

## Decision

For an issue target, `autonomous` reads the state as step 2 of `plan-work` says and takes the state that its step 3 names. It reads `plan-work` and never runs it. `story with tasks` starts the task loop. `story to split` and `task in place` go on to the start-step table: a story with criteria and no sub-issues is its own task. Any other state, such as an epic, an issue with no kind, a closed issue, an invalid shape or a story without criteria, stops the run with "plan and approve it with `plan-work` first", and the run changes nothing. The check runs also when an open PR closes the issue. A PR target skips it.

## Rejected alternatives

- A second kind rule in `autonomous`. The two skills could then disagree on what is planned.
- A separate stop for a closed issue. It has nothing to deliver, so the `plan-work` stop is enough.

## Consequences

- `plan-work` is a [Must] dependency of `autonomous`. A change to its states or to its read changes what `autonomous` accepts.
