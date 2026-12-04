# 110. At `full` the unattended run settles the `stop` rows of the local review

## Status

Accepted. Amends ADR 108 for the local review, and ADR 54 at `full` only: the run settles the `stop` rows in place of the person.

## Context

The local review of `produce` marks a finding `stop` when its fix needs a decision that the spec does not cover. A fix check also adds a new finding as a `stop` row. A `stop` row is not a question, so the `## Answers at full` table of ADR 108 did not cover it. On scratch task #2, a `full` run stopped on such a row (`--format ""` exits 0), and every later run stopped at the same place until a person settled the row.

## Decision

`produce/references/unattended.md` gets one `## Answers at full` row for a `stop` row of the local review: at step 4, a row that step 8 adds, or a `stopped` file that step 1 finds not settled. The subagent settles the row as a person does. The Decision becomes `fix`, with the smallest change that meets the acceptance criteria, or `skip` when no criterion needs the fix. The decision is written under `## Assumptions` of the spec or the task issue, and of the report. Then the local review goes on from step 5 at step 4, else from step 7. A fix that would change the data model or a public contract beyond the spec keeps `stop`, and the run stops with the row. The Finding cell of each settled row gets `(settled at full, round <n>)`. All rows settled in one pass share one round. At step 1, a file that still has a `fix` row that is `not fixed` or `partly fixed` stops as step 1 says. When `self-review.md` already has round `review.max_rounds`, a new `stop` row stops the run with "fix rounds used up". `references/local_review.md` does not change.

## Rejected alternatives

- Make `local_review.md` read the level and write no `stop` row at `full`. Every playbook that runs the local review then depends on the level, and `step` and `roles` could change by mistake.
- Let the unattended session settle `self-review.md` after the subagent stops, then run `produce` again. The session changes no file, and the next run would start one more subagent for the same review.
- Always `fix` a `stop` row. Some findings are outside every acceptance criterion, and a forced fix grows the change.
- Always `skip` a `stop` row. A real fault, such as the `--format ""` exit code, would reach the PR.
- Count the rounds in the outer run. The local review runs inside one subagent, so the outer run cannot see its rounds. The count in `self-review.md` also holds across runs.

## Consequences

- A `full` run can fix or skip a finding that the person would settle in another way. The spec, the issue and the report name each decision.
- A loop of new `stop` rows ends after `review.max_rounds` settle rounds.
- At `step` and `roles` a `stop` row still stops the run.
