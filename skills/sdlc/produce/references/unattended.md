# Unattended

An unattended run of `produce` takes a task, a story, a spec path or an open PR, and has no person to answer. It names the state as SKILL.md does, and runs the playbook of each state, or the check of each verify row, in its own fresh subagent. It ends at a merge-ready Code PR for the task, or for each unblocked task of a story. It also ends at the `until` state that the activator gives, or at a hard stop. It never approves or merges.

## Run

Keep a log for each task: each state with the facts that matched, what ran, and its result. `<ptarget>`, the target of each `/sdlc:produce` step, is the spec path when the run started on one, else the task. `<pr>` is the open Code PR of the task and `<spr>` its open Spec PR, as SKILL.md step 2 reads them.

1. **Load settings** - Load the settings as SKILL.md step 1 says, with its fallbacks. Also read `review.max_rounds` (fallback 2). With no settings file, or an `issue.tracker` other than `github`, stop.
2. **Name the state** - Read the target and name its state as SKILL.md steps 2 and 3 say. Read only: change nothing and run no playbook. The states are those of SKILL.md step 3 and `references/pr_state.md`. On the first pass, a PR target that is not open stops the run. A Spec PR or a Code PR target stands for its task, and `<ptarget>` is that task. A fix in words, or a Code PR that closes no issue, stops the run. When the author of `<pr>` or `<spr>` is not the `gh` user (`gh api user --jq .login`), stop. Add the state and its facts to the log.
3. **Pick the step** - Take the first match:

   | State | Next |
   | --- | --- |
   | The `until` state | Stop with "reached <state>". |
   | A state after the `until` state in the flow order below | Stop with "past <until>: <state>". |
   | `not planned` | Stop. |
   | `story with tasks` | Start the task loop below. |
   | `done` | The task ends. |
   | `checks running` | Run `gh pr checks <pr> --watch`. Go to step 2. |
   | `spec PR to merge`, `waits for approval`, `merge-ready` | The step is `/sdlc:verify <pr>`. When its reply names `all checked` and ran no check, the PR is merge-ready: stop. |
   | The merge row of `spec in review` | Stop. |
   | A row that names a playbook file | The step is `/sdlc:produce <ptarget>`. |
   | A row that names verify `<file>` | The step is `/sdlc:verify <pr>` on the PR of the row. |
   | Any other `none, next:` row | Stop with its next step. |

   The flow order is `no spec`, `spec in review`, `spec ready`, `built`, `proven`, any state of `references/pr_state.md`, `done`. The states of `references/pr_state.md` have no order among them. The run stops on one of them only when it is named.

   Until states: `no spec`, `spec in review`, `spec ready`, `built`, `proven`, `threads to answer`, `not reviewed`, `finding without thread`, `findings open`, `fixes to check`, `not documented`, `checks failed`, `no official QA`, `checks running`, `spec PR to merge`, `waits for approval`, `merge-ready`, `done`

   Count fix rounds for `answer_review.md` on `findings open` or on an open finding of `spec in review`, and repair rounds for `repair.md`. When `review.max_rounds` such steps already ran for the task, stop.

   Task loop: take the task sub-issues of the story in sub-issue order, and read `gh issue view <n> --json state,blockedBy` for each. Skip a closed task. Skip a task that an open issue blocks, and log `#<n>: blocked by #<m>; start the run again on the story after #<m> merges`. Run steps 2 to 6 for each task left, with that task as the target and `<ptarget>`, and with an empty log and round counts. A merge-ready PR, `reached` or `past` ends the task, and the loop goes on with the next task. Any other stop ends the run.
4. **Run the step** - Start one fresh subagent for the step: follow `orchestrator` when it is installed. Else start a subagent with an empty context, not a fork of this session. Never run a playbook or a check in this session. Give it only this brief, filled in:

   ```
   Goal: run `<step>` once, with no person to answer, and report its result.

   - Run the skill with exactly this target. Add no flag.
   - Expected: <the state of step 2 for /sdlc:produce, or "the check that verify names" for /sdlc:verify>. The skill names it before any change. When it names another state, change nothing and stop with "state mismatch: <expected> expected, <found> found".
   - Answer each question from `## Answers` of `references/unattended.md` in the folder of that skill. When no row matches, stop and name the question.
   - Never post a PR approval or an [approval] comment, never type merge, never run merge.md, never run setup or plan-work.
   - Wait for each subagent that the skill starts. Reply only when the skill has ended.

   Give the report of the skill, then end with these lines:
   result: done|stop
   state: <the state or check that the skill named>
   ran: <the playbook or check that ran, or none>
   prs: <numbers of the PRs you opened, or none>
   stop: <cause> - <target>   (only when result is stop)
   ## Assumptions
   - <playbook> <point>: <answer>, one line for each answer given in place of the person
   ```
5. **Read the reply** - When the result is `stop`, or the reply has no result, stop with its cause and target. Do not continue the subagent to get one. When the reply names another state than the brief expected, stop. Keep the PRs it opened and its `## Assumptions` lines. Add what ran and its result to the log. Then name the state again as step 2 says. When the state, the step, the PR of the row and its head are the same as before step 4, stop with "no progress". For a verify step, stop so only when its reply ran no check, or ran the same check as the verify step before it.
6. **Go on** - Go to step 3.

