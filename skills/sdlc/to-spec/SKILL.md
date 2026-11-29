---
name: to-spec
description: Use when a task is picked up and needs its spec before the build. Reads the code, confirms or raises the size, writes a flat spec file in the specs folder, verifies it, and opens a Spec PR when configured. Triggers - spec this task, write the spec, pick up the next task. Not for L-story designs, splitting a story into tasks, or writing code.
argument-hint: "<issue> [--auto]"
---

## Args

- **issue** [Must] - Number or key of a task.

Ask interactively if any **Must** arg is missing.

## Flags

- **--auto** [Optional] - Write, verify, apply blocking findings, and deliver the spec without asking. If absent, stop for approval when `spec.review` is `manual`.

## Flow Graph

```mermaid
flowchart TD
    A[1. Load settings]
    B[2. Read the issue]
    C{3. Can to-spec?}
    D[4. Create the branch]
    E[5. Read the code]
    F{6. Size holds?}
    G[7. Write spec]
    H{8. Approved?}
    I[9. Deliver spec]
    J[10. Report]

    A --> B
    B -->|No tool| J
    B --> C
    C -->|No| J
    C -->|Yes| D
    D --> E
    E --> F
    F -->|No| J
    F -->|Yes| G
    G --> H
    H -->|No| G
    H -->|Yes| I
    I --> J
```

## Flow steps

1. **Load settings** - If `.sdlc/settings.json` does not exist, stop and say `Run /setup first.` Read `default_branch`, `issue.*`, `specs.*` (fallback `.sdlc/specs`, `.sdlc/specs/archived`, `pr`), `work.path` (fallback `.sdlc/work`), `task.path` (fallback `.sdlc/task`), `spec.*`, `sizing.*`, `templates.spec`, and `guides.development`. If `guides.development` is `null`, say that you run without one. Read `references/tracker_github.md`, `references/tracker_jira.md`, or `references/tracker_linear.md` for `issue.tracker`. If `--auto` is passed, read `references/auto_mode.md`.
2. **Read the issue** - Read the issue with its title, body, state, parent and sub-issues, as the tracker reference says. Read the parent story and its design (under `specs.path` or the legacy task folder), if there is one.
3. **Can to-spec?** - If the issue is not an open task (if it is a story, tell the user to run `design` for an L story or `to-tasks` for an M story), or the task already has a merged spec, go to step 10 and name the cause. A merged spec is `<specs.path>/<issue>-*.md` (excluding `*-design.md` and `<specs.archive_path>/`) or the legacy `<task.path>/<issue>/SPEC.md` on `origin/<default_branch>`. When `specs.delivery` is `direct`, the `## SPEC.md` comment on the issue (when `spec.storage` is `issue_comment`) also counts, and so does the spec file on a local `spec/<issue>-*` branch. If not, go to step 4.
4. **Create the branch** - Read `references/delivery.md`. When `specs.delivery` is `pr`, or `spec.storage` is `local` or `both`, fetch `origin <default_branch>` and switch to `spec/<issue>-<slug>` from `origin/<default_branch>` (or create it).
5. **Read the code** - Read the code that the work touches. Count the exact modules, files and changed lines. When a decision needs an outside fact that the code cannot give, run the `research` skill with that one question.
6. **Size holds?** - Read `references/resize.md`. If a trigger in it holds, raise the size as it says and go to step 10. If not, go to step 7.
7. **Write spec** - Read `references/spec.md` and write `<specs.path>/<issue>-<slug>.md` from `templates.spec` (or `assets/templates/spec.md` if missing, and note that in the report), storing it as `references/delivery.md` and `spec.storage` say.
8. **Approved?** - If `spec.review` is `auto` (or `--auto` is passed when `spec.review` is not `pr`), run `verify-spec` on the spec and apply each blocking finding. If `spec.review` is `manual`, show the spec to the person; if changes are requested, go to step 7. If approved, `spec.review` is `off`, or `spec.review` is `pr` (reviewed on the Spec PR), go to step 9.
9. **Deliver spec** - Follow `references/delivery.md`: when `specs.delivery` is `pr`, commit `<specs.path>/<issue>-<slug>.md`, push `spec/<issue>-<slug>`, and open a Spec PR (`Spec for #<issue>`). When `specs.delivery` is `direct`, commit the file (if `local` or `both`) and post or update the `## SPEC.md` comment (if `issue_comment` or `both`).
10. **Report** - Give the report from the Output section.

## Rules

1. Never restate requirements. Link to the issue and the story.
2. Never use `Closes #<issue>`, `Fixes #<issue>`, or `Resolves #<issue>` in a Spec PR body; use `Spec for #<issue>`.

## Output

- `<specs.path>/<issue>-<slug>.md` (and the Spec PR link when `specs.delivery` is `pr`), verification findings, and the size line (confirmed or raised, with the signal that changed).
