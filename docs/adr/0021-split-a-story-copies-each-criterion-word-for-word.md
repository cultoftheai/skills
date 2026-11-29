# 21. Split a story copies each criterion word for word into one task

## Status

Accepted

## Context

The `split_story_into_tasks` playbook of `plan-work` cuts a story with acceptance criteria into tasks. Every criterion of the story must end up in exactly one task, and no task may have a criterion that the story lacks. The same playbook also says that no task names a file, class, schema or build step, because that belongs in the spec that `to-spec` writes later. A story criterion can itself name a class or a table, and a shared foundation or a prefactoring may serve no criterion of the story at all.

## Decision

Step 1 puts each acceptance criterion of the story, word for word, in exactly one task, and never splits, merges or adds a criterion. The no-build-detail rule covers the title and the goal of a task; a criterion keeps the words of the story. A shared foundation or a prefactoring may take no criterion, and its body then has the line `None: it prepares the tasks it blocks.` under `## Acceptance criteria`. Before the breakdown is shown, step 1 checks that every criterion is in exactly one task and no task has another, and redrafts until that holds.

## Rejected alternatives

- Rewrite the criteria in the words of each task. The criteria could then no longer be checked against the story by comparing lines.
- Remove the class or table name from a criterion that has one, to follow the no-build-detail rule. The task would then have a criterion that the story lacks.
- Give a foundation or a prefactoring a criterion of its own. The task would then have a criterion that the story lacks.

## Consequences

- A person can check the breakdown by finding each `- [ ]` line of the story in one task body.
- A build detail that the story put in a criterion is carried into the task as it is.
