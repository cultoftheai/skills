# 53. A built branch goes on from the local review and builds no unit again

## Status

Accepted

## Context

`produce` names the state `built` when a task branch has code commits, no PR, and no local QA pass for its head. A build can stop in the local review, in local QA, or mid-build. Story #267 asks that the next run asks for no data shape and builds no unit again. DESIGN §8.7 says `built` covers a stop mid-build too, and that the `criteria` axis of the review catches a missing unit.

## Decision

`playbooks/prove_branch.md` runs on `built`. It switches to the task branch, then runs the local review and local QA of `implement_spec.md` with the same proven rule (ADR 52). It has no data shape step and no build step. When `self-review.md` already passed for HEAD, it skips the review and goes on to local QA.

## Rejected alternatives

- Run `implement_spec.md` again. It asks for the data shape and builds the test plan again.
- Compare the test plan with the commits and build the missing units. The playbook would guess which commit covers which item. The `criteria` axis of the review finds a missing unit, and the person decides on it.
- Always run a new review. When the review passed for HEAD and only local QA could not run, a new review costs a round and finds nothing new.

## Consequences

- A unit left out by a stop mid-build comes back as a review finding, not as a build step.
- The `built` row switches on with no change to `produce/SKILL.md` (ADR 46).
