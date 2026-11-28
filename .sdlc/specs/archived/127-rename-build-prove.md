# Spec: Rename build and prove to implement-spec and qa

Task: #127. Story: #125. Design: none.
Size: S, confirmed. 1 module (`skills/sdlc`, plus its symlinks, the `.sdlc/scripts` copies and `README.md`), about 16 files, about 270 inserted plus deleted lines (under the 400-line review limit), no risk path.

## Data shape
- Names: `build`→`implement-spec`, `prove`→`qa`.
- `next_step.sh`: in `SKILLS`, replace `build prove` with `implement-spec qa`. Rename `after_build`/`after_prove` to `after_implement_spec`/`after_qa`; `decide` (`next_step.sh:640`) already maps `-` to `_`. Every `skill build|prove` call and every `wait_then "..." "build ..."` string uses the new name. `--after build|prove` then exits 2, as for any unknown skill.
- User-facing messages: `ship_gates.sh:248` says `run qa <pr> first`; `qa_check.sh:162` says `run qa --local first`.

## Seam
- Folders: `git mv skills/sdlc/build skills/sdlc/implement-spec` and `git mv skills/sdlc/prove skills/sdlc/qa`. Set `name:` in each `SKILL.md`. Replace the symlinks `.claude/skills/{build,prove}` and `.agents/skills/{build,prove}` with links under the new names. The plugin manifests list `./`, so they need no edit.
- `Next:` lines come from `next_step.sh` and from the hard-coded fallback in step 10 of `shape/SKILL.md` (`to-spec/SKILL.md` once #126 lands). `skills/sdlc/next/tests/test_next_step.sh` holds the script output; the grep in the Test plan holds the fallback.

## Files
- `skills/sdlc/implement-spec/` (moved) - `name:`, the flow node and step "Can build?" → "Can implement-spec?", the `prove` dependency and step 8 (`qa <ref> --local`), the trigger "build this task" → "implement this task", and the 4 `build` references in `references/local_review.md`.
- `skills/sdlc/qa/` (moved) - `name:`, `--after qa` in step 7, Rules 3-4 (`implement-spec` fixes what `qa` finds), the triggers "prove the PR, prove the task" → "QA the PR, QA the task".
- `skills/sdlc/{handle-review/SKILL.md,handle-review/references/standalone.md,submit/SKILL.md,shape/SKILL.md}` - skill references only (`qa --local`, `qa <id> --local`, the `Next: /sdlc:implement-spec <issue>` fallback).
- `skills/sdlc/next/scripts/next_step.sh`, `skills/sdlc/next/tests/test_next_step.sh` - names, function names, header comments and asserts (about 55 test lines).
- `skills/sdlc/ship/scripts/ship_gates.sh`, `skills/sdlc/ship/tests/test_ship_gates.sh:202,212`, `skills/sdlc/next/tests/test_next_step.sh:272`, `skills/sdlc/qa/scripts/qa_check.sh:162` - the two messages.
- `skills/sdlc/setup/tests/test_install.sh:5` - `prove/scripts/qa_check.sh` → `qa/scripts/qa_check.sh`.
- `.sdlc/scripts/{next_step.sh,ship_gates.sh,qa_check.sh}` - refreshed with `sh skills/sdlc/setup/scripts/install.sh .`.
- `README.md` - the plugin row, the mermaid nodes and the two table rows. Add 2 rows to the "Renamed skills" table from #126, or create that section (table plus the `/sdlc:setup` re-run note) if #126 has not landed.
- `.claude/skills/*`, `.agents/skills/*` - 4 symlinks.

## Test plan
- `sh skills/sdlc/next/tests/run.sh` passes with the asserts set to the new names. This proves the `Next:` lines (AC3).
- `sh skills/sdlc/ship/tests/run.sh`, `sh skills/sdlc/qa/tests/run.sh` and `sh skills/sdlc/setup/tests/run.sh` pass. This proves the messages and that `install.sh` finds `qa_check.sh` under `qa/` (AC1).
- `python3 skills/misc/create-skill/scripts/lint_skill.py skills/sdlc/<dir>` exits 0 for `implement-spec` and `qa` (AC1).
- `grep -rnwE 'build|prove' skills README.md .sdlc/scripts .sdlc/templates` lists only the words that Assumptions keeps, and `ls .claude/skills/build .agents/skills/prove` fails (AC2, AC4, AC5).
- After `/plugin` install from this branch, `/sdlc:implement-spec` and `/sdlc:qa` are listed and `/sdlc:build` and `/sdlc:prove` are not (AC1, AC2, checked by hand).

## Assumptions
- These words stay because they are not skill names: "the build", "a clean build", "build files", "build it", "others build on", "how to build a task", "prove" as an English verb, the branch `4-build-four` in `test_specs.sh`, and "proven".
- `.sdlc/specs/archived/`, `.sdlc/task/` and the stale `respond` in `README.md` stay as they are.
- #126 and #128 edit the same lines of `next_step.sh`, its tests and `README.md`; whichever PR lands second rebases.

## Open questions
- None.
