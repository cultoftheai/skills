# Unattended

An unattended run of `produce` takes a task, a story, a spec path or an open PR, and has no person to answer. It names the state as SKILL.md does, and runs the playbook of each state, or the check of each qa row, in its own fresh subagent. It ends at a merge-ready Code PR for the task, or for each unblocked task of a story. A task whose Spec PR this run opened ends after its spec review, with the Spec PR open. It also ends at the `until` state that the activator gives, or at a hard stop. At `step` and `roles` it never approves or merges. At `full` it merges each PR as `## Answers at full` says.

## Run

Level: the activator gives the level: `step`, `roles` or `full`. Put it in each brief. At `step` the run is as below. At `roles` the run starts no qa step: the task ends with a hand-off to `/sdlc:qa <pr>`. At `full` each question gets a decision from `## Answers at full`, and a row that names `merge.md` runs it after the full guard of step 3.

Keep a log for each task: each state with the facts that matched, what ran, and its result. `<ptarget>`, the target of each `/sdlc:produce` step, is the spec path when the run started on one, else the task. `<pr>` is the open Code PR of the task and `<spr>` its open Spec PR, as SKILL.md step 2 reads them.

1. **Load settings** - Load the settings as SKILL.md step 1 says, with its fallbacks. Also read `review.max_rounds` (fallback 2) and `autonomy.full_repos` (fallback `[]`). With no settings file, or an `issue.tracker` other than `github`, stop.
2. **Name the state** - Read the target and name its state as SKILL.md steps 2 and 3 say. Read only: change nothing and run no playbook. The states are those of SKILL.md step 3 and `references/pr_state.md`. On the first pass, a PR target that is not open stops the run. A Spec PR or a Code PR target stands for its task, and `<ptarget>` is that task. A fix in words, or a Code PR that closes no issue, stops the run. When the author of `<pr>` or `<spr>` is not the `gh` user (`gh api user --jq .login`), stop. Add the state and its facts to the log.
3. **Pick the step** - Take the first match:

   | State | Next |
   | --- | --- |
   | The `until` state | Stop with "reached <state>". |
   | A state after the `until` state in the flow order below | Stop with "past <until>: <state>". |
   | At `step` and `full`, any state, when this run ran `write_spec.md` for the task and then the qa step on its Spec PR | Stop with "spec reviewed: Spec PR #<spr> left for review", whatever the verdict and `specs.build_after`. A later run follows `specs.build_after`. |
   | `not planned` | Stop. |
   | `story with tasks` | Start the task loop below. |
   | `done` | The task ends. |
   | At `full`, `not documented`, `checks failed`, `no official QA`, `spec PR to merge`, `waits for approval`, `merge-ready` or the merge row of `spec in review`, when a finding thread has no reply | The step is `/sdlc:produce <ptarget>`, with `answer_review.md` on the PR of that thread in place of the playbook of the state, as `## Answers at full` says. A finding thread has no reply when it is an unresolved thread of a finding of any severity, `nit` included, with no comment after its first one: on `<pr>`, of the newest full review or of a newer `<prefix> [verify]` review, as `references/pr_state.md` names them; on `<spr>`, of the newest `<prefix> [spec]` review. |
   | `checks running` | Run `gh pr checks <pr> --watch`. Go to step 2. |
   | `spec PR to merge`, `waits for approval`, `merge-ready` | At `roles`, the task ends with the hand-off `/sdlc:qa <pr>`. Else the step is `/sdlc:qa <pr>`. When its reply names `all checked` and ran no check, the PR is merge-ready. At `step`, stop. At `full`, when the row names `merge.md` for this repository, check the full guard, then the step is `/sdlc:produce <ptarget>`. Else stop. |
   | The merge row of `spec in review` | At `full`, check the full guard, then the step is `/sdlc:produce <ptarget>`. Else stop. |
   | The row of `spec in review` that names `review_spec.md` | At `roles`, the task ends with the hand-off `/sdlc:qa <spr>`. Else the step is `/sdlc:qa <spr>`, which runs the spec review in its own fresh subagent. Never run `review_spec.md`. |
   | A row that names a playbook file | The step is `/sdlc:produce <ptarget>`. |
   | A row that names qa `<file>` | At `roles`, the task ends with the hand-off `/sdlc:qa <pr>` on the PR of the row. Else the step is `/sdlc:qa <pr>` on the PR of the row. |
   | `finding without thread`, or the row of `spec in review` with a finding only in the review body | At `full`, the step is `/sdlc:produce <ptarget>`, answered from `## Answers at full`. Else stop with its next step. |
   | Any other `none, next:` row | Stop with its next step. |

   The flow order is `no spec`, `spec in review`, `spec ready`, `built`, `proven`, any state of `references/pr_state.md`, `done`. The states of `references/pr_state.md` have no order among them. The run stops on one of them only when it is named.

   Full guard: read `autonomy.full_repos` from `.sdlc/settings.json` again, and the repository with `gh repo view --json nameWithOwner --jq .nameWithOwner`. When the list does not hold the repository, stop with "`full` needs <owner/repo> in `autonomy.full_repos`".

   Until states: `no spec`, `spec in review`, `spec ready`, `built`, `proven`, `threads to answer`, `not reviewed`, `finding without thread`, `findings open`, `fixes to check`, `not documented`, `checks failed`, `no official QA`, `checks running`, `spec PR to merge`, `waits for approval`, `merge-ready`, `done`

   Count fix rounds for `answer_review.md` on `findings open` or on an open finding of `spec in review`, and repair rounds for `repair.md`. When `review.max_rounds` such steps already ran for the task, stop. A step on a finding thread with no reply at `full` is no fix round: it answers only threads with no reply, so it cannot run twice on the same thread. At `full`, the local review counts its settle rounds in `self-review.md`, as `## Answers at full` says.

   Task loop: take the task sub-issues of the story in sub-issue order, and read `gh issue view <n> --json state,blockedBy` for each. Skip a closed task. Skip a task that an open issue blocks, and log `#<n>: blocked by #<m>; start the run again on the story after #<m> merges`. Run steps 2 to 6 for each task left, with that task as the target and `<ptarget>`, and with an empty log and round counts. A merge-ready PR, a hand-off to qa, `spec reviewed`, `reached` or `past` ends the task, and the loop goes on with the next task. Any other stop ends the run.
