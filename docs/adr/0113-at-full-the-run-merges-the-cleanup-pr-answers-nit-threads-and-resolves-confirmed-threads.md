# 113. At `full` the run merges the cleanup PR, answers nit threads and resolves confirmed threads

## Status

Accepted. Amends ADR 107 and ADR 108 at `full` only, and ADR 95 at `full` only: with `review.resolve` `reviewer`, a `full` run resolves the threads that a fix check confirmed.

## Context

The first `full` run on scratch task #2 merged Code PR #7 but left four gaps. Cleanup PR #8, which archives the spec, stayed open. The nit thread on `greet.sh:3` got no reply: `answer_review.md` keeps only threads with `needs_reply` and `blocking` or `should-fix` finding threads, and the run posts the findings as the `gh` user. Three threads stayed unresolved, because `review.resolve` was `reviewer` and no person reviews at `full`. The PR body left out "Local review: ran before QA.", because `references/evidence.md` read only the `Reviewed` commit, and the fix of the local review came after it.

## Decision

`produce/references/unattended.md` gets three `## Answers at full` rows and one hard stop. After `merge.md` merges a Code PR, its subagent merges each cleanup PR of step 6: after the full guard, when the `gh` user wrote it, each file is under `<specs.path>/` or `<task.path>/`, and its checks pass. It posts the `[approval]` comment first. Else the run stops with "cleanup PR #<n> not merged: <cause>". At step 2 of `answer_review.md`, the run also keeps each nit thread with no reply. It fixes the nit when the fix stays inside the files of the PR, else it declines it with a reply. Before `not documented` and every later state up to the merge, a finding thread of any severity with no reply makes the run take one `answer_review.md` step, on the Code PR or the Spec PR. It is no fix round, so a nit after the last fix round does not stop the run, and a review with only nits gets replies too. Before it merges a cleanup PR, the run waits up to 2 minutes for checks to be reported. With `review.resolve` `reviewer`, step 3 of `merge.md` first resolves each thread whose newest `[verify]` reply is `fixed`, for the reviewer. `qa` still resolves nothing. `references/evidence.md` counts the `Verified` commit of `self-review.md`, its `Reviewed` commit when `Verified` is `no`, as `prove_branch.md` already does, and the `local review` check of `qa/references/checks.md` reads the same commit. This last change holds at every level.

## Rejected alternatives

- Leave the cleanup PR to the person. A `full` run then never ends with the spec archived, and the person must still merge one PR.
- Run `merge.md` again on the cleanup PR. Its gates need an Official QA comment and run on a Code PR, and a cleanup PR has no task state.
- Change `references/pr_state.md` so that a nit thread is a finding thread at every level. `step` and `roles` would then start `answer_review.md` on nits that the person chose to leave.
- Always fix a nit. A fix outside the files of the PR grows the change.
- Resolve the threads in `qa`. `qa` advises only and changes nothing on a PR but its own review or comment.
- Resolve the threads in `answer_review.md`. It runs before the fix check, so no `[verify]` reply confirms a fix yet.
- Set `review.resolve` to `author` for a `full` run. The run then resolves a thread at its own fix reply, before any check.

## Consequences

- A `full` run ends with the cleanup PR merged, every finding thread answered, and each confirmed thread resolved.
- The fix check of `qa` does not check a nit fix.
- At `step` and `roles` the cleanup PR, the nit threads and the resolve stay with the person.
