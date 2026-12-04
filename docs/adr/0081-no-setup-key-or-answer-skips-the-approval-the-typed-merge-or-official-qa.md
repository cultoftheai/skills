# 81. No setup key or answer skips the approval, the typed merge or Official QA

## Status

Accepted

## Context

The delivery path keys of ADR 80 let a team turn steps off. ADR 25 keeps the merge approval with the person, and Official QA is the proof that the change works on its real surface. A team that turns off the reviews could also want to turn off QA or the approval.

## Decision

`setup` has no key that skips the PR approval, the typed `merge` or Official QA. `review.checks` takes only `spec` and `code`, so `qa` is not an allowed value. `walkthrough.md` refuses any other value, and any answer that asks to skip the approval, the `merge` or Official QA: `setup` says why and asks the key again. An empty `review.checks` is allowed, because Official QA and the approval still run.

## Rejected alternatives

- `qa` as a value of `review.checks`. A team could then merge a change that nobody ran.
- A separate `qa.enabled` or `merge.approval` key. The same reason, and ADR 25 already rejects a flag that skips the person.
- Forbid an empty `review.checks`. Story #270 lets a team turn a review off, and QA still guards the merge.

## Consequences

- Every path that `setup` can write ends with Official QA, the approval of a person and a typed `merge`.
- A team that wants fewer steps can only turn off the spec review, the code review, the Spec PR and the docs step.
