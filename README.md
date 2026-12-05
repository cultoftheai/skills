# cultoftheai skills

Agent skills for Claude Code and Codex. They take a request from a raw idea to merged, documented code.

GitHub issues (or Jira or Linear) hold the record of the work. A fix that changes no behaviour skips the ticket, the spec and the docs. A feature gets a story, a spec for each task and an ADR. A story that does not split into tasks is its own task.

## Plugins

| Plugin | Skills | Purpose |
| --- | --- | --- |
| `sdlc` | setup, plan-work, produce, qa | The delivery workflow. |
| `misc` | create-skill, root-cause, research, orchestrator, autonomous, retro | General skills that also work outside the delivery workflow, skills for writing skills in the house format of this repository, and an activator that runs a skill with no person at the keyboard. |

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

1. Run `/sdlc:setup` once in each repository. It writes `.sdlc/settings.json`, adds the templates and drafts the helper files, such as `CONTRIBUTING.md`, from the repository.
2. Give a raw request to `/sdlc:plan-work`. It writes the story.
3. Run `/sdlc:produce` on each task, for example `/sdlc:produce 42`. It names the state of the task, runs one step and names the next one. When the next step is a check, run `/sdlc:qa` on the target it names. Run `produce` again until the PR merges.

Each skill asks with the question tool of the harness when it has one, else in plain text. Each question has an ID, such as `Q1`, so you can answer `Q1: yes`. Each answer ends with a `**Next step**` block under a `---` line. A run with no person asks nothing. The rules are in `references/talk.md` of `produce` and of `create-skill`.

People stay in the loop at these points: they approve the story, approve the PR, and confirm the merge. These three always stay with the person, and no flag skips them. In a solo-maintainer repository, the merge step of `produce` asks the maintainer to approve the PR in chat and records that approval on the PR.

## Skill order

