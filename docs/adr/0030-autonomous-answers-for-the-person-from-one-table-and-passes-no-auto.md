# 30. Autonomous answers for the person from one table and passes no `--auto`

## Status

Accepted

## Context

Each skill has its own `--auto`, so an unattended run skips questions differently in every skill. `/sdlc:autonomous` must run the delivery steps without a person, and #210 removes `--auto` later.

## Decision

`autonomous` runs each step in its own fresh subagent and passes `--auto` to no skill. The subagent runs the skill as a person would start it. When the skill asks, the subagent takes the answer from `skills/sdlc/autonomous/references/unattended.md`, and writes one line under `## Assumptions` for it. A question with no row stops the run and names it. The `to-spec` manual approval is a `review` of the spec file in a fresh subagent, with each blocking finding applied.

## Rejected alternatives

- Pass `--auto` to each skill. The answers would stay spread over one `auto_mode.md` for each skill, and #210 removes the flag.
- Run the steps in this session. The context of one step would leak into the next, and the build would review itself.
- Ask the person at a question with no row. A headless run has no person, so the run would hang.

## Consequences

- A new question in a skill stops `autonomous` until `unattended.md` has a row for it.
- The report lists every answer that the run gave in place of the person.
