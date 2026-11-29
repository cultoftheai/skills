# Spec: Complete a story that has no acceptance criteria

Task: #166 (a story with no tasks, built as one task). Story: #166. Epic: #162.
Written against `163-plan-work-skill` at b2d200a (stacked on the open Code PR #171 of #163; nothing of #162 is on `main` yet).

## Data shape
- Input, from `plan-work` SKILL.md steps 2 and 3 in state `story without criteria` (routing row 6): an open story with no `## Acceptance criteria` heading, with its title, body and comments, and its parent epic with its title and body when it has one.
- Siblings: the other stories under the same epic, each with its title, body and `## Acceptance criteria` bullets, open or closed. They come from `## Read state` of the tracker reference run on the epic (GitHub: `gh issue view <epic> --json ...,subIssues`, then `--json title,body,state,issueType` per sub-issue; Jira: children by `parent = <key>` with their description; Linear: sub-issues with their description). A story with no parent has no siblings.
- Draft, shown before any write: the story's new body from `templates.story`, with its five sections in order (`## Problem`, `## Who it is for`, `## Outcome`, `## Acceptance criteria`, `## Out of scope`), each filled, no `<...>` placeholder left, about 30 lines at most. The title stays.
- Report data: the story link and whether it was edited, the duplicate found or none, what is missing when no criterion could be written, and the next step.

## Seam
- SKILL.md step 5 reads `playbooks/complete_story.md` and runs its steps; its last step goes to SKILL.md step 6, which prints the playbook's Output. The format stays as #163 set it: `# Complete a story`, the `State:` line, `## Steps`, `## Rules`, `## Output`, no frontmatter. Tracker calls stay "as the tracker reference says" (`## Read state`, `## Search`, `## Edit`); the playbook names no tracker command and never uses `## Create`.
- A test holds it as a dry run: a fresh agent follows SKILL.md and the playbook on a described tracker state and lists the questions, the draft and the tracker commands it would run, writing nothing. The repo has no test runner (`TESTING.md` is a stub).

## Files
- `skills/sdlc/plan-work/playbooks/complete_story.md` - keeps its seven steps and their names; changes:
  - Steps 1 and 2 (duplicate search, skipping the story itself): unchanged.
  - Step 3: drop the depth (light, medium, deep) and its confirm question. Ask only questions whose answer changes an acceptance criterion or the out-of-scope list; ask none when there is no such question (AC5). "Stop early" stays, reworded to "Stop early when no open question changes a criterion or the out-of-scope list."; "Read the code only to learn how the system behaves now, never to design." stays.
  - Step 4: fill every section of `templates.story` (the `assets/templates/story.md` fallback stays), no placeholder left (AC1). Keep the meaning of an existing Problem and Outcome, rewording only to fit the template; write a missing Outcome from the Problem and the parent epic's title and body, or from the Problem alone when there is no epic; write a missing Problem, Who or Out of scope from the story's title, body and comments, its epic and the answers; fold other text of the old body into the section it belongs to (AC2). Use the project's own terms from the story, its comments, its epic and the code; each criterion is behaviour that someone who did not write it can check without reading the code, with no class names, files, schema or how to build it (AC3). When the story has a parent epic, read the siblings as the Data shape says, and drop or rewrite each criterion that checks the same behaviour as a sibling criterion (AC4). At most about 30 lines (AC6).
  - Step 5: if no criterion can be written as observable behaviour, or another section cannot be filled from those sources, change nothing on the tracker, say what is missing and go to SKILL.md step 6; otherwise go to step 6 (AC7).
  - Step 6: show the whole draft, and name each piece of the old body that the draft leaves out. A correction goes to step 3, and steps 4 to 6 write and show a new draft (AC8).
  - Step 7: edit the story's body in place (`## Edit`); the title stays and no issue is created (AC1).
  - Rules: keep the implementation-detail rule; add "Create no issue, and edit nothing on the tracker before the person approves the draft" (AC1, AC8) and "Never repeat a criterion of a sibling story" (AC4).
  - Output: the edited story, and for the report: its link, the duplicate found or none, what is missing when nothing was edited, a fallback template when used, and the next step: run `plan-work` on the story to split it into tasks (AC9).

## Test plan
Dry run: a fresh agent runs `/plan-work <story>` by the text of `plan-work/SKILL.md` and this playbook on a described tracker state, reports each question, the draft and each tracker call it would make, and makes none.
- Story #20 under epic #10 with only `## Problem` and `## Outcome`: the run plans one `gh issue edit 20 --body-file` and no `gh issue create`; the draft has the five headings of `.sdlc/templates/story.md` in order and no `<...>` placeholder (AC1).
- The same story: the draft's Problem and Outcome say what the old ones said. A story with only `## Problem`: the draft's Outcome follows from that problem and the epic's goal (AC2).
- A hand-written story whose old body names a class and a table: no criterion in the draft names a class, file, table, column or build step, and a reader of the story alone can say whether each holds (AC3).
- Epic #10 with sibling #21 whose criteria include "A CSV export has one row per invoice": the run reads #10's state with its sub-issues and their bodies, and no criterion of the draft checks that behaviour (AC4).
- For each question asked, a different answer would change a criterion or an out-of-scope line of the draft; there is no depth question. A story whose criteria follow from its text gets no question (AC5).
- Every draft in these runs is about 30 lines at most (AC6).
- A story with the Problem "make billing better", no Outcome and no epic, where the answers give no behaviour: the run says what is missing and plans no edit (AC7).
- A story whose old body has a "## Notes" section with a class name: the draft shown names that class name as left out (AC1, AC3).
- No edit is planned before the approval point; a correction such as "drop the email criterion" gives a new draft shown again and still no write (AC8).
- The report links #20 and names `plan-work` on #20 as the next step (AC9).
- File checks: `grep -nE -- '--auto|unattended|to-ticket|to-tasks' skills/sdlc/plan-work/playbooks/complete_story.md` finds nothing; the file has no `---` line, one `# ` title, a `State:` line, `## Steps`, `## Rules` and `## Output`, and its last step ends with "Go to SKILL.md step 6."; `git diff --name-only origin/163-plan-work-skill -- skills README.md` lists only that file.

## Assumptions
- Stacked delivery (orchestrator decision): no PR of epic #162 is merged yet, and this run may not approve or merge any PR. This branch starts from `origin/163-plan-work-skill`, not `origin/main`, and the Spec PR targets `163-plan-work-skill`.
- Orchestrator decisions: this story owns only `complete_story.md`; `plan-work` SKILL.md, the other playbooks, the tracker references, the templates and `README.md` stay (#164 to #168 build in parallel, #169 owns the README). The #163 playbook format stays, and the playbook carries what it needs. No `--auto` and no unattended mode; no pointer to `to-ticket` or `to-tasks`; the next step points at `plan-work`, which then finds `story to split`.
- Every run is interactive, so "an interactive run" in AC8 is every run.
- A section other than the criteria that cannot be filled (no Problem or Who can be drawn from the story, its comments, its epic or the answers) stops the run like AC7, with no edit: AC5 allows no question about it, and AC1 needs every section filled.
- The duplicate search of #163 stays: an open issue with the same outcome stops the run before any question; closed matches do not.
- The depth question goes: AC5 allows only questions that change a criterion or the out-of-scope list.
- Only the body changes, as `## Edit` in each tracker reference gives it; the title and the tracker type stay.
- Siblings are read by running `## Read state` on the epic, because the state read of SKILL.md step 2 gives the parent but not its other children; this needs no change to a tracker reference. A sibling counts open or closed; "repeats" means it checks the same behaviour, not only the same words.
- Text of the old body outside the template sections goes into the section it belongs to; implementation detail in it is left out, by the playbook's rule, and step 6 names what is left out before the person approves.

## Open questions
- None.
