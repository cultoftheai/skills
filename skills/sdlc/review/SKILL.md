---
name: review
description: Use when a pull request or a branch before its PR needs a code diff review from a fresh context before a person approves it. Selects the playbook for the target and runs it. The code playbook starts up to three reviewer subagents with no memory of the build, one for each axis at the ultra level. Checks a code diff against the acceptance criteria and the code review guide, and at ultra for files that contradict each other, and reports findings by severity. With --local, it reviews the branch before a PR exists and posts nothing. With --verify, it only checks that earlier findings were fixed. Triggers - review this PR, review the diff, review the branch. Not for verifying specs (which is what verify-spec does), or for answering review comments on your own PR (which is what handle-review does).
argument-hint: "<pr | task | -> [--level ultra|high] [--local] [--verify] [--auto]"
---

## Dependencies

- **(skill) `orchestrator`** [Must] - Says how to start and brief the reviewers.
- **(skill) `handle-review`** [Must] - Its thread queries list the review threads and post the `[verify]` replies.
- **(cli tool) gh** [Must] - Reads the PR and the issue, and posts the review.
- **(cli tool) git** [Must] - Fetches the PR head commit, or the default branch for the branch diff.

## Args

- **target** [Must] - A PR number, or with `--local` a task number or `-` for a no-ticket fix.

Ask interactively if any **Must** arg is missing.

## Flags

- **--level** [Optional] - `ultra` or `high`. Sets how many reviewers read a PR diff and which axes each one checks. If absent, the level is `high`. With `--local`, the level is always `ultra`.
- **--local** [Optional] - Reviews the branch diff against the default branch, before a PR exists. Posts nothing and hands off to nobody: the caller takes the findings. If absent, the target is a PR.
- **--verify** [Optional] - A PR, or the branch with `--local`. Checks only that the findings of earlier rounds were fixed and that the fixes broke nothing. `--level` is ignored with it. If absent, the run is a full review.
- **--auto** [Optional] - Never ask. At the round limit, take the recommended option. With no target and no `--local`, review the PR of the current branch, and write that assumption under `## Assumptions` in the review body. With `--local`, the target is required: with `--local --auto` and no target, stop and say that `--local` needs a target. If absent, ask for a missing target.

## Flow Graph

```mermaid
flowchart TD
    A[1. Check settings]
    B[2. Select playbook]
    C{3. Playbook found?}
    D[4. Run playbook]
    E[5. Report]

    A --> B
    B --> C
    C -->|No| E
    C -->|Yes| D
    D --> E
```

## Flow steps

1. **Check settings** - If `.sdlc/settings.json` does not exist, say `Run /setup first.` and stop.
2. **Select playbook** - Read the target. With `--auto`, no target and no `--local`, the target is the PR of the current branch from `gh pr view`. Take the first row that matches:

   | # | Playbook | Matches when | File |
   | --- | --- | --- | --- |
   | 1 | `code` | `--local` is set, or `gh pr view <target>` finds a PR | `playbooks/code.md` |

3. **Playbook found?** - If a row matches, go to step 4. If not, say that `review` only reviews pull requests or `--local` branch diffs (use `verify-spec` for specs), and go to step 5.
4. **Run playbook** - Read the file of the row and run its steps with the target and the flags. A `references/` path in a playbook is relative to the directory of this SKILL.md, and `<skill-dir>` is that directory. The `code` playbook reads `references/reviewer_brief.md`, `references/verify_brief.md` and `<skill-dir>/../handle-review/references/threads.md`.
5. **Report** - Give the report from the Output section.

## Rules

1. Run at most one playbook in a run.
2. Follow the Rules of the playbook that runs.

## Output

- What the playbook gives, as the Output section of its file says.
- A report: the playbook that ran, or none with the reason, and the report of the playbook.
