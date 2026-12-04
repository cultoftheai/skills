# 45. Produce reads the state on every run and stores none

## Status

Accepted

## Context

The state of a task changes outside `produce`: a person pushes a commit, merges a Spec PR or approves a PR. Story #265 asks that the next run then names the new state, and leaves out any state file, label or tracker stage.

## Decision

`produce` reads the state from the tracker, the PRs, the branches and the local evidence on every run. It writes the state nowhere. The local proof is the `self-qa.md` run that counts for the head of the task branch, found through `git worktree list`, by the rule of `open-pr` step 3.

## Rejected alternatives

- A state file in the work folder. It goes stale after any change made outside `produce`.
- A label or a tracker stage. It needs a write on every step, and a person can change it by hand.

## Consequences

- Each run costs a few `gh` and `git` reads.
- The local evidence stays on the machine. On another machine the branch reads as `built`, so it is proven again. That is safe, only slower.
