# 91. A spec path stays the produce target for the whole run

## Status

Accepted

## Context

Story #271 lets `autonomous` start on the path of a spec file. `produce` takes a spec path as a ready spec. Given the task number, `produce` finds a merged spec, a direct one, an open Spec PR or, with `specs.author` `person`, a spec on the task branch. A hand-written file with the default `specs.author` is none of these.

## Decision

When the run starts on a spec path, every `produce` subagent gets that path as its target, before and after the PR opens. `produce` takes the task from the leading `<n>-` of the file name, so the PR states of the task still match. On any other target, `produce` gets the task. `verify` always gets the PR of the row.

## Rejected alternatives

- Switch to the task number after the first step. With the default `specs.author`, `produce` would then name `no spec` and write a second spec.
- Commit the spec in this session first. The run changes nothing itself (rule 4); `implement_spec.md` already commits a spec path on the task branch.

## Consequences

- The spec file must stay at its path in the checkout where the run started, until the run ends.
- The report names each state with the same target that the person can give to `/sdlc:produce`.
