# 23. orchestrator is an optional dependency of implement-spec, qa and review

## Status

Accepted

## Context

`orchestrator` moved from the `sdlc` plugin to `misc`, so a team can install it without the delivery workflow. `implement-spec`, `qa` and `review` marked it `[Must]`: `implement-spec` starts `review --local` in a fresh subagent with it, `qa` starts the Official QA subagent, and the `code` and `spec` playbooks of `review` start the reviewers and the spec verifier. An `sdlc`-only install would then miss a required skill.

## Decision

The three skills keep `orchestrator` as an `[Optional]` dependency. Each Dependencies line says that it ships in `misc` and gives the fallback for when it is not installed. The steps that say "Follow `orchestrator`" (`implement-spec/references/local_review.md` steps 2 and 8, `qa` step 4, `review/playbooks/code.md` step 3 and `review/playbooks/spec.md` step 4) stay as they are. For the playbooks, the line is in `review/SKILL.md`, which the router reads first.

## Rejected alternatives

- Remove the reference from the three skills. The delegation rules would then not apply even when `misc` is installed.
- Add a condition to each of the five steps as well. The Dependencies line already says what to do without the skill, as ADR 12 decided for `root-cause`.

## Consequences

- `sdlc` runs end to end without `misc`.
- With `misc` installed, the three skills still follow `orchestrator`.
- Anyone who used `/sdlc:orchestrator` must install `misc` and use `/misc:orchestrator`.
