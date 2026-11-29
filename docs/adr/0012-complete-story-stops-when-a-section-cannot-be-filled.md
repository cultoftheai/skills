# 12. Complete a story stops when a section cannot be filled

## Status

Accepted

## Context

The `complete_story` playbook of `plan-work` rewrites a story in place from the story template. Step 4 fills every section (Problem, Who it is for, Outcome, Acceptance criteria and Out of scope) and leaves no `<...>` placeholder. Each section has its own sources: a missing Outcome comes from the Problem and the parent epic, and a missing Problem, Who it is for or Out of scope comes from the story, its comments, its epic and the answers. Step 3 asks only questions that change a criterion or the out-of-scope list (ADR 11).

## Decision

Step 5 stops the run when no acceptance criterion can be written as observable behaviour, or when another section cannot be filled from the sources that step 4 gives for that section. The run changes nothing on the tracker, says what is missing and names the next step: add what is missing to the story, then run `plan-work` on it again.

## Rejected alternatives

- Ask a question about the section that cannot be filled. Step 3 allows only questions that change a criterion or the out-of-scope list.
- Write the story with that section empty or with a placeholder. Every section must be filled, so the story would not be complete.

## Consequences

- A vague story, such as one whose only Problem is "make billing better", is left unchanged until a person adds to it.
- The tracker changes only when every section can be filled and the person approves the draft.
