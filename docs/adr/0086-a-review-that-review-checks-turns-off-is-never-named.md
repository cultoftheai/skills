# 86. A review that review.checks turns off is never named

## Status

Accepted

## Context

Story #270 lets a team choose which reviews run. Setup writes `review.checks`, a subset of `["spec","code"]` (ADR 80). `verify` names each check of the head as `done` or `missing` and runs the first missing one (ADR 71). `produce` names a PR state for each review step. Issue #287 asks that a review turned off is not named as unchecked, is not run, and that `produce` names no step that waits for it.

## Decision

`verify` reads `review.checks` with the fallback `["spec","code"]`. In `verify/references/checks.md`, a turned-off check is left out of the list of the target and its row is skipped:

- Without `spec`, V1 is skipped on a Spec PR and on an issue. A `.md` path typed as the target still gets V1, because the person asked for it by hand.
- Without `code`, V2, V3, V5 and V6 are skipped. V4 Official QA always stays. Without `code`, V4 runs with no code review, which amends ADR 77.

`produce/references/pr_state.md` skips R2 to R5 without `code`. R1 stays, since a thread to answer comes from a person. The order of the rows does not change.

## Rejected alternatives

- List a turned-off check as `skipped`. The person would still read it as a step of the path, and the story asks that it is not named.
- Skip V1 on a spec path too. Then `verify <spec-path>` would do nothing, though the person asked for that check.
- Let `review.checks` turn off Official QA. ADR 81 keeps Official QA on every path.

## Consequences

- With `review.checks` `[]`, a Code PR goes from its checks straight to Official QA and the merge gates.
- The merge gates do not change: they never required a review comment of the bot.
