# 106. Autonomous chains skills through the Hand-off line of each run

## Status

Accepted.

## Context

At `roles` and `full`, story #317 asks that a run goes from `plan-work` to `produce` to `verify`. ADR 100 keeps `autonomous` free of skill knowledge, so it cannot know which skill comes next or on which targets.

## Decision

The `## Report` part of each unattended file ends with one `Hand-off: <command>` line, or `Hand-off: none` (#320). After each skill run, `autonomous` reads these lines in order. `none` ends. At `step` it reports the command as the next step. At `roles` it asks the person "Run <command>? (yes / no)" and runs it only on `yes`. With no person, as in a headless run, it ends and names the command. At `full` it runs the command at once. A command runs as a new skill run from step 3 of `autonomous`, with the same level and `--until`. A target that stopped with "reached" or "past" its `--until` state does not chain: its hand-off is reported only. A chained skill that names no `--until` state ends the chain with a stop, before it changes anything. After 10 hand-offs the run stops with "chain limit". When the chain ends early, each command left in the queue goes under `## Stops` as not started. The report gets one section per skill run, then `## Assumptions`, `## Stops` and `## Merged`.

## Rejected alternatives

- A fixed chain `plan-work` → `produce` → `verify` in `autonomous`. It is skill knowledge, and a new skill would need a change in `autonomous`.
- Each skill starts the next skill itself. The level, the yes at `roles` and the chain limit would repeat in each skill, and one report could not show the whole chain.
- No chain limit. `produce` and `verify` can hand off to each other on each failed check, so a run with no progress could loop for ever.
- Follow the hand-off of a target that reached `--until`. At `full` the run would go on past the state at which the person asked it to stop.
- Drop `--until` for a chained skill that does not name the state. A typo would then run every later skill to the end, which ADR 102 refuses for the first skill.

## Consequences

- A skill joins a chain by giving a `Hand-off:` line. `autonomous` does not change.
- With `--until`, every skill of the chain must name the state, or the chain stops at the first skill that does not.
- At `roles`, a headless run never goes past the first hand-off.
- A chain of more than 10 hand-offs needs a new run, started from the report.
- The report shape changes at every level, `step` included: each skill run is a `## <n>. /<plugin:skill> <targets>` section with a `### <target>` part per target, in place of a `## <target>` section. A reader or script of old reports must follow the new headings.
