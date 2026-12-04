# 95. Integration fixes of the produce states

## Status

Accepted

## Context

The integration check of epic #264 (PR #309) found three places where the merged `produce` text named a state that did not fit the story or could not move on.

- A spec path given as the target was always a ready spec. On a task with an open Spec PR that is not ready, `produce <task>` named `spec in review` and `produce <spec-path>` named `spec ready`. Story #265 criterion 2 says that a task, its spec path, its Spec PR and its Code PR name the same state.
- A `follow-up` reply had no marker. Row R4 of `references/pr_state.md` matched the thread on every run, and `answer_review.md` ran again with nothing new to do.
- With `specs.build_after` `merge`, a Spec PR waited for a GitHub approval. In a solo repository the author cannot give one.

## Decision

- A spec path given as the target is a ready spec only while the task has no open Spec PR. With an open Spec PR, the state comes from that PR. This narrows the readiness statement of ADR 91 and of DESIGN §8.13 (ADR 84). A hand-written file with no Spec PR is still ready.
- A `follow-up` reply starts with `<prefix> follow-up:`. R4, and the open-finding rule of a Spec PR, leave out a thread whose newest reply is `<prefix> declined:` or `<prefix> follow-up:`. This is a second new marker next to the docs-skip comment.
- In a solo repository, by the `approval` gate of `references/gates.md`, a Spec PR with `specs.build_after` `merge` goes to `merge.md`. That playbook takes the approval in chat and the typed `merge`, as R11 does for a Code PR.

## Rejected alternatives

- Let a spec path always win over an open Spec PR. Then the spec review and the merge wait could be skipped by typing the path.
- Resolve a follow-up thread instead of marking it. With `review.resolve` `reviewer`, `produce` must not resolve threads.
- Keep asking for a GitHub approval in a solo repository. The run would stop there for good.

## Consequences

- `produce <spec-path>` and `produce <task>` name the same state while a Spec PR is open.
- A follow-up thread stays unresolved but no longer counts as an open finding.
- A solo maintainer with `specs.build_after` `merge` merges the Spec PR through `merge.md`. No gate is skipped.
