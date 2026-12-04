# 112. autonomy.level ask asks the person for the level of each run, and is the default answer of setup

## Status

Accepted. Amends ADR 103 where it makes `step` the default answer of group 8, ADR 104 where it asks `autonomy.full_repos` only for `full`, and ADR 105 where it lists the values of `autonomy.level`.

## Context

Story #317 lets a team set one autonomy level for every `/misc:autonomous` run. Some teams want to choose the level per run: `step` for a real task, `roles` for a chain they watch, `full` for a scratch idea. Today they must type `--level` each time or change the committed settings. Issue #328 asks for a value that makes each run ask.

## Decision

`autonomy.level` takes `ask` besides `step`, `roles` and `full`. `setup` proposes `ask` as the default answer and asks `autonomy.full_repos` for `ask` as for `full`, with the `full` warning. With `ask`, `autonomous` asks "Which level for this run: step, roles or full?" before any change and says what each level does. It offers `full` only when the repo is in `autonomy.full_repos`, and else names `full` as unavailable and why. The answer goes through the same `full` guard as the flag. `--level` skips the question. With no person, as in a headless run, the level is `step`, and the run says so at the start. A missing key still reads as `step`. The unattended files get a concrete level from `autonomous`, so they do not change.

## Rejected alternatives

- `--level ask`. The flag already names one level for one run. A flag that asks adds nothing that leaving it out of the command does not give.
- Offer `full` at the question in any repo. One answer could then merge PRs in a real project. `autonomy.full_repos` stays the one place where the team allows `full`.
- Stop a headless `ask` run with "no person to ask". Headless QA (`TESTING.md`) and scripted runs would fail in every repo that keeps the default. `step` is the level of today and stops at each open question.
- Keep `step` as the default answer of `setup`. Issue #328 asks to propose `ask`. It changes nothing for a run with no person, and a person sees each level before any change.
- Read a missing key as `ask`. Old settings files would start to ask, and their headless runs would not change anyway.

## Consequences

- `autonomous` asks one more question, only at `ask` and only before any change.
- A repo set up again with the defaults asks `autonomy.full_repos`. An empty list means `full` is never offered.
- The level of a run at `ask` is not in the committed settings, but the run says it on the first line and `full` still needs the committed list.
