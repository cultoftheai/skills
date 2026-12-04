# Spec: Pass over the states that the settings skip in an unattended run

Task: #289. Story: #271. Epic: #264.
Shared design: `.sdlc/task/264/DESIGN.md` §4, §5, §6. Written against `main` at 90cca1e.

## Data shape
- No new data. `autonomous` reads the settings that step 1 of `produce` reads, with its fallbacks, and `review.max_rounds`. It changes none of them for the run.
- The `## Overrides` section of `unattended.md` (one row: `specs.delivery` → `pr`) is removed. The answers table stays.
- So each state or check that `produce` and `verify` pass over by the settings is passed over by the run too:
  - `specs.delivery` `direct`: no `spec in review`, no R1 on a Spec PR, no R10, no `spec review` on a PR.
  - `specs.build_after` `merge`: the merge row of `spec in review` stops the run (as today).
  - `specs.author` `person`: `no spec` stops the run with the write-by-hand step (as today).
  - `review.checks` without `spec` or `code`: the checks and states it turns off are never named.
  - `docs.before_merge` `false`: no `not documented`.

## Seam
- `skills/sdlc/autonomous` only. `produce` and `verify` already read every path setting (#285, #286, #287). The repo has no test runner (`TESTING.md`); file checks and desk runs hold it.

## Files
- `skills/sdlc/autonomous/SKILL.md` - step 1 drops "Its overrides hold for the whole run".
- `skills/sdlc/autonomous/references/unattended.md` - the `## Overrides` section is removed.
- `skills/sdlc/autonomous/references/step_brief.md` - the brief drops "apply its overrides".
- `docs/adr/0092`, and the status of ADR 31, whose last consequence the override came from.

## Test plan
- AC1: no file in `skills/sdlc/autonomous` sets or overrides a setting (`rg -n -i 'override' skills/sdlc/autonomous` finds nothing). Desk run on this repo's settings for each key of DESIGN §4: the state that step 4 reads is the state of `produce` step 3, and the check is the one of `verify/references/checks.md`, so each state they pass over is passed over by the run.
- Lint of `create-skill` on `autonomous`, every named path exists, `rg -- '--auto' skills` adds nothing.

## Assumptions
- No setting gets a fixed unattended value. ADR 81 already keeps the approval, the typed `merge` and Official QA on with any settings, so the run needs no override for safety.
- With `specs.delivery` `direct` and `spec.review` `pr`, `write_spec.md` shows the spec to the person. The existing `unattended.md` row of its step 5 answers it with a `verify` spec review.

## Open questions
- None.
