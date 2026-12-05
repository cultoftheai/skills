# Spec: Run the spec review on its own and ask whether to build now after the Spec PR opens

Task: #339.
Builds on #337 (ADR 119). Written against `337-spec-pr-and-question-depth` at 642156d.

## Data shape
- New playbook `review_spec.md` of `produce`. It runs on the review row of `spec in review`: the open Spec PR `<spr>` has no `<prefix> [spec]` review whose commit is its head, and `spec` is in `review.checks`. `write_spec.md` runs it right after it opens the Spec PR, under the same condition.
- The review runs as `/sdlc:qa <spr>` in one fresh subagent. Its brief holds only the Spec PR number, the spec path and the head SHA. `produce` reports the verdict and the findings from its result.
- Verdict: `pass` when the new review has no `blocking` or `should-fix` finding. Else `findings`: the playbook reports them with no build choice, and gives `/sdlc:produce <task>` when the state row names a playbook, else the next step of the row.
- Build choice, only on a pass: **Build now** or **Later**.
  - Build now: `merge.md` on `<spr>` with its gates, the chat approval and the typed `merge`. After the merge, the state is read again, and on `spec ready` `implement_spec.md` runs, which creates the task branch from the updated `origin/<default_branch>`. A failed gate stops the run and names who can clear it. The next step is a bare `/sdlc:produce`.
  - Later: nothing more changes. The next step is `/sdlc:produce <task>`.
- `target` of `produce` becomes Optional. With no target, the run takes the target of the newest `produce` run in this conversation. A PR target stands for its task. With none, it asks for the target.
- `specs.build_after` stays. Build now always merges first. The key still decides what a later run, a new conversation or a later unattended run does with a reviewed open Spec PR.
- Rule 2 of `produce` gets one exception: `write_spec.md` may go on to `review_spec.md`, and Build now runs `merge.md` and then `implement_spec.md`, whether `review_spec.md` started from `write_spec.md` or from the `spec in review` row.
- Unattended: the loop runs the spec review as its qa step, or hands off to `qa` at `roles`. When the run opened the Spec PR, it then stops with "spec reviewed: Spec PR #<spr> left for review", whatever the verdict and `specs.build_after`. The stop ends the task, not the run of a story.

## Seam
- `skills/sdlc/produce`: SKILL.md (args, step 2, the sub-step row, rule 2), the new playbook, `write_spec.md` step 7, `merge.md` and `unattended.md`. The repo has no test runner (`TESTING.md`): file checks and a desk run hold it.

## Files
- `skills/sdlc/produce/playbooks/review_spec.md` - new.
- `skills/sdlc/produce/SKILL.md` - description, dependency, args, step 2, the sub-step row, rule 2.
- `skills/sdlc/produce/playbooks/write_spec.md` - step 7 goes on to `review_spec.md`; output.
- `skills/sdlc/produce/playbooks/merge.md` - the state line and the next step for Build now.
- `skills/sdlc/produce/references/unattended.md` - the review row runs as a qa step; a step 3 row and a hard stop end the task after the spec review of a Spec PR the run opened; answer rows for the review after `write_spec.md` and for the build choice.
- `skills/sdlc/setup/references/walkthrough.md` - `specs.build_after` names Build now.
- `docs/adr/0120-produce-runs-the-spec-review-and-asks-to-build-now-or-later.md`.
- `README.md` - the `produce` command, the `no spec` and `spec in review` rows, the `specs.build_after` row.

## Test plan
- AC1: the review row of `spec in review` names `review_spec.md`; `write_spec.md` step 7 runs it after the Spec PR opens.
- AC2: `review_spec.md` step 1 starts a fresh subagent whose brief holds only the Spec PR number, the spec path and the head SHA; step 2 reports the verdict and the findings from its result.
- AC3: step 2 on findings goes to the report with no build choice.
- AC4: step 3 asks Build now or Later only on a pass.
- AC5: steps 4 to 6 run `merge.md`, stop on a failed gate with who can clear it, then read the state and run `implement_spec.md`.
- AC6: Later gives `/sdlc:produce <task>` and changes nothing.
- AC7: SKILL.md args and step 2 take the target from the conversation, else ask; Build now gives a bare `/sdlc:produce`.
- AC8: `unattended.md` has the rows for the review and the build choice, and the `spec reviewed` stop in step 3 and in the hard stops.
- AC9: ADR 120 exists.
- `claude plugin validate skills/sdlc` and `skills/misc`, every named path exists, the lint of `create-skill` on `produce` and `setup`.

## Decisions
- Does Build now replace `specs.build_after`? - No. Build now always merges first, and the key decides what a later or unattended run does with a reviewed open Spec PR.
- Does the review run in the run that opens the Spec PR? - Yes, `write_spec.md` goes on to `review_spec.md`. The `spec in review` row still runs it for a head with no review.
- How does the review stay independent? - `produce` starts a fresh subagent that runs `/sdlc:qa <spr>`, with only the Spec PR number, the spec path and the head SHA. Rejected: run `qa` in the produce session, since the session that wrote the spec would then check and post the findings.
- What does the unattended loop do? - Its own qa step runs the spec review in a fresh subagent, or hands off to `qa` at `roles`. When the run opened the Spec PR, it then stops with the Spec PR open, whatever `specs.build_after` says. A subagent run of `write_spec.md` does not go on to `review_spec.md`, and the build choice is Later with no prompt. Rejected: go on after the review as `specs.build_after` says, since the issue asks the run to stop with the Spec PR open for review.
- Where is a bare `/sdlc:produce` suggested? - Only after Build now. Other next steps keep the target, since they may run in a new session.

## Assumptions
- A Spec PR with no `spec` in `review.checks` gets no automatic review and no build choice. It follows the rows of today.
- Build now in a team repository with no approval stops at the `approval` gate of `merge.md`, which names who can clear it.

## Open questions
- None.
