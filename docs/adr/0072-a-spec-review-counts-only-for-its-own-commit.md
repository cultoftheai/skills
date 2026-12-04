# 72. A spec review counts only for its own commit

## Status

Accepted

## Context

`verify` must tell if the head of a Spec PR has its spec review. Code and QA checks let docs and spec commits after them pass (the QA-for-head rule of `merge-pr`). On a Spec PR every commit is a spec commit, so that rule would let an old review count for a changed spec. A spec path given by hand has no PR to hold a review.

## Decision

A `<review.prefix> [spec]` review counts only for the head that is its `commit_id`. A Spec PR whose head has no such review gets the spec check. A spec path always gets the spec check, and the check posts nothing for it. An issue target takes its open Code PR, else its open Spec PR, else its spec, which is then checked as a spec path.

## Rejected alternatives

- Let spec commits after a `[spec]` review keep it valid. Every Spec PR commit is a spec commit, so no change would ever be checked again.
- Record a local spec check in the work folder. The check is cheap, posts nothing and changes nothing, so running it again costs little.

## Consequences

- Each push to a Spec PR asks for a new spec review.
- A spec path never reaches `all checked`.
