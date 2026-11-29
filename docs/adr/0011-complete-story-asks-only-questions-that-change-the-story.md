# 11. Complete a story asks only questions that change the story

## Status

Accepted

## Context

`plan-work` sends an open story with no `## Acceptance criteria` section to the `complete_story` playbook (state `story without criteria`). Step 3 of the playbook asked questions before it wrote the story. It first suggested a depth: light (1 to 5 questions), medium (6 to 10) or deep (more than 10), and asked the person to confirm or change it. The person then got questions up to that depth.

## Decision

Step 3 asks only questions whose answer changes an acceptance criterion or the out-of-scope list. It asks none when there is no such question, and it stops early when no open question changes a criterion or the out-of-scope list. The depth and its confirm question are gone.

## Rejected alternatives

- Keep the depth (light, medium, deep) and its confirm question. The confirm question changes no criterion, and a fixed depth pushes the run to ask questions that change nothing.

## Consequences

- A story whose criteria follow from its own text gets no question.
- The run cannot ask about a section other than the criteria and the out-of-scope list. When such a section cannot be filled, the run stops (ADR 12).
