# 16. to-spec keeps research as an optional dependency

## Status

Accepted

## Context

`to-spec` step 5 ran the `research` skill when a decision needed a fact from outside the code. `research` now ships in `misc`, and `sdlc` must run end to end without `misc`.

## Decision

`to-spec` lists `research` under `## Dependencies` as `[Optional]`. Step 5 runs it when it is in the skill list. If it is not, the agent reads the primary source itself and links it in the spec.

## Rejected alternatives

- Remove the pointer from `to-spec`. An SDLC repository that also installs `misc` would lose the research step that it has today.

## Consequences

- `to-spec` runs with or without `misc`.
- Without `research`, the outside facts in a spec have no `RESEARCH.md` entry, only the link in the spec.