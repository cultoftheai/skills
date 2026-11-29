# 2. New stories get only a problem and an outcome

## Status

Accepted

## Context

The `create_missing_stories` playbook of `plan-work` drafts one story for each missing line of an epic. The story template (`templates.story`, and `skills/sdlc/plan-work/assets/templates/story.md`) has five sections. The epic usually says only what each story is for, not who it serves, its acceptance criteria or what is out of scope.

## Decision

The body of each new story has exactly two sections, `## Problem` and `## Outcome`, written from the title, body and comments of the epic. The playbook adds no other section and no implementation detail. The playbook carries this shape itself and does not read the template for it.

A body with `## Problem` reads as a story by the kind rule of `plan-work`, also on a tracker with no issue types. With no `## Acceptance criteria` heading, the next `plan-work` run on it routes to `story without criteria`, which completes the story. The report names that run as the next step.

## Rejected alternatives

- Fill the five-section story template. The other three sections would be guessed from an epic that does not hold them.

## Consequences

- Each new story needs one more `plan-work` run before it is ready to split into tasks.
- The two-section shape lives in the playbook, apart from the story template.
