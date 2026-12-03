# Spec: Limit `spec.review` to `pr` and `manual`

Task: #215. Story: #210.

## Data shape
- `spec.review` in `.sdlc/settings.json` allows `pr` and `manual` only. `auto` and `off` are no longer valid. The default in `skills/sdlc/setup/references/settings.json` stays `pr`. No key is added, renamed or removed.

## Seam
- `setup` takes allowed values only from `references/walkthrough.md` (Rule 2). Step 3 of `skills/sdlc/setup/SKILL.md:44` already asks again a key whose value walkthrough does not allow, step 5 asks it in its group, and step 6 checks each answer the same way. So the only setup change is the value list in walkthrough group 4. That gives both halves of the criterion: the offer has two values, and an existing `auto` or `off` is asked again while every valid key is kept (Rule 1). No setup step changes.
- `to-spec` step 7 is the one reader of the value. It drops the `auto` and `off` branches. `pr` goes to step 8. Any other value, including an old `auto` or `off` that setup has not yet migrated, is handled as `manual`: show the spec to the person. So spec review goes through a Spec PR or the person even before a new `setup` run.
- The `--auto` clause of to-spec step 7 and `setup --auto` stay as they are. #216 removes them with the flag.

## Files
- `skills/sdlc/setup/references/walkthrough.md:27` - group 4: `spec.review` (`pr` for review on the Spec PR, or `manual` for review by the person).
- `skills/sdlc/to-spec/SKILL.md:57` - step 7: "If `--auto` is passed and `spec.review` is not `pr`, run `review` on the spec file (its `spec` playbook) and apply each blocking finding. Otherwise, if `spec.review` is not `pr`, show the spec to the person as for `manual`; if changes are requested, go to step 6. If approved, or `spec.review` is `pr` (reviewed on the Spec PR), go to step 8."
- `skills/sdlc/to-spec/references/auto_mode.md:5` - "even when `spec.review` is `manual`" (drop "or `off`"), so no file names a removed value before #216 deletes it.

## Test plan
- `rg -n -F spec.review skills` names no `auto` or `off` value; the only `auto` left beside it is the `--auto` flag (data shape).
- `/setup` in a scratch repo with no settings file: group 4 offers only `pr` and `manual`. Answering `auto` is named by the step 6 check and asked again (AC, first half).
- `/setup` in a scratch repo whose settings hold `"spec.review": "auto"`, then `"off"`: only `spec.review` is asked, in group 4, with `pr` and `manual`; every other key is kept. With `"manual"` it is not asked (AC, second half).
- `/to-spec` on a scratch task with `"spec.review": "off"`: it shows the spec and waits for approval before delivery (story goal).

## Open questions
- None.
