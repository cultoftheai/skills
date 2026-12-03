# 35. Autonomous repairs failed checks and a failed Official QA

## Status

Accepted. Supersedes the last sentence of the Decision of ADR 32 and its third rejected alternative.

## Context

ADR 32 stopped the run on a failed check or a failed Official QA, and left a fix to #212. A PR that has reached that point must still end merge-ready.

## Decision

A repair step fixes them. It is the fix step with a second brief in `references/fix_brief.md`. It reads each failed check and the newest `[qa] fail` that counts for the head, fixes each failure in a commit, runs `qa <task> --local` until it passes, and pushes. It runs a cancelled GitHub Actions check again, and stops on a cancelled check of another kind. A failed `qa <pr>`, a failed `checks` gate in step 7, and row 8 of `references/pr_point.md` start it, on the task path too. After a repair the next step is `review <pr>`, and the step list goes on from there. At most `review.max_rounds` repair steps run, then the run stops with "repair rounds used up".

## Rejected alternatives

- Keep the stop. A PR with a failed check could then never become merge-ready unattended.
- Run only `qa <pr>` after a repair. Repair commits would reach a merge-ready PR with no review.

## Consequences

- `review.max_rounds` caps fix rounds and repair rounds in `autonomous`, each on its own count.
- A repair costs a new review round, and at the round limit of the `code` playbook the run takes its recommended option.
