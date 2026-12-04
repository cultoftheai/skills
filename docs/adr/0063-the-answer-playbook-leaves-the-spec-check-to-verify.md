# 63. The answer playbook leaves the spec check to verify

## Status

Accepted

## Context

On a Spec PR, the `feedback` playbook ran `review <spec-path> --local` after it changed the spec. DESIGN §8.3 says that `produce` never runs `verify`. A spec fix moves the head of the Spec PR, so no `<prefix> [spec]` review counts for it.

## Decision

On a Spec PR, `answer_review.md` runs no QA of the app and no local spec review. It pushes the fix and replies. The next run of `produce` names `/sdlc:verify <spr>` for the new head, when `spec` is in `review.checks`.

## Rejected alternatives

- Run the spec review from the playbook. `produce` would then run `verify`, against DESIGN §8.3, and the review would post nothing that the state can read.
- Copy the spec brief of `review` into `produce`. It would be a second spec review, apart from the one that `verify` owns.

## Consequences

- A spec fix is checked once, by `verify`, with a review that counts for its head.
- With `spec` not in `review.checks`, a spec fix is checked by no one before the person approves.
