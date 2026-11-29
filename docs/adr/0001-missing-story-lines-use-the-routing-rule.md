# 1. Missing story lines use the routing rule

## Status

Accepted

## Context

`plan-work` sends an epic to the `create_missing_stories` playbook when one of its story lines names no child issue (state 4 in `skills/sdlc/plan-work/SKILL.md`). The playbook then decides again, line by line, which lines get a new story. If the two checks differ, `plan-work` can route an epic to the playbook and the playbook finds nothing to create, or the playbook creates a story for a line that routing counted as matched.

## Decision

Step 1 of the playbook uses the rule of routing state 4 word for word: a line is missing when it neither holds the number or key of a child issue as a whole reference (so `#42` does not hold `#4`) nor is the whole title of a child issue, ignoring case (so the line "Login with SSO" is not the title "Login"). A child counts whether it is open or closed. Rule 1 creates one story for each missing line and none for a line that names a child.

The title of a new story is the story line, the text after its bullet. After the stories are created, each line names its child, so a second run finds no missing line.

## Rejected alternatives

- A matching rule of the playbook's own. Routing and the playbook would then read the same epic differently.

## Consequences

- Routing and the playbook always agree on which lines are missing.
- A change to the matching rule must change routing state 4 and playbook step 1 together.
