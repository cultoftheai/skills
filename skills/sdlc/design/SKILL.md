---
name: design
description: Use when an L story needs an architecture design before it is sliced into tasks. Reads the code, confirms or updates the size, writes a flat design file in the specs folder, verifies it, and opens a Design PR when configured. Triggers - design this story, write the design, architect this L story. Not for task specs or for splitting a story into tasks.
argument-hint: "<story> [--auto]"
---

## Args

- **story** [Must] - Number or key of an L story that has no tasks yet.

Ask interactively if any **Must** arg is missing.

## Flags

- **--auto** [Optional] - Write, verify, apply blocking findings, and deliver the design without asking. If absent, stop for approval when `spec.review` is `manual`.

## Flow Graph

```mermaid
flowchart TD
    A[1. Load settings]
    B[2. Read the story]
    C{3. Can design?}
    D[4. Create the branch]
    E[5. Read the code]
    F{6. Still L?}
    G[7. Write design]
    H{8. Approved?}
    I[9. Deliver design]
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

1. **Load settings** - If `.sdlc/settings.json` does not exist, stop and say `Run /setup first.` Read `default_branch`, `issue.*`, `specs.*`, `work.path`, `task.path` (fallback `.sdlc/task`), `spec.*`, `sizing.*`, `templates.design`, and `guides.development`. If `guides.development` is `null`, say that you run without one. Read `references/tracker_github.md`, `references/tracker_jira.md`, or `references/tracker_linear.md` for `issue.tracker`. If `--auto` is passed, read `references/auto_mode.md`.
2. **Read the story** - Read the story with its title, body, state, parent, sub-issues, and comments, as the tracker reference says.
3. **Can design?** - The issue must be an open L story (by its `## Size` line) with no sub-issues and no merged design. A merged design is `<specs.path>/<story>-*-design.md` or the legacy `<task.path>/<story>/DESIGN.md` on `origin/<default_branch>`. When `specs.delivery` is `direct`, the `## DESIGN.md` comment on the story (when `spec.storage` is `issue_comment`) also counts, and so does the design file on a local `design/<story>-*` branch. If it is closed, not size `L`, not a story, already has tasks, or has a merged design, go to step 10 and name the cause. If not, go to step 4.
4. **Create the branch** - Read `references/delivery.md`. When `specs.delivery` is `pr`, or `spec.storage` is `local` or `both`, fetch `origin <default_branch>` and switch to `design/<story>-<slug>` from `origin/<default_branch>` (or create it).
5. **Read the code** - Read the code that the story touches to identify decisions shared across tasks (data model, changed contracts, module boundaries, patterns to follow). When a decision needs an outside fact that the code cannot give, run the `research` skill with that one question.
6. **Still L?** - Read `references/design.md`. If no section holds a decision shared by two or more tasks, set the `## Size` line of the story to `M` as the tracker reference says, write the reason in a comment on the story, write no design, and go to step 10. If an open question changes the data model or a public contract and cannot be resolved, stop and go to step 10.
7. **Write design** - Write `<specs.path>/<story>-<slug>-design.md` from `templates.design` (or `assets/templates/design.md` if missing, and note that in the report), storing it as `references/delivery.md` and `spec.storage` say.
8. **Approved?** - If `spec.review` is `auto` (or `--auto` is passed when `spec.review` is not `pr`), run `verify-spec` on the design and apply each blocking finding. If `spec.review` is `manual`, show the design to the person; if changes are requested, go to step 7. If approved, `spec.review` is `off`, or `spec.review` is `pr` (reviewed on the Design PR), go to step 9.
9. **Deliver design** - Follow `references/delivery.md`: when `specs.delivery` is `pr`, commit `<specs.path>/<story>-<slug>-design.md`, push `design/<story>-<slug>`, and open a Design PR (`Design for #<story>`). When `specs.delivery` is `direct`, commit the file (if `local` or `both`) and post or update the issue comment (if `issue_comment` or `both`).
10. **Report** - Give the report from the Output section.

## Rules

1. Never restate story requirements. Link to the story instead.
2. Only include decisions shared by two or more tasks; single-task details belong in task specs later.
3. Never use `Closes #<story>`, `Fixes #<story>`, or `Resolves #<story>` in a Design PR body; use `Design for #<story>`.

## Output

- `<specs.path>/<story>-<slug>-design.md` (and the Design PR link when `specs.delivery` is `pr`), verification findings, and any size change with its signal.