```mermaid
flowchart LR
    setup([setup]) --> planWork[plan-work<br/>stories, tasks]
    fix([fix, no ticket]) --> produce

    planWork -->|epic| planWork
    planWork --> produce[produce<br/>spec, build, PR, docs, merge]
    produce -->|next state| produce
    produce -->|names a check| qa[qa<br/>spec, code review, QA<br/>fresh subagents]
    qa -->|findings, failed QA| produce
    qa -->|all checked| produce
    produce -->|merged| retro[retro<br/>misc]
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
| `setup` | A repository has no `.sdlc/settings.json`, the settings must change, or the repository needs its helper files. Runs a playbook for each missing part in one run: settings, templates, helper files. |
| `plan-work` | A raw request or an issue must become a story, an epic of stories, or tasks. Names the tracker state and runs the one playbook for it. |
| `produce` | A planned task, its spec or its PR must move on toward merge. Names the delivery state and one next step, and runs the one playbook for it: write the spec, review the Spec PR, build, prove the branch, open the PR, answer the review, repair failed checks, update the docs, or merge. |
| `qa` | A spec, a branch or a PR needs an independent check, and you do not want to choose it. Names the checks the head commit has and runs the one still missing from a fresh context. Changes nothing in the repository. |
| `retro` | A task has shipped. Turns repeated corrections into rules. Ships in `misc` and reads `.sdlc/settings.json`. |
| `autonomous` | A skill must run with no person at the keyboard, on one target or a pasted list: `plan-work` from a description to tasks ready to pick, `produce` to the specs or to merge-ready PRs, `qa` to every check. Ships in `misc`. Follows the `references/unattended.md` of the skill in fresh subagents, and stops at its hard stops or at the `--until` state. At `step` and `roles` it never approves or merges. Only a person starts it. |
| `research` | `plan-work` or `produce` needs a fact from outside the code. Ships in `misc` and runs without `.sdlc/settings.json`. |
| `root-cause` | Something breaks and you are about to fix it. Ships in `misc`. The build, fix, `answer_review.md` and `repair.md` playbooks of `produce` apply it when it is installed. |
| `orchestrator` | A skill hands work to a subagent. Ships in `misc`. `produce`, `qa` and `autonomous` follow it when it is installed. |
| `create-skill` | You want to add a new skill to this repository. |

### Setting up with `setup`

`/sdlc:setup [file]` reads what the repository has and runs one playbook for each part that is missing, in one run. The playbooks are in `skills/sdlc/setup/playbooks/`:

| # | State | Runs when | Playbook |
| --- | --- | --- | --- |
| 1 | `settings to write` | No settings file, a missing or invalid key, a tracker move, or a reset | `configure_settings.md` |
| 2 | `templates to add` | A template or a specs or work folder is missing, or a reset | `add_templates.md` |
| 3 | `file to write` | For each helper file that is offered and is missing, empty or TODO-only, or a reset | `write_file.md` |

When `.sdlc/settings.json` already exists, `setup` shows what it found and asks for one of these answers: `keep` fills only the gaps, `reset` asks every key again and offers every template and helper file again, and `stop` changes nothing. Each playbook still writes only after a yes, and nothing is committed.

### Writing the helper files with `setup`

`setup` offers each helper file of `skills/sdlc/setup/references/files.md` when the repository needs it:

| Kind | File | Offered when |
| --- | --- | --- |
| `development` | `guides.development`, such as `CONTRIBUTING.md` | The key is not `null` |
| `code_review` | `guides.code_review`, such as `REVIEWING.md` | The key is not `null` |
| `qa` | `guides.qa`, such as `TESTING.md` | The key is not `null` |
| `pr_template` | `.github/pull_request_template.md` | The repository is on GitHub |
| `codeowners` | `.github/CODEOWNERS` | The repository is on GitHub and has two or more authors in the last year, or the file exists |
| `agents` | `AGENTS.md`, or `CLAUDE.md` when only that exists | Always |

For each file, `write_file.md` reads a brief in `references/files/<kind>.md`. The brief gives the sections, a suggestion for each, what to scan and the questions. The playbook audits the current file and the files that overlap it, scans the repository, and shows an outline where each line names its source: the repository, the current file, the generic file in `assets/files/`, or an answer it still needs. Then it asks only what the repository did not answer, drafts the file, and checks that each command and path exists. It writes the file after a yes. When a guide file is declined and does not exist, its key goes back to `null`. To write one file on its own, run `/sdlc:setup qa` or `/sdlc:setup TESTING.md`.

### Choosing the delivery path in `setup`

Group 5 of `/sdlc:setup` asks for the delivery path of the repository. Each key shows its default, and the defaults keep the full path. A repository that already has a settings file is asked only the keys it lacks or holds with a value that is not allowed.

| Key | Values | Default |
| --- | --- | --- |
| `specs.delivery` | `pr` puts each spec on its own Spec PR for review, `direct` commits it with no PR after the person approves it in chat | `pr` |
| `specs.build_after` | `review` builds on an open Spec PR once it is reviewed, `merge` waits for its merge. Ignored with `direct`. Build now after the spec review of `produce` always merges first | `review` |
| `specs.author` | `produce` writes the specs, `person` writes them by hand and runs `produce <spec-path>` | `produce` |
| `review.checks` | the reviews that run, a subset of `["spec","code"]` | `["spec","code"]` |
| `docs.before_merge` | `true` updates the docs on the PR before the merge, `false` skips that step | `true` |

No key of this group and no answer skips the PR approval, the typed `merge` or Official QA. `review.checks` takes no `qa`. Only `autonomy.level` `full` lets a run give the approval and the typed `merge`.

### Choosing the autonomy level in `setup`

Group 8 of `/sdlc:setup` asks how far `/misc:autonomous` goes. A repository that already has a settings file is asked only the keys it lacks or holds with a value that is not allowed.

| Key | Values | Default |
| --- | --- | --- |
| `autonomy.level` | `step` runs one skill and stops at each open question and at merge-ready. `roles` runs `plan-work`, `produce` and `qa` as a chain and waits for the person at each hand-off. `full` takes a brief to a merged PR with no person. `ask` asks the person for the level on each `/misc:autonomous` run. A missing key reads as `step` | `ask` |
| `autonomy.full_repos` | the `owner/repo` names where `full` may run. Asked only for `ask` and `full`, with the current repo offered | `[]` |

With `ask` or `full`, setup warns: "the run decides open questions itself and merges PRs with no person; use it only in scratch or side projects". A `full` run refuses before any change in a repo that `autonomy.full_repos` does not list. `full` skips no check: Official QA still runs. Both keys sit in the committed `.sdlc/settings.json`. There is no hidden switch and no environment variable.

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
| `story with tasks` | none, next: `produce` on each task |
| `story to split` | `split_story_into_tasks.md` |
| `task in place` | none, next: `produce` on the task |

The kind comes from `issue.types`. When the type gives no single kind (Linear, an issue with no type, a type that two kinds share), it comes from the body: `## Stories` makes an epic, else `## Problem` a story, else `## Goal` a task.

