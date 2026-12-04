# 84. With hand-written specs, produce names the spec path and builds from it

## Status

Accepted

## Context

Story #270 lets a team write its specs by hand (`specs.author: person`). Then `produce <task>` on a task with no spec writes none, and says to write the spec and run `produce <spec-path>`. DESIGN §8.13 makes a spec path given as the target a ready spec, so `spec ready` follows.

## Decision

Row 5 `no spec` runs no playbook with `specs.author` `person`. Its next step is: write `<specs.path>/<task>-<slug>.md`, then `/sdlc:produce <specs.path>/<task>-<slug>.md`. On a spec path target, step 1 of `implement_spec.md` commits the file alone on the task branch (`Add the spec for #<task>`) before any unit, when the branch does not hold it as it is. A commit that changes only `<specs.path>/` is no code commit, so the task stays `spec ready` until the first unit. Later runs on the task read the hand-written spec on the task branch `<task>-*` as a ready spec, and `verify <task>` reviews it at that branch head.

## Rejected alternatives

- A new state, such as `spec to write`. It would match the same facts as `no spec`, and the state names would differ by a setting.
- Let `write_spec.md` write an empty template for the person. The issue says that `produce` writes none.
- Ask for a Spec PR for a hand-written spec. The person wrote and read the spec; `specs.delivery` still decides about a Spec PR when `produce` writes it.

## Consequences

- The Code PR carries the spec that it builds from.
- A hand-written spec gets no spec review before the build. `verify <spec-path>` still runs it when the person asks.
