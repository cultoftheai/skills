# 57. A fix in words finds its next state from the checked-out fix branch

## Status

Accepted

## Context

A fix has no issue, so `produce` cannot find its branch, its PR or its evidence through a task. `open_pr.md` (#278) opens a no-ticket PR from the branch that is checked out, with the work folder `<work.path>/fix/`, and left open how a fix reaches it. Rule 2 of `produce` runs at most one playbook in a run, and ADR 45 stores the state nowhere.

## Decision

On a fix in words, `produce` step 2 reads the checked-out branch: its name, its commits ahead of `origin/<default_branch>`, its PRs and the newest run of `<work.path>/fix/self-qa.md`. First match:

- A `fix/` branch with an open PR: that no-ticket PR is the target, and it takes row 4.
- A `fix/` branch with commits, no PR, and a `self-qa.md` pass that counts for its head, whose slug and commit subjects are the same edit: row 9 `proven`, which runs `open_pr.md`.
- Any other case: row 10 `fix to make`. On a `fix/` branch with commits and no PR, `make_fix.md` goes on from the local review.

So the next step after a proven fix is `/sdlc:produce "<edit>"` on the same branch.

## Rejected alternatives

- `make_fix.md` opens the PR itself. It would run two playbooks in one run, against Rule 2, and skip the stop where the person sees the proof.
- Match the words to an earlier fix. The words can differ from run to run; the checked-out branch does not.
- Store the edit and its branch in a file. ADR 45 keeps the state in git and on the tracker only.

## Consequences

- A fix is found only from the worktree where its branch is checked out.
- The row 4 PR states then run on the fix PR, with R6 skipped as for any no-ticket PR.
- A checked-out `fix/` branch that holds another edit is never resumed or opened: `make_fix.md` stops and names the branch. This guards against a mismatch; it does not find a fix by its words.