4. **Run the step** - Start one fresh subagent for the step: follow `orchestrator` when it is installed. Else start a subagent with an empty context, not a fork of this session. Never run a playbook or a check in this session. Give it only this brief, filled in:

   ```
   Goal: run `<step>` once, with no person to answer, and report its result.

   - Run the skill with exactly this target. Add no flag.
   - Level: <level>.
   - Expected: <the state of step 2 for /sdlc:produce, or "the check that qa names" for /sdlc:qa>. The skill names it before any change. When it names another state, change nothing and stop with "state mismatch: <expected> expected, <found> found".
   - <Only at level full on a finding thread with no reply:> Run playbooks/answer_review.md on <the PR of the threads> in place of the playbook of that state, for the threads <urls>.
   - Answer each question from `## Answers` of `references/unattended.md` in the folder of that skill, and at level full first from its `## Answers at full`. When no row matches, stop and name the question.
   - Never post a PR approval review, and never run setup or plan-work. Never post an [approval] comment, never type merge and never run merge.md, except at level full as `## Answers at full` of produce says.
   - Wait for each subagent that the skill starts. Reply only when the skill has ended.

   Give the report of the skill, then end with these lines:
   result: done|stop
   state: <the state or check that the skill named>
   ran: <the playbook or check that ran, or none>
   prs: <numbers of the PRs you opened, or none>
   merged: <numbers of the PRs you merged, or none>
   stop: <cause> - <target>   (only when result is stop)
   ## Assumptions
   - <playbook> <point>: <answer>, one line for each answer given in place of the person
   ```
5. **Read the reply** - When the result is `stop`, or the reply has no result, stop with its cause and target. Do not continue the subagent to get one. When the reply names another state than the brief expected, stop. Keep the PRs it opened or merged and its `## Assumptions` lines. Add what ran and its result to the log. Then name the state again as step 2 says. When the state, the step, the PR of the row and its head are the same as before step 4, stop with "no progress". For a qa step, stop so only when its reply ran no check, or ran the same check as the qa step before it. At `full`, a qa step on a merge row whose reply names `all checked` and ran no check is not a lack of progress: take the merge step of that row in step 3.
6. **Go on** - Go to step 3.

Never post a PR approval review, and never run `setup` or `plan-work`. At `step` and `roles`, never post an `[approval]` comment, never type `merge`, and never run `playbooks/merge.md`. At `full`, only the subagent of a `merge.md` row does these, as `## Answers at full` says. Change no file, commit, PR or issue in this session: the subagents make every change. Ask the person nothing: answer from `## Answers` and `## Answers at full`, or stop.

