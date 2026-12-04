# 49. Produce reads merge-ready from its own copy of the merge gates

## Status

Accepted

## Context

The last PR states of `produce` are `waits for approval` and `merge-ready`. `merge-pr` checks four gates in `references/gates.md`: approval, checks, threads and qa. #272 deletes `merge-pr`, and the merge playbook of #281 needs the same gates. Naming a state must change nothing, but the gates expect a checkout of the PR head.

## Decision

`produce` keeps an exact copy of the gates in `references/gates.md`. `pr_state.md` reads them on the fetched PR head with no checkout, so line 1 of the `qa` gate does not apply. `waits for approval` matches when only `approval` fails; `merge-ready` when all four pass. The QA rows use the same QA-for-head rule. On a PR of another author, a `threads` gate that fails only on threads the gh user answered last also gives `waits for approval`, and the next step names the PR author.

## Rejected alternatives

- Link `../merge-pr/references/gates.md`. #272 would break the link.
- Write new merge rules for `produce`. Two rule sets could then disagree on what merge-ready means.
- Check out the PR head to read the gates. It changes the working tree before the state is named.

## Consequences

- The gates exist twice until #272 deletes `merge-pr`. A change to one must go to both.
- The merge playbook of #281 checks the same gates again on a checkout before it merges.
