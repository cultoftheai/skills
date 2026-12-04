# Spec: Give each unattended file its levels, decisions and hand-off

Task: #320. Story: #317.
Shared contract: the autonomy contract of story #317 (`autonomy.level` `step`, `roles`, `full`, `autonomy.full_repos`, the `Hand-off:` line, ADRs 107 to 109). Written against `main` at f3d2b4b.

## Data shape
- The activator gives the run its level: `step`, `roles` or `full`. Each brief of a subagent carries `Level: <level>`.
- Each of `plan-work`, `produce` and `verify` `references/unattended.md` gets:
  - a `Level:` paragraph at the top of `## Run`;
  - a `## Answers at full` table after `## Answers`, taken first at `full`, whose last row decides any other question;
  - a `Levels` column in `## Hard stops` (`any`, `step, roles`, `full`, `roles`);
  - one last report line `Hand-off: <command with targets>` or `Hand-off: none`.
- A decision at `full`: the smallest choice that meets the acceptance criteria, written under `## Assumptions` of the spec or issue that the step works on, and listed in the report.
- `produce` at `roles`: a verify step ends the task with `Hand-off: /sdlc:verify <pr>`.
- `produce` at `full`: at a row that names `merge.md`, check `autonomy.full_repos` again, then run `/sdlc:produce <ptarget>`. `merge.md` posts `<prefix> [approval] unattended run at autonomy.level full` and gets `merge` typed by the run. A refused merge stops.
- `verify` hands off `/sdlc:produce <target>` after a failed check, and at `all checked` when it ran a check or the level is `full`.
- `plan-work` hands off `/sdlc:produce <leaves>`.

## Seam
- The three unattended files, and one rule in `produce/playbooks/merge.md`. The activator (#319) reads the `Hand-off:` line and passes the level. Settings keys come from #318. The repo has no test runner (`TESTING.md`); file checks and desk runs hold it.

## Files
- `skills/sdlc/{plan-work,produce,verify}/references/unattended.md`.
- `skills/sdlc/produce/playbooks/merge.md` - rule 5.
- `docs/adr/0107`, `0108`, `0109`.

## Test plan
- AC1: at `step` every row of `## Answers` and every stop of today holds; `git diff origin/main` only adds full rows, the `Levels` column and the `Hand-off:` line.
- AC2: `produce` `## Run` step 3 and `## Hard stops` stop a verify step at `roles` with `Hand-off: /sdlc:verify <pr>`.
- AC3: each `## Answers at full` ends with the decide row; each brief says where a decision is written.
- AC4: `produce` runs the full guard before `/sdlc:produce` at a merge row; its `## Answers at full` answers `merge.md` steps 4 and 5; `Merge refused` is a hard stop.
- AC5: each `## Report` ends with the `Hand-off:` line.
- Lint of `create-skill` on `plan-work`, `produce` and `verify`, every named path exists, `claude plugin validate skills/sdlc`, desk run on an issue of this repo.

## Assumptions
- At `full`, Duplicate, Criteria missing and Invalid shape still stop `plan-work`: they are results of a playbook, not questions, and a fix of the tree would change issues the run did not write.
- `verify` never merges at any level. The merge at `full` runs only in `produce`.

## Open questions
- None.
