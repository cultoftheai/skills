# 69. Produce merges a Spec PR with the same merge playbook

## Status

Accepted

## Context

`produce` names a merge step for an open Spec PR in two places: R10 `spec PR to merge`, before the Code PR merges, and the merge row of `spec in review` with `specs.build_after` `merge`. Story #268 asks that a Spec PR goes through the answer and merge steps with no QA of the app, and that the document step never runs on it. Today `merge-pr` merges both kinds of PR with the same gates.

## Decision

The Spec PR uses `playbooks/merge.md`, the same as a Code PR, with the same four gates, the same approval and the same typed `merge`. The `qa` gate passes a PR whose files are all under `<specs.path>/`, so no app QA runs. `after_merge.md` opens no cleanup PR for it, because it changes no file outside `<specs.path>/`. `pr_state.md` gives a Spec PR only R1 and R10, so the document step never runs on it.

## Rejected alternatives

- A separate playbook for the Spec PR. It would copy the gates and the merge steps, and the two could drift apart.
- Merge the Spec PR with no approval, because it holds only a spec. No run of `produce` merges without a person (ADR 81).
- Leave the Spec PR to `merge-pr`. #272 deletes that skill.

## Consequences

- A Spec PR waits for the same approval and typed `merge` as a Code PR.
- The next step after a Spec PR merge is `/sdlc:produce <task>`.
