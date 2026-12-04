# cultoftheai skills

Agent skills for Claude Code and Codex. They take a request from a raw idea to merged, documented code.

GitHub issues (or Jira or Linear) hold the record of the work. A fix that changes no behaviour skips the ticket, the spec and the docs. A feature gets a story, a spec for each task and an ADR. A story that does not split into tasks is its own task.

## Plugins

| Plugin | Skills | Purpose |
| --- | --- | --- |
| `sdlc` | setup, plan-work, produce, to-spec, implement-spec, qa, open-pr, review, document, merge-pr, verify, retro, autonomous | The delivery workflow. |
| `misc` | create-skill, root-cause, research, orchestrator | General skills that also work outside the delivery workflow, and skills for writing skills in the house format of this repository. |

## Install

Claude Code:

```
/plugin marketplace add cultoftheai/skills
/plugin install sdlc@cultoftheai
/plugin install misc@cultoftheai
```

Codex:

```
codex plugin marketplace add cultoftheai/skills
```

Then install `sdlc` and `misc` from `/plugins` and start a new session.

## How we use it

1. Run `/sdlc:setup` once in each repository. It writes `.sdlc/settings.json`, adds the templates and offers to write the guide files.
2. Give a raw request to `/sdlc:plan-work`. It writes the story.
3. Run each next skill directly, for example `/sdlc:review 42`.

People stay in the loop at these points: they approve the story, approve the PR, and confirm the merge. These three always stay with the person, and no flag skips them. In a solo-maintainer repository, `merge-pr` asks the maintainer to approve the PR in chat and records that approval on the PR.

## Skill order

```mermaid
flowchart LR
    setup([setup]) --> planWork[plan-work<br/>stories, tasks]
    fix([fix, no ticket]) --> implementSpec

    planWork -->|epic| planWork
    planWork --> toSpec[to-spec<br/>SPEC.md]
    toSpec --> implementSpec[implement-spec]

    implementSpec --> localreview[review --local<br/>ultra, fresh subagent]
    localreview -->|fixes| implementSpec
    localreview -->|clean verify| qa[qa<br/>QA.md]
    qa -->|fail| implementSpec
    qa -->|pass| openPr[open-pr<br/>open PR]
    openPr --> review[review<br/>fresh subagent]
    review -->|threads to answer| feedback[review --playbook feedback<br/>answer threads]
    feedback --> review
    review -->|clean, no ticket| mergePr
    review -->|clean| document[document<br/>docs + ADR]
    document --> mergePr[merge-pr<br/>merge]
    mergePr --> retro[retro]
    retro -->|next task| planWork

    subgraph helpers [Helpers used by other skills]
        orchestrator[orchestrator<br/>misc, subagent rules]
        research[research<br/>misc, outside facts]
        rootcause[root-cause<br/>misc, fix at the source]
    end
```

### What each skill does

| Skill | Use it when |
| --- | --- |
| `setup` | A repository has no `.sdlc/settings.json`, or the settings must change. |
| `plan-work` | A raw request or an issue must become a story, an epic of stories, or tasks. Names the tracker state and runs the one playbook for it. |
| `produce` | A planned task, its spec or its PR must move on toward merge. Names the delivery state and one next step, and runs the one playbook for it. While a state has no playbook, it names the skill of today. |
| `to-spec` | A task, or a story with no tasks, needs its `SPEC.md`. |
| `implement-spec` | A task with a merged spec (or, with `--spec-pr`, an open Spec PR), or a fix with no ticket, must be coded. Runs the local review before `qa`. |
| `qa` | A change must be shown to work on its real surface. Records `QA.md`. |
| `open-pr` | A proven change needs a PR. |
| `review` | A PR or a branch before its PR needs a review from a fresh context. Selects the playbook for the target; `code` reviews a code diff, `spec` verifies a spec or a Spec PR, `feedback` answers the review threads of a PR. |
| `document` | A reviewed PR needs the docs and ADRs updated before merge. |
| `merge-pr` | An approved PR passes the merge gates and can merge. |
| `verify` | A spec, a branch or a PR needs an independent check, and you do not want to choose it. Names the checks the head commit has and runs the one still missing from a fresh context. Changes nothing in the repository. |
| `retro` | A task has shipped. Turns repeated corrections into rules. |
| `autonomous` | An approved story or task, its spec file, or an open PR must become a merge-ready PR (one for each unblocked task of a story) with no person at the keyboard. Reads the state that `produce` names and the check that `verify` names, runs each playbook or check in its own fresh subagent, answers their questions from fixed unattended rules, and stops on a decision a person must make. It never approves or merges. Only a person starts it. |
| `research` | `plan-work` or `to-spec` needs a fact from outside the code. Ships in `misc` and runs without `.sdlc/settings.json`. |
| `root-cause` | Something breaks and you are about to fix it. Ships in `misc`. `implement-spec` and the fix and repair steps of `autonomous` apply it when it is installed. |
| `orchestrator` | A skill hands work to a subagent. Ships in `misc`. `implement-spec`, `qa`, `review` and `autonomous` follow it when it is installed. |
| `create-skill` | You want to add a new skill to this repository. |

