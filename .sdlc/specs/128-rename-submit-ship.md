# Spec: Rename submit and ship to open-pr and merge-pr

Task: #128. Story: #125. Design: none.
Size: S, confirmed. 1 module (`skills/sdlc`, plus its symlinks, the `.sdlc/scripts` copies and `README.md`), about 12 files, about 200 inserted plus deleted lines (under the 400-line review limit), no risk path.

## Data shape
- Names: `submit`→`open-pr`, `ship`→`merge-pr`.
- `next_step.sh`: in `SKILLS`, replace the 2 old names. Rename `after_submit`/`after_ship` to `after_open_pr`/`after_merge_pr`; the dispatch at `next_step.sh:640` already maps `-` to `_`. Every `skill submit|ship` call and every `wait_then "..." "ship ..."` call uses the new name. `--after submit|ship` then exits 2, as for any unknown skill.

## Seam
- Folders: `git mv skills/sdlc/submit skills/sdlc/open-pr` and `git mv skills/sdlc/ship skills/sdlc/merge-pr`. Set `name:` in each `SKILL.md`. Replace the symlinks `.claude/skills/{submit,ship}` and `.agents/skills/{submit,ship}` with links under the new names. `install.sh` globs `*/scripts/*`, so `ship_gates.sh` and `on_merge.sh` still install from the new folder.
- `Next:` lines come from `next_step.sh`, and the `--after` calls in `open-pr/SKILL.md:49` and `merge-pr/SKILL.md:50`. `skills/sdlc/next/tests/test_next_step.sh` holds the script output.

## Files
- `skills/sdlc/{open-pr,merge-pr}/` (moved) - `name:`, `--after <new>`, and any self-reference in the description or steps.
- `skills/sdlc/merge-pr/scripts/on_merge.sh:10` - comment "by ship" → "by merge-pr".
- `skills/sdlc/next/scripts/next_step.sh` - names, function names, header comments (`:362`, `:458`, `:479`, `:488`, `:522`, `:550`, `:555`, `:568`).
- `skills/sdlc/next/tests/test_next_step.sh` - `--after` args, asserts and the comment at `:41` (about 38 lines).
- `skills/sdlc/setup/assets/settings.schema.json:332,349` - descriptions name `merge-pr`; the key `specs.on_ship` stays.
- `.sdlc/scripts/{next_step.sh,on_merge.sh,settings.schema.json}` - refreshed with `sh skills/sdlc/setup/scripts/install.sh .`.
- `README.md` - the plugin row (`:11`), `ship --auto` (`:39`), the mermaid nodes (`:61-68`), the table rows (`:89`, `:93`). Add 2 rows to the "Renamed skills" table.
- `.claude/skills/*`, `.agents/skills/*` - 4 symlinks.

## Test plan
- `sh skills/sdlc/next/tests/run.sh` passes with the asserts on the new names (AC3).
- `sh skills/sdlc/merge-pr/tests/run.sh` and `sh skills/sdlc/setup/tests/run.sh` pass: the gate and on-merge scripts work from the moved folder and still install (AC1).
- `python3 skills/misc/create-skill/scripts/lint_skill.py skills/sdlc/<dir>` exits 0 for `open-pr` and `merge-pr` (AC1).
- `grep -rnwE 'submit|ship' skills README.md .sdlc/scripts .sdlc/templates CONTRIBUTING.md REVIEWING.md TESTING.md LABELING.md` lists only what Assumptions keeps; `ls .claude/skills/ship .agents/skills/submit` fails (AC2, AC4, AC5).
- After `/plugin` install from this branch, `/sdlc:merge-pr` is listed and `/sdlc:ship` is not (AC1, AC2, by hand).

## Assumptions
- These stay because they are not skill names or would break installed repos: the verb "ship" in prose (`to-tasks/references/slicing.md:7`, `to-ticket/references/sizing.md:12`), the setting `specs.on_ship`, the scripts `ship_gates.sh` and `on_merge.sh`, the workflow `sdlc-on-merge.yml`, and the `merge-pr/tests/test_ship_gates.sh` file that tests `ship_gates.sh`.
- PR #131 (#126) merges first and adds the "Renamed skills" section and the `/setup` re-run note. Build rebases on it; if it has not merged, add the section with these 2 rows and the note.
- `.sdlc/specs/archived/` and `.sdlc/task/` stay as they are.

## Open questions
- None.
