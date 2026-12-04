# Spec: Settle local review `stop` rows at `autonomy.level` full

Task: #324. Story: #317.
Shared contract: the autonomy contract of story #317 (§2: at `full` each question gets the smallest choice that meets the acceptance criteria). Found on scratch task #2: a fix check added a `stop` row and the `full` run stopped. Written against `main` at 8a305c0.

## Data shape
- A `stop` row: a row of `self-review.md` with the Decision `stop`. It comes from step 4 of `references/local_review.md`, from a row that step 8 adds, or from a `stopped` file that step 1 finds not settled.
- At `full`, the subagent settles each `stop` row as a person does: the Decision becomes `fix`, with the smallest change that meets the acceptance criteria, or `skip` when no criterion needs the fix. It adds `(settled at full, round <n>)` to the Finding cell; all rows of one pass share `<n>`. Then the local review goes on from step 5 at step 4, else from step 7, as from a file that a person settled.
- Each decision is written under `## Assumptions` of the spec or of the task issue, and under `## Assumptions` of the report, as `## Answers at full` says.
- A fix that changes the data model or a public contract beyond the spec keeps `stop`. The run stops with "settle needs a change beyond the spec: row <n>".
- Round limit: `<n>` counts the settle rounds in `self-review.md`. When `review.max_rounds` (fallback 2) rounds are there and a new `stop` row comes, the row keeps `stop` and the run stops with "fix rounds used up".

## Seam
- `skills/sdlc/produce/references/unattended.md` only: one row in `## Answers at full` and one hard stop. `references/local_review.md` and the playbooks do not change; at `step` and `roles` the `## Answers` row still stops on a `stop` row. The repo has no test runner (`TESTING.md`); file checks and desk runs hold it.

## Files
- `skills/sdlc/produce/references/unattended.md`.
- `docs/adr/0110-at-full-the-unattended-run-settles-the-stop-rows-of-the-local-review.md`.

## Test plan
- AC1: the new `## Answers at full` row covers the `stop` row of step 4, of step 8 and of step 1, gives `fix` or `skip`, writes the decision down and goes on from step 5 or step 7.
- AC2: the same row keeps `stop` for a change to the data model or a public contract beyond the spec; `## Hard stops` names it with the row.
- AC3: `git diff origin/main` adds only a `## Answers at full` row, a `full` hard stop and the round line; `## Answers` and the `step`, `roles` stops do not change.
- AC4: the row counts settle rounds in `self-review.md` and stops with "fix rounds used up" past `review.max_rounds`; the `Fix rounds used up` hard stop names it.
- Lint of `create-skill` on `produce`, every named path exists, `claude plugin validate skills/sdlc`, desk run on the scratch #2 log and on an issue of this repo.

## Assumptions
- A `fix` row that is `not fixed` or `partly fixed` after a verify still stops at every level. The issue names only `stop` rows.
- The round count lives in `self-review.md`, so it holds across runs. The subagent that runs the local review cannot see the fix rounds of the outer run.

## Open questions
- None.
