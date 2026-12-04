# 60. The open PR playbook checks the evidence for the head again

## Status

Accepted

## Context

The `proven` state of `produce` already means that the newest `self-qa.md` run is a pass that counts for the head. A no-ticket fix (#277) can reach the same playbook without that state check.

## Decision

`playbooks/open_pr.md` checks the work files in the branch diff and the evidence for the head again before it pushes, with `## Counts for the head` of `references/evidence.md`. When either check fails, it opens no PR and says why.

## Rejected alternatives

- Trust the state that SKILL.md step 3 named. A no-ticket fix would then open a PR with no proof.
- A second copy of the counts-for-head rule in the playbook. The two copies could drift apart.

## Consequences

- The playbook and the state table read one rule from `references/evidence.md`.