## Answers

The answers a playbook gets in place of the person. Take the row for the playbook and the point where it asks. When two rows match, take the more specific row. Write one line under `## Assumptions` of the report for each answer, as `<playbook> <point>: <answer>`. A playbook is a file in `playbooks/`. The local review is `references/local_review.md`, which `implement_spec.md` and `prove_branch.md` run.

| Playbook | Point | Answer |
| --- | --- | --- |
| `write_spec.md` | Step 4, the depth | Show no depth and ask no question. |
| `write_spec.md` | Step 4, each open question | Take the smallest choice that meets the acceptance criteria, and write it under `## Assumptions` of the spec. Add the section when it is missing. Write `- None.` under `## Decisions`. A question on the data model or a public contract stays a hard stop, as `references/spec.md` says. With `specs.delivery` `pr`, step 7 opens the Spec PR. |
| `write_spec.md` | Step 6, `specs.delivery` is `direct`, so the spec is shown to the person | When `spec` is in `review.checks`, follow `orchestrator` to start one fresh subagent that runs `/sdlc:qa <spec-path>`, and apply each blocking finding to the spec. Then answer yes to the step 6 approval in the session. This is not a PR approval. |
| `write_spec.md` | Step 7, the spec review after the Spec PR opens | Do not run `review_spec.md`. End the step with the Spec PR open. Step 3 of `## Run` runs the spec review next, as a qa step, or hands off to `qa` at `roles`. Then the run stops with the Spec PR open for review, as step 3 says. |
| `review_spec.md` | Step 3, Build now or later. Applies only if `review_spec.md` runs, which the loop never starts. Kept as a guard for a subagent that follows `write_spec.md` step 7 anyway | Later, with no prompt. Change nothing more and never run `merge.md` from this step. The run then stops with the Spec PR open for review, as step 3 of `## Run` says. |
| `implement_spec.md` | Step 2, the data shape | Yes. |
| `implement_spec.md`, `prove_branch.md` | A choice or decision that the spec does not cover, outside a local review recommendation | Stop and name it. |
| Local review | Step 4 decide | Take each recommendation, also each `fix`. A fix that the local review recommends is not a choice that the spec leaves open. Stop only on a `stop` row, or when the fix itself needs a choice that the spec does not cover. |
| Local review | A finding on the spec file that an open Spec PR merged in | `skip`. The Spec PR merges before the Code PR, so the file leaves the Code PR diff. A `stop` recommendation still stops the run. At `full`, see `## Answers at full`. |
| `answer_review.md` | Step 4, confirm the triage | Confirm the triage. A `decline` becomes `needs-you`, except the `decline` of step 3 for a finding on the spec file of the open Spec PR. Change no file for a `needs-you` thread. When a thread is `needs-you`, post the replies, then stop and name each such thread. |
| `merge.md` | Step 4, the approval in chat, and step 5, the typed `merge` | Never answer. The run never starts `merge.md`. If it starts, stop before its step 4 with "approval and typed `merge` are left to the person". |
| any | Any other question | Stop and name the question. |

## Answers at full

At `full`, a row of this table wins over a row of `## Answers` for the same point. Its last row takes the place of the last row of `## Answers`. Write each decision under `## Assumptions` of the spec when the step writes the spec, else under `## Assumptions` at the end of the task issue body. Add the section when it is missing. Also write it under `## Assumptions` of the report, as an answer.

