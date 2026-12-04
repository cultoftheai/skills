---
name: autonomous
description: Use when an approved story or task, its spec file, or an open pull request must become a merge-ready pull request (one for each unblocked task of a story) with no person at the keyboard. Reads the state that produce names and the check that verify names, runs each playbook or check in its own fresh subagent, answers their questions from fixed unattended rules, and stops on any decision that a person must make. Triggers - deliver this task unattended, deliver this story unattended, deliver this spec unattended, run the task autonomously, take this task to a PR on its own, continue this PR unattended. Not for merging a PR, approving one, or running one step yourself.
argument-hint: "<task|story|spec-path|pr>"
disable-model-invocation: true
---

## Dependencies

- **(skill) `produce`** [Must] - Its state table names the state of the task, read here only. Each of its playbooks runs as `/sdlc:produce <ptarget>` in a fresh subagent.
- **(skill) `verify`** [Must] - Its check table names the check that the head of a PR still needs, read here only. Each check runs as `/sdlc:verify <pr>` in a fresh subagent.
- **(skill) `plan-work`** [Must] - Read only, through step 2 of `produce`: its state says if the target is planned. Never run it.
- **(skill) `orchestrator`** [Optional] - Says how to start each step in a fresh subagent. Ships in the `misc` plugin. When it is not installed, start a subagent with an empty context, not a copy of this conversation (in Claude Code a new `Agent` call that does not fork, in Codex a new `codex exec "<brief>"` session, which has no history), give it only the brief, and take its final message as its result.
- **(cli tool) gh** [Must] - Reads the issue, the PRs, their reviews and checks, and waits for running checks.
- **(cli tool) git** [Must] - Reads the specs, the task branch and its commits.

## Args

- **target** [Must] - Number or key of a task or a story, the path of a spec file such as `.sdlc/specs/42-login.md`, or the number of an open PR.

If the **Must** arg is missing, stop and name it. Do not ask for it.

## Flow Graph

```mermaid
flowchart TD
    A[1. Load settings]
    B[2. Read the target]
    C{3. Task left?}
    D[4. Name the state]
    E{5. What runs?}
    F[6. Run the step]
    G[7. Wait for checks]
    H{8. Step stopped?}
    I{9. Merge-ready?}
    J[10. Report]

    A -->|No settings| J
    A --> B
    B -->|Stop| J
    B --> C
    C -->|Yes| D
    C -->|No| J
    D -->|Stop| J
    D --> E
    E -->|Playbook or check| F
    E -->|Checks running| G
    E -->|Person approves| I
    E -->|Done or story| C
    E -->|Stop| J
    F --> H
    G --> D
    H -->|Yes| J
    H -->|No| D
    I -->|Check missing| F
    I -->|Yes| C
```

## Flow steps

1. **Load settings** - If `.sdlc/settings.json` does not exist, say `Run /setup first.` and go to step 10. Never run `setup`. If `issue.tracker` is not `github`, stop with the cause "autonomous runs only on GitHub issues" and go to step 10. Read the settings that step 1 of `../produce/SKILL.md` reads, with its fallbacks, and `review.max_rounds` (fallback 2). Read `references/unattended.md`. Its overrides hold for the whole run, also for the reads of steps 4 and 9.
2. **Read the target** - Take the first match:
   - A path that ends in `.md`: the task is the leading `<n>-` of the file name. A name with no such prefix, or no file at the path, stops the run with the cause "no spec at <path>". `<ptarget>` is the path.
   - A number that `gh pr view <target> --json number,state,author,files,body,closingIssuesReferences` finds: a PR that is not open stops with "PR <target> is not open". A Spec PR, as step 2 of `../produce/SKILL.md` tests it, stands for the task in its `Spec for #<n>` line. A Code PR must close exactly one issue and have the `gh` user (`gh api user --jq .login`) as author. Otherwise stop with "the PR closes no task", "the PR closes more than one task" or "PR of another author". The task is the one issue it closes.
   - Any other number or key: the task is that issue.

   Except for a spec path, `<ptarget>` is the task. On a stop, the target is `<target>`: go to step 10. Otherwise go to step 3.
