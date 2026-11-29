# 23. Split a story stops at the first failed create

## Status

Accepted

## Context

After the person approves the breakdown, the `split_story_into_tasks` playbook of `plan-work` creates each task as a sub-issue of the story, with its blocked-by links, blockers first. A create can fail part way, after some tasks exist on the tracker.

## Decision

If a create fails, step 4 creates no more tasks and goes to the report. The report links the tasks that were created and lists the tasks that were not created with their criteria and blockers, so no criterion and no edge is lost. The run does not roll back the tasks it created and does not retry the failed create.

## Rejected alternatives

- Roll back the tasks already created. The run would delete issues from the tracker, while the report already keeps every criterion and edge of the tasks not created.
- Retry the failed create. A create that failed with an error may still have created the issue, so a retry can create it twice.

## Consequences

- The person creates the rest by hand from the report.
- Blockers are always created before the tasks they block, so a task that exists has all its blocked-by links.
