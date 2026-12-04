# Spec: Ask for the autonomy level on each `/misc:autonomous` run with `autonomy.level: ask`

Task: #328. Story: #317.
Builds on #318 (setup keys), #319 (activator level and guard) and #320 (unattended levels). Written against `main` at f40b2b5.

## Data shape
- `autonomy.level` takes `ask` besides `step`, `roles` and `full`. `references/settings.json` of `setup` holds `ask` as the default, so group 8 proposes it. A missing key still reads as `step` in `autonomous`.
- `--level` keeps the values `step`, `roles` and `full`. `--level ask` is an unknown level.
- `ask` in `autonomous`, before any change:
  - With no person (headless): the level is `step`, and the run says "`autonomy.level` is `ask` and no person can answer: level `step`" at the start.
  - Else read `autonomy.full_repos` and the repo, then ask "Which level for this run: step, roles or full?" with one line for each level. `full` is offered only when the repo is in the list. Else it is named as unavailable, with the cause.
  - The answer goes through the same `full` guard as a level from the flag or the file.
- `setup` asks `autonomy.full_repos` when the level is `ask` or `full`, with the `full` warning.
- The unattended files of `plan-work`, `produce` and `qa` get a concrete level from the activator. They do not change.

## Seam
- `skills/sdlc/setup` (walkthrough group 8, the default, step 3 and rule 6) and `skills/misc/autonomous/SKILL.md` (flag, step 2, rule 1). No test runner (`TESTING.md`): file checks and a desk run hold it.

## Files
- `skills/sdlc/setup/SKILL.md`, `skills/sdlc/setup/references/walkthrough.md`, `skills/sdlc/setup/references/settings.json`.
- `skills/misc/autonomous/SKILL.md`.
- `README.md` - the setup autonomy table and the "Running unattended" section.
- `docs/adr/0112`.

## Test plan
- AC1: walkthrough group 8 allows `ask` and `references/settings.json` defaults to it; `autonomous` step 2 reads a missing key as `step`.
- AC2: `autonomous` step 2 asks the question before step 3, with one line for each level, and offers `full` only for a listed repo, else names why it is unavailable.
- AC3: the flag is read first, so `--level` skips the question; `--level full` meets the same guard.
- AC4: headless `ask` runs at `step` and says so at the start.
- AC5: group 8 asks `autonomy.full_repos` for `ask` and `full`, with the warning.
- AC6: the README names `ask`; ADR 112 records it.
- Lint of `create-skill` on `setup` and `autonomous`, every named path exists, `claude plugin validate skills/misc` and `skills/sdlc`, desk run on a real issue of this repo.

## Assumptions
- The question accepts only an offered level. Another answer gets the question again.
- `full` chosen at the question still gets the guard and the `full` notice, as from the flag.

## Open questions
- None.
