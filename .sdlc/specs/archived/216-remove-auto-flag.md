# Spec: Remove `--auto` from every skill

Task: #216. Story: #210.

## Data shape
- No skill flag is added. `--auto` leaves the `argument-hint` and the Flags list of `to-spec`, `implement-spec`, `review`, `qa`, `setup` and `retro`. Each skill runs as it does today without the flag. The four `references/auto_mode.md` files are deleted.
- `merge-pr` Rule 3 ("do not pass `--auto` to `gh pr merge`") stays. It names a flag of `gh`, not of a skill.

## Seam
- Each `--auto` clause in a step or reference is dropped, and the interactive path stays as the only path. `to-spec` step 7 keeps the rule from #220: "If no Spec PR reviews the spec, show the spec to the person as for `manual` ... A Spec PR reviews the spec only when `spec.review` is `pr` and `specs.delivery` is `pr`."
- `setup` always runs steps 7 and 8, so the Output loses "left to do", which only the `--auto` skip gave.
- The `## Assumptions` section of the review and retro templates is written only by `--auto` runs. It goes with the flag.
- `skills/sdlc/autonomous` (#211) answers in place of the person, so it is the one headless path. The code PR waits for #211 on `main`.
- Without `--auto`, `to-spec` never runs the agent spec review: the person or the Spec PR reviews the spec. Its Output loses "verification findings". The description keeps "verifies it", which the person's approval still does.
- The repo has no test runner. `rg` checks, the create-skill lint and a headless run hold it.

## Files
- `skills/sdlc/to-spec/SKILL.md` - hint, Flags (section goes), step 1, step 7, Output; `references/tracker_jira.md`, `tracker_linear.md` - the `--auto` sentence; `references/auto_mode.md` - deleted.
- `skills/sdlc/implement-spec/SKILL.md` - hint (`"<task|fix> [--spec-pr]"` after #211), Flags, steps 1 and 8; `references/local_review.md` step 4; `tracker_jira.md`, `tracker_linear.md`; `references/auto_mode.md` - deleted.
- `skills/sdlc/review/SKILL.md` - hint, Flags, steps 2 and 4; `playbooks/code.md` step 1, `playbooks/spec.md` step 2, `playbooks/feedback.md` step 1; `references/review_format.md` Assumptions line; `assets/templates/review.md` Assumptions section; `references/auto_mode.md` - deleted.
- `skills/sdlc/qa/SKILL.md` - hint, `target` default ("none, for a `--local` no-ticket fix"), Flags, step 2.
- `skills/sdlc/setup/SKILL.md` - hint, Flags (section goes), step 1, Output; `references/walkthrough.md`, `references/trackers.md` - the `--auto` sentences; `references/auto_mode.md` - deleted.
- `skills/sdlc/retro/SKILL.md` - hint, Flags, steps 4 and 7; `assets/templates/retro.md` - Assumptions section.
- `skills/sdlc/autonomous/SKILL.md` (from #211) - Rule 2 "Never pass `--auto` to a skill." goes; the rules after it are renumbered.
- `skills/misc/create-skill/references/templates/SKILL_TEMPLATE.md` - the example uses `--dry-run` ("List the fixes and change nothing") in place of `--auto`. The intro sentence that names `references/auto_mode.md` goes. Node and step "1. Load auto mode" go; the other nodes and steps are renumbered. `references/guidelines.md` - examples `"<pr-number> [--dry-run]"` and "Read `references/review_format.md`."
- `.sdlc/templates/review.md`, `.sdlc/templates/retro.md` - same as the skill templates.
- `README.md` - review usage line, "`setup --auto` skips the offer".
- `TESTING.md` - the QA guide: run headless QA of the skills only as `claude -p "/sdlc:autonomous <task>"` on a scratch task, never pass `--auto`, and QA a skill that `autonomous` does not run in an interactive session.

## Test plan
- `rg -n -e '--auto' -e auto_mode skills README.md TESTING.md .sdlc/templates` finds only `merge-pr` Rule 3 (AC1).
- `find skills -name auto_mode.md` finds nothing; each `references/` path in every SKILL.md exists (AC1).
- The create-skill lint passes on the template example; `rg -- '--auto' skills/misc/create-skill` finds nothing (AC2).
- `TESTING.md` names `/sdlc:autonomous` for headless QA and has no `--auto` (AC3).

## Assumptions
- Old ADRs stay as they are. A new ADR supersedes ADR 28 and the `--auto` line of ADR 29.

## Open questions
- None.
