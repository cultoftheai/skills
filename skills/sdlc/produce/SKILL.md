---
name: produce
description: Use when a planned task, its spec or its pull request must move on toward merge, or a small fix with no ticket must be made, and the person wants the next step done. Reads where the task stands (spec, Spec PR, task branch, local proof, Code PR), names one state and one next step, and runs the one playbook of that state - write the spec, review the Spec PR, build it, prove the branch, open the PR, answer review threads, repair failed checks, update the docs or merge. Triggers - produce this task, continue this task, what is next for this task, where does this task stand, spec this task, write the spec, pick up the next task, implement this task, implement the spec, start coding, make this small fix, open the PR, create a pull request, address PR comments, fix review feedback, answer review threads, handle review, document this task, update the docs for this PR, add an ADR, merge the PR, land this. Not for planning an issue, for checking a spec or a PR on its own (use qa), or for a run with no person.
argument-hint: "[task|spec-path|pr|edit]"
---

## Dependencies

- **(skill) `plan-work`** [Must] - Read only: its kind rule and state table say if the target is planned. Never run it.
- **(skill) `qa`** [Must] - Runs the local review of `references/local_review.md`, the spec review of `playbooks/review_spec.md` in a fresh subagent, and the checks that a state names as its next step.
- **(skill) `orchestrator`** [Optional] - Says how to start and brief the subagents of the local review, the local QA and the spec review. Ships in the `misc` plugin. Without it, start a subagent with an empty context, as `references/local_review.md` and `playbooks/review_spec.md` say.
- **(skill) `root-cause`** [Optional] - Traces a failure to its source in the playbooks that build, fix and repair. Ships in the `misc` plugin. Without it, trace the failure to the first place where it went wrong and fix it there.
- **(skill) `research`** [Optional] - Answers one question from outside the code for `playbooks/write_spec.md`. Ships in the `misc` plugin. Without it, read the primary source yourself.
- **(cli tool) gh** [Must] - Reads the issue, the PRs and their reviews.
- **(cli tool) git** [Must] - Reads the specs, the task branch and its commits.

## Args

- **target** [Optional] - Number or key of a task, a spec path such as `.sdlc/specs/42-login.md`, the number of a PR, or a small fix in words in quotes, such as `"fix the typo in the README"`. Default: the target of the newest `produce` run in this conversation, as step 2 says.

Ask interactively if any **Must** arg is missing.

## Flow Graph

```mermaid
flowchart TD
    A[1. Load settings]
    B[2. Read the target]
    C[3. Name the state]
    D{4. Anything to run?}
    E[5. Run the playbook]
    F[6. Report]

    A --> B
    A -->|No settings| F
    B -->|Invalid target| F
    B --> C
    C --> D
    D -->|No| F
    D -->|Yes| E
    E --> F
```

## Flow steps

