# Unattended

An unattended run of `plan-work` takes a loose description, an epic or a story, and plans it with no person to answer. It runs the playbooks of SKILL.md step 3 one at a time, on each issue that it creates or reaches, until every leaf is ready to pick: a `task in place`, or a story whose split gave one task, which `produce` takes as its own task.

## Run

Level: the activator gives the level: `step`, `roles` or `full`. Put it in the brief. At `step` and `roles` the run is as below. At `roles` only the activator changes: it asks the person before it runs the hand-off. At `full` each question gets a decision from `## Answers at full`, so the run does not stop on an open or unanswered question.

1. **Load settings** - Load the settings as SKILL.md step 1 says. When `.sdlc/settings.json` does not exist, stop with "No settings". Never run `setup`.
2. **Name the state** - The queue starts with the target: an issue, or the loose description. Take the first item of the queue. Read its state and name it as SKILL.md steps 2 and 3 say. Read only: change nothing on the tracker.
3. **Stop or pass** - Take the first match:
   - The `until` state that the activator gave: leave the issue and every issue under it, keep "reached <state>", and go to step 6.
   - `invalid shape`: run its playbook in step 4. It changes nothing. Then stop with "Invalid shape" and go to step 6.
   - `closed` or `task in place`: the issue is done. Go to step 6.
   - `epic complete`: add each open child story to the queue. Go to step 6.
   - `story with tasks`: add each open task sub-issue to the queue. Go to step 6.
   - A state with a playbook: go to step 4.
4. **Run the playbook** - Start one fresh subagent with the brief below. Never fork, and never run a playbook in this session. Fill `<target>` with the issue, or for a loose description with the path of a temporary file outside the repository that holds its text, since SKILL.md step 2 reads a description from a file path, `<expected>` with the state of step 2, and `<level>` with the level of the run. Put nothing else from this run in the brief.

   ```
   Goal: run `/sdlc:plan-work <target>` once, with no person to answer, and report its result.

   - Run the skill with exactly this target. Add no flag.
   - The skill names its state before any change. When it names another state than `<expected>`, change nothing and stop with the cause "state mismatch: <expected> expected, <found> found".
   - Level: <level>. Answer each question from `references/unattended.md` ## Answers of plan-work, and at level full first from its ## Answers at full. When no row matches, stop and name the question.
   - When the playbook ends with nothing written, such as a duplicate or missing criteria, give `result: stop` with that cause.
   - Never approve a PR, never post an [approval] comment, never type merge, and never run merge.md, setup or produce.

   Give the report of the skill. Then end your reply with these lines:

   result: done|stop
   state: <the state that the skill named>
   ran: <the playbook that ran, or none>
   issues: <created #n or edited #n for each issue written, `one task` when the split gave one task, or none>
   stop: <cause> - <target>          (only when result is stop)
   ## Assumptions
   - <playbook> <point>: <answer>
   ```
5. **Read the result** - When the result is `stop`, or the reply has no result, keep its cause and target as a stop of the issue and go to step 6. Add its `## Assumptions` lines to the run. When the split gave `one task`, the story is done: go to step 6. When a loose description created no issue, keep a stop for the description and go to step 6. Otherwise put the issue back first in the queue: for a loose description, the story or the epic that it created. Name its state again as in step 2. When the state, the issue, its body and its sub-issues are the same as before the playbook, stop with "no progress" and go to step 6. Otherwise go to step 3.
6. **Next** - When the queue is empty, give the report. Otherwise go to step 2.

## Answers

The answers a playbook gets in place of the person. A playbook is a file in `playbooks/` of this skill. Write one line under `## Assumptions` of the report for each answer, as `<playbook> <point>: <answer>`.

