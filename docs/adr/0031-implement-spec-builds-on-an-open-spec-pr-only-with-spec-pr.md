# 31. implement-spec builds on an open Spec PR only with `--spec-pr`

## Status

Accepted, amended by ADR 0092

## Context

`autonomous` opens a Spec PR and builds the task in the same run, before a person merges the spec. `implement-spec` step 2 stops on a spec that is not merged.

## Decision

`implement-spec` has the flag `--spec-pr`. With it, when no merged spec exists, the open Spec PR of the task counts: its body has `Spec for #<task>` and its head branch starts with `spec/<task>-`. Step 2 merges that head branch into the task branch with `git merge --no-edit` and says so in the report. Without it, step 2 stops as before. `autonomous` passes it after `to-spec`, and its report says to merge the Spec PR before the Code PR.

## Rejected alternatives

- Always accept an open Spec PR. An interactive `implement-spec` would then build on a spec that nobody reviewed.
- Stop `autonomous` at the Spec PR. The run would need a person before it reaches a Code PR.
- Require a merged spec. The same reason: a person must merge first.

## Consequences

- The Code PR holds the spec commit until the Spec PR merges.
- The `to-spec` step of `autonomous` always delivers on a Spec PR, whatever `specs.delivery` says, so `--spec-pr` finds it.