The playbooks are plain files in `skills/sdlc/plan-work/playbooks/`, one for each state. They have no frontmatter and no slash command, and are not skills. `plan-work` also ships the epic, story and task templates, so `setup` offers them.

### Delivering with `produce`

`/sdlc:produce [task|spec-path|pr]` takes the number or key of a task, a spec path, or a PR number. With no target, it takes the target of the newest `produce` run in the conversation, and asks for one when there is none. It reads where the task stands: the tracker, the plan-work state, the spec, the Spec PR, the task branch, the local proof and the PRs. It names one state and one next step before it changes anything, and runs at most one playbook. The one exception is the chain after a Spec PR opens: the spec review, then on **Build now** the merge and the build. It reads the state again on every run and stores it nowhere. The first state that matches wins:

| State | Playbook |
| --- | --- |
| `not planned`: plan-work names the issue other than `task in place`, `story to split`, `story with tasks` or `closed` | none, next: `plan-work` on the issue |
| `story with tasks` | none, next: `produce` on each open task |
| `done`: the issue is closed, or a merged PR closes it | none, no next step |
| the PR state below: an open Code PR closes the task, or is the target | the playbook of that state |
| `no spec` | `write_spec.md`: asks the open questions up to a depth the person confirms, then opens the Spec PR and runs `review_spec.md` on it, or with `direct` asks for the approval in chat |
| `spec in review`: an open Spec PR that is not ready | `answer_review.md`, `review_spec.md`, the person approves, or `merge.md` |
| `spec ready`: a ready spec and nothing built | `implement_spec.md` |
| `built`: code commits on the task branch, no local proof for its head | `prove_branch.md` |
| `proven`: a `self-qa.md` pass that counts for the head, no PR | `open_pr.md` |

`review_spec.md` runs the spec review of `qa` in a fresh subagent that gets only the Spec PR number, the spec path and the head SHA, and reports the verdict and the findings. On a pass it asks **Build now** or **Later**. Build now merges the Spec PR through `merge.md` and its gates, then runs `implement_spec.md` on a task branch from the updated default branch, and suggests a bare `/sdlc:produce`. Later leaves the Spec PR open and gives `/sdlc:produce <task>`. An unattended run asks nothing: its own `qa` step runs the review. When the run opened the Spec PR, it then stops with the Spec PR open for review, whatever `specs.build_after` says. A later run goes on as `specs.build_after` says.

A spec is ready when it is merged, delivered direct, hand-written on the task branch, or, while the task has no open Spec PR, given as the path. With `specs.build_after` `review`, the default, an open Spec PR is also ready when it has no thread to answer, no open finding and a `[spec]` review for its head. With no settings file it says `Run /setup first.`, and on a target that is not a task, a spec or a PR it says so. Then it names no state.

On an open Code PR, the state comes from the PR, its threads, its checks and the four merge gates. A task, its spec, its Spec PR and its Code PR give the same state. The first that matches wins:

| State | Playbook |
| --- | --- |
| `threads to answer`: a thread with a reply to give, on the Code PR or the Spec PR | `answer_review.md` |
| `not reviewed`: no code review, or a commit after it that no fix reply names | none, next: `qa` `code_review.md` |
| `finding without thread`: a finding only in a review body | none, next: the person answers it |
| `findings open`: a finding thread with no fix | `answer_review.md` |
| `fixes to check`: a finding thread whose newest reply is a fix reply | none, next: `qa` `recheck.md` |
| `not documented`: `docs.before_merge` is on, no docs commit and no `[docs] none:` comment | `document.md` |
| `checks failed`: a failed or cancelled check, or a failed Official QA for the head | `repair.md` |
| `no official QA`: no Official QA pass for the head | none, next: `qa` `official_qa.md` |
| `checks running`: a check is pending | none, next: wait, then `produce <pr>` |
| `spec PR to merge`: the Spec PR of the task is open | `merge.md` on the Spec PR |
| `waits for approval`: only the approval gate fails | none, next: the person approves the PR |
| `merge-ready`: all four gates pass | `merge.md` |