### Writing the guides with `setup`

After the templates, `/sdlc:setup` offers to write each guide file that `guides.development`, `guides.code_review` or `guides.qa` points to. It does this on every run, also when it keeps every setting. For each guide, it asks a few short questions, reads the repository, and fills the rest from a generic guide in `skills/sdlc/setup/assets/guides/`. It shows the finished file and writes it only after a yes. It does not commit the file. The report says for each guide whether it was written, kept or declined. A guide key that is `null` gets no file.

### Choosing the delivery path in `setup`

Group 5 of `/sdlc:setup` asks for the delivery path of the repository. Each key shows its default, and the defaults keep the full path. A repository that already has a settings file is asked only the keys it lacks or holds with a value that is not allowed.

| Key | Values | Default |
| --- | --- | --- |
| `specs.delivery` | `pr` puts each spec on its own Spec PR, `direct` commits it with no PR | `pr` |
| `specs.build_after` | `review` builds on an open Spec PR once it is reviewed, `merge` waits for its merge. Ignored with `direct` | `review` |
| `specs.author` | `produce` writes the specs, `person` writes them by hand and runs `produce <spec-path>` | `produce` |
| `review.checks` | the reviews that run, a subset of `["spec","code"]` | `["spec","code"]` |
| `docs.before_merge` | `true` updates the docs on the PR before the merge, `false` skips that step | `true` |

No key and no answer skips the PR approval, the typed `merge` or Official QA. `review.checks` takes no `qa`.

### Planning with `plan-work`

`/sdlc:plan-work <description|issue>` takes a loose description, or the number or key of an issue. On an issue it reads the type, the parent, the sub-issues, the blocked-by links and, on a story, whether it has an `## Acceptance criteria` section. It names the state before it changes anything on the tracker, and runs at most one playbook. The first state that matches wins:

| State | Playbook |
| --- | --- |
| `invalid shape`: a parent and sub-issue pair that is not a story under an epic or a task under a story | `report_invalid_shape.md`: names each broken pair, changes nothing |
| `closed` | none |
| `raw description`: loose text, or an issue with no kind | `frame_raw_description.md` |
| `epic with missing stories`: a `## Stories` line that names no child issue by number, key or whole title | `create_missing_stories.md`: after approval, creates one story for each such line |
| `epic complete` | none, next: `plan-work` on each story |
| `story without criteria` | `complete_story.md` |
| `story with tasks` | none, next: `to-spec` on each task |
| `story to split` | `split_story_into_tasks.md` |
| `task in place` | none, next: `to-spec` on the task |

The kind comes from `issue.types`. When the type gives no single kind (Linear, an issue with no type, a type that two kinds share), it comes from the body: `## Stories` makes an epic, else `## Problem` a story, else `## Goal` a task.

The playbooks are plain files in `skills/sdlc/plan-work/playbooks/`, one for each state. They have no frontmatter and no slash command, and are not skills. `plan-work` also ships the epic, story and task templates, so `setup` offers them.

### Delivering with `produce`

