---
name: retro
description: Use when a task has shipped and the user wants to learn from it, or wants a periodic check of the lessons so far. Finds corrections that repeat in the chats and review threads of a task and proposes each one as a rule in the cheapest form, such as a lint rule, a test or a guide line. Triggers - retro, retrospective, lessons learned, what went wrong, repeated corrections. Not for reviewing code or a pull request.
argument-hint: "[task] [--repo] [--auto]"
---

## Dependencies

- **(cli tool) jq** [Must] - Reads the JSONL transcripts with the filters in `references/harness.md`.
- **(cli tool) gh** [Must] - Reads the `## Size` line of the task and its merged pull request.
- **(cli tool) zstd** [Optional] - Reads compressed Codex transcripts.

## Args

- **task** [Optional] - Issue number of the shipped task. Required when `--repo` is absent.

Ask interactively if any **Must** arg is missing.

## Flags

- **--repo** [Optional] - Run a repo retro over all work folders under `<work.path>`. If absent, run a feature retro on one task.
- **--auto** [Optional] - Do not ask. Mark every proposal `proposed`, apply nothing, and write each choice you made instead of asking under `## Assumptions` in `retro.md`. If absent, the user accepts or rejects each proposal.

## Flow Graph

```mermaid
flowchart TD
    A[1. Load settings]
    B{2. Repo retro?}
    C[3. Collect repo findings]
    D[4. Collect evidence]
    E[5. Find repeats]
    F[6. Check sizing]
    G[7. Choose form]
    H[8. Get approval]
    I[9. Record and apply]
    J[10. Report]

    A --> B
    B -->|Yes| C
    B -->|No| D
    C --> G
    D --> E
    E --> F
    F --> G
    G --> H
    H --> I
    I --> J
```

## Flow steps

1. **Load settings** - If `.sdlc/settings.json` does not exist, stop and say `Run /setup first.` Read `work.path` (fallback `.sdlc/work`), `task.path` (fallback `.sdlc/task`), `retro.scope`, `templates.retro` and the `sizing` keys.
2. **Repo retro?** - If `--repo` is passed, go to step 3. If not, go to step 4.
3. **Collect repo findings** - Read `references/repo_retro.md` and do what it says. Go to step 7.
4. **Collect evidence** - Read `references/harness.md`. For each harness in it, read the transcripts with the filter as it says. `<path>` is the worktree of the task when `retro.scope` is `worktree`, and the repo root when it is `repo`. If the worktree is gone, ask the user for its path, or use the repo root with `--auto`. If no harness has a session of the path, there is no chat data: tell the user and use only the review data. Read `<work.path>/<task>/review-triage.md` (falling back to legacy `<task.path>/<task>/REVIEW.md`, or git history if that legacy folder was removed).
5. **Find repeats** - Group the user messages and review threads by the mistake that they correct. Keep a group only when it holds two or more corrections. Drop each lesson that a `retro.md` under `<work.path>` (or a legacy `RETRO.md` under `<task.path>`) marks as rejected.
6. **Check sizing** - Compare the `## Size` line in the body of the task with the merged pull request: changed files, changed lines, tasks and modules. When the task has none, compare the `## Size` line of its parent story with all merged pull requests of the story's tasks. When neither has one, skip this check and say so. If the size was wrong, propose a change to one `sizing` key, never more.
7. **Choose form** - For each lesson, take the cheapest form that stops the repeat: a lint rule or a test, then a line in a guide, then an edit to a skill, then a note. Name the file that the lesson changes.
8. **Get approval** - Show the proposals. Ask the user to accept or reject each one, and ask for the reason of each rejection. Skip this step with `--auto`.
9. **Record and apply** - Write `<work.path>/<task>/retro.md` (or `<work.path>/retro.md` for `--repo`) in the format of `references/retro_format.md` without staging or committing it (`mkdir -p`; warn if `git check-ignore -q <work.path>` fails). Apply each accepted lesson. Do not commit.
10. **Report** - Give the report from the Output section.

## Rules

1. Never read a transcript file directly. Read chats only through the filters in `references/harness.md`.
2. Write each lesson in your own words. Never copy chat or review text into a file.
3. Change no file other than the target `retro.md` under `<work.path>` before the user accepts the change, and never stage or commit files under `<work.path>/`.

## Output

- `retro.md` under `<work.path>` with each lesson and its status (uncommitted), and the accepted changes, not committed.
- A report to the user: each lesson with its form and status, and whether chat data was used.
