---
name: plan-work
description: Use when a raw request (a client email, meeting notes, a one-line idea, a bug report) or an existing issue must be planned into a story, an epic of stories, or tasks. Reads the tracker state of the issue (type, parent, sub-issues, blocked-by links, acceptance criteria), names the state and runs the one matching playbook - frame a raw description, create missing stories, complete a story, split a story into tasks, or report an invalid shape. Triggers - plan this work, plan this issue, which planning step is next, what is next for this epic, ticket this, turn this into a story, write a user story, new feature request, turn this story into tasks, split the story into tasks, break this down, plan the tasks. Not for writing a spec or for coding a task.
argument-hint: "<description|issue>"
---

## Dependencies

- **(skill) `produce`** [Must] - Read only: `../produce/references/talk.md` says how to ask the person and how to give the next step. Never run it.

## Args

- **input** [Must] - A loose description as text or a file path, or the number or key of an issue.

Ask interactively if any **Must** arg is missing.

## Flow Graph

```mermaid
flowchart TD
    A[1. Load settings]
    B[2. Read the input]
    C[3. Name the state]
    D{4. Anything to plan?}
    E[5. Run the playbook]
    F[6. Report]

    A --> B
    B -->|No tool| F
    B --> C
    C --> D
    D -->|No| F
    D -->|Yes| E
    E --> F
```

## Flow steps

1. **Load settings** - Read `../produce/references/talk.md` and follow it in each message to the person. If `.sdlc/settings.json` does not exist, stop and say `Run /setup first.` Read `issue.*` and `templates.*`. Read the reference for `issue.tracker`: `references/tracker_github.md`, `references/tracker_jira.md` or `references/tracker_linear.md`. Every playbook uses this reference.
2. **Read the input** - A number such as `42` or `#42`, or a key such as `ABC-12`, is an issue. Anything else is a loose description: the text, or the file at that path. For an issue, read its state as `## Read state` in the tracker reference says. If no tool is connected for the tracker and the person does not connect one, go to step 6 and name the missing tool. The state is:
   - The title, body, comments, kind and state of the issue.
   - Its parent with its kind, and each sub-issue with its kind and state.
   - Its blocked-by links.
   - On a story, whether the body has an `## Acceptance criteria` heading.
   - On an epic, its story lines: the text after the `- ` of each bullet after `## Stories`, up to the next heading or the first line that is neither a bullet nor blank.
   - Kind: one of three kinds, epic, story or task. The key of `issue.types` whose value is the tracker type of the issue gives the kind. The keys `task` and `subtask` both give the kind task, so a type that only those two keys share gives one kind. When the type gives no kind or more than one of the three kinds (Linear, a repository with no types, an issue with no type, or a type that two of the three kinds share), take the kind from the body by checking these headings in this order, wherever they stand in the body: `## Stories` makes an epic, else `## Problem` a story, else `## Goal` a task. A body with none of them has no kind.
3. **Name the state** - Take the first state in this order that matches, and tell the person the state before any change on the tracker:

   | # | State | Matches when | Playbook |
   | --- | --- | --- | --- |
   | 1 | `invalid shape` | The pair of the issue under its parent, or of any sub-issue under the issue, is not a story under an epic or a task under a story | `playbooks/report_invalid_shape.md` |
   | 2 | `closed` | The issue is closed | none |
   | 3 | `raw description` | The input is a loose description, or an issue with no kind | `playbooks/frame_raw_description.md` |
   | 4 | `epic with missing stories` | An epic has a story line that neither holds the number or key of a child issue as a whole reference (such as `#42` or `ABC-12`, so `#42` does not hold `#4`) nor is the whole title of a child issue, ignoring case (so the line "Login with SSO" is not the title "Login") | `playbooks/create_missing_stories.md` |
   | 5 | `epic complete` | Any other epic | none |
   | 6 | `story without criteria` | A story has no `## Acceptance criteria` heading | `playbooks/complete_story.md` |
   | 7 | `story with tasks` | A story with criteria has task sub-issues | none |
   | 8 | `story to split` | A story with criteria has no sub-issues | `playbooks/split_story_into_tasks.md` |
   | 9 | `task in place` | Any other task | none |

4. **Anything to plan?** - If the state has a playbook, go to step 5. If not, change nothing on the tracker, and give the next step in the report: nothing for `closed`, `plan-work` on each story for `epic complete`, `produce` on each task for `story with tasks`, and `produce` on the task for `task in place`. Go to step 6.
5. **Run the playbook** - Read the playbook that the state names in its Playbook column, and run its steps with the state from step 2.
6. **Report** - Give the report from the Output section.

## Rules

1. Name the state to the person before any change on the tracker.
2. Run at most one playbook in a run.

## Output

- What the playbook creates or changes on the tracker, or nothing.
- A report: the state found, the playbook that ran or none, the playbook's output, and at the end the next step in the block of `../produce/references/talk.md`.
