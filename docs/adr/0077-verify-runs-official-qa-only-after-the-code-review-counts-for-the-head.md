# 77. Verify runs Official QA only after the code review counts for the head

## Status

Accepted, amended by ADR 0086

## Context

Story #269 puts Official QA in `verify` next to the spec review, the code review and the fix check. `verify` runs one check in a run, the first one missing for the head (ADR 71). A QA run is the slowest check: it starts the real app. A code review often ends in fix commits, and a fix commit moves the head, so a QA result from before the fixes no longer counts.

## Decision

In `skills/sdlc/verify/references/checks.md`, V4 `official QA` comes after V2 `fix check` and V3 `code review`. `verify` names Official QA only on a Code PR whose newest full review counts for the head and whose fix replies are checked. `skills/sdlc/verify/playbooks/official_qa.md` then checks each acceptance criterion on a clean checkout of the head, from one fresh subagent, and posts one comment `<review.prefix> [qa] pass` or `fail` with a `Commit:` line.

## Rejected alternatives

- Run QA before the code review. Each fix after the review would ask for QA again.
- Run QA and the code review in the same run. It breaks the one-check rule of ADR 71, and a failed review makes the QA run wasted.

## Consequences

- A Code PR gets at most one QA run per head whose code review counts for it, unless only docs or spec commits follow it.
- A Spec PR never gets Official QA.
