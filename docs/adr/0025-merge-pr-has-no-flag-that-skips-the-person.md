# 25. merge-pr has no flag that skips the person

## Status

Accepted

## Context

`merge-pr --auto` merged without the typed `merge` confirmation. In a solo-maintainer repository with no approval yet, it also posted an `approved by --auto` comment that passed the `approval` gate. An unattended run could then approve and merge a PR with no person in the loop.

## Decision

`merge-pr` has no flags. Step 3 asks the maintainer in chat before it posts the solo approval comment, and step 4 always asks the person to type `merge`. Rule 1 says that no flag or argument skips either step. The README says that story approval, PR approval and the merge confirmation always stay with the person.

## Rejected alternatives

- Keep `--auto` and make it do nothing. A flag that is listed but has no effect misleads the reader, and the person must always be asked.
- Also stop the `approval` gate from accepting an `approved by --auto` comment. That is a change to the merge gates, which is out of scope here.

## Consequences

- An unattended run stops at step 3 or step 4 and waits for the person.
- An `approved by --auto` comment that is already on an open PR still passes the `approval` gate, because the gate matches the `[approval]` prefix.
