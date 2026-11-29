# Spec: Report an invalid tracker shape

Task: #168 (a story with no tasks, built as one task). Story: #168. Epic: #162.
Written against `163-plan-work-skill` at 610cfbb (stacked on the open Code PR #171 of #163; nothing of #162 is on `main` yet). `plan-work` SKILL.md step 5 runs the playbook for the state `invalid shape` (routing row 1).

## Data shape
- Input: the state read of SKILL.md step 2, where routing row 1 matched: the issue with its kind, its parent with its kind, and each sub-issue with its kind and state. Kind is `epic`, `story`, `task` or no kind.
- Broken pair: the issue under its parent, or a sub-issue under the issue, that is not a story under an epic or a task under a story, open or closed. Each one gets a report line: the child's link, kind and `closed` when closed; the parent's link and kind; the expected shape; one step for the person.
- Link: the web URL of the issue as the tracker tool gives it (GitHub `url`, which `parent` and `subIssues` carry; Linear `url`; Jira `<site>/browse/<key>`, where `<site>` is the scheme and host of the `self` URL that the Jira tool gives for the issue). When the state read lacks it (on GitHub, for the input issue itself), the playbook reads the issue again for it. That is a read, not a change. When no URL can be had, the line gives the number or key and says the link is missing.
- Report data: the state, one line for each broken pair, a conflict line for each issue that two steps make two kinds, the line `Nothing was changed on the tracker.`, and the next step: take the steps, then run `plan-work` on the issue again.

## Seam
- `skills/sdlc/plan-work/playbooks/report_invalid_shape.md` is the only change. The format stays as #163 set it: `# Report an invalid shape`, the `State:` line, `## Steps` (the last goes to SKILL.md step 6, which prints the playbook's Output), `## Rules`, `## Output`, no frontmatter. The playbook writes nothing to the tracker and names no tracker command.
- A test holds it as a dry run: a fresh agent follows SKILL.md and the playbook on a described tracker state and lists the report and each tracker call it would make, writing nothing. The repo has no test runner (`TESTING.md` is a stub).

## Files
- `skills/sdlc/plan-work/playbooks/report_invalid_shape.md` - the `State:` line adds "It reports the shape and changes nothing." New steps, rules and output:
  1. **Find the broken pairs** - as now, and take closed sub-issues too. Check every pair. Do not stop at the first broken one (AC2).
  2. **Name each pair** - one line for each broken pair: `<child link> (<kind>) under <parent link> (<kind>): expected <shape>. Step: <step>.` Use the links from the Data shape, `no kind` for an issue that has none, and `closed` after a closed child (AC1).
     - Expected shape, by the child's kind: a task - `a task under a story`; a story - `a story under an epic`; an epic - `an epic with no parent`; no kind - `a story under an epic or a task under a story` (AC1).
     - Step: the first row that matches gives the one step of the pair, and each step leaves that pair valid. It can break another pair, such as the pair of the changed issue under its own parent, and the next run of `plan-work` names that pair (AC3). 1 - an epic under any parent: take it out from under its parent. 2 - a child with no kind: under an epic, make it a story; under a story, make it a task; under a task, make it a task and move it under a story; under a parent with no kind, make the parent an epic and the child a story. 3 - a story or a task under a parent with no kind: make the parent an epic over a story or a story over a task. 4 - a task under an epic: create a story under the epic and move the task under it. 5 - a task under a task: move it under a story, such as the story of its parent. 6 - a story under a story: make it a task of that story when it is one slice of it, else move it under an epic. 7 - a story under a task: move it under an epic. To make an issue a kind is to set its tracker type: the value of `issue.types` for that kind, or of `subtask` for a task under a story. Where SKILL.md step 2 takes the kind from the body (a tracker with no types, or a type that two kinds share), it is also to give its body the heading of the kind (`## Stories`, `## Problem` or `## Goal`) and take out the heading of any other kind.
     - Conflict: when the steps of two lines make one issue two different kinds, one line after them names the issue and both kinds, and says to take one of the two steps, then run `plan-work` again (AC3).
  3. **Report** - add the line `Nothing was changed on the tracker.` and the next step from the Data shape. Go to SKILL.md step 6 (AC5).
  - Rules: 1 - create, edit, move, close, link or comment on no issue. Read only. If the person asks for a fix during the run, do not make it: name the step for them to take (AC4). 2 - name every broken pair, not only the first (AC2).
  - Output: for the report, the state `invalid shape`, one line for each broken pair, a conflict line for each issue that two steps make two kinds, the line `Nothing was changed on the tracker.`, and the next step (AC1 to AC3, AC5).

## Test plan
Dry run: a fresh agent runs `/plan-work <issue>` by the text of `plan-work/SKILL.md` and this playbook on a described tracker state. It reports what it would print and each tracker call it would make, and makes none.
- Epic #10 with story #11, open tasks #12 and #13 and closed task #14 directly under it: the report has one line each for #12, #13 and #14 (#14 marked `closed`), each with its URL, `task`, parent #10 with its URL and `epic`, `expected a task under a story`, and the step to create a story under #10 and move the task under it. #11 has no line (AC1 to AC3).
- Epic #40 under epic #41, with task #42 under #40: two lines, `#40 (epic) under #41 (epic)` with the step to take it out from under #41, and `#42 (task) under #40 (epic)`. The URL of #40, which the state read does not give, comes from a read (AC1, AC2).
- `/plan-work 20` on task #20 under task #21, `/plan-work 30` on story #30 under task #31, and `/plan-work 50` on epic #50 whose child #51 has no type and none of the kind headings: each gives one line with the expected shape and the step of rows 5, 7 and 2 ("make it a story"). Every step, if taken, leaves a story under an epic or a task under a story. On Jira, each line gives a `<site>/browse/<key>` link (AC1, AC3).
- `/plan-work 60` on issue #60 with no kind, with story #61 and task #62 under it: two lines by row 3 (make #60 an epic over a story; make #60 a story over a task) and one `Conflict:` line for #60 that names both kinds (AC3).
- On #10, the person replies "fix them for me" when the run names the state `invalid shape`: no change is planned, and the run names the steps instead. Each run above has a stand-in `gh` first on `PATH` that logs every call and refuses writes; the log has only `gh issue view` calls: no `gh issue create`, `edit`, `close` or `comment`, and no sub-issue, parent or blocked-by change (AC4).
- Every report above has the line `Nothing was changed on the tracker.` and the next step `plan-work` on the issue again (AC5).
- File checks: `git diff --name-only origin/163-plan-work-skill...HEAD -- skills README.md` lists only the playbook. `grep -c '^---' skills/sdlc/plan-work/playbooks/report_invalid_shape.md` is 0. `grep -nE -- '--auto|unattended|to-ticket|to-tasks' skills/sdlc/plan-work/playbooks/report_invalid_shape.md` finds nothing. The file has one `# ` title, a `State:` line, `## Steps`, `## Rules` and `## Output`, and its last step ends with "Go to SKILL.md step 6.".

## Assumptions
- Stacked delivery (orchestrator decision): no PR of epic #162 is merged yet, and this run may not approve or merge any PR. This branch starts from `origin/163-plan-work-skill`, not `origin/main`, and the Spec PR targets `163-plan-work-skill`.
- Orchestrator decisions: this story owns only `report_invalid_shape.md`. `plan-work` SKILL.md, the other playbooks, the tracker references, the templates and `README.md` stay as they are (#164 to #168 build in parallel, #169 owns the README). The #163 playbook format stays, and the playbook carries what it needs. No `--auto` and no unattended mode. No pointer to `to-ticket` or `to-tasks`.
- "Under it" in AC2 means the pairs that routing row 1 checks: the issue under its parent and each direct sub-issue under the issue. A deeper pair shows when `plan-work` runs on that child. Which shapes are invalid is #163's.
- "Its type" in AC1 is the kind that SKILL.md step 2 reads (from the tracker type through `issue.types`, or from the body), since the shape is checked on it and Linear has no types.
- A closed child in a wrong place is named too, marked `closed`, because routing row 1 counts it.
- A step is a suggestion for the person. The playbook gives one step for each pair and offers to take none. An epic in a wrong place is taken out from under its parent, not made a story, because its own stories would then sit under a story.
- Every run is interactive, so "an interactive run too" in AC4 is every run. A read of an issue's URL is not a change.
- The GitHub `## Read state` asks for no `url` for the input issue itself. The playbook reads the URL instead of changing `tracker_github.md`.

## Open questions
- None.