Never post a PR approval or an `[approval]` comment, never type `merge`, never run `playbooks/merge.md`, and never run `setup` or `plan-work`. Change no file, commit, PR or issue in this session: the subagents make every change. Ask the person nothing: answer from `## Answers`, or stop.

## Answers

The answers a playbook gets in place of the person. Take the row for the playbook and the point where it asks. When two rows match, take the more specific row. Write one line under `## Assumptions` of the report for each answer, as `<playbook> <point>: <answer>`. A playbook is a file in `playbooks/`. The local review is `references/local_review.md`, which `implement_spec.md` and `prove_branch.md` run.

| Playbook | Point | Answer |
| --- | --- | --- |
| `write_spec.md` | Step 5, no Spec PR reviews the spec, so it is shown to the person | When `spec` is in `review.checks`, follow `orchestrator` to start one fresh subagent that runs `/sdlc:verify <spec-path>`, and apply each blocking finding to the spec. Then answer yes to the step 5 approval in the session. This is not a PR approval. |
| `implement_spec.md` | Step 2, the data shape | Yes. |
| `implement_spec.md`, `prove_branch.md` | A choice or decision that the spec does not cover, outside a local review recommendation | Stop and name it. |
| Local review | Step 4 decide | Take each recommendation, also each `fix`. A fix that the local review recommends is not a choice that the spec leaves open. Stop only on a `stop` row, or when the fix itself needs a choice that the spec does not cover. |
| Local review | A finding on the spec file that an open Spec PR merged in | `skip`. The Spec PR merges before the Code PR, so the file leaves the Code PR diff. A `stop` recommendation still stops the run. |
| `answer_review.md` | Step 4, confirm the triage | Confirm the triage. A `decline` becomes `needs-you`, except the `decline` of step 3 for a finding on the spec file of the open Spec PR. Change no file for a `needs-you` thread. When a thread is `needs-you`, post the replies, then stop and name each such thread. |
| `merge.md` | Step 4, the approval in chat, and step 5, the typed `merge` | Never answer. The run never starts `merge.md`. If it starts, stop before its step 4 with "approval and typed `merge` are left to the person". |
| any | Any other question | Stop and name the question. |

## Hard stops

| Stop | When | Report |
| --- | --- | --- |
| No settings | `.sdlc/settings.json` does not exist | `Run /setup first.` Never run `setup`. |
| Not GitHub | `issue.tracker` is not `github` | "the unattended run of produce runs only on GitHub issues" - the target |
| Invalid target | SKILL.md step 2 names an invalid target, or the target is a fix in words | Its cause - the target |
| PR not open | A PR target is merged or closed | "PR <target> is not open" - the PR |
| PR closes no task | A Code PR target closes no issue | "the PR closes no task" - the PR |
| PR of another author | The author of `<pr>` or `<spr>` is not the `gh` user | "PR of another author" - that PR |
| Not planned | `not planned` | "plan and approve it with `/sdlc:plan-work <task>` first" - the task |
| Spec PR to merge first | The merge row of `spec in review` | "the build waits for the merge of Spec PR #<spr>; its approval and the typed `merge` are left to the person" - `<spr>` |
| Person step | Any other `none, next:` row, such as `finding without thread`, the approval of the Spec PR with `specs.build_after` `merge`, or `no spec` with `specs.author` `person` | Its next step - its PR or task |
| Reached | The `until` state is named, before its playbook | "reached <state>" - the task |
| Past | The state named comes after the `until` state in the flow order | "past <until>: <state>" - the task |
| State mismatch | The subagent names, or stops on, another state or check than the brief expected | Both names - the target of the step |
| No progress | After a step, the state, the step, the PR and its head are the same as before it, and a verify step ran no new check | "no progress" - the PR or task |
| Fix rounds used up | `review.max_rounds` fix rounds ran for the task | "fix rounds used up" - the PR |
| Repair rounds used up | `review.max_rounds` repair rounds ran for the task | "repair rounds used up" - the PR |
| Step stopped | The reply gives `result: stop`, or no result | Its cause - its target |
| Merge-ready | `spec PR to merge`, `waits for approval` or `merge-ready`, and `/sdlc:verify <pr>` names `all checked` | "approval and typed `merge` are left to the person" - the PR |
| Approval or merge | A step would approve a PR, post an `[approval]` comment, type `merge`, run `merge.md`, or run `setup` | Stop before it - the PR |

## Parallel

Yes for targets of different tasks: each task has its own branches and PRs. Run each target in its own checkout, and run the tasks of one story one after another.

## Report

For each task: the log in order, with each state found, the step that ran in its subagent and its result. Then the PR links, and whether the Code PR is merge-ready. At a merge-ready PR, give the gate lines that `references/pr_state.md` read and the line `approval: left to the person`. With `spec PR to merge`, also say to merge Spec PR #<spr> before the Code PR. Give any stop with its cause and target. For a story, then give each skipped task with its line, and each task not started.
