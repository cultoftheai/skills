# 102. --until stops each target at a state that the skill names

## Status

Accepted.

## Context

A team wants the specs of many tasks and then stops, so a person can read them before the build. `produce` already names `spec ready` and `spec in review`. `autonomous` must not know these names (ADR 100).

## Decision

`--until <state>` takes a state id. Before any change, `autonomous` checks it against the `Until states:` line of `## Run` in the unattended file. When the file has no such line, it checks the names in the state or check tables of the `SKILL.md` of the skill and of the `references/` files that `SKILL.md` loads.md` of the skill and of the `references/` files that `SKILL.md` loads. A name that is not there is refused, with the list of states, and the run changes nothing. Each target stops when the skill names that state, before its playbook runs, and the report says "reached <state>". The batch of specs is `/misc:autonomous sdlc:produce 101 102 103 --until "spec ready"`, or `--until "spec in review"` when the team merges Spec PRs by hand.

## Rejected alternatives

- A fixed list of stop points in `autonomous`, such as `--specs-only`. It is skill knowledge, and it changes with every skill.
- Stop after a number of steps. The person cannot know how many steps a target needs to reach a state.
- Accept any name and stop when it never shows. A typo would run each target to the end.

## Consequences

- A new state in a skill can be an `--until` stop with no change in `autonomous`.
- A renamed state breaks the `--until` calls that use the old name. The run refuses them before any change.
