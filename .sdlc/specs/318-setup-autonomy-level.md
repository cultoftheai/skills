# Spec: Ask for the autonomy level in `/sdlc:setup`

Task: #318. Story: #317.
Shared contract of #318, #319 and #320: `autonomy` keys, levels and ADR numbers. Written against `main` at f3d2b4b.

## Data shape
- New settings keys, with defaults in `references/settings.json`: `"autonomy": { "level": "step", "full_repos": [] }`.
- `autonomy.level`: `step`, `roles` or `full`. A missing key reads as `step`.
- `autonomy.full_repos`: a list of `owner/repo` names, as `gh repo view --json nameWithOwner` gives them. `[]` allowed.
- Both keys sit in the committed `.sdlc/settings.json`. No environment variable and no hidden switch.

## Seam
- `skills/sdlc/setup` only. Step 3 already asks a missing or invalid key and keeps every valid one, so a repo with a settings file is asked only the new keys. The repo has no test runner (`TESTING.md`); file checks and a desk run hold it.

## Files
- `skills/sdlc/setup/references/settings.json` - the `autonomy` keys and defaults.
- `skills/sdlc/setup/references/walkthrough.md` - detection of the current repo, a new group 8 "Autonomy", the allowed values and the `full` warning.
- `skills/sdlc/setup/SKILL.md` - eight groups, the `full_repos` rule in step 3, rule 6 names the one `full` exception.
- `README.md` - a "Choosing the autonomy level in `setup`" section with the keys and the warning.
- `docs/adr/0103`, `docs/adr/0104`.

## Test plan
- AC1: group 8 asks `autonomy.level` with the default `step`, gives the `full` warning, and asks `autonomy.full_repos` only after `full`, offering the repo that `gh repo view --json nameWithOwner` names.
- AC2: desk run on this repo's `.sdlc/settings.json`, which has no `autonomy` keys: step 3 names `autonomy.level` as missing, group 8 asks it, and every other valid key is kept. With `step` or `roles`, `full_repos` gets `[]` with no question.
- AC3: the README section lists both keys, their values, defaults and the `full` warning.
- Lint of `create-skill` on `setup`, every named path exists, `claude plugin validate skills/sdlc` and `skills/misc`.

## Assumptions
- `full_repos` is not asked and keeps its value when the level is not `full`; a missing one gets `[]`. A stale list does nothing below `full`.
- `full` turns off no check: Official QA still runs, and only the PR approval and the typed `merge` are given by the run.

## Open questions
- None.