| Playbook | Point | Answer |
| --- | --- | --- |
| `implement_spec.md`, `prove_branch.md` | A choice or decision that the spec does not cover | Take the smallest choice that meets the acceptance criteria. |
| Local review | Step 4 decide, a fix that needs a choice that the spec does not cover | Take the smallest choice that meets the acceptance criteria. |
| Local review | A row with the Decision `stop`: at step 4, a row that step 8 adds, or a `stopped` file that step 1 finds not settled | Settle it as a person does, in place of the stop. Set the Decision to `fix`, with the smallest change that meets the acceptance criteria, or to `skip` when no criterion needs the fix. Add `(settled at full, round <n>)` to its Finding cell. All rows settled in one pass get the same `<n>`: 1 more than the highest round already in `self-review.md` before this pass, else 1. At step 4 the file does not exist yet, so `<n>` is 1. Write the decision down as above. Then go on from step 5 at step 4, and from step 7 after step 8. At step 1, go on from step 7 only when the file is then settled as step 1 says. Else stop as step 1 says, and name the rows that are left. Keep `stop` and stop with "settle needs a change beyond the spec: row <row>" when the fix would change the data model or a public contract beyond the spec. Keep `stop` and stop with "fix rounds used up" when the file already has round `review.max_rounds` (fallback 2). |
| `answer_review.md` | Step 2, the threads to keep | Also keep each unresolved thread of a `nit` finding of the newest full review, or of a newer `<prefix> [verify]` review, as `references/pr_state.md` names them, that has no reply after its first comment. On a Spec PR, keep each such thread of the newest `<prefix> [spec]` review. At step 3 give it `fix` when the fix changes only files that `gh pr diff <pr> --name-only` lists, else `decline` with its reason. Step 7 replies to it as to every kept thread, so no finding thread is left with no reply. |
| `answer_review.md` | Step 4, confirm the triage | Confirm the triage. A `decline` stays a `decline`, with its reason in the reply. For a `needs-you` thread, take the smallest choice that meets the acceptance criteria: a fix inside the spec, else a decline with its reason. Post the replies and go on. |
| SKILL.md step 4 | The brief names a finding thread with no reply | Run `playbooks/answer_review.md` on the PR of the threads in place of the playbook of the state. Its step 2 keeps the thread as the `answer_review.md` step 2 row says, and step 7 replies to it. |
| SKILL.md step 4 | `finding without thread`, or a finding only in the body of the newest `[spec]` review: the person answers the finding | Run `playbooks/answer_review.md` on that finding as on a thread: take the smallest fix that meets the acceptance criteria, commit and push it, and post a PR comment `<prefix> fixed in <sha>` that quotes the finding. Write the decision down as above. When no fix inside the spec meets the criteria, stop and name the finding. |
| `merge.md` | Step 3, before the gates, when `review.resolve` is `reviewer` | Act for the reviewer. List the threads of `<pr>` as `## List` of `references/threads.md` says. Resolve each one whose newest `<prefix> [verify]` reply starts with `<prefix> [verify] fixed:`, as its `## Resolve` says. Resolve no other thread. Name each resolved thread in the report. |
| `merge.md` | Step 4, the approval in chat | Yes. Post `<prefix> [approval] unattended run at autonomy.level full` with `gh pr comment <pr> --body "<prefix> [approval] unattended run at autonomy.level full"`, in place of the chat approval line. When a gate still fails, stop with the gate lines. |
| `merge.md` | Step 5, the typed `merge` | `merge`. |
| `merge.md` | Step 6, `gh pr merge` fails, for example on branch protection | Stop with "merge refused: <error>". Never retry with `--admin` or `--auto`. |
| `merge.md` | Step 6, after the merge of a Code PR, the cleanup PR of each closed issue that `references/after_merge.md` opened or found open | Read it with `gh pr list --head sdlc/<issue>-cleanup --state open --json number,author,files,headRefOid`, as `<cpr>`. Check the full guard of `## Run` step 3 again. When its author is not the `gh` user, or a file is outside `<specs.path>/` and `<task.path>/`, stop with "cleanup PR #<cpr> not merged: <cause>". Checks may not be reported right after the PR opens. Read `gh pr checks <cpr>` every 10 seconds until it lists a check, for at most 2 minutes. When it lists none by then, and `.github/workflows/` on `origin/<base>` holds no file, take `no checks reported`; with a workflow file, stop with "cleanup PR #<cpr> not merged: no checks reported". When it lists a check, run `gh pr checks <cpr> --watch`. Then check the `checks` gate of `references/gates.md` on `<cpr>`, and on a fail stop the same way. Post the `[approval]` comment of step 4 on `<cpr>`. Run `gh pr merge <cpr> --<method> --match-head-commit <headRefOid>` with the method of step 5, and delete its branch with `git push origin --delete sdlc/<issue>-cleanup`. A branch that the repository already deleted is not an error. Name `<cpr>` under `merged:`. |
| any | Any other question | Take the smallest choice that meets the acceptance criteria, write it down as above, and go on. |

## Hard stops

