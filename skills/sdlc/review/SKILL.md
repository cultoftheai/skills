---
name: review
description: Use when a pull request, a spec or a branch before its PR needs a review from a fresh context before a person approves it. Selects the playbook for the target and runs it. The code playbook starts up to three reviewer subagents with no memory of the build, one for each axis at the ultra level. Checks a code diff against the acceptance criteria and the code review guide, and at ultra for files that contradict each other, and reports findings by severity. With --local, it reviews the branch before a PR exists and posts nothing. With --verify, it only checks that earlier findings were fixed. The spec playbook starts one verifier subagent that checks a spec file or a Spec PR against the five spec questions and every cited file path, symbol and seam. Triggers - review this PR, review the diff, review the branch, verify this spec, check this spec PR, review this spec. Not for answering review comments on your own PR (which is what handle-review does).
argument-hint: "<pr | task | spec-path | -> [--level ultra|high] [--local] [--verify] [--auto]"
---

## Dependencies

- **(skill) `orchestrator`** [Optional] - Says how to start and brief the reviewers and the spec verifier. Ships in the `misc` plugin. When it is not installed, start a subagent with an empty context, not a copy of this conversation (in Claude Code a new `Agent` call that does not fork, in Codex a new `codex exec "<brief>"` session, which has no history), give it only the brief, and take its final message as its result. If you cannot start one, stop and say so.
- **(skill) `handle-review`** [Must] - Its thread queries list the review threads and post the `[verify]` replies.
- **(cli tool) gh** [Must] - Reads the PR and the issue, and posts the review.
- **(cli tool) git** [Must] - Fetches the PR head commit, or the default branch for the branch diff.

## Args

- **target** [Must] - A PR number, the path of a spec file, or without `--local` the number of an issue that has a spec. With `--local`, a task number or `-` for a no-ticket fix.

Ask interactively if any **Must** arg is missing.

## Flags

- **--level** [Optional] - `ultra` or `high`. Sets how many reviewers read a PR diff and which axes each one checks. If absent, the level is `high`. With `--local`, the level is always `ultra`. The `spec` playbook ignores it.
- **--local** [Optional] - Reviews the branch diff against the default branch, before a PR exists. Posts nothing and hands off to nobody: the caller takes the findings. With a spec path, the spec is verified locally with or without it. If absent, the target is a PR, a spec path or an issue that has a spec.
- **--verify** [Optional] - A PR, or the branch with `--local`. Checks only that the findings of earlier rounds were fixed and that the fixes broke nothing. `--level` is ignored with it. The `spec` playbook ignores it. If absent, the run is a full review.
- **--auto** [Optional] - Never ask. At the round limit, take the recommended option. With no target and no `--local`, review the PR of the current branch, and write that assumption under `## Assumptions` in the review body. With `--local`, the target is required: with `--local --auto` and no target, stop and say that `--local` needs a target. With the `spec` playbook, at the round limit verify again only when commits landed after the latest `[spec]` review, else skip, and write no `## Assumptions` in the review body. If absent, ask for a missing target.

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
2. **Select playbook** - Read the target. With `--auto`, no target and no `--local`, the target is the PR of the current branch from `gh pr view`. Read `specs.path` (fallback `.sdlc/specs`), `specs.archive_path` (fallback `.sdlc/specs/archived`), `task.path` (fallback `.sdlc/task`) and `spec.storage` (default `local`) from `.sdlc/settings.json`. A Spec PR is a PR whose `gh pr view <pr> --json files` lists at least one file, every path under `<specs.path>/`, and one path outside `<specs.archive_path>/` with `additions` above 0. Take the first row that matches:

   | # | Playbook | Matches when | File |
   | --- | --- | --- | --- |
   | 1 | `spec` | The target is a file path that ends in `.md`. Without `--local` only, it may also be a Spec PR, or an issue that is not a PR and has a spec: `<specs.path>/<issue>-*.md`, `<task.path>/<issue>/SPEC.md`, or the issue comment starting with `## SPEC.md` when `spec.storage` is `issue_comment` | `playbooks/spec.md` |
   | 2 | `code` | `--local` is set, or `gh pr view <target>` finds a PR | `playbooks/code.md` |

3. **Playbook found?** - If a row matches, go to step 4. If not, say that `review` only reviews pull requests, specs or `--local` branch diffs, and go to step 5.
4. **Run playbook** - Read the file of the row and run its steps with the target and the flags. A `references/` path in a playbook is relative to the directory of this SKILL.md, and `<skill-dir>` is that directory. The `code` playbook reads `references/reviewer_brief.md`, `references/verify_brief.md` and `<skill-dir>/../handle-review/references/threads.md`. The `spec` playbook reads `references/spec_brief.md`.
5. **Report** - Give the report from the Output section.

## Rules

1. Run at most one playbook in a run.
2. Follow the Rules of the playbook that runs.

## Output

- What the playbook gives, as the Output section of its file says.
- A report: the playbook that ran, or none with the reason, and the report of the playbook.
