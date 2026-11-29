# 41. A framed issue is edited in place, body only

## Status

Accepted

## Context

The `frame_raw_description` playbook of `plan-work` frames a raw request as one story, or as an epic with one child story for each outcome. The input can be loose text or an existing issue with no kind. An existing issue already has a number, a title, comments and links that point to it.

## Decision

The playbook edits the body of an existing issue in place (`## Edit` in the tracker reference), so that it becomes the story or the epic. It creates no copy of that issue. For an epic, it creates each child story under that issue, with that issue as its parent. The title and the tracker type of the issue stay. The draft that the person approves says which issue is edited in place and that it keeps its title.

On a tracker where the type gives no kind, `plan-work` takes the kind from the body (`## Stories` makes an epic, `## Problem` a story), so the new body is enough for the next run to route the issue.

## Rejected alternatives

- Create a new story or epic and leave or close the old issue. The links and comments on the old issue would point to a copy.
- Change the tracker type of the issue in the same step. It would put tracker commands in the playbook, and Jira does not allow a change to Epic by an edit.

## Consequences

- On Jira, an issue framed in place as an epic keeps its old type, and Jira can refuse a story whose parent is not an Epic, so its child stories may fail to be created there. GitHub and Linear are not affected.
- The original body of the issue is replaced; the tracker's edit history keeps it.