| Stop | Levels | When | Report |
| --- | --- | --- | --- |
| No settings | any | `.sdlc/settings.json` does not exist | `Run /setup first.` Never run `setup`. |
| Not GitHub | any | `issue.tracker` is not `github` | "the unattended run of produce runs only on GitHub issues" - the target |
| Invalid target | any | SKILL.md step 2 names an invalid target, or the target is a fix in words | Its cause - the target |
| PR not open | any | A PR target is merged or closed | "PR <target> is not open" - the PR |
| PR closes no task | any | A Code PR target closes no issue | "the PR closes no task" - the PR |
| PR of another author | any | The author of `<pr>` or `<spr>` is not the `gh` user | "PR of another author" - that PR |
| Not planned | any | `not planned` | "plan and approve it with `/sdlc:plan-work <task>` first" - the task |
| Spec PR to merge first | step, roles | The merge row of `spec in review` | "the build waits for the merge of Spec PR #<spr>; its approval and the typed `merge` are left to the person" - `<spr>` |
| Person step | any | Any other `none, next:` row, such as `finding without thread` (at `step` and `roles` only), the approval of the Spec PR with `specs.build_after` `merge`, or `no spec` with `specs.author` `person` | Its next step - its PR or task |
| Spec reviewed | step, full | This run opened the Spec PR of the task, and its spec review ran | "spec reviewed: Spec PR #<spr> left for review", with the verdict, and next: review Spec PR #<spr>; with findings, answer them with `/sdlc:produce <task>` - `<spr>`. Ends the task, not the run |
| Reached | any | The `until` state is named, before its playbook | "reached <state>" - the task |
| Past | any | The state named comes after the `until` state in the flow order | "past <until>: <state>" - the task |
| State mismatch | any | The subagent names, or stops on, another state or check than the brief expected | Both names - the target of the step |
| No progress | any | After a step, the state, the step, the PR and its head are the same as before it, and a qa step ran no new check. At `full`, not a qa step on a merge row that names `all checked` | "no progress" - the PR or task |
| Fix rounds used up | any | `review.max_rounds` fix rounds ran for the task. At `full`, also a new `stop` row when `self-review.md` already has settle round `review.max_rounds` | "fix rounds used up" - the PR or task |
| Repair rounds used up | any | `review.max_rounds` repair rounds ran for the task | "repair rounds used up" - the PR |
| Step stopped | any | The reply gives `result: stop`, or no result | Its cause - its target |
| Merge-ready | step, full | `spec PR to merge`, `waits for approval` or `merge-ready`, and `/sdlc:qa <pr>` names `all checked`. At `full`, only when the row names no `merge.md` for this repository | "approval and typed `merge` are left to the person" - the PR |
| Approval or merge | step, roles | A step would post an `[approval]` comment, type `merge` or run `merge.md` | Stop before it - the PR |
| PR approval or setup | any | A step would post a PR approval review, merge with `--admin` or `--auto`, or run `setup` | Stop before it - the PR |
| Hand-off to qa | roles | A row whose step is `/sdlc:qa <pr>` | `Hand-off: /sdlc:qa <pr>` - the task. Ends the task, not the run |
| Not in full_repos | full | The full guard of step 3 does not find the repository in `autonomy.full_repos` | "`full` needs <owner/repo> in `autonomy.full_repos`" - the PR |
| Stop beyond the spec | full | The local review keeps a `stop` row whose fix would change the data model or a public contract beyond the spec | "settle needs a change beyond the spec: row <row>" with its finding - the task |
| Merge refused | full | `merge.md` names a failed gate, or `gh pr merge` fails, for example on branch protection | The gate lines or "merge refused: <error>" - the PR |
| Cleanup PR not merged | full | After the Code PR merged, a cleanup PR of `merge.md` step 6 is of another author, changes a file outside `<specs.path>/` and `<task.path>/`, reports no check while the base has a workflow file, fails a check, or `gh pr merge` refuses it | "cleanup PR #<cpr> not merged: <cause>" - the cleanup PR |

## Parallel

Yes for targets of different tasks: each task has its own branches and PRs. Run each target in its own checkout, and run the tasks of one story one after another.

## Report

For each task: the log in order, with each state found, the step that ran in its subagent and its result. Then the PR links, and whether the Code PR is merge-ready. At `full`, each PR merged, with its link and its merge commit. At a merge-ready PR that the run did not merge, give the gate lines that `references/pr_state.md` read and the line `approval: left to the person`. With `spec PR to merge`, also say to merge Spec PR #<spr> before the Code PR. Give any stop with its cause and target. For a story, then give each skipped task with its line, and each task not started.

End the report with one line. At `roles`, when a task ended with a hand-off to qa: `Hand-off: /sdlc:qa <pr> …`, with the PR of each such task. Else `Hand-off: none`, and the person step, such as the approval and the typed `merge`, or the review of Spec PR #<spr> after a `spec reviewed` stop, is named above it.
