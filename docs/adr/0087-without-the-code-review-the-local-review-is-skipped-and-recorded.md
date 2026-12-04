# 87. Without the code review the local review is skipped and recorded

## Status

Accepted

## Context

The local review of `produce` runs `verify <task> --local` (ADR 51). With `code` off, `verify` names no V5 or V6 (ADR 86), so that call would find nothing to check. The task is proven only when `self-review.md` passed for the head (ADR 52), and the PR body says "Local review: ran before QA." only when it passed.

## Decision

Without `code` in `review.checks`, `references/local_review.md` starts no review and no verify. It writes `self-review.md` with no row, the head as `Reviewed`, `Verified: no` and `Status: skipped`. `implement_spec.md` and `prove_branch.md` take `passed`, or `skipped` while `code` is not in `review.checks`, as a local review that counts.

## Rejected alternatives

- Call `verify --local` anyway and treat `all checked` as no finding. The file would say `passed`, and the PR body would claim a review that never ran.
- Drop `self-review.md` from the proven rule when `code` is off. Two proven rules are harder to read than one more status value.
- Keep the local review on when the code review is off. The team chose no code review; a hidden one costs subagents it did not ask for.

## Consequences

- The PR body leaves out the local review line, because the `Status` is not `passed`.
- Local QA still runs, and Official QA still runs on the PR.
