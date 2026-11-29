# 22. Split a story allows one-layer tasks only as a foundation or a prefactoring

## Status

Accepted

## Context

The `split_story_into_tasks` playbook of `plan-work` drafts tasks that are vertical slices: each one cuts through every layer for one narrow outcome and can ship as one PR and be used or shown alone. Some work must still come first and covers one layer only, such as a new stored field that two slices both need. The playbook used to avoid horizontal slices except shared foundations, and it listed a wide change as three tasks: expand, migrate and contract.

## Decision

A task that covers one layer only, such as backend-only or UI-only, is allowed only as a shared foundation or a prefactoring that another task builds on. A shared foundation and a prefactoring each come first as their own task, and each task that needs it is blocked by it through a native blocked-by. A blocking edge is added only when a task cannot start before the other one merges, so independent slices run in parallel. The check before the breakdown is shown confirms that each one-layer task blocks another task. The expand, migrate and contract line is removed: a wide change that does not fit one PR is cut into prefactorings, each blocking the tasks that need it.

## Rejected alternatives

- Keep expand, migrate and contract as three tasks. No task builds on the contract task, so it would be a one-layer task that is neither a foundation nor a prefactoring.

## Consequences

- Every task in a breakdown either gives a result someone can use or see, or blocks a task that does.
- A wide change takes more than one prefactoring when one does not fit a PR.
