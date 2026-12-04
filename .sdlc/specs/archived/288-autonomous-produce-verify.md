# Spec: Deliver a task, a story, a spec or a PR unattended through `produce` and `verify`

Task: #288. Story: #271. Epic: #264.
Shared design: `.sdlc/task/264/DESIGN.md` §5, §6, §7. Written against `main` at ee93876. The states of `produce/SKILL.md` step 3 and `produce/references/pr_state.md`, and the checks of `verify/references/checks.md`, win over the DESIGN tables.

## Data shape
- Arg `target` [Must]: a task, a story, a spec path or an open PR. `argument-hint` `"<task|story|spec-path|pr>"`. No flag.
- `<ptarget>`, the target of every `produce` run: the spec path when the run started on one, else the task. A Spec PR or a Code PR target gives its task. A Code PR that closes no task, more than one, or has another author stops the run (as today).
- The run log, one entry per point: the state that `produce` steps 2 and 3 name for `<ptarget>` (read only), the check that `verify/references/checks.md` names for the PR of the row when the row is a verify step or R10 to R12, and what ran: a `produce` playbook, a `verify` check, a wait, a stop or merge-ready.
- By state: a playbook row → one fresh subagent runs `/sdlc:produce <ptarget>`; a verify row → one runs `/sdlc:verify <pr>`; `checks running` → `gh pr checks --watch`; `spec PR to merge`, `waits for approval`, `merge-ready` → merge-ready once `verify` names `all checked`, else that check runs; `not planned`, a person step, and the build-after-merge rows of `spec in review` → stop; `story with tasks` → the task loop of today.
- `step_brief.md` gets the expected state or check. The reply ends with `result`, `state` or `check`, `ran`, `prs`, `stop` and `## Assumptions`. Another state or check named stops with "state mismatch".
- Guards: the same state and the same playbook or check as the last done step stops with "no progress". `answer_review.md` on open findings (R4, or the finding row of `spec in review`) and `repair.md` (R7) each run at most `review.max_rounds` times per task, then "fix rounds used up" or "repair rounds used up".

## Seam
- `skills/sdlc/autonomous/SKILL.md` only reads `../produce/SKILL.md`, `../produce/references/pr_state.md` and `../verify/references/checks.md`, as ADR 37 reads `plan-work`. No other skill changes. The repo has no test runner (`TESTING.md`); file checks and desk runs hold it.

## Files
- `skills/sdlc/autonomous/SKILL.md` - rewritten on the loop above.
- `skills/sdlc/autonomous/references/step_brief.md` - one brief for a `produce` or a `verify` run.
- `skills/sdlc/autonomous/references/unattended.md` - rows for the questions of the `produce` playbooks.
- `skills/sdlc/autonomous/references/pr_point.md`, `fix_brief.md` - deleted.
- `README.md` - the `autonomous` row. `docs/adr/0089`–`0091`.

## Test plan
- AC1: on a spec path, `<ptarget>` stays the path, so `produce` names `spec ready` and goes on to a merge-ready PR; every question has a row in `unattended.md`.
- AC2: task, story (task loop, blocked tasks skipped) and PR targets end at R10 to R12 with `all checked`.
- AC3: `not planned` stops with "plan and approve it with `plan-work` first" before any subagent.
- AC4: the report lists each state, check and playbook in order; the brief makes the subagent stop on a mismatch.
- AC5: each playbook and check runs in one fresh subagent; the report gives its `result`.
- AC6: a failed check (R4, R7, a spec finding) runs `answer_review.md` or `repair.md`, then the check again, at most `review.max_rounds` times.
- AC7: `unattended.md` rows for `write_spec.md`, `implement_spec.md`, the local review, `answer_review.md` and `merge.md`; a stop names its cause and target.
- AC8: merge-ready only at R10 to R12 with `verify` at `all checked` for the head.
- AC9: rules and brief forbid approval, `[approval]`, `merge.md` and merge; the report says the approval and the typed `merge` are left to the person.
- Lint of `create-skill`, every named path exists, `claude plugin validate skills/sdlc`, `rg -- '--auto'` adds nothing.

## Assumptions
- The plan-work check comes from `produce` row 1 for every target, also a PR target (ADR 37 skipped it there): the task of an approved PR is planned, so nothing changes in practice.
- The `specs.delivery` override stays until #289 and also holds for the reads of the run.

## Open questions
- None.
