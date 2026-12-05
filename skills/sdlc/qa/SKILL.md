---
name: qa
description: Use when a spec, a branch before its PR or a pull request needs an independent check from a fresh context, and you do not want to choose the check. Reads which checks the head commit already has, names them, and runs the one check still missing - spec review, fix check, code review or Official QA, or the local review of a branch with --local. Each check runs in fresh subagents that get only paths and SHAs. Changes nothing in the repository; on a PR it only adds its own review or comment. Triggers - verify this, run the spec check, verify the PR, verify the branch, which checks are missing, run the next check, review this PR, review the diff, review the branch, verify this spec, check this spec PR, review this spec, verify the fixes, QA the PR, run QA, check it works. Not for fixing findings, answering review threads or local self-QA.
argument-hint: "<spec-path | pr | issue | task --local | - --local>"
---

## Dependencies

- **(skill) `produce`** [Must] - Read only: `../produce/references/talk.md` says how to ask the person and how to give the next step. Never run it.
- **(skill) `orchestrator`** [Optional] - Says how to start and brief the subagent of a check. Ships in the `misc` plugin. When it is not installed, start a subagent with an empty context, not a copy of this conversation (in Claude Code a new `Agent` call that does not fork, in Codex a new `codex exec "<brief>"` session, which has no history), give it only the brief, and take its final message as its result.
- **(cli tool) gh** [Must] - Reads the PR, its reviews, threads, comments and checks, and the issue, and posts the review or comment of a check. Needs a logged-in user.
- **(cli tool) git** [Must] - Fetches the PR head and reads its commits. Never commits or pushes.

## Args

- **target** [Must] - The path of a spec file, a PR number, or the number or key of an issue. With `--local`, a task number or `-` for a no-ticket fix.

Ask interactively if any **Must** arg is missing.

## Flags

- **--local** [Optional] - Checks the branch of the current worktree against the default branch, before a PR exists. Posts nothing; the caller takes the findings. If absent, the target is a spec path, a PR or an issue.

## Flow Graph

```mermaid
flowchart TD
    A[1. Load settings]
    B[2. Read the target]
    C[3. Name the checks]
    D{4. Anything to check?}
    E[5. Run the check]
    F[6. Report]

    A --> B
    A -->|No settings| F
    B --> C
    B -->|Invalid target| F
    C --> D
    D -->|No| F
    D -->|Yes| E
    E --> F
```

## Flow steps

1. **Load settings** - Read `../produce/references/talk.md` and follow it in each message to the person. If `.sdlc/settings.json` does not exist, say `Run /setup first.` and go to step 6. Read `default_branch`, `specs.path` (fallback `.sdlc/specs`), `specs.archive_path` (fallback `.sdlc/specs/archived`), `specs.delivery` (fallback `pr`), `specs.author` (fallback `produce`), `task.path` (fallback `.sdlc/task`), `work.path` (fallback `.sdlc/work`), `spec.storage` (default `local`), `review.prefix` (default `:robot:`) and `review.checks` (default `["spec","code"]`). Read `references/checks.md` and `references/threads.md`.
2. **Read the target** - Take the first line that matches:
   - `--local` with a task number or `-`: a local target. Its folder is `<work.path>/<task>/`, or `<work.path>/fix/` for `-`.
   - A path that ends in `.md`: a spec path. When no file is at that path, it is an invalid target.
   - `gh pr view <target> --json number,state,files,body,closingIssuesReferences,headRefOid` finds a PR. A PR that is not open is an invalid target ("the PR is not open"). A Spec PR lists at least one file, every path under `<specs.path>/`, and one path outside `<specs.archive_path>/` with `additions` above 0. With `specs.delivery` `direct`, a Spec PR is an invalid target ("`specs.delivery` is `direct`, so a spec gets no PR"). Any other PR is a Code PR.
   - A number or key of an issue: take its open Code PR: for each PR in `gh issue view <n> --json closedByPullRequestsReferences`, keep it when `gh pr view <m> --json state` is `OPEN`, and read it as a PR, as the line above says. More than one open PR is an invalid target ("more than one open PR closes the issue"). With none, take its open Spec PR (`gh pr list --state open --json number,headRefName` with a head that starts with `spec/<n>-`, only with `specs.delivery` `pr`), else its spec (`<specs.path>/<n>-*.md`, `<task.path>/<n>/SPEC.md`, the issue comment that starts with `## SPEC.md` when `spec.storage` is `issue_comment`, with `specs.delivery` `direct` `<specs.path>/<n>-*.md` on a local or `origin` branch `spec/<n>-*`, or with `specs.author` `person` `<specs.path>/<n>-*.md` on a local or `origin` task branch `<n>-*`) as a spec path. A spec found on a branch is read at the head of that branch. With none of these, it is an invalid target ("no spec and no open PR").
   - Anything else is an invalid target ("not a spec, a PR, an issue or a --local task").

   On an invalid target, check nothing and go to step 6.
3. **Name the checks** - Read the head and the checks it has as `references/checks.md` says, and take the first row of its table that matches. Before any check starts, tell the person the target, the head commit, each check of the target with `done` (and its review or comment link) or `missing`, and the check that runs now.
4. **Anything to check?** - If the row is `all checked`, run nothing, post nothing, say that the head has every check, and go to step 6. Otherwise go to step 5.
5. **Run the check** - Read the playbook of the row, `playbooks/<file>`, and run its steps with the target, the head commit and the flag. A `references/` or `assets/` path in a playbook is relative to the directory of this SKILL.md.
6. **Report** - Give the report from the Output section.

## Rules

1. Name the checks to the person before a check starts.
2. Run at most one check in a run.
3. Run each check in subagents with a fresh context. Give them only the paths, numbers and SHAs their brief asks for: no summary, plan or opinion from this session.
4. Never commit, push, edit or write a file in the repository, resolve a thread, open an issue, approve or request changes. On a PR, add only the review or comment of the check that runs.
5. Ask no round-limit question. Do not read `review.max_rounds`.

## Output

- What the check posts, as the Output section of its playbook says, or nothing.
- A report: the target and its head commit, the checks it has, the check that ran or none with the reason, and the report of the playbook.
- At the end, the next step in the block of `../produce/references/talk.md`: `/sdlc:qa <target>` when the check passed and the head still misses a check, `/sdlc:produce <target>` after any other check or at `all checked`, with `--local` `None - the caller takes the findings.`, and after a stop, the cause to fix first, such as `/sdlc:setup`.
