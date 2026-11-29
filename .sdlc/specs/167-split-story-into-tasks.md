# Spec: Split a story that has acceptance criteria into tasks

Task: #167 (a story with no tasks, built as one task). Story: #167. Epic: #162.
Written against `163-plan-work-skill` at 97d4ca0 (stacked on the open Code PR #171 of #163; nothing of #162 is on `main` yet).

## Data shape
- Input, from `plan-work` SKILL.md steps 2 and 3 in state `story to split` (routing row 8): an open story with an `## Acceptance criteria` heading and no sub-issues, with its title, body and comments.
- Draft task, shown before any write: a title; a body from `templates.task` with `## Goal` (what the task delivers, or for a foundation or prefactoring what it makes possible) and `## Acceptance criteria` (its criteria, each copied word for word from the story, or the line `None: it prepares the tasks it blocks.`); a role (vertical slice, shared foundation or prefactoring); its blockers, by the titles of other draft tasks.
- Created task: a sub-issue of the story with the type of the `subtask` kind in `issue.types`, that body, and a native blocked-by link to each blocker; its link is kept for the report.
- Report data: each task with its link and its blockers, or the one-task result, or a declined breakdown, or on a failed create the tasks created (with links) and those not created (with their criteria and blockers); a fallback template when used; the next step: `to-spec` on each task, `to-spec` on the story for one task, `plan-work` on the story again after a decline.

## Seam
- SKILL.md step 5 reads `playbooks/split_story_into_tasks.md` and runs its steps; its last step goes to SKILL.md step 6, which prints the playbook's Output. The format stays as #163 set it: `# Split a story into tasks`, the `State:` line, `## Steps`, `## Rules`, `## Output`, no frontmatter. Tracker calls stay "as the tracker reference says" (`## Create` with type, parent and blockers); the playbook names no tracker command.
- A test holds it as a dry run: a fresh agent follows SKILL.md and the playbook on a described tracker state and lists the breakdown and the tracker commands it would run, writing nothing. The repo has no test runner (`TESTING.md` is a stub).

## Files
- `skills/sdlc/plan-work/playbooks/split_story_into_tasks.md` - keeps its four steps and their names; changes:
  - Step 1, "A good task": keep the vertical-slice, one-PR and no-later-dependency bullets; replace "Avoid horizontal layer-only slices" with: a task that covers one layer only (such as backend-only or UI-only) is allowed only as a shared foundation or a prefactoring that another task builds on (AC3).
  - Step 1, new "Criteria" bullets: put each criterion of the story, word for word, in exactly one task; never split, merge or add a criterion; a foundation or prefactoring may take none (AC2).
  - Step 1, "Order": a shared foundation, and a prefactoring, each come first, and each task that needs it is blocked by it through a native blocked-by (AC4); drop the expand, migrate, contract line (AC3); the merge test for an edge stays (AC5).
  - Step 1, "Task body": the template line and its `assets/templates/task.md` fallback stay; the goal goes under `## Goal` and the criteria under `## Acceptance criteria`, or the `None: ...` line when it takes none (AC1); no title or goal names a file, class, schema or build step, and a criterion keeps the words of the story (AC6, AC2); edges stay native links, not text.
  - Step 1, new "Check" bullet: before step 2, check that every criterion of the story is in exactly one task and no task has another, that each one-layer task is a foundation or prefactoring that blocks a task, and that each edge passes the merge test; redraft until all hold (AC2 to AC5).
  - Step 2: unchanged; one task creates nothing and the report says to run `to-spec` on the story (AC7).
  - Step 3: show each task's title, goal, criteria and blockers; a change goes to step 1; a decline creates nothing, says so and goes to SKILL.md step 6 (AC8).
  - Step 4: create each task as a sub-issue of the story with the task type and its blocked-by links, blockers first, as `## Create` says, and keep each new task's link (AC1, AC4, AC9). If a create fails, create no more tasks and go to SKILL.md step 6 (AC2).
  - Rules: rule 1 adds "no files, class names, schema or steps" and that a criterion copied from the story keeps its words (AC6, AC2); rule 2 adds "and add no criterion that the story lacks" (AC2); new rule 3 "Create nothing on the tracker before the person approves the breakdown" (AC8).
  - Output: the task sub-issues, and for the report the data in Data shape: each task with its link and its blockers, the one-task result, a declined breakdown, or a failed create with the tasks not created and their criteria and blockers, a fallback template when used, and the next step (AC7, AC9).

## Test plan
Dry run: a fresh agent runs `/plan-work <story>` by the text of `plan-work/SKILL.md` and this playbook on a described tracker state, reports the breakdown and each tracker call it would make, and makes none.
- Story #30 under epic #10 with four criteria for a CSV and a PDF invoice export: the run plans one `gh issue create --type Task --parent 30 --body-file` per task (this repo's `issue.types.subtask` is `Task`), each body with `## Goal` and `## Acceptance criteria`; on Linear the same story plans no type and keeps `## Goal` (AC1).
- The same run: each `- [ ]` line of #30 is in exactly one task body, word for word, and no task body has a `- [ ]` line that #30 lacks (AC2).
- Story #31 whose two criteria both need a new stored invoice field: the breakdown has a foundation task first and both slices plan `--blocked-by` on it; each other task gives a result someone can use or see alone; no task covers one layer only unless it is that foundation (AC3, AC4).
- Story #30: the CSV and PDF tasks have no blocked-by between them (AC5).
- A story whose body names a class and a table: no task title or goal names a file, class, table, column or build step (AC6).
- A story with a criterion that names a class: the task copies that criterion word for word, and no task title or goal names a file, class, table, column or build step (AC2, AC6).
- Story #33 with one criterion: no `gh issue create` is planned and the report says to run `to-spec` on #33 (AC7).
- No create is planned before the approval point; the shown breakdown has each title, goal, criteria and blockers; on #31, "merge the two export tasks" gives a new breakdown of two tasks shown again; on #30, the same change leaves one task and the step 2 result; "no" plans no create (AC7, AC8).
- After approval on #31: the report lists each task with its link and its blockers, the foundation created before the slices. If the second create fails, the report links the foundation and lists the slices not created with their criteria and blockers (AC2, AC9).
- File checks: `grep -nE -- '--auto|unattended|to-ticket|to-tasks' skills/sdlc/plan-work/playbooks/split_story_into_tasks.md` finds nothing; the file has no `---` line, one `# ` title, a `State:` line, `## Steps`, `## Rules` and `## Output`, and its last step ends with "Go to SKILL.md step 6."; `git diff --name-only origin/163-plan-work-skill...HEAD -- skills README.md` lists only that file.

## Assumptions
- Stacked delivery (orchestrator decision): no PR of epic #162 is merged yet, and this run may not approve or merge any PR. This branch starts from `origin/163-plan-work-skill`, not `origin/main`, and the Spec PR targets `163-plan-work-skill`.
- Orchestrator decisions: this story owns only `split_story_into_tasks.md`; `plan-work` SKILL.md, the other playbooks, the tracker references, the templates and `README.md` stay (#164 to #168 build in parallel, #169 owns the README). The #163 playbook format stays, and the playbook carries what it needs. No `--auto` and no unattended mode; no pointer to `to-ticket` or `to-tasks`.
- Every run is interactive, so "an interactive run" in AC8 is every run.
- A shared foundation or a prefactoring may take no criterion of the story (AC2 forbids inventing one); its body then says `None: it prepares the tasks it blocks.` instead of a `- [ ]` line.
- Criteria are copied word for word, so AC2 can be checked by comparing lines.
- "The task type" is the type of the `subtask` kind in `issue.types`, as `## Create` in each tracker reference gives it. Linear has no types, so there the `## Goal` heading makes `plan-work` read the issue as a task.
- The expand, migrate, contract line goes: its contract task is built on by no task, so AC3 would not hold for it. A wide change that does not fit one PR is cut into prefactorings, each blocking the tasks that need it.
- Blockers are shown by title, since no task exists before approval; the report gives links.
- A declined breakdown ends the run with nothing created; the next step is `plan-work` on the story again.
- A failed create is not rolled back or retried: the report names the tasks created and lists the rest with their criteria and blockers, so no criterion or edge is lost. A new `plan-work` run then finds `story with tasks`, which has no playbook, so the person creates the rest.

## Open questions
- None.
