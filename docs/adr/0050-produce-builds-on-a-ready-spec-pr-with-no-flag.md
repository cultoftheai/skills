# 50. produce builds on a ready Spec PR with no flag

## Status

Accepted

## Context

ADR 31 gave `implement-spec` the flag `--spec-pr` to build on an open Spec PR. Story #267 asks that the person names no other skill and types no `--spec-pr`. `produce` already decides when an open Spec PR is ready (`specs.build_after`, ADR 46 and DESIGN §2).

## Decision

`playbooks/implement_spec.md` builds on any ready spec. When the ready spec is on an open Spec PR, step 1 merges its head branch into the task branch with `git merge --no-edit`. A spec delivered direct on `spec/<task>-*` is merged the same way. The report says to merge the Spec PR before the Code PR.

## Rejected alternatives

- Keep the flag. Story #267 forbids it, and the state already says if the Spec PR is ready.
- Copy the spec file into a new commit on the task branch. The same file would then come from two commits, and the merge of the Spec PR would conflict with the Code PR.

## Consequences

- ADR 31 holds only for `implement-spec`, until #272 removes it.
- The Code PR holds the spec commit until the Spec PR merges.
