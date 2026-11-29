---
name: to-tasks
description: Use when a user story, or an L story with a merged design, must be split into tasks before work starts. Cuts the story into small, independent A-Z vertical slices deliverable before full feature completeness, puts shared data models and prefactoring first as blocking tasks, and creates the tasks as sub-issues with native blocking links. Triggers - turn this story into tasks, split the story into tasks, break this down, plan the tasks. Not for writing a spec or for sizing a raw request.
argument-hint: "<story> [--auto]"
---

## Args

- **story** [Must] - Number or key of the story issue.

Ask interactively if any **Must** arg is missing.

## Flags

- **--auto** [Optional] - Create the tasks without confirming the breakdown. If absent, stop for approval of the breakdown.

## Flow Graph

```mermaid
flowchart TD
    A[1. Load settings]
    B[2. Read the story]
    C{3. Can to-tasks?}
    D[4. Draft tasks]
    E{5. One task?}
    F{6. Approved?}
    G[7. Create tasks]
    H[8. Report]

    A --> B
    B -->|No tool| H
    B --> C
    C -->|No| H
    C -->|Yes| D
    D --> E
    E -->|Yes| H
    E -->|No| F
    F -->|No| D
    F -->|Yes| G
    G --> H
```

## Flow steps

1. **Load settings** - If `.sdlc/settings.json` does not exist, stop and say `Run /setup first.` Read `default_branch`, `issue.*`, `specs.path` (default `.sdlc/specs`), `specs.delivery` (default `pr`), `task.path` (default `.sdlc/task`), `spec.storage`, `sizing.m_max_tasks` and `templates.task`. Read the reference for `issue.tracker`: `references/tracker_github.md`, `references/tracker_jira.md` or `references/tracker_linear.md`. If `--auto` is passed, read `references/auto_mode.md`.
2. **Read the story** - Read the story with its title, body, state and comments, as the tracker reference says. Read the design if there is one: `<specs.path>/<story>-*-design.md` in the working tree or on `<default_branch>` (`git show origin/<default_branch>:<specs.path>/<story>-*-design.md`), or the `## DESIGN.md` comment on the story when `spec.storage` is `issue_comment`.
3. **Can to-tasks?** - The story must be open. An L story (by its `## Size` line) needs a merged design (otherwise run `design` first): `<specs.path>/<story>-*-design.md` or the legacy `<task.path>/<story>/DESIGN.md` on `origin/<default_branch>`. When `specs.delivery` is `direct`, the `## DESIGN.md` comment on the story (when `spec.storage` is `issue_comment`) also counts, and so does the design file on a local `design/<story>-*` branch, read with `git show <branch>:<path>`. If the story fails its check, go to step 8 and name the cause. If not, go to step 4.
4. **Draft tasks** - Read `references/slicing.md` and draft the tasks with their blocking edges.
5. **One task?** - If the breakdown has one task, the story is an S. Set the `## Size` line of the story to S as the tracker reference says, create no task, and go to step 8. If not, go to step 6.
6. **Approved?** - Show the breakdown: each task's title, goal, criteria and blockers. If the person changes it, go to step 4. If the person approves, go to step 7.
7. **Create tasks** - Create the tasks under the story in blocking order, so that each blocker exists first, each with its blocking links. Do this as the tracker reference says.
8. **Report** - Give the report from the Output section.

## Rules

1. Never write how to build a task. That is the spec, and `to-spec` writes it when the task is picked up.
2. Put each acceptance criterion of the story in exactly one task.

## Output

- Task sub-issues of the story, with native blocking links, and a report: each task with its blockers, and any re-size with its reason.
