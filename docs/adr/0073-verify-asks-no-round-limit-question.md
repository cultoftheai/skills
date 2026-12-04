# 73. Verify asks no round-limit question

## Status

Accepted

## Context

The `spec` and `code` playbooks of `review` count earlier reviews and ask the person whether to review again when `review.max_rounds` is hit. Story #269 says the person picks no check, level or mode in `verify`. The round limit guards the fix loop, which `produce` and `autonomous` run.

## Decision

`verify` does not read `review.max_rounds` and asks no round-limit question. It runs the check that the head is missing. `autonomous` and the `answer_review.md` playbook of `produce` keep the round limit.

## Rejected alternatives

- Keep the question from `review`. It is a choice the story bars, and it would stop an unattended `autonomous` run in the middle of a check.
- Skip the check silently at the limit. The head would then stay unchecked with no reason given.

## Consequences

- A loop of fixes and checks ends where the fix rounds are counted, not in `verify`.
