# 31. An epic in a wrong place is taken out from under its parent

## Status

Accepted

## Context

The `report_invalid_shape` playbook of `plan-work` names each broken pair of an issue, with one step for the person to take. A pair is valid only as a story under an epic or a task under a story, so an epic is valid only with no parent. An epic under another issue usually has stories of its own under it.

## Decision

For an epic under any parent, the step is `Take it out from under its parent.` (row 1 of the step table). This row comes first, so it wins over every other row for an epic child.

## Rejected alternatives

- Make the epic a story of its parent. Its own stories would then sit under a story, and each of them would become a new broken pair.

## Consequences

- The epic and its stories keep their kinds, so the step breaks no pair below the epic.
- The epic no longer sits under the old parent. A story line for it in the old parent's `## Stories` list then has no child, which the next `plan-work` run on that parent reports as a missing story.
