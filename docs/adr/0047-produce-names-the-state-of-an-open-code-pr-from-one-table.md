# 47. Produce names the state of an open Code PR from one table

## Status

Accepted

## Context

Story #265 asks that `produce` names the state of an open Code PR, and the same state when it starts on the task, its spec or its Spec PR. `autonomous` already finds the point of an open PR in `references/pr_point.md` (ADR 34), but it stops on a PR of another author and keeps the table for unattended runs.

## Decision

Row 4 of `produce` step 3 matches an open Code PR of the task, or an open Code PR as the target. It comes before every spec and branch row, so each entry point reaches it. Its state comes from `references/pr_state.md`: twelve rows, first match, read from the PR, its threads, its reviews with their commit, its checks and the four merge gates. The rows keep the order and the tests of `pr_point.md`, and add a docs skip, running checks, an open Spec PR, a missing approval and merge-ready. Each row names a playbook or a person step, and the command of today. A PR of another author is not refused.

## Rejected alternatives

- Point `produce` at `../autonomous/references/pr_point.md`. Its rows name start steps of `autonomous`, not states, and #288 deletes the file.
- Refuse a PR of another author, as `autonomous` does. `produce` only names the state and the next step, and the person may act on any PR.
- A separate state for each entry point. The criterion asks for one state from every entry point.

## Consequences

- Until the playbooks of #279, #280 and #281 land, each PR row gives the command of today.
- `autonomous` keeps its own refusal of a PR of another author.
