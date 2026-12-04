# 101. Autonomous takes a pasted list of targets and runs them in parallel only when the skill allows it

## Status

Accepted. Amends ADR 36: the task loop of a story is now a rule of `produce/references/unattended.md`.

## Context

Story #310 asks for the specs of a pasted list of tasks in one run, and for `plan-work` on one broad description. A pasted list holds spaces, commas or new lines. A description holds the same characters. `plan-work` edits one tracker tree, so two of its runs at the same time can create the same story twice.

## Decision

The targets are one quoted description, or a list split on spaces, commas and new lines, with empty items and repeats dropped and the order kept. `autonomous` passes each target as it is, and the skill decides if it is valid. Targets run at the same time only when `## Parallel` of the unattended file says yes, and never two subagents for one target. A stop ends only its own target unless `## Hard stops` says it ends the run. The report has one `## <target>` section for each target, then `## Assumptions` and `## Stops`.

## Rejected alternatives

- One target for each run, with a shell loop for a list. Each run would give its own report, and the person would have to merge them.
- Always run in parallel. Two `plan-work` runs would race on the same tracker tree.
- Validate the targets in `autonomous`. It would need to know what an issue, a spec path or a PR is for each skill.

## Consequences

- A pasted list from a chat or a spreadsheet works as it is.
- A target that is not valid stops in the skill, and the other targets go on.