A no-ticket PR skips `not documented`. A PR of another author is not refused.

### Checking with `qa`

`/sdlc:qa <spec-path | pr | issue | task --local | - --local>` takes one target and one flag, `--local`. The person picks no check. It reads which checks the head commit already has, tells the person, and runs one check, the first that matches:

| Check | Runs when |
| --- | --- |
| `spec review` | A spec path (always; posts nothing), or a Spec PR with no `[spec]` review for its head. Posts one comment review that starts with `<review.prefix> [spec]`. |
| `fix check` | A Code PR where each commit since the code review is named in a fix reply, and no `[verify]` review for its head. |
| `code review` | A Code PR with no code review that counts for its head. |
| `official QA` | A Code PR with no Official QA result that counts for its head. |
| `local fix check`, `local review` | `--local`, from the state of `self-review.md`. Posts nothing. |
| `all checked` | None of these. Runs nothing and posts nothing. |

Each check runs in subagents with a fresh context that get only paths and SHAs. `qa` never commits, pushes, edits a file, resolves a thread, opens an issue, approves or requests changes. The checks are plain files in `skills/sdlc/qa/playbooks/`.

### Running unattended with `autonomous`

`/misc:autonomous <plugin:skill> <targets> [--until <state>] [--level step|roles|full]` runs a skill with no person at the keyboard. It works for each skill that ships `references/unattended.md`: `plan-work`, `produce` and `qa`. That file holds the loop, the answers the run gives in place of the person, the hard stops and the parallel rule. `autonomous` only follows it, and knows no state of its own. For another skill it says "`<skill>` has no unattended mode" and changes nothing.

- Targets are issue numbers, keys, URLs, spec paths or PR numbers, separated by spaces, commas or new lines, or one quoted description. A pasted list works.
- `--until <state>` stops each target when the skill names that state, before its playbook runs. A state that the skill does not name is refused before any change.
- Targets run at the same time only when the unattended file of the skill allows it.
- The level is `--level`, else `autonomy.level` of `.sdlc/settings.json`, else `step`. The run says its level at the start.
  - `ask`: before any change, the run asks "Which level for this run: step, roles or full?" and says what each level does. It offers `full` only in a repo listed in `autonomy.full_repos`, and else says why `full` is not available. `--level` skips the question. With no person, as in `claude -p`, the run uses `step` and says so.
  - `step`: one skill. The run reports the next command and stops.
  - `roles`: after each skill, the run asks "Run <command>? (yes / no)". With no person, as in `claude -p`, it ends and names the next command.
  - `full`: the run goes on to the next skill at once, decides open questions itself and merges the PRs. It runs only in a repo listed in `autonomy.full_repos`, also with `--level full`. Else it refuses before any change. It stops after 10 hand-offs.
- The next command comes from the `Hand-off:` line of each skill's report. `autonomous` knows no order of skills.
- The report has one section for each skill run, then `## Assumptions`, `## Stops` and `## Merged`.
- At `step` and `roles`, no run approves a PR, types `merge` or runs `merge.md`. No run runs `setup`. Only a person starts `autonomous`.

| Recipe | Run |
| --- | --- |
| A broad description to tasks ready to pick | `/misc:autonomous sdlc:plan-work "<description>"` |
| The specs of a pasted list of tasks | `/misc:autonomous sdlc:produce 101 102 103 --until "spec ready"`. Use `--until "spec in review"` when the team merges Spec PRs by hand. |
| A raw pasted text to specs | First the `plan-work` recipe, then the spec recipe on the tasks it reports. |
| A task, a story or a PR to merge-ready PRs | `/misc:autonomous sdlc:produce <target>`. A task with no spec stops at its Spec PR after the spec review, or at `roles` at the hand-off to `qa`. Run it again to build. |
| Every missing check of a PR | `/misc:autonomous sdlc:qa <pr>` |
| A brief to tasks, then each task to a PR and its checks, with a yes at each hand-off | `/misc:autonomous sdlc:plan-work "<brief>" --level roles` |
| A task to a merged PR in a scratch repo listed in `autonomy.full_repos` | `/misc:autonomous sdlc:produce <task> --level full` |

## Renamed skills

