# 96. Unattended plan-work approves its own drafts and writes its assumptions into each issue

## Status

Accepted. Amends the Decision of ADR 3 for unattended runs: a drafted story also gets `## Assumptions`.

## Context

Each writing playbook of `plan-work` shows a draft and waits for "Approved?". Its "Ask questions" steps ask the person what the request leaves open. An unattended run of `plan-work` (#311) has no person, and a team still needs to see later what the run decided for them.

## Decision

`plan-work/references/unattended.md` asks no question. It plans only what the description, the issue, its comments and its epic name. When two readings stay within them, it takes the one with fewer outcomes, and puts behaviour they leave open under `## Out of scope`. A question whose answer changes the scope, the data model or a public contract, and that those sources cannot answer, stops the issue and names the question. At each "Approved?" step the run adds a `## Assumptions` section to the end of each body it writes, then approves its own draft. In this run, a story that `create_missing_stories.md` drafts gets that section as a third section after `## Problem` and `## Outcome`. The attended flow does not change: `SKILL.md` and the playbooks are not edited.

## Rejected alternatives

- Stop at each "Approved?" step. A broad description could then never reach tasks in one run.
- Post the assumptions as a comment. A comment is easy to miss, and the next `complete_story.md` run reads the body, where it keeps the old `## Assumptions` lines.
- List the assumptions only in the report of the run. The report is gone after the session; the issue stays.
- Answer every open question with a best guess. A guess on scope, the data model or a public contract is a product decision, which the person makes.

## Consequences

- Each issue that an unattended run writes says that no person approved it, and what the run decided.
- A story that the run created holds a `## Assumptions` section that its template lacks.
