# 89. Autonomous runs the playbook or check that produce and verify name

## Status

Accepted. Supersedes the start-step table of ADR 34 and the repair brief of ADR 35.

## Context

`/sdlc:autonomous` kept its own step list, its own PR table in `references/pr_point.md` and its own fix and repair briefs. `produce` now names the state of a task, a spec or a PR, and `verify` names the check that a head still needs (ADR 44, ADR 47, ADR 71). Story #271 asks that `autonomous` reads those states and runs their playbooks, so the two copies cannot drift.

## Decision

Before each step, `autonomous` reads the state of the task as steps 2 and 3 of `produce` say, and, for a verify row or the merge rows, the check of `verify/references/checks.md`. It reads them only, as ADR 37 reads `plan-work`. A row with a `produce` playbook runs `/sdlc:produce <target>` in one fresh subagent. A verify row runs `/sdlc:verify <pr>` in one. `checks running` waits with `gh pr checks --watch`. A person step stops the run. `spec PR to merge`, `waits for approval` and `merge-ready` end the task as merge-ready once `verify` names `all checked` for the Code PR, else that check runs first. Then the run reads the state again. `pr_point.md` and `fix_brief.md` are deleted.

## Rejected alternatives

- Keep the own step list and `pr_point.md`. Two copies of the PR states would drift, and a person at the keyboard would see other states than a headless run.
- One subagent that runs `produce` again and again up to merge-ready. Its context would carry from one playbook to the next, and the build would review itself.
- Run the playbook files in the subagent in place of `/sdlc:produce`. The subagent would skip the state that `produce` names, so the run could not check it.
- Read only the `produce` state for merge-ready. A docs commit moves the head, and `verify` can still name a check for the new head that `produce` does not ask for.

## Consequences

- `produce` and `verify` are [Must] dependencies of `autonomous`. A new state or check changes what the run does with no change here.
- The plan-work check now comes from row 1 of `produce` for every target, also a PR target, where ADR 37 skipped it. The task of an approved PR is planned, so the run acts the same.
- The run never starts `merge.md`, not even for a Spec PR. The report says to merge an open Spec PR before the Code PR.
