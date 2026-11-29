# 13. Complete a story reads sibling stories through the epic

## Status

Accepted

## Context

A criterion of a story under an epic must not repeat a criterion of another story under the same epic. The state read of `plan-work` (SKILL.md step 2) gives the story and its parent, but not the other children of the parent.

## Decision

When the story has a parent epic, step 4 of the `complete_story` playbook reads the state of the epic as `## Read state` in the tracker reference says. The other stories of the epic, open or closed, are the sibling stories. The playbook drops or rewrites each criterion that checks the same behaviour as a criterion of a sibling story. A story with no epic has no siblings.

## Rejected alternatives

- Make the state read of `plan-work` or a tracker reference also return the siblings. That changes files that every state of `plan-work` uses, for a need that only this playbook has.

## Consequences

- The playbook names no tracker command of its own. It works on each tracker that has a `## Read state` section.
- A sibling counts when it checks the same behaviour, not only when it has the same words.
