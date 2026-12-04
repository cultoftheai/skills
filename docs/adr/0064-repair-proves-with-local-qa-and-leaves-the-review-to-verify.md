# 64. Repair proves with local QA and leaves the review to verify

## Status

Accepted

## Context

The repair brief of `autonomous` fixes each failed check and each failed check of a failed Official QA, runs local QA until it passes, and pushes. Story #268 asks the same of `produce`. A repair adds code commits that no review has seen.

## Decision

`playbooks/repair.md` makes one commit for each failure, runs `references/local_qa.md` until it passes, and pushes. It runs a cancelled GitHub Actions check again and changes nothing for it. When only cancelled checks failed, it pushes nothing. It runs no local review. The new commits are named in no fix reply, so the next run of `produce` names R2 `not reviewed`, and `verify` reviews them.

## Rejected alternatives

- Run `references/local_review.md` before the push. The code review of R2 runs anyway, so the change would be reviewed twice.
- Stop on a cancelled check. A cancel is mostly a runner or a newer push, and a new run settles it with no change.
- Stop and ask on a failed Official QA. The QA comment names the failed checks, and story #268 asks for the same repair step.

## Consequences

- A repair moves the PR back to the code review, so no unreviewed commit reaches merge-ready.
- A cancelled check that is not a GitHub Actions run stops the playbook, and the person runs it again.