`/sdlc:produce <task|spec-path|pr>` takes the number or key of a task, a spec path, or a PR number. It reads where the task stands: the tracker, the plan-work state, the spec, the Spec PR, the task branch, the local proof and the PRs. It names one state and one next step before it changes anything, and runs at most one playbook. It reads the state again on every run and stores it nowhere. The first state that matches wins:

| State | Playbook | Today |
| --- | --- | --- |
| `not planned`: plan-work names the issue other than `task in place`, `story to split`, `story with tasks` or `closed` | none, next: `plan-work` on the issue | same |
| `story with tasks` | none, next: `produce` on each open task | same |
| `done`: the issue is closed, or a merged PR closes it | none, no next step | - |
| the PR state below: an open Code PR closes the task, or is the target | the playbook of that state | the today command of that state |
| `no spec` | `write_spec.md` | `to-spec <task>` |
| `spec in review`: an open Spec PR that is not ready | `answer_review.md`, `verify` `spec.md`, the person approves, or `merge.md` | `review <spr> --playbook feedback`, `review <spr>`, `review <spr> --playbook feedback` or the person answers the finding, the person, `merge-pr <spr>` |
| `spec ready`: a ready spec and nothing built | `implement_spec.md` | `implement-spec <task>` |
| `built`: code commits on the task branch, no local proof for its head | `prove_branch.md` | `implement-spec <task>` |
| `proven`: a `self-qa.md` pass that counts for the head, no PR | `open_pr.md` | `open-pr <task>` |

A spec is ready when it is merged, delivered direct, or given as the path. With `specs.build_after` `review`, the default, an open Spec PR is also ready when it has no thread to answer, no open finding and a `[spec]` review for its head. A playbook runs only when its file exists in `skills/sdlc/produce/playbooks/`. Until then the next step is the command in the Today column, and the run changes nothing. With no settings file it says `Run /setup first.`, and on a target that is not a task, a spec or a PR it says so. Then it names no state.

On an open Code PR, the state comes from the PR, its threads, its checks and the four merge gates. A task, its spec, its Spec PR and its Code PR give the same state. The first that matches wins:

| State | Playbook | Today |
| --- | --- | --- |
| `threads to answer`: a thread with a reply to give, on the Code PR or the Spec PR | `answer_review.md` | `review <pr> --playbook feedback` |
| `not reviewed`: no code review, or a commit after it that no fix reply names | none, next: `verify` `code_review.md` | `review <pr>` |
| `finding without thread`: a finding only in a review body | none, next: the person answers it | same |
| `findings open`: a finding thread with no fix | `answer_review.md` | `autonomous <pr>` |
| `fixes to check`: a finding thread whose newest reply is a fix reply | none, next: `verify` `recheck.md` | `review <pr> --verify` |
| `not documented`: `docs.before_merge` is on, no docs commit and no `[docs] none:` comment | `document.md` | `document <task>` |
| `checks failed`: a failed or cancelled check, or a failed Official QA for the head | `repair.md` | `autonomous <pr>` |
| `no official QA`: no Official QA pass for the head | none, next: `verify` `official_qa.md` | `qa <pr>` |
| `checks running`: a check is pending | none, next: wait, then `produce <pr>` | same |
| `spec PR to merge`: the Spec PR of the task is open | `merge.md` on the Spec PR | `merge-pr <spr>` |
| `waits for approval`: only the approval gate fails | none, next: the person approves the PR | same |
| `merge-ready`: all four gates pass | `merge.md` | `merge-pr <pr>` |

A no-ticket PR skips `not documented`. A PR of another author is not refused.

### Checking with `verify`

`/sdlc:verify <spec-path | pr | issue | task --local | - --local>` takes one target and one flag, `--local`. The person picks no check. It reads which checks the head commit already has, tells the person, and runs one check, the first that matches:

| Check | Runs when |
| --- | --- |
| `spec review` | A spec path (always; posts nothing), or a Spec PR with no `[spec]` review for its head. Posts one comment review that starts with `<review.prefix> [spec]`. |
| `fix check` | A Code PR where each commit since the code review is named in a fix reply, and no `[verify]` review for its head. |
| `code review` | A Code PR with no code review that counts for its head. |
| `official QA` | A Code PR with no Official QA result that counts for its head. |
| `local fix check`, `local review` | `--local`, from the state of `self-review.md`. Posts nothing. |
| `all checked` | None of these. Runs nothing and posts nothing. |

