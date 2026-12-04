# 75. Verify checks only the fixes and leaves self-review.md to the caller

## Status

Accepted

## Context

`review --verify` checks that earlier findings were fixed, on a PR or with `--local`. The person picks it. In `verify`, `references/checks.md` names the fix check (V2) when each commit after the newest full review is named in a fix reply, and the local fix check (V5) when `self-review.md` has a `fix` row with a Fix SHA and an empty Verify. `verify` never writes a file in the repository.

## Decision

The `recheck.md` playbook runs both checks with `references/verify_brief.md`, copied from `review`. On a PR it checks only the threads with a fix, replies `<review.prefix> [verify] <result>: <path>:<line>` in each, and posts one review whose body starts with `<review.prefix> [verify] pass` or `fail`. With `--local` it checks only the `fix` rows with a Fix SHA and an empty Verify, posts nothing, and gives the results file to the caller. The caller, the local review of `produce`, writes the Verify column.

## Rejected alternatives

- Check every `fix` row, as `review --local --verify` does. Rows that already have a Verify result were checked in an earlier round, and V5 would not name the check for them.
- Let `verify` write the Verify column of `self-review.md`. It breaks the rule that `verify` writes no file, and `produce` already owns that file.

## Consequences

- A local round needs the caller to record the results, or V5 names the same check again.
- A review fix that changes the code beyond its finding is checked only on the lines that a fix commit changed.
