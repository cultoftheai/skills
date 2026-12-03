---
name: autonomous
description: Use when an approved story or task, or an open pull request, must become a merge-ready pull request (one for each unblocked task of a story) with no person at the keyboard. Runs to-spec, implement-spec, open-pr, review, document and qa, each in its own fresh subagent, answers their questions from fixed unattended rules, and stops on any decision that a person must make. Triggers - deliver this task unattended, deliver this story unattended, run the task autonomously, take this task to a PR on its own, continue this PR unattended. Not for merging a PR, approving one, or running one step yourself.
argument-hint: "<task|pr>"
disable-model-invocation: true
---

## Dependencies

- **(skill) `to-spec`** [Must] - Writes the spec and opens the Spec PR.
- **(skill) `implement-spec`** [Must] - Builds the task, on an open Spec PR with `--spec-pr`.
- **(skill) `open-pr`** [Must] - Opens the Code PR.
- **(skill) `review`** [Must] - Reviews the Code PR, answers its review threads, and verifies the fixes.
- **(skill) `document`** [Must] - Pushes the docs and ADRs to the Code PR.
- **(skill) `qa`** [Must] - Runs Official QA on the Code PR, and local self-QA in the fix and repair steps.
- **(skill) `plan-work`** [Must] - Read only: its kind rule and state table say if the target is planned. Never run it.
- **(skill) `root-cause`** [Optional] - Applied in the fix and repair steps when a check fails. Ships in the `misc` plugin. When it is not installed, trace the failure to the first place where it went wrong and fix it there.
- **(skill) `orchestrator`** [Optional] - Says how to start each step in a fresh subagent. Ships in the `misc` plugin. When it is not installed, start a subagent with an empty context, not a copy of this conversation (in Claude Code a new `Agent` call that does not fork, in Codex a new `codex exec "<brief>"` session, which has no history), give it only the brief, and take its final message as its result.
- **(cli tool) gh** [Must] - Reads the issue and the PRs, and checks the merge gates.
- **(cli tool) git** [Must] - Checks out the PR head for the merge gates.

## Args

- **task** [Must] - Number or key of a task or a story, or the number of an open PR.

If the **Must** arg is missing, stop and name it. Do not ask for it.

## Flow Graph

```mermaid
flowchart TD
    A[1. Load settings]
    B[2. Read the target]
    C[3. Find the start step]
    D[4. Run the next step]
    E{5. Step stopped?}
    F{6. Steps left?}
    G[7. Check merge-ready]
    H[8. Report]

    A -->|No settings| H
    A --> B
    B --> C
    C -->|Stop| H
    C --> D
    D --> E
    E -->|Yes| H
    E -->|No| F
    F -->|Yes| D
    F -->|No| G
    G -->|Repair| D
    G -->|Next task| C
    G --> H
```

## Flow steps

1. **Load settings** - If `.sdlc/settings.json` does not exist, say `Run /setup first.` and go to step 8. Never run `setup`. If `issue.tracker` is not `github`, stop with the cause "autonomous runs only on GitHub issues" and go to step 8. Read `default_branch`, `issue.types`, `specs.path` (fallback `.sdlc/specs`), `specs.archive_path` (fallback `.sdlc/specs/archived`), `task.path` (fallback `.sdlc/task`), `spec.storage`, `work.path` (fallback `.sdlc/work`), `review.prefix` (fallback `:robot:`) and `review.max_rounds` (fallback 2).
2. **Read the target** - Run `gh pr view <task> --json number,state,files,body` to learn if the target is a PR. A PR that is not open stops the run with the cause "PR <task> is not open": go to step 8. For a Spec PR, as step 2 of `../review/SKILL.md` tests it, `<task>` becomes the number in its `Spec for #<n>` line. Any other PR is the Code PR to continue: `<pr>` is that PR. List the open PRs with `gh pr list --state open --json number,title,body,headRefName,closingIssuesReferences`. When `<pr>` is not set and an open PR has `<task>` in `closingIssuesReferences`, `<pr>` is that PR. When `<pr>` is set, read `references/pr_point.md` and check the PR as its section "Check the PR" says. On a stop, go to step 8. Read the issue with `gh issue view <task> --json number,title,state`. When the target is an issue (`gh pr view <task>` found no PR), also read the state of the issue as step 2 of `../plan-work/SKILL.md` says, with the section "Read state" of `../plan-work/references/tracker_github.md`, and run `gh issue view <n> --json state,blockedBy` for each task sub-issue. Each node of `blockedBy` has the `state` of a blocker. Run `git fetch origin <default_branch>`.
3. **Find the start step** - When the target is an issue, first take the state that step 3 of `../plan-work/SKILL.md` names for `<task>`. A state other than `story with tasks`, `story to split` or `task in place` stops the run with the cause "plan and approve it with `plan-work` first" and the target `<task>`: change nothing and go to step 8. On `story with tasks`, start the task loop below. Otherwise take the first row that matches. The run starts at the step of that row and goes on through the step list below.

   | # | Found | Start step |
   | --- | --- | --- |
   | 1 | Step 2 set `<pr>` | the step of the first row in `references/pr_point.md` that matches; on a stop, go to step 8 |
   | 2 | A merged spec on `origin/<default_branch>`, as step 2 of `implement-spec` finds it | `implement-spec <task>` |
   | 3 | An open Spec PR: its body has `Spec for #<task>` and its head branch starts with `spec/<task>-` | `implement-spec <task> --spec-pr` |
   | 4 | None of these | `to-spec <task>` |

   Step list: `to-spec <task>` → `implement-spec <task> --spec-pr` (without `--spec-pr` when row 2 matched) → `open-pr <task>` → `review <pr>` → `document <task>` → `qa <pr>`. `<pr>` is the Code PR that `open-pr` opened, or the PR of row 1.

   Task loop: take the task sub-issues of the story in sub-issue order. Skip a closed task. Skip a task that an open issue blocks, and keep the line `#<n>: blocked by #<m>; start the run again on the story after #<m> merges`. For the next task left, `<task>` is that task, the round counts of step 6 start again, and `<pr>` is the open PR that has the task in `closingIssuesReferences`, checked as the section "Check the PR" of `references/pr_point.md` says; on a stop, go to step 8. Then take the first of rows 1 to 4 that matches; row 1 matches when the loop set `<pr>`. When no task is left, go to step 8.
