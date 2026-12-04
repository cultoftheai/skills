# 109. Each unattended report ends with one `Hand-off:` line

## Status

Accepted.

## Context

At `roles` and `full` the activator chains `plan-work`, `produce` and `verify`. ADR 100 says that the activator holds no knowledge of a skill, so it cannot work out the next skill from the states.

## Decision

`## Report` of each unattended file ends with exactly one line: `Hand-off: <command with targets>` or `Hand-off: none`.

- `plan-work`: `/sdlc:produce <leaves>`, with each leaf ready to pick.
- `produce`: at `roles`, a verify step is not run in the session. The task ends with `/sdlc:verify <pr>`, and the line names the PR of each such task. At `step` and `full` the verify step runs as today, so the line is `none`, with the person step, such as the approval, named above it.
- `verify`: `/sdlc:produce <target>` for each target with a failed check, and for each target at `all checked` when the run ran a check on it or the level is `full`. Else `none`.

## Rejected alternatives

- The activator reads the states of the skills to pick the next one. It breaks ADR 100.
- One hand-off line for each target. The activator then needs a rule to merge them, and one command with several targets already runs them.
- `verify` always hands off to `produce` at `all checked`. At `roles`, `produce` at merge-ready hands off to `verify` again, and the chain loops with no check run.

## Consequences

- At `roles`, a PR that is merge-ready ends with a `verify` run that runs no check and hands off `none`. The person then merges.
- A skill with no `Hand-off:` line ends the chain.
