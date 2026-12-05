---
name: retro
description: Use when a task has shipped and the user wants to learn from it, or wants a periodic check of the lessons so far. Finds corrections that repeat in the chats and review threads of a task and proposes each one as a rule in the cheapest form, such as a lint rule, a test or a guide line. Triggers - retro, retrospective, lessons learned, what went wrong, repeated corrections. Not for reviewing code or a pull request.
argument-hint: "[task] [--repo]"
---

## Dependencies

- **(skill) `create-skill`** [Must] - Read only: `../create-skill/references/talk.md` says how to ask the person and how to give the next step. Never run it.
- **(cli tool) jq** [Must] - Reads the JSONL transcripts with the filters in `references/harness.md`.
- **(cli tool) zstd** [Optional] - Reads compressed Codex transcripts.

## Args

- **task** [Optional] - Issue number of the shipped task. Required when `--repo` is absent.

Ask interactively if any **Must** arg is missing.

## Flags

- **--repo** [Optional] - Run a repo retro over all work folders under `.sdlc/work/`. If absent, run a feature retro on one task.

## Flow Graph

```mermaid
flowchart TD
    B{1. Repo retro?}
    C[2. Collect repo findings]
    D[3. Collect evidence]
    E[4. Find repeats]
    G[5. Choose form]
    H[6. Get approval]
    I[7. Record and apply]
    J[8. Report]

    B -->|Yes| C
    B -->|No| D
    C --> G
    D --> E
    E --> G
    G --> H
    H --> I
    I --> J
```

## Flow steps

1. **Repo retro?** - Read `../create-skill/references/talk.md` and follow it in each message to the person. If `--repo` is passed, go to step 2. If not, go to step 3.
2. **Collect repo findings** - Read `references/repo_retro.md` and do what it says. Go to step 5.
3. **Collect evidence** - Read `references/harness.md`. For each harness in it, read the transcripts with the filter as it says. `<path>` is the worktree of the task. If the worktree is gone, ask the user for its path. If no harness has a session of the path, there is no chat data: tell the user and use only the review data. Read `.sdlc/work/<task>/review-triage.md` (falling back to legacy `.sdlc/task/<task>/REVIEW.md`, or git history if that legacy folder was removed).
4. **Find repeats** - Group the user messages and review threads by the mistake that they correct. Keep a group only when it holds two or more corrections. Drop each lesson that a `retro.md` under `.sdlc/work/` (or a legacy `RETRO.md` under `.sdlc/task/`) marks as rejected.
5. **Choose form** - For each lesson, take the cheapest form that stops the repeat: a lint rule or a test, then a line in a guide, then an edit to a skill, then a note. Name the file that the lesson changes.
6. **Get approval** - Show the proposals. Ask the user to accept or reject each one, and ask for the reason of each rejection.
7. **Record and apply** - Write `.sdlc/work/<task>/retro.md` (or `.sdlc/work/retro.md` for `--repo`) in the format of `references/retro_format.md` without staging or committing it (`mkdir -p`; warn if `git check-ignore -q .sdlc/work` fails). Apply each accepted lesson. Do not commit.
8. **Report** - Give the report from the Output section.

## Rules

1. Never read a transcript file directly. Read chats only through the filters in `references/harness.md`.
2. Write each lesson in your own words. Never copy chat or review text into a file.
3. Change no file other than the target `retro.md` under `.sdlc/work/` before the user accepts the change, and never stage or commit files under `.sdlc/work/`.

## Output

- `retro.md` under `.sdlc/work/` with each lesson and its status (uncommitted), and the accepted changes, not committed.
- A report to the user: each lesson with its form and status, and whether chat data was used.
- At the end, the next step in the block of `../create-skill/references/talk.md`: review and commit the accepted changes, or `None - <reason>.` when no change was accepted.