| Playbook | Point | Answer |
| --- | --- | --- |
| `frame_raw_description.md` | Step 3, ask questions | Ask none. Plan only the outcomes that the description names: add none and drop none. When it reads two ways within them, take the reading with fewer outcomes. When the answer changes the scope, the data model or a public contract and the description cannot answer it, stop and name the question. |
| `complete_story.md` | Step 3, ask questions | Ask none. Write criteria only for behaviour that the story, its comments and its epic name, and put each behaviour they leave open under `## Out of scope`. When the answer changes the scope, the data model or a public contract and those sources cannot answer it, stop and name the question. |
| `frame_raw_description.md`, `complete_story.md` | Step 6, approved? | Add a `## Assumptions` section at the end of each body of the draft: the line `- Approved by an unattended plan-work run, with no person.` and one line for each answer that this run gave for that issue. Keep the lines of an `## Assumptions` section of the old body. Then approve the draft. |
| `create_missing_stories.md` | Step 3, approved? | Add the `## Assumptions` section, as for step 6 of `frame_raw_description.md`, after `## Problem` and `## Outcome` of each draft. It is the only section that step 2 does not draft. Then approve the drafts. |
| `split_story_into_tasks.md` | Step 3, approved? | Add the `## Assumptions` section, as for step 6 of `frame_raw_description.md`, at the end of each task body. Then approve the breakdown. |
| `report_invalid_shape.md` | Rule 1, a fix of a broken pair | Make no fix. Stop with "invalid shape" and the lines of the report. |
| any | A correction or a decline of a draft | Give none. |
| any | Any other question | Stop and name the question. |

## Answers at full

At `full`, a row of this table wins over a row of `## Answers` for the same point. Its last row takes the place of the last row of `## Answers`. A decision is an answer: write it under `## Assumptions` of the issue body, as the approval rows of `## Answers` say, and in the report.

| Playbook | Point | Answer |
| --- | --- | --- |
| `frame_raw_description.md` | Step 3, a question that changes the scope, the data model or a public contract | Take the smallest choice that meets the outcomes of the description. |
| `complete_story.md` | Step 3, a question that changes the scope, the data model or a public contract | Take the smallest choice that meets the story and its epic. |
| any | Any other question | Take the smallest choice that meets the acceptance criteria, write it down as above, and go on. |

## Hard stops

A stop holds the issue and every issue under it, and the run goes on with the rest of the queue. A stop marked "Ends the run" ends the whole run.

| Stop | Levels | When | Report |
| --- | --- | --- | --- |
| No settings | any | `.sdlc/settings.json` does not exist | `Run /setup first.` Ends the run. Target: the repository. |
| No tracker tool | any | SKILL.md step 2 finds no tool for `issue.tracker` | The missing tool. Ends the run. Target: the target of the run. |
| Tracker error | any | A read, a create or an edit on the tracker fails | The command and its error, and for a split the tasks created and the tasks not created. Ends the run. Target: the issue. |
| Duplicate | any | Step 2 of `frame_raw_description.md` or `complete_story.md` names a duplicate | Each duplicate with its link. Target: the issue or the description. |
| Criteria missing | any | Step 5 of `frame_raw_description.md` or `complete_story.md` writes nothing | What is missing. Target: the issue or the description. |
| Open question | step, roles | A question whose answer changes the scope, the data model or a public contract, and that the description, the issue, its comments and its epic cannot answer | The question. Target: the issue or the description. |
| Invalid shape | any | The state is `invalid shape`, after its playbook ran. It changes nothing | Each broken-pair line and each conflict line of the playbook. Target: the issue. |
| State mismatch | any | The subagent names another state than step 2 named | Both states. Target: the issue. |
| No progress | any | Step 5 finds the same state, issue, body and sub-issues as before the playbook | The state. Target: the issue. |
| Unanswered question | step, roles | A question with no row in `## Answers` other than the last one | The question. Target: the issue or the description. |
| Approval or merge | any | A step would approve a PR, post an `[approval]` comment, type `merge`, run `merge.md`, run `setup` or run `produce`. The run never does any of these | The step. Ends the run. Target: the issue. |

## Parallel

No. The issues of a target share one tracker tree, and a playbook reads sibling issues that another run may be writing, so targets run one after another.

## Report

- For each issue, in the order it was read: each state named, the playbook that ran and its result, and each issue created or edited, with its link.
- The leaves ready to pick: each `task in place`, and each story whose split gave one task. To write only their specs, run `/misc:autonomous sdlc:produce <leaves> --until "spec ready"`.
- Each issue left by a stop or by `until`, with its state.
- Each answer under `## Assumptions`, as `<playbook> <point>: <answer>`, with its issue.
- The last line: `Hand-off: /sdlc:produce <leaves>`, with each leaf, or `Hand-off: none` when there is no leaf.
