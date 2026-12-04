# 54. A settled self-review.md carries the person's decisions into the next run

## Status

Accepted

## Context

The local review stops when a finding needs a decision that the spec does not cover, or when a fix is not verified. Story #267 asks that the person settles the open findings, runs `produce` again, and that run goes on with those decisions and starts no new review. `implement-spec` did this with its "Settled?" step. #275 left it out of `produce`'s `references/local_review.md`, for this task to add.

## Decision

`references/local_review.md` gets step 1 **Settled?** back. A `stopped` `self-review.md` is settled when its `Reviewed` commit is an ancestor of HEAD, no row has the Decision `stop`, and no `fix` row is `not fixed` or `partly fixed`. The run then goes to the Fix step with those rows. A `stopped` file that is not settled stops the run again and names the rows to settle. A `stopped` file whose `Reviewed` commit is not an ancestor of HEAD, after a rebase or a reset, was written for another history: the run stops and says to delete it, since no edit of its rows can settle it. The verify runs only when a `fix` row has a `Fix` SHA and an empty `Verify`. The person settles by editing the Decision column, as the settle paragraph says, and deletes the file to start over.

## Rejected alternatives

- Start a new review on every run. The person's decisions would be lost, which the story forbids.
- Ask for the decisions in chat. A run after a stop is a new run; the file is the only place the decisions live, and ADR 45 stores no state elsewhere.
- Start a new review on a `stopped` file that is not settled, as `implement-spec` did. It drops the open decisions without a word.
- Run the verify whenever a `fix` row exists. When every `fix` row is already verified, `verify --local` reads no row to check and runs a full review (V6).

## Consequences

- Both `implement_spec.md` and `prove_branch.md` get the settle path, since they share the reference.
- A person who wants a fresh review deletes `self-review.md`.
- A settled run checks only the fix commits (ADR 75). A code commit that the person adds while settling is not reviewed, so the settle text says to make none, or to delete the file after one.
