---
name: implement-spec
description: Use when a task with a merged spec is ready to be coded, or when a no-ticket fix (one obvious edit that changes no behaviour) must be made. Names the data shape first, works test-first where a seam exists, commits passing units, runs local self-review and local self-QA in .sdlc/work, and stops when the spec leaves a decision open. Triggers - implement this task, implement the spec, start coding, make this small fix. Not for writing the spec or opening the PR.
argument-hint: "<task|fix> [--spec-pr] [--auto]"
---

## Dependencies

- **(skill) `root-cause`** [Optional] - Applied when a test, a check, the build, or local QA fails. Ships in the `misc` plugin. When it is not installed, trace the failure to the first place where it went wrong and fix it there.
- **(skill) `review`** [Must] - Runs the local self-review of the branch and its verify.
- **(skill) `qa`** [Must] - Runs local self-QA on the running surface.
- **(skill) `orchestrator`** [Optional] - Says how to start `review` in a fresh subagent. Ships in the `misc` plugin. When it is not installed, start a subagent with an empty context, not a copy of this conversation (in Claude Code a new `Agent` call that does not fork, in Codex a new `codex exec "<brief>"` session, which has no history), give it only the brief, and take its final message as its result.

## Args

- **task** [Must] - Number or key of a task with a merged spec (with `--spec-pr`, an open Spec PR), or, for a no-ticket fix, the edit in words.

Ask interactively if any **Must** arg is missing.

## Flags

- **--spec-pr** [Optional] - When the task has no merged spec, its open Spec PR counts: step 2 merges the head branch of that PR into the task branch. If absent, step 2 stops on a spec that is not merged.
- **--auto** [Optional] - Follow the spec without check-ins and take the recommendation for each local review finding. If absent, show the data shape before the logic, ask at each choice the spec leaves open, and ask which findings to fix.

## Flow Graph

```mermaid
flowchart TD
    A[1. Load settings]
    B{2. Can implement-spec?}
    C[3. Name the data shape]
    D[4. Build one unit]
    E{5. Covered by the spec?}
    F{6. Units left?}
    G[7. Local review]
    H{8. Local QA}
    I[9. Report]

    A --> B
    B -->|No| I
    B -->|Yes| C
    C --> D
    D --> E
    E -->|No| I
    E -->|Yes| F
    F -->|Yes| D
    F -->|No| G
    G -->|Stop| I
    G -->|Pass| H
    H -->|Fail| G
    H -->|Stop| I
    H -->|Pass| I
```

## Flow steps

1. **Load settings** - If `.sdlc/settings.json` does not exist, stop and say `Run /setup first.` Read `default_branch`, `issue.*`, `specs.path` (fallback `.sdlc/specs`), `specs.archive_path` (fallback `.sdlc/specs/archived`), `work.path` (fallback `.sdlc/work`), `task.path` (fallback `.sdlc/task`), `spec.storage`, and the `guides.development` file. If the guide is `null`, say that you run without one. Read the reference for `issue.tracker`: `references/tracker_github.md`, `references/tracker_jira.md`, or `references/tracker_linear.md`. If `--auto` is passed, read `references/auto_mode.md`.
2. **Can implement-spec?** - A task, or a story with no task sub-issues, needs to be open and to have its merged spec on `origin/<default_branch>` at `<specs.path>/<task>-*.md` (excluding `<specs.archive_path>/`), falling back to `<task.path>/<task>/SPEC.md` or the issue comment `## SPEC.md` when `spec.storage` is `issue_comment`. With `--spec-pr`, when no merged spec exists, an open Spec PR of the task counts: an open PR whose body has `Spec for #<task>` and whose head branch starts with `spec/<task>-` (`gh pr list --state open --json number,body,headRefName`). Fetch `origin <default_branch>` and switch to or create `<task>-<slug>` from `origin/<default_branch>` (keep an existing `<task>-*` branch). With `--spec-pr` on an open Spec PR, fetch its head branch, merge it into the task branch with `git merge --no-edit origin/<head-branch>`, and say so in the report. A no-ticket fix needs no ticket and no spec file; it must change no behaviour, on a branch from `origin/<default_branch>`. If a condition fails, go to step 9 and name it. Otherwise create `<work.path>/<task>/` (or `<work.path>/fix/` for a no-ticket fix) without staging or committing it (if `git check-ignore -q <work.path>` fails, warn to gitignore `<work.path>/` via `setup`), and go to step 3.
3. **Name the data shape** - Before any logic, write the types, records or messages that the change adds or changes, as the spec says.
4. **Build one unit** - Take the next item of the spec's test plan. Where a seam exists, write the test first and see it fail. A bug fix starts with a failing test that shows the bug. When something breaks, apply `root-cause`. End the unit with a passing check and commit it.
5. **Covered by the spec?** - If the next unit needs a decision that the spec does not cover, stop and go to step 9 to name the decision. If not, go to step 6.
6. **Units left?** - If the test plan has an item that is not built, go to step 4. If not, go to step 7.
7. **Local review** - Read `references/local_review.md` and run it: review the branch in a fresh subagent, write `<work-folder>/self-review.md` (never commit it), apply chosen fixes, and verify them. On a stop, go to step 9; when it passes, go to step 8.
8. **Local QA** - Run `qa <ref> --local` (with `--auto` when passed), writing `<work-folder>/self-qa.md` without committing it. If it passes, go to step 9. If checks fail on the running surface, apply `root-cause`, commit the fix, and loop back to step 7 so self-review and self-QA both pass on `HEAD`. If `qa --local` stops because the app cannot run or setup is missing, go to step 9.
9. **Report** - Give the report from the Output section.

## Rules

1. Never make a decision that the spec does not cover. Stop and name it.
2. Never commit a unit whose check fails.
3. Never stage or commit files under `<work.path>/`.

## Output

- Commits on the task branch, `<work.path>/<id>/self-review.md` and `<work.path>/<id>/self-qa.md` (uncommitted), and a report: the commits, the Spec PR merged in with `--spec-pr`, the checks run, each local review finding with its decision and result, the local QA result, and any stop with its reason.
