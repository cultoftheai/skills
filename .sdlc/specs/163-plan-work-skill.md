# Spec: Add the planning skill and its playbooks

Task: #163 (a story with no tasks, built as one task). Story: #163. Epic: #162.
Written against `main` at 8fc4749. `to-ticket` and `to-tasks` stay as they are (#169 removes them).

## Data shape
- Input: an issue number or key, or anything else as a loose description (text or a file path, as `to-ticket` takes it).
- Tracker state, read before anything changes: the issue's title, body, comments, kind and state, its parent (with its kind), each child issue (with its kind and state), its blocked-by links, on a story whether the body has an `## Acceptance criteria` heading, and on an epic its story lines: the text after the `- ` of each bullet after `## Stories`, up to the next heading or the first line that is neither a bullet nor blank. There are three kinds: epic, story and task. Kind is the tracker type matched through `issue.types`; the keys `task` and `subtask` both give the kind task, so a type that only those two keys share gives one kind; when the type gives no kind or more than one of the three kinds (Linear, a repository with no types, an issue with no type, or a type that two of the three kinds share), kind comes from the body, checking these headings in this order wherever they stand in the body: `## Stories` makes an epic, else `## Problem` a story, else `## Goal` a task; a body with none of them has no kind.
- States, named in this order, first match wins: `invalid shape` (the issue's own parent pair or any sub-issue pair is not story under epic or task under story), `closed`, `raw description` (loose text, or an issue with no kind), `epic with missing stories` (a story line that neither holds a child's number or key as a whole reference, such as `#42` or `ABC-12`, so `#42` does not hold `#4`, nor is the whole title of a child, ignoring case), `epic complete`, `story without criteria`, `story with tasks`, `story to split`, `task in place`.
- Routing, one playbook per state: `raw description` → `frame_raw_description.md`, `epic with missing stories` → `create_missing_stories.md`, `story without criteria` → `complete_story.md`, `story to split` → `split_story_into_tasks.md`, `invalid shape` → `report_invalid_shape.md`. `closed`, `epic complete`, `story with tasks` and `task in place` have no playbook: they get the state and the next step (`plan-work` on each story, `to-spec` on each task or the task, nothing for a closed issue) and no tracker change.

## Seam
- `plan-work/SKILL.md` is the router: 1 Load settings (as `to-ticket` step 1, reads one `references/tracker_*.md`), 2 Read the input (`No tool` goes to 6), 3 Name the state (the order and routing table above; tells the person the state before any change), 4 Anything to plan? (`No` goes to 6), 5 Run the playbook ("Read `playbooks/<file>.md` and run its steps"), 6 Report. It holds no playbook step.
- Each `playbooks/<file>.md` is the seam that #164 to #168 change, one file each. Format, no frontmatter: `# <Title>`, a `State:` line, `## Steps` (numbered; the last returns to SKILL.md step 6), `## Rules`, `## Output`. A playbook uses the tracker reference that step 1 loaded and reads no file from `references/`, so the content it carries over sits in the playbook.
- A test holds it on scratch tracker issues, one per state. The repo has no test runner (`TESTING.md` is a stub).

## Files
- `skills/sdlc/plan-work/SKILL.md` (new) - house format from `skills/misc/create-skill/references/templates/SKILL_TEMPLATE.md`: `name: plan-work`, description in the `Use when ... Not for` form, `argument-hint: "<description|issue>"`, Args, no Flags, Flow Graph, the six steps, Rules (name the state before any change; run at most one playbook), Output.
- `skills/sdlc/plan-work/references/tracker_github.md`, `tracker_jira.md`, `tracker_linear.md` (new) - `## Read state` (GitHub: `gh issue view <n> --json title,body,state,comments,issueType,parent,subIssues,blockedBy`, then `--json title,state,issueType` for the parent and each sub-issue; Jira: summary, description, status, comments, issue type, parent, the children from JQL `parent = <key>` with their types, and `Blocks` links; Linear: title, description, state, comments, parent, sub-issues and `blocks` relations), then `## Search`, `## Create` (with `--type`, `--parent`, `--blocked-by`), `## Edit`, `## Comment` merged from the `to-ticket` and `to-tasks` tracker references. The `--auto` lines go; a missing Jira or Linear tool stays "ask the person to connect one".
- In every carried-over step, "go to step 9" (`to-ticket`) and "go to step 8" (`to-tasks`) become "go to SKILL.md step 6", and "step 4"-style jumps point at the playbook's own steps.
- `skills/sdlc/plan-work/playbooks/frame_raw_description.md` (new) - `to-ticket` steps 2 to 8 and its `references/story.md`, for loose text or an issue framed again in place.
- `playbooks/complete_story.md` (new) - `to-ticket` steps 2 to 8 for one story framed again (skip itself as a duplicate, story part of `references/story.md`, edit the body in place).
- `playbooks/split_story_into_tasks.md` (new) - `to-tasks` steps 4 to 7 and its `references/slicing.md`, with the one-task result.
- `playbooks/create_missing_stories.md` (new) - names each `## Stories` line with no child issue; creates nothing.
- `playbooks/report_invalid_shape.md` (new) - names the state as `invalid shape` and each pair that breaks it; changes nothing.
- `skills/sdlc/plan-work/assets/templates/epic.md`, `story.md` (copies of `to-ticket/assets/templates/`), `task.md` (copy of `to-tasks/assets/templates/`) (new) - `setup` step 7 copies the templates of every skill, so it offers these with or without the old skills. `setup` is unchanged.
- `.claude/skills/plan-work`, `.agents/skills/plan-work` (new) - symlinks to `../../skills/sdlc/plan-work`.
- `README.md` - add `plan-work` to the `sdlc` row of the Plugins table and a row to "What each skill does". The diagram and the `to-ticket`/`to-tasks` rows stay (#169).

## Test plan
- `test -f skills/sdlc/plan-work/SKILL.md && test -e .claude/skills/plan-work/SKILL.md && test -e .agents/skills/plan-work/SKILL.md`; `grep -rn -- '--auto\|auto_mode' skills/sdlc/plan-work` finds nothing; the create-skill step 9 lint rules hold for `plan-work`, and each `references/`, `assets/` and `playbooks/` path in SKILL.md exists (AC1).
- `ls skills/sdlc/plan-work/playbooks` lists the five files; `find skills/sdlc/plan-work/playbooks -name SKILL.md` and `grep -l '^---' skills/sdlc/plan-work/playbooks/*` find nothing; after `/plugin` install from this branch, `/sdlc:plan-work` is listed and no playbook is a skill or a slash command (AC1, AC2).
- On scratch issues, one per state above, `/plan-work <n>` prints the state it found before any tracker write, and runs only the playbook in the routing table; the five playbook states each reach a different file (AC3, AC4).
- A story with criteria under a story, and a closed task with a sub-issue: both report `invalid shape` (AC5).
- A story with tasks, a task under a story, a closed issue and an epic whose stories all exist: each reports its state and next step, and `gh issue view <n> --json updatedAt` matches before and after (AC6).
- The same brief to `/to-ticket` and `/plan-work`, the same criteria-less story framed again, and the same story to `/to-tasks` and `/plan-work`: issues, body and tasks match (AC7).
- An epic with one `## Stories` line that has no child: the report names that line and `gh issue list --state all` shows no new issue (AC8).
- `cmp` each `plan-work/assets/templates/*.md` with its `to-ticket` or `to-tasks` copy; `/setup` on a scratch repo with a copy of `skills/sdlc` without `to-ticket` and `to-tasks` offers the epic, story and task templates; with both copies present, it asks keep or override for the second copy of each (AC9).
- `grep -n 'plan-work' README.md` shows the Plugins row and the "What each skill does" row (AC10).

## Assumptions
- Orchestrator decisions: the skill is `skills/sdlc/plan-work/` in the house format, with the two symlinks; SKILL.md is the router and holds no playbook behaviour; playbooks are snake_case files in `playbooks/`, one per state, with no frontmatter and no SKILL.md, all five present after this task; no `--auto` and no `auto_mode.md`; `to-ticket` and `to-tasks` stay; `setup` offers the epic, story and task templates from `plan-work`. `/poteto-mode` is only the model, not a dependency.
- `invalid shape` is named even before `closed`, as AC5 says "ahead of every other state".
- A story with no criteria routes to `complete_story.md` even when it has tasks; `story with tasks` means a story with criteria and task sub-issues.
- A task with no parent is `task in place`: it forms no pair, so it is not an invalid shape.
- When the tracker type gives no single kind (a `null` type key, an issue with no type, or a type that two of the three kinds share; `task` and `subtask` sharing `Task` give one kind), kind comes from the template headings, so a Linear issue and a typed GitHub issue route alike. A story line also matches a child by its key, so Jira and Linear children count. Both rules were widened after the local review of the build (orchestrator decision in place of the person).
- The tracker references are router files shared by all playbooks; the story and slicing rules are copied into the playbooks that use them, so #164 to #168 each touch one file.
- Until #169 the three templates exist twice with the same content. `setup` stays unchanged and, in that window, asks keep or override for the second copy of each; either answer gives the same file.
- The story-line match is plain on purpose (a whole number or key, or the whole title), so an epic that `to-ticket` wrote with outcome lines can read as missing stories. In this version that only names lines and creates nothing; #165 owns the final rule.
- `split_story_into_tasks.md` gets the story's comments from the state read, as `to-tasks` step 2 reads them today.

## Open questions
- None.
