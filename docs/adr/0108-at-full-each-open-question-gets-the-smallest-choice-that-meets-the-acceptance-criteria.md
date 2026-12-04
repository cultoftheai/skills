# 108. At `full` each open question gets the smallest choice that meets the acceptance criteria

## Status

Accepted.

## Context

At `step`, an unattended run stops at each question that its `## Answers` table does not answer, such as a choice the spec does not cover or a `needs-you` review thread. A `full` run must reach a merged PR, so it cannot stop there. The person must still see each choice the run made.

## Decision

Each `references/unattended.md` of `plan-work`, `produce` and `verify` gets a `## Answers at full` table after `## Answers`. At `full` its row wins for the same point, and its last row takes the place of the last row of `## Answers`: take the smallest choice that meets the acceptance criteria, write it down, and go on. `plan-work` writes it under `## Assumptions` of the issue body. `produce` writes it under `## Assumptions` of the spec when the step writes the spec, else of the task issue body. `verify` writes it in the review or comment that the check posts. Each decision is also a line under `## Assumptions` of the report. `## Hard stops` gets a `Levels` column: the open and unanswered question stops hold at `step` and `roles` only. Tracker errors, state mismatch, no progress and the round limits stop at every level. In `plan-work`, Duplicate, Criteria missing and Invalid shape also stop at every level. In `produce`, a finding only in a review body has no thread, so at `full` it gets a row of its own: `answer_review.md` fixes it, and a PR comment `<prefix> fixed in <sha>` quotes it.

## Rejected alternatives

- A `Level` column in `## Answers`. It changes every row of today, and the `step` rows are harder to read.
- Ask the question in an issue comment and wait. The run then has a person in the loop, which `full` removes.
- Take the option that the playbook recommends with no record. The person cannot review or undo a choice they cannot see.
- Decide on a duplicate or an invalid shape. They are results of a playbook, not questions, and a fix would change issues that the run did not write.

## Consequences

- A `full` run can make a choice the person would not make. The spec, the issue and the report name it.
- At `step` and `roles` the answers and stops are those of today.