4. **Run the next step** - Read `references/step_brief.md`. For a fix step or a repair step, also read `references/fix_brief.md`. Fill the brief for the step and follow `orchestrator` to start one fresh subagent with it. Never fork, and never run a step in this session. Read the step result at the end of its reply: keep the PR numbers it opened, and add its `## Assumptions` lines to the run, each with the step name.
5. **Step stopped?** - If the result is `stop`, or the reply has no step result, keep the cause and the target and go to step 8. Do not continue the subagent to get a result. If not, go to step 6.
6. **Steps left?** - After `review <pr>`, read the playbook that ran and its result from the reply. `feedback` ran: the next step is `review <pr>` again. `code` passed, or failed only on nits: the next step is `document <task>`. `code` failed on a `blocking` or `should-fix` finding: the next step is the fix step, then `review <pr> --verify`. A `review <pr> --verify` that passed goes on to `document <task>`; one that failed starts the fix step again. When a `code` review or a verify has a `blocking` or `should-fix` finding that is only in the review body, with no thread, the fix step and `review --verify` cannot see it: stop with the cause "finding with no thread" and the target `<pr>`, and go to step 8. When `review.max_rounds` fix steps ran and the newest verify did not pass, stop with the cause "fix rounds used up" and the target `<pr>`, and go to step 8. A `qa <pr>` that failed: the next step is the repair step. After a repair step, the next step is `review <pr>`, and the step list goes on from there. When the next step is a repair step and `review.max_rounds` repair steps ran, stop with the cause "repair rounds used up" and the target `<pr>`, and go to step 8. After any other step, the next step is the next one in the step list. If a step is left, go to step 4. If not, go to step 7.
7. **Check merge-ready** - Wait for the pending checks with `gh pr checks <pr> --watch`. Check out the head of `<pr>` and pull it. Read `../merge-pr/references/gates.md` (relative to the directory of this SKILL.md) and check its `checks`, `threads` and `qa` gates. Give one line for each gate as that file says, and the line `approval: left to the person`. The PR is merge-ready when the three gates pass. When the `checks` gate fails on a check with the bucket `fail` or `cancel`, the next step is the repair step, with the round limit of step 6: go to step 4. When another gate fails, the run stops: the cause is its gate line and the target is `<pr>`. In the task loop, when the PR is merge-ready, go to the task loop of step 3 for the next task.
8. **Report** - Give the report from the Output section.

## Rules

1. Never ask the person a question. Answer each question of a step from `references/unattended.md`, or stop and name it.
2. Never post a PR approval or an `[approval]` comment, never merge, and never run `merge-pr` or `setup`.
3. Run each step in its own fresh subagent.
4. Change no file, commit or PR in this session. The steps make every change. Step 7 only checks out the PR head.

## Output

- The Spec PR and the Code PR that the steps opened, for each task of a story.
- A report: the row of `references/pr_point.md` that matched when the run continued a PR, each step that ran with its subagent and its result, the PR links, the gate lines of step 7 and whether the Code PR is merge-ready, and any stop with its cause and target. For a story, give this for each task, then each skipped task with its line and each task not started. When a Spec PR is open, say to merge it before the Code PR. End with `## Assumptions`: one line for each answer a step gave in place of the person.
