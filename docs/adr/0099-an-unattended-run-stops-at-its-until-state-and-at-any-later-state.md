# 99. An unattended run stops at its until state and at any later state

## Status

Accepted

## Context

Story #310 asks that `/misc:autonomous sdlc:produce 101 102 103 --until "spec ready"` writes the spec of each pasted task and stops there. The activator stops a run when the skill names the `until` state. A task of the list can already be past that state, for example `built`. With a stop only on the named state, the run would go on with it to a merge-ready PR.

## Decision

`produce` stops before the playbook of the `until` state, with "reached <state>". It also stops at a state that comes after the `until` state in the flow order `no spec`, `spec in review`, `spec ready`, `built`, `proven`, any state of `references/pr_state.md`, `done`, with "past <until>: <state>". The states of `references/pr_state.md` have no order among them, so the run stops on one of them only when it is named. In a story, `reached` and `past` end the task, and the run goes on with the next task. `verify` stops when the `until` check is named. Its run is short and ends at `all checked`, so it has no `past` stop.

## Rejected alternatives

- Stop only when the `until` state is named. A task past it would go on to a merge-ready PR in a run that asked only for specs.
- An order for the states of `references/pr_state.md`. A PR moves back and forth among them, for example from `findings open` to `not reviewed`.
- A `--until` flag on `produce` itself. ADR 33 keeps the skills free of flags for runs with no person.

## Consequences

- `--until "spec in review"` with `specs.delivery` `direct` stops at `spec ready` as "past", so a team that merges Spec PRs by hand and one that does not use the same command.
- A new state of SKILL.md step 3 needs a place in the flow order of `references/unattended.md`.
