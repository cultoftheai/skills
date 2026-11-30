# 19. Review selects feedback on the gh user's own PR with a thread to answer

## Status

Accepted

## Context

`review` selects a playbook for the target. The `feedback` playbook answers review threads, commits and pushes. A thread needs an answer when its last comment is not from the `gh` user (`needs_reply` in `references/threads.md`). A reviewer whose own thread the PR author answered also sees `needs_reply` true on that PR.

## Decision

Row 1 of the playbook table is `feedback`. It matches when `--local` and `--verify` are absent, the target is a PR, a thread has `needs_reply` true, and the `gh` user (`gh api user --jq .login`) is the PR author. The `spec` and `code` rows keep their tests as rows 2 and 3.

## Rejected alternatives

- No author test. A reviewer would enter `feedback` and commit to the author's branch.
- Select by who opened the thread. A reviewer would enter `feedback` on a PR where another reviewer's thread waits for the author.
- Put the row after `code`. It could never match, as `code` matches every PR.

## Consequences

- On a PR whose author is not the `gh` user, plain `review <pr>` runs `code` or `spec`. Such an account answers threads with `--playbook feedback` (ADR 0020).
- On a PR with no thread to answer, plain `review <pr>` posts a review.
- With one GitHub account, threads that `review` posts never have `needs_reply` true, so they are answered by hand.