Each check runs in subagents with a fresh context that get only paths and SHAs. `verify` never commits, pushes, edits a file, resolves a thread, opens an issue, approves or requests changes. The checks are plain files in `skills/sdlc/verify/playbooks/`. Until a check has its playbook there, `verify` runs nothing and names the `review` or `qa` command that runs it today.

### Reviewing with `review`

`/sdlc:review <pr | task | spec-path | -> [--playbook code|spec|feedback] [--level ultra|high] [--local] [--verify]` selects one playbook for the target and runs it. With `--playbook`, it runs that playbook when the target fits it, and stops with a message when it does not. Without it, the first row that matches wins:

| Target | Playbook |
| --- | --- |
| Without `--local` and `--verify`, a PR of the `gh` user with a review thread to answer (its last comment is from someone else), or any PR with `--playbook feedback` | `feedback.md`: triages each thread to answer, applies the accepted changes as commits, verifies them (`qa --local` on a Code PR), replies on every thread, resolves the fixed threads when `review.resolve` is `author`, and asks for re-review once. It writes the triage log to `review-triage.md` in the work folder and never commits it. It is the only playbook that commits, pushes, opens an issue or resolves a thread. |
| A spec file path, or without `--local` a Spec PR (every changed path under the specs folder, and one of them, outside its archive folder, adds lines) or an issue that has a spec | `spec.md`: verifies the spec in one fresh verifier subagent against the five spec questions and every cited path, symbol and seam, and posts one comment review on a Spec PR. It never commits, opens an issue or resolves a thread. |
| A PR, or with `--local` a task or `-` for a no-ticket fix | `code.md`: reviews the code diff in fresh reviewer subagents and posts one comment review on a PR. It never commits, opens an issue or resolves a thread. |

The playbooks are plain files in `skills/sdlc/review/playbooks/`. They have no frontmatter and no slash command, and are not skills.

## Renamed skills

| Old name | New name |
| --- | --- |
| `frame` | `plan-work` |
| `slice` | `plan-work` |
| `to-ticket` | `plan-work` |
| `to-tasks` | `plan-work` |
| `verify-spec` | `review` |
| `handle-review` | `review --playbook feedback` |
| `shape` | `to-spec` |
| `build` | `implement-spec` |
| `prove` | `qa` |
| `submit` | `open-pr` |
| `ship` | `merge-pr` |

`plan-work` also starts on the phrases that started `to-ticket` and `to-tasks`, such as "ticket this", "write a user story", "split the story into tasks" and "break this down".

`verify-spec` is now the `spec` playbook of `review`: run `/sdlc:review <spec-path | spec-pr | issue>`. To verify a spec locally, give its path, as `/sdlc:review <task> --local` reviews the code of the branch.

`handle-review` is now the `feedback` playbook of `review`: run `/sdlc:review <pr> --playbook feedback`. It works as `handle-review` did, for any `gh` user, and changes nothing on a PR with no thread to answer. Without `--playbook`, `/sdlc:review <pr>` selects `feedback` only on your own PR with threads to answer, and otherwise reviews the PR.

`root-cause` moved from `sdlc` to `misc`, so it is now `/misc:root-cause`. Install `misc` to keep it.

`research` moved from `sdlc` to `misc`, so it is now `/misc:research`. Install `misc` to keep it. `to-spec` runs without it.

`orchestrator` moved from `sdlc` to `misc`, so it is now `/misc:orchestrator`. Install `misc` to keep it. `implement-spec`, `qa` and `review` run without it.

Existing repositories must run `/sdlc:setup` again, and delete `.sdlc/scripts/` and `.github/workflows/sdlc-on-merge.yml`. Issues already in flight keep working.

## Removed: sizing and `design`

The skills no longer size work. No skill writes or reads a `## Size` section, a size label or a size field, and no skill routes or stops on a size. The `design` skill is gone.

In an existing repository, `/sdlc:setup` names the old keys `sizing`, `issue.estimation`, `issue.size_field` and `templates.design` as unknown. Delete them, and delete `.sdlc/templates/design.md`.