| Old name | New name |
| --- | --- |
| `frame` | `plan-work` |
| `slice` | `plan-work` |
| `to-ticket` | `plan-work` |
| `to-tasks` | `plan-work` |
| `to-spec` | `produce` |
| `shape` | `produce` |
| `implement-spec` | `produce` |
| `build` | `produce` |
| `open-pr` | `produce` |
| `submit` | `produce` |
| `document` | `produce` |
| `merge-pr` | `produce` |
| `ship` | `produce` |
| `handle-review` | `produce` |
| `review` | `qa`, and `produce` to answer review threads |
| `verify-spec` | `qa` |
| `verify` | `qa` |
| `prove` | `qa`, and `produce` for local self-QA |
| `/sdlc:autonomous` | `/misc:autonomous` |

`plan-work` also starts on the phrases that started `to-ticket` and `to-tasks`, such as "ticket this", "write a user story", "split the story into tasks" and "break this down".

`produce` starts on the phrases that started `to-spec`, `implement-spec`, `open-pr`, `document` and `merge-pr`, such as "spec this task", "implement the spec", "open the PR", "document this task" and "merge the PR". It also starts on the phrases that asked `review` to answer threads, such as "address PR comments". `qa` starts on the phrases that started `verify`, and on the phrases that asked `review` or the old `qa` skill (Official QA) for a check, such as "review this PR", "verify this spec" and "QA the PR". No old command stays as an alias.

`verify` is now `qa`: `/sdlc:verify <target>` is now `/sdlc:qa <target>`, and `/misc:autonomous sdlc:verify` is now `/misc:autonomous sdlc:qa`. Reviews and replies keep the `[verify]` marker, so the checks of an open PR still count.

You no longer pick the step. `/sdlc:produce <task>` reads where the task stands and runs the step that comes next. `/sdlc:qa <target>` reads which checks the head has and runs the one still missing.

| Old form | Run now |
| --- | --- |
| `implement-spec <task> --spec-pr` | `/sdlc:produce <task>`. With `specs.build_after` `review`, the default, an open Spec PR with a `[spec]` review for its head and nothing to answer is a ready spec, and `produce` builds on it. With `merge`, `produce` waits for the merge of the Spec PR and builds only after it. |
| `review <task> --local` | `/sdlc:qa <task> --local`, or `/sdlc:qa - --local` for a no-ticket fix. `produce` runs it in the local review of each build. |
| `review <pr> --verify` | `/sdlc:qa <pr>`. It runs the fix check when each commit after the code review is named in a fix reply. For a branch, `/sdlc:qa <task> --local` runs the local fix check when `self-review.md` has a fixed row to check. |
| `review <pr> --level ultra` or `--level high` | `/sdlc:qa <pr>`. The code review always runs all three axes. It has no level. |
| `review <target> --playbook code` or `--playbook spec` | `/sdlc:qa <target>`. It picks the code review or the spec review from the target. |
| `review <pr> --playbook feedback` | `/sdlc:produce <pr>`. It answers the threads when the PR, or the Spec PR of its task, has a thread to answer. |
| `qa <task> --local` of the old `qa` skill | `/sdlc:produce <task>`. It runs local self-QA after each build, and again on a `built` branch. Official QA of a PR is `/sdlc:qa <pr>`. `/sdlc:qa <task> --local` now runs the local review. |

`root-cause` moved from `sdlc` to `misc`, so it is now `/misc:root-cause`. Install `misc` to keep it.

`research` moved from `sdlc` to `misc`, so it is now `/misc:research`. Install `misc` to keep it. `produce` runs without it.

`orchestrator` moved from `sdlc` to `misc`, so it is now `/misc:orchestrator`. Install `misc` to keep it. `produce` and `qa` run without it.

`autonomous` moved from `sdlc` to `misc`, so it is now `/misc:autonomous`. Install `misc` to keep it. It takes the skill to run first: `/sdlc:autonomous 42` is now `/misc:autonomous sdlc:produce 42`.

Existing repositories must run `/sdlc:setup` again, and delete `.sdlc/scripts/` and `.github/workflows/sdlc-on-merge.yml`. Issues already in flight keep working.

## Removed: sizing and `design`

The skills no longer size work. No skill writes or reads a `## Size` section, a size label or a size field, and no skill routes or stops on a size. The `design` skill is gone.

In an existing repository, `/sdlc:setup` names the old keys `sizing`, `issue.estimation`, `issue.size_field` and `templates.design` as unknown. Delete them, and delete `.sdlc/templates/design.md`.