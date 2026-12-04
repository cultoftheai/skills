# 97. Unattended plan-work walks the issue tree one issue at a time

## Status

Accepted

## Context

`plan-work` runs one playbook on one issue. Its goal for #311 is that a broad description ends as tasks ready to pick, which takes many runs on many issues: frame the description, create the missing stories, complete each story, split each one into tasks.

## Decision

The run keeps a queue of issues that starts with the target. It names the state of the first one, runs its playbook in one fresh subagent, and reads the state again. A loose description is replaced by the story or the epic that it framed. `epic complete` adds the open child stories, and `story with tasks` adds the open tasks. An issue is done at `task in place`, at `closed`, or when its split gave one task, since `produce` takes such a story as its own task. `invalid shape` runs its read-only playbook and then stops. A stop holds the issue and the issues under it, and the run goes on with the rest of the queue. A missing settings file, a missing tracker tool, a tracker error and any approval or merge step end the whole run. Targets run one after another.

## Rejected alternatives

- End the whole run at the first stop. One open question on one story would then leave every other story of the epic unplanned.
- Run the stories of an epic in parallel. They share one tracker tree, and `complete_story.md` reads the sibling stories that another run may be writing.
- Go on into `produce` after the split. Story #310 keeps that chaining out of scope; the report gives the `produce` command for the leaves.
- Make a one-task story a stop. It is ready to pick, as ADR 37 already takes it.

## Consequences

- The report lists the leaves ready to pick, and each issue left by a stop with its state.
- The `until` state of the activator holds each issue that reaches it, such as `story to split` to read the stories before the split.
