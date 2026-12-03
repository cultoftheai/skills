---
name: to-spec
description: Use when a task is picked up and needs its spec before the build. Reads the code, writes a flat spec file in the specs folder, verifies it, and opens a Spec PR when configured. Triggers - spec this task, write the spec, pick up the next task. Not for splitting a story into tasks, or for writing code.
argument-hint: "<issue> [--auto]"
---

## Dependencies

- **(skill) `research`** [Optional] - From the misc plugin. Answers one question from outside the code. Without it, read the primary source yourself.

## Args

- **issue** [Must] - Number or key of a task, or of a story with no tasks.

Ask interactively if any **Must** arg is missing.

## Flags

- **--auto** [Optional] - Write, verify, apply blocking findings, and deliver the spec without asking. If absent, stop for approval when no Spec PR reviews the spec.

## Flow Graph

```mermaid
flowchart TD
    A[1. Load settings]
    B[2. Read the issue]
    C{3. Can to-spec?}
    D[4. Create the branch]
    E[5. Read the code]
    G[6. Write spec]
    H{7. Approved?}
    I[8. Deliver spec]
    J[9. Report]

    A --> B
    B -->|No tool| J
    B --> C
    C -->|No| J
    C -->|Yes| D
    D --> E
    E --> G
    G -->|Stop| J
    G --> H
    H -->|No| G
    H -->|Yes| I
    I --> J
```

## Flow steps

1. **Load settings** - If `.sdlc/settings.json` does not exist, stop and say `Run /setup first.` Read `default_branch`, `issue.*`, `specs.*` (fallback `.sdlc/specs`, `.sdlc/specs/archived`, `pr`), `work.path` (fallback `.sdlc/work`), `task.path` (fallback `.sdlc/task`), `spec.*`, `templates.spec`, and `guides.development`. If `guides.development` is `null`, say that you run without one. Read `references/tracker_github.md`, `references/tracker_jira.md`, or `references/tracker_linear.md` for `issue.tracker`. If `--auto` is passed, read `references/auto_mode.md`.
2. **Read the issue** - Read the issue with its title, body, state, parent and sub-issues, as the tracker reference says. Read the parent story, if there is one.
3. **Can to-spec?** - If the issue is not open, is a story with task sub-issues (tell the user to spec its tasks), or already has a merged spec, go to step 9 and name the cause. A story with no task sub-issues is its own task. A merged spec is `<specs.path>/<issue>-*.md` (excluding `<specs.archive_path>/`) or the legacy `<task.path>/<issue>/SPEC.md` on `origin/<default_branch>`. When `specs.delivery` is `direct`, the `## SPEC.md` comment on the issue (when `spec.storage` is `issue_comment`) also counts, and so does the spec file on a local `spec/<issue>-*` branch. If not, go to step 4.
4. **Create the branch** - Read `references/delivery.md`. When `specs.delivery` is `pr`, or `spec.storage` is `local` or `both`, fetch `origin <default_branch>` and switch to `spec/<issue>-<slug>` from `origin/<default_branch>` (or create it).
5. **Read the code** - Read the code that the work touches. When a decision needs an outside fact that the code cannot give, run the `research` skill with that one question when it is in your skill list. If it is not, read the primary source yourself and link it in the spec.
6. **Write spec** - Read `references/spec.md` and write `<specs.path>/<issue>-<slug>.md` from `templates.spec` (or `assets/templates/spec.md` if missing, and note that in the report), storing it as `references/delivery.md` and `spec.storage` say. On a hard stop that `references/spec.md` names, write no spec and go to step 9.
7. **Approved?** - If `--auto` is passed and no Spec PR reviews the spec, run `review` on the spec file (its `spec` playbook) and apply each blocking finding. Otherwise, if no Spec PR reviews the spec, show the spec to the person as for `manual`; if changes are requested, go to step 6. If approved, or a Spec PR reviews the spec, go to step 8. A Spec PR reviews the spec only when `spec.review` is `pr` and `specs.delivery` is `pr`.
8. **Deliver spec** - Follow `references/delivery.md`: when `specs.delivery` is `pr`, commit `<specs.path>/<issue>-<slug>.md`, push `spec/<issue>-<slug>`, and open a Spec PR (`Spec for #<issue>`). When `specs.delivery` is `direct`, commit the file (if `local` or `both`) and post or update the `## SPEC.md` comment (if `issue_comment` or `both`).
9. **Report** - Give the report from the Output section.

## Rules

1. Never restate requirements. Link to the issue and the story.
2. Never use `Closes #<issue>`, `Fixes #<issue>`, or `Resolves #<issue>` in a Spec PR body; use `Spec for #<issue>`.

## Output

- `<specs.path>/<issue>-<slug>.md` (and the Spec PR link when `specs.delivery` is `pr`), verification findings, and any stop with its cause.