1. **Load settings** - Read `references/talk.md` and follow it in each message to the person. If `.sdlc/settings.json` does not exist, say `Run /setup first.`, name no state and go to step 6. Read `default_branch`, `issue.*`, `specs.path` (fallback `.sdlc/specs`), `specs.archive_path` (fallback `.sdlc/specs/archived`), `specs.delivery` (fallback `pr`), `specs.build_after` (fallback `review`), `specs.author` (fallback `produce`), `spec.storage` (fallback `local`), `task.path` (fallback `.sdlc/task`), `work.path` (fallback `.sdlc/work`), `review.prefix` (fallback `:robot:`), `review.checks` (fallback `["spec","code"]`) and `docs.before_merge` (fallback `true`). Read the reference for `issue.tracker`: `references/tracker_github.md`, `references/tracker_jira.md` or `references/tracker_linear.md`.
2. **Read the target** - With no target, take the target of the newest `produce` run in this conversation. A PR target of that run stands for its task. With no such run, ask the person for the target. Then take the first match:
   - A path that ends in `.md`: the task is the leading `<n>-` of the file name. A name with no such prefix is an invalid target. The file must exist in the working tree. A missing file is an invalid target: "no spec at <path>".
   - A number that `gh pr view <n> --json number,state,files,body,closingIssuesReferences` finds is a PR. A Spec PR is a PR whose files are all under `<specs.path>/` and one of them, outside `<specs.archive_path>/`, has `additions` above 0. Its task is the `<n>` of its `Spec for #<n>` line. With `specs.delivery` `direct`, a Spec PR is an invalid target: "`specs.delivery` is `direct`, so a spec gets no PR". Any other PR is a Code PR. Its task is the one issue in `closingIssuesReferences`. With none, it is a no-ticket PR. With more than one, it is an invalid target: "the PR closes more than one task".
   - Another number or key: an issue. The task is that issue.
   - Text of two or more words: a fix in words. It has no task.
   - Anything else is an invalid target: "not a task, a spec or a PR".

   On an invalid target, say why, name no state and go to step 6. For a fix in words, run `git fetch origin <default_branch>`, then read `references/evidence.md` and the checked-out branch: its name, its commits in `git log origin/<default_branch>..HEAD`, its PRs (`gh pr list --head <branch> --state all --json number,state`) and the newest run of `<work.path>/fix/self-qa.md`. When the branch starts with `fix/` and has an open PR, that no-ticket PR is the target: read it as the last item of the list below says, and go to step 3. Otherwise go to step 3. For every other target, read the state. Read the issue as the tracker reference says. Read its plan-work state as steps 2 and 3 of `../plan-work/SKILL.md` say, without running a playbook, with `## Read state` of the tracker reference. Read `references/threads.md` and `references/evidence.md`. Run `git fetch origin`. Then read:
   - The PRs of the task: `gh pr list --state all --search "<task>" --json number,state,title,body,headRefName,closingIssuesReferences`. Keep each PR that has the task in `closingIssuesReferences`, and each Spec PR whose body has `Spec for #<task>` and whose head branch starts with `spec/<task>-`. With `specs.delivery` `direct`, keep no Spec PR.
   - The merged spec: `<specs.path>/<task>-*.md` on `origin/<default_branch>`, outside `<specs.archive_path>/`, the legacy `<task.path>/<task>/SPEC.md`, or the issue comment that starts with `## SPEC.md` when `spec.storage` is `issue_comment`.
   - A spec delivered direct: with `specs.delivery` `direct`, `<specs.path>/<task>-*.md` on a local or `origin` branch `spec/<task>-*`.
   - A hand-written spec: with `specs.author` `person`, `<specs.path>/<task>-*.md` on a local or `origin` task branch `<task>-*`.
   - On the open Spec PR: its threads (`## List` of `references/threads.md`), its reviews with their `commit_id` (`gh api repos/{owner}/{repo}/pulls/<spr>/reviews`) and its head (`gh pr view <spr> --json headRefOid`).
   - The task branch, its code commits and its evidence, as `references/evidence.md` says.
   - On an open Code PR of the task, or an open Code PR as the target: read `references/pr_state.md` and `references/gates.md`, then read that PR as `## Read the PR` of `references/pr_state.md` says.
