# 74. Verify starts one reviewer per axis with no level

## Status

Accepted

## Context

The `code` playbook of `review` has a `--level` flag. At `high`, the default on a PR, one reviewer checks the `criteria` and `guide` axes. At `ultra`, and always with `--local`, three reviewers check one axis each. One brief lists the axes. Story #269 says the person picks no check, level or mode in `verify`, and #283 asks for one reviewer per axis at the same time.

## Decision

The `code_review.md` playbook of `verify` has no level. It starts one fresh reviewer for each of `criteria`, `guide` and `consistency`, all in one message, on a PR and with `--local`. An axis with nothing to check does not start: `criteria` when the change has no task, `guide` when `guides.code_review` is null. The review and the report name each axis that did not start. The brief is split: `references/reviewer_brief.md` holds the common part, and `playbooks/code_review/<axis>.md` holds the part of one axis. A reviewer gets the issue or the guide path only when its axis reads it. Each finding is posted as `<review.prefix> [<axis>] <severity>:`.

## Rejected alternatives

- Keep `high` as the default on a PR. It is a level the person would have to pick to get `consistency`, which the story rules out.
- One reviewer for all three axes. It is cheaper, but the axes compete for the attention of one context, and a finding is harder to trace to its axis.
- Keep one brief with an axes list. Each reviewer would carry the text of the axes it does not check.

## Consequences

- Each code review costs up to three subagents, as `review --level ultra` does today.
- `consistency` always starts, so a code review always posts a review on a PR.
