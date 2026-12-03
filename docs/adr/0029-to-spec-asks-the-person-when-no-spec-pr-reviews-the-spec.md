# 29. to-spec asks the person when no Spec PR reviews the spec

## Status

Accepted

## Context

`to-spec` step 7 skipped its approval stop when `spec.review` was `pr`, because a Spec PR would review the spec. With `specs.delivery` set to `direct`, step 8 commits the spec and opens no Spec PR. So the spec got no review from a person or on a PR.

## Decision

In `to-spec` step 7, a Spec PR reviews the spec only when `spec.review` is `pr` and `specs.delivery` is `pr`. In every other case, step 7 shows the spec to the person before delivery, as for `manual`. With `--auto`, it runs the agent spec review instead, as it does for `manual`. `setup` still accepts `spec.review: pr` with `specs.delivery: direct`.

## Rejected alternatives

- Make `setup` reject the pair. Setup checks each key against its own list of values and has no rule for a pair of keys. A pair rule would also need setup to ask an existing pair again. The `to-spec` change also covers a settings file that setup never checks again.

## Consequences

- With `spec.review: pr` and `specs.delivery: direct`, `to-spec` stops for the person's approval.
- The setup walkthrough still describes `pr` as review on the Spec PR. It does not say that direct delivery makes `to-spec` ask the person.
- Until `--auto` is removed, `to-spec --auto` with the pair gets only the agent spec review.
