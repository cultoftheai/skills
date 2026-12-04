# 83. With direct spec delivery, produce and verify name no Spec PR

## Status

Accepted

## Context

Story #270 says that when a spec gets no PR of its own (`specs.delivery: direct`), `produce` and `verify` name no Spec PR as a state or as a next step. Both skills find Spec PRs by their files and their `Spec for #<n>` line. A repository that moved from `pr` to `direct` can still have an old open Spec PR.

## Decision

With `specs.delivery` `direct`, `produce` keeps no Spec PR of the task in step 2. So it never names `spec in review`, R1 on a Spec PR or R10, and it gives no `--spec-pr`. In `verify`, an issue target skips its open Spec PR and takes its spec. In both skills, a Spec PR given as the target is an invalid target: "`specs.delivery` is `direct`, so a spec gets no PR".

## Rejected alternatives

- Read a Spec PR target as the spec file that it adds. The skill would then act on a PR that the settings say does not exist, and the next run on the task would name a different state.
- Change each state row and each check row. One rule at the read keeps the tables as they are, and no row can miss it.

## Consequences

- With `direct`, V1 runs only on a spec path, never on a PR.
- An old open Spec PR stays as it is. The person closes it or sets `specs.delivery` back to `pr`.