3. **Task left?** - Outside the task loop, the task of step 2 is the only task: go to step 4 the first time, and to step 10 after it. In the task loop, which step 5 starts on a story, take the task sub-issues of the story in sub-issue order. Read `gh issue view <n> --json state,blockedBy` for each one. Each node of `blockedBy` has the `state` of a blocker. Skip a closed task. Skip a task that an open issue blocks, and keep the line `#<n>: blocked by #<m>; start the run again on the story after #<m> merges`. For the next task left, `<task>` and `<ptarget>` are that task, and its log and round counts start empty: go to step 4. When no task is left, go to step 10.
4. **Name the state** - Read the state of `<ptarget>` as steps 2 and 3 of `../produce/SKILL.md` say. A `references/` path there is in the folder of that skill. Read only: change nothing and run no playbook. `<pr>` is the open Code PR of the task and `<spr>` its open Spec PR, as `produce` reads them. When the author of `<pr>` or of `<spr>` is not the `gh` user, stop with "PR of another author" and the target of that PR, and go to step 10. When the row names verify `<file>`, also read the check that `../verify/references/checks.md` names for the PR of that row. When the state is `spec PR to merge`, `waits for approval` or `merge-ready`, read that check for `<pr>`. Read it only, with the paths of that file in the folder of `verify`. Add the state, the facts that matched, and the check to the log of the task.
5. **What runs?** - Take the first match:

   | State | Next |
   | --- | --- |
   | `not planned` | Stop with the cause "plan and approve it with `plan-work` first" and the target `<task>`. Change nothing. |
   | `story with tasks` | Start the task loop: go to step 3. |
   | `done` | The task is done: go to step 3. |
   | `checks running` | Go to step 7. |
   | `spec PR to merge`, `waits for approval`, `merge-ready` | Go to step 9. |
   | The merge row of `spec in review` | Stop with the cause "the build waits for the merge of Spec PR #<spr>; its approval and the typed `merge` are left to the person" and the target `<spr>`. |
   | A row that names a `produce` playbook | The step is `/sdlc:produce <ptarget>`: go to step 6. |
   | A row that names verify `<file>` | The step is `/sdlc:verify <pr>` on the PR of the row: go to step 6. |
   | Any other row: a person step, such as `finding without thread`, the approval of the Spec PR with `specs.build_after` `merge`, or `no spec` with `specs.author` `person` | Stop with its next step as the cause and its PR or task as the target. |

   Before step 6, check the guards. When the state, the playbook or check, the PR of the row and its head are the same as those of the last step that was done, stop with "no progress". Count fix rounds for `answer_review.md` on `findings open` or on an open finding of `spec in review`, and repair rounds for `repair.md`. When `review.max_rounds` such steps already ran for the task, stop with "fix rounds used up" or "repair rounds used up". The target is the PR. On a stop, go to step 10.
6. **Run the step** - Read `references/step_brief.md`. Fill it with the step and the state or check of step 4, and follow `orchestrator` to start one fresh subagent with it. Never fork, and never run a playbook or a check in this session. Read the lines at the end of its reply. Keep the PR numbers it opened, and add its `## Assumptions` lines to the run, each with its state. Add what ran and its result to the log. Go to step 8.
7. **Wait for checks** - Run `gh pr checks <pr> --watch` on the PR of the row. Go to step 4.
8. **Step stopped?** - If the result is `stop`, or the reply has no result, keep the cause and the target and go to step 10. Do not continue the subagent to get a result. If the reply names another state or check than step 4 named, stop with "state mismatch", both names and the target, and go to step 10. If not, go to step 4.
9. **Merge-ready?** - When step 4 read a check other than `all checked` for the Code PR, the step is `/sdlc:verify <pr>` with that check: go to step 6. Otherwise the PR is merge-ready. Keep the gate lines that `../produce/references/pr_state.md` read, and the line `approval: left to the person`. With `spec PR to merge`, also say to merge Spec PR #<spr> before the Code PR. Go to step 3.
10. **Report** - Give the report from the Output section.

## Rules

1. Never ask the person a question. Answer each question of a playbook from `references/unattended.md`, or stop and name it.
2. Never post a PR approval or an `[approval]` comment, never merge, and never run the `merge.md` playbook of `produce`. Never run `plan-work` or `setup`.
3. Run each playbook and each check in its own fresh subagent.
4. Change no file, commit, PR or issue in this session. The subagents make every change.
5. Read the state again after each step. Never store it.

## Output

- The PRs that the subagents opened, for each task of a story.
- A report for each task: the log in order, with each state found, the check that `verify` named, the playbook or check that ran for it in its subagent, and its result. Then the PR links, the gate lines of step 9 and whether the Code PR is merge-ready, and any stop with its cause and target. At a merge-ready PR, say that the approval and the typed `merge` are left to the person. For a story, then give each skipped task with its line and each task not started. End with `## Assumptions`: one line for each answer a playbook got in place of the person.
