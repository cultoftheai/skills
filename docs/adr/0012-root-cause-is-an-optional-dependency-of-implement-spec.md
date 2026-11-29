# 12. root-cause is an optional dependency of implement-spec

## Status

Accepted

## Context

`root-cause` moved from the `sdlc` plugin to `misc`, so a team can install it without the delivery workflow. `implement-spec` applied it whenever a test, a check, the build or local QA failed, and marked it `[Must]`. An `sdlc`-only install would then miss a required skill.

## Decision

`implement-spec` keeps `root-cause` as an `[Optional]` dependency. Its Dependencies line says that it ships in `misc`, and that without it the agent traces the failure to the first place where it went wrong and fixes it there. Flow steps 4 and 8 still say "apply `root-cause`".

## Rejected alternatives

- Remove the reference from `implement-spec`. The debugging rule would then not apply even when `misc` is installed.
- Add a condition to steps 4 and 8 as well. The Dependencies line already says what to do without the skill, and repeating it in each step adds text for no change in behaviour.

## Consequences

- `sdlc` runs end to end without `misc`.
- With `misc` installed, `implement-spec` still applies `root-cause`.
- Anyone who used `/sdlc:root-cause` must install `misc` and use `/misc:root-cause`.