3. **Name the state** - Take the first state in this order that matches, and tell the person the state before any change:

   | # | State | Matches when | Playbook |
   | --- | --- | --- | --- |
   | 1 | `not planned` | The plan-work state is not `task in place`, `story to split`, `story with tasks` or `closed` | none, next: `/sdlc:plan-work <n>` |
   | 2 | `story with tasks` | The plan-work state is `story with tasks` | none, next: `/sdlc:produce <task>` for each open task |
   | 3 | `done` | The issue is closed, or a merged PR has the task in `closingIssuesReferences` | none, no next step |
   | 4 | the state of `references/pr_state.md` | An open PR has the task in `closingIssuesReferences`, or the target is an open Code PR | the playbook of that state |
   | 5 | `no spec` | No merged spec, no spec delivered direct, no hand-written spec, no open Spec PR, and the target is not a spec path | `write_spec.md`. With `specs.author` `person`: none, next: write `<specs.path>/<task>-<slug>.md`, where `<slug>` is a short kebab-case name from the issue title, then `/sdlc:produce <specs.path>/<task>-<slug>.md` |
   | 6 | `spec in review` | An open Spec PR that is not ready | the sub-step below |
   | 7 | `spec ready` | A ready spec, and no task branch with code commits | `implement_spec.md` |
   | 8 | `built` | A task branch with code commits, and its newest `self-qa.md` run is not a pass that counts for its head | `prove_branch.md` |
   | 9 | `proven` | A task branch whose newest `self-qa.md` run is a pass that counts for its head | `open_pr.md` |
   | 10 | `fix to make` | A fix in words, as below | `make_fix.md` |

   A no-ticket PR skips rows 1 to 3 and 5 to 9: open, it takes row 4; merged, `done`; closed, an invalid target, "the PR is closed". A fix in words takes row 9 when the checked-out branch starts with `fix/`, its slug and commit subjects are the same edit, it has commits and no PR, and its newest run of `<work.path>/fix/self-qa.md` is a pass that counts for its head. In every other case it takes row 10.

   A spec is ready when it is merged, delivered direct, hand-written on the task branch, or, while the task has no open Spec PR, given as the target path. With `specs.build_after` `review`, an open Spec PR is also ready when it has no thread with `needs_reply`, no open finding, and a `<prefix> [spec]` review whose commit is its head. That review is needed only when `spec` is in `review.checks`. With `specs.build_after` `merge`, an open Spec PR is never ready. An open finding is a `blocking` or `should-fix` finding of the newest `<prefix> [spec]` review, inline or in its body, except an inline finding whose newest reply is a `<prefix> declined:` or `<prefix> follow-up:` reply.

   Sub-step of `spec in review` on the Spec PR `<spr>`, first match:

   | Matches when | Playbook |
   | --- | --- |
   | A thread with `needs_reply` | `answer_review.md` |
   | No `<prefix> [spec]` review whose commit is the head, and `spec` is in `review.checks` | `review_spec.md` |
   | A `blocking` or `should-fix` finding only in the body of the newest `<prefix> [spec]` review | none, next: the person answers the finding on PR #<spr> |
   | An open finding | `answer_review.md` |
   | With `specs.build_after` `merge`, no review with the state `APPROVED`, and the repository is not solo by the `approval` gate of `references/gates.md` | none, next: the person approves PR #<spr> |
   | With `specs.build_after` `merge`, any other case | `merge.md` |

   In `spec in review`, with `specs.build_after` `merge`, also say that the build waits for the merge of Spec PR #<spr>.
4. **Anything to run?** - When the row names a playbook file, go to step 5. For "qa `<file>`", change nothing and give the next step `/sdlc:qa <pr>`, on the PR of that row. For a `none, next:` row, change nothing in the repository, on the tracker or on a PR, and give that text as the next step. Fill in each `<…>` so the person can run the command as written. Go to step 6.
5. **Run the playbook** - Read `playbooks/<file>` and run its steps with the target, the task and what step 2 read.
6. **Report** - Give the report from the Output section.

## Rules

1. Name the state to the person before any change.
2. Run at most one playbook in a run, except for this chain: `write_spec.md` may go on to `review_spec.md`, and the **Build now** of `review_spec.md` runs `merge.md` and then `implement_spec.md`, whether `review_spec.md` started from `write_spec.md` or from the `spec in review` row.
3. Read the state again on every run. Never store it in a file, a label, a comment or a tracker stage.
4. Give one next step: a command that the person can run as written, or the thing that only the person can do. In `done`, and after `merge.md` merges a Code PR, give no next step.

## Output

- What the playbook changed, or nothing.
- A report: the target and its task, the state found with the facts that matched it, the playbook that ran or none, the playbook's output, and at the end the next step in the block of `references/talk.md`. On no settings or an invalid target, the cause and no state.
