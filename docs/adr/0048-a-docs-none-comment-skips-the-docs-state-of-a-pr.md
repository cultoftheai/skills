# 48. A docs none comment skips the docs state of a PR

## Status

Accepted

## Context

ADR 34 reads the docs point from a commit with the trailer `SDLC-Docs-Only: true`. A `document` run that finds nothing to document leaves no such commit, so the next run asks for docs again. Story #268 asks that it does not ask again. Some teams also want no docs step before merge.

## Decision

The PR state `not documented` matches when `docs.before_merge` is true (the default) and the PR has no docs commit and no PR comment that starts with `<prefix> [docs] none:`. A no-ticket PR never matches it. `produce` only reads the comment; the document step writes it.

## Rejected alternatives

- An empty commit with the trailer. It moves the head, runs CI again and can make the Official QA count for an older commit.
- A label on the PR. A person can change it by hand, and ADR 45 keeps the state out of labels.
- A file in the work folder. It stays on one machine and goes stale.

## Consequences

- A docs skip costs one PR comment, with its reason in plain view.
- ADR 34 still holds for `autonomous` until #288.
