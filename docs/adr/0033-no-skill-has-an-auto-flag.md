# 33. No skill has an `--auto` flag

## Status

Accepted. Supersedes ADR 28 and the `--auto` lines of ADR 29.

## Context

`--auto` let `to-spec`, `implement-spec`, `review`, `qa`, `setup` and `retro` run with no person. Each skill took the recommended option, or skipped a question, in place of the person. `/sdlc:autonomous` (#211) now runs a task headless and answers in place of the person from one table (ADR 30).

## Decision

No skill in `sdlc` or `misc` lists or accepts `--auto`. The four `references/auto_mode.md` files are gone. Each skill keeps only its interactive path. Headless runs of the skills go through `/sdlc:autonomous`, and `TESTING.md` says so. The `create-skill` template example uses `--dry-run` in place of `--auto`.

- `setup` always runs step 8, the guide offer. ADR 28 no longer applies.
- `to-spec` step 7 never runs the agent spec review. When no Spec PR reviews the spec, it shows the spec to the person. The `--auto` lines of ADR 29 no longer apply.
- `implement-spec` step 3 shows the data shape to the person and waits for a yes. Before, only the text of the `--auto` flag said so.
- The `## Assumptions` section of the review and retro templates is gone, because only `--auto` runs wrote it.

## Rejected alternatives

- Keep `--auto` and make it do nothing. A listed flag with no effect misleads the reader, as ADR 25 says.
- Keep `--auto` in the skills that do not touch approval or merge. Two headless paths would then answer for the person in different ways.

## Consequences

- A script that calls a skill with `--auto` now stops at the first question.
- `merge-pr` Rule 3 still names `--auto`, because it is the flag of `gh pr merge`.
- `setup` has no headless run.
