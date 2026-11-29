# Spec: Revert all auto-labeling features from skills

Task: #141 (an S story, one task). Story: #141. Design: none.
Size: S, kept. The owner overrides the L triggers in the issue. 11 skills and README, about 200 changed lines, mostly deleted. No risk path.
Blocked by PR #142 (#135): it deletes `next` and the scripts and inlines the label commands this task removes. Paths and steps below are as on #142's tree. Start only after it merges, and re-check each cited step then.

## Data shape
- The size is only the `## Size` line in the issue body. For `document`, a task with no `## Size` line is not XS. `retro` handles it as its Files entry says.
- Settings keys stay. No skill reads `issue.stages`, `issue.size_field` or `guides.labeling`, and `setup` no longer asks them. Their defaults in `setup/references/settings.json` stay.

## Seam
- Each `## Size` section in a `tracker_*.md` (to-ticket, to-tasks, to-spec, design) says to rewrite the `## Size` line in the body, or append a `## Size` section when the body has none (`gh issue edit --body-file`; on Jira and Linear, update the description). It sets no label and no estimate. Every caller that raises a size keeps working through this.
- Each `## Stage` section in a `tracker_*.md` (to-ticket, to-tasks, to-spec, design, implement-spec) is deleted, with every step that calls it. Each "Add labels" sentence goes too. Issue reads and "Read the issue with its title, body, labels" steps drop `labels` and add `state`. The Jira and Linear tracker references of to-spec, design, to-tasks and implement-spec get the open rule that to-ticket's already has: Jira status category not `done`, Linear state type not `completed` or `canceled`.
- Gates need an open issue and read files, not stages: `design` an L story (by its `## Size` line) with no sub-issues and no merged design, `to-tasks` a merged design for an L story (by its `## Size` line), `to-spec` a task with no merged spec, `implement-spec` a merged spec. "Merged" means `<specs.path>/<n>-*.md` excluding `*-design.md` and `<specs.archive_path>/` (a design: `<n>-*-design.md`) or the legacy `<task.path>/<n>/SPEC.md` (`DESIGN.md`) on `origin/<default_branch>`. With `direct` delivery, which set `shaped` on commit before, every gate also counts the `## SPEC.md` (`## DESIGN.md`) issue comment when `spec.storage` is `issue_comment`, and the gates in `to-spec`, `design` and `to-tasks` also count the file on the local `spec/<n>-*` or `design/<n>-*` branch (`to-tasks` reads it with `git show <branch>:<path>`). `implement-spec` keeps needing it on `origin/<default_branch>`, as today.
- Stage words go from args, descriptions and README rows: "a `shaped` task" becomes "a task with a merged spec", "a shaped L story" becomes "an L story with a merged design", "a `ready` task" becomes "a task".

## Files
- `to-ticket/SKILL.md` steps 1 and 9, Output: no labeling guide, no labels, no size or stage set. The `## Size` line in the body stays.
- `to-tasks/SKILL.md` description, args, steps 1, 2, 3, 5, 7 and Output; `references/slicing.md` (M story over `m_max_tasks`), `auto_mode.md`. Step 5 and slicing set the story's `## Size` line.
- `to-spec/SKILL.md` description, args, steps 2, 3, 9 and Output; `references/delivery.md` Spec PR and Direct delivery bullets: no stage, no "keep `ready`".
- `design/SKILL.md` description, args, steps 2, 3, 9 and Output; `references/delivery.md` Design PR and Direct delivery bullets.
- `implement-spec/SKILL.md` description, args, step 2 and Output (no "task `in-progress`").
- `open-pr/SKILL.md` description ("moves the issue to review") and step 5: drop the `review` stage.
- `merge-pr/SKILL.md` step 5 and Output ("the stage set on each issue"); `references/after_merge.md`: delete the stage bullets and the "Set a stage" paragraph, and the "skips a stage that is set" sentence. Keep the `gh pr view` read and the stop when not `MERGED`, under `## Cleanup PR`. The cleanup runs for a Code PR that closes issues, not one that "set `done`".
- `verify-spec/SKILL.md` step 3: drop `labels` from the issue read.
- `document/SKILL.md` gh dependency, steps 2 and 3: XS only when the task's `## Size` line says XS.
- `retro/SKILL.md` gh dependency and step 6: compare the task's own `## Size` line with the merged PR. When the task has none, compare the parent story's line with all merged PRs of the story's tasks. When neither has one, skip the check and say so.
- `setup/SKILL.md`: description without stage and size labels, steps 3 to 5 and Rule 2 leave `issue.stages`, `issue.size_field` and `guides.labeling` out of the check, detection and questions: an existing value is kept as it is, a missing one gets its default from `references/settings.json` without asking, delete step 7 (Offer labels), renumber, and fix the step references this shifts (step 2 "go to step 9"; `walkthrough.md` "go to step 9", "step 8 copies in"; `auto_mode.md` "Skip steps 7 and 8", "step 9 report"), drop "labels" from the gh dependency and Output. `references/trackers.md`: drop the `issue.stages` and `issue.size_field` fills, the label lines and the label table. `references/walkthrough.md`: drop `guides.labeling`, `issue.stages`, `issue.size_field`; `issue.estimation` defaults to `tshirt` with no `gh label list`, and its question says "sizes XS to XL", not "size labels". `auto_mode.md`: drop labels.
- `README.md`: setup step and migration note without labels, `implement-spec` row without "shaped", flow diagram edge `retro -->|next ready task|` without "ready". Delete `LABELING.md`. Set `guides.labeling` to `null` in this repo's `.sdlc/settings.json`.

## Test plan
- ``grep -rnE 'label|issue\.stages|size_field|\b(shaped|in-progress)\b|`(ready|blocked)`|`(review|done)` stage|at `done`|stage (is set|set on|to)|set the stage|moves the issue|\bready (L |M |S |user )?(story|task)|issue stage|size and stage' skills README.md --exclude=settings.json`` lists only `create-skill` flow-graph node-label rules, research's description and "Label findings", `document` rule 4, and the `setup/SKILL.md` lines that leave the three kept keys out (AC1-4, AC8).
- `/to-ticket`, `/to-tasks`, `/to-spec`, `/design`, `/implement-spec` on a scratch GitHub issue: its labels match before and after (AC1). One resize updates only the `## Size` line.
- Read the Jira and Linear `tracker_*.md`: no status, estimate or label write is left (AC2).
- `/setup` on a scratch repo: no label offer, no labeling, stage or size field question (AC4).
- `/document` on an XS-sized issue skips; `/retro` reads the `## Size` line (AC6, AC7).
- `test ! -e skills/sdlc/next` passes (AC5).
- Gates on scratch issues with no stage labels, with `pr` delivery: `to-spec` on a task with an open Spec PR runs, and after the PR merges it stops; `implement-spec` stops before the spec merges and runs after; `design` on an L story with a merged design stops; `to-tasks` on an L story stops before its Design PR merges; each stops on a closed issue. With `direct` delivery: `to-spec` stops once its spec is committed on `spec/<n>-*`; `to-tasks` runs on that branch's design; with `issue_comment` storage, the `## SPEC.md` comment lets `implement-spec` run.
- The PR description lists each removed behaviour (AC9).

## Assumptions
- PR #142 merges first. It deletes `next`, so AC5 has no subject left and needs no change here. The owner confirmed on 2026-11-29 that #142's deletion meets AC5. The AC9 PR description says so, and claims no `next` change. If `skills/sdlc/next` still exists when this starts, stop and re-size: AC5 then needs `next_step.sh` changes.
## Open questions
- None.
