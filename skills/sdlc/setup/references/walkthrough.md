# Detection and question groups

## Detection

Detect first. Each question then shows the detected value, or the default in `references/settings.json` when detection found nothing.

| Key | How to detect |
|---|---|
| `default_branch` | `gh repo view --json defaultBranchRef --jq .defaultBranchRef.name`. If that fails, `git symbolic-ref --short refs/remotes/origin/HEAD` without the `origin/` part. |
| `issue.tracker` | `github` when the `origin` URL has the host `github.com`. Any other host: nothing detected. |
| `guides.development` | A file named `DEVELOPMENT.md`, `CONTRIBUTING.md`, `CONVENTIONS.md` or `STYLEGUIDE.md` |
| `guides.code_review` | A file named `CODE_REVIEW.md`, `REVIEW.md` or `REVIEWING.md` |
| `guides.qa` | A file named `QA.md` or `TESTING.md` |
| `autonomy.full_repos` | The current repo: `gh repo view --json nameWithOwner --jq .nameWithOwner`. If that fails, nothing detected. Detect only when group 8 asks it (level `ask` or `full`). |
| `research.engine` | A web search or documentation tool that is connected in this session. Use its name as the harness lists it (see `references/harness.md`). None: `null`. |

- Look for guide files at the repo root and in `.sdlc/`. Compare names without case. When several files match, show all of them.
- A path in the settings file is relative to the repo root.

## Groups

Ask in this order. Each group is one turn: up to 4 interactive questions in each call, and each key with no fitting option in plain text with its ID.

1. Repository: `default_branch`, `issue.tracker`.
   - When `issue.tracker` is picked, ask it even when it was detected. On a move, offer the tracker that the person named. Offer GitHub (marked as detected when it was), Jira and Linear, and let the person type another tracker. A typed tracker other than `github`, `jira` or `linear` is a hard stop: name it and go to step 9. For Jira and Linear, say that the skills work through the connected Jira or Linear tool.
2. Tracker: `issue.project`, `issue.types`. Ask only the picked keys, or all of them after `issue.tracker` is rejected at step 4 of `playbooks/configure_settings.md`. Read `references/trackers.md` for the tracker in `issue.tracker`. Detect those keys as it says, then ask.
3. Guides: `guides.development`, `guides.code_review`, `guides.qa`. When detection found no file, offer `CONTRIBUTING.md`, `REVIEWING.md` or `TESTING.md` at the repo root, and `null`. Say that the run offers to draft each guide file later. Tell the person that a skill with a `null` guide runs without one and says so.
4. Specs and work: `specs.path` (committed specs folder), `specs.archive_path` (archived specs folder), `specs.on_ship` (`archive`, `delete`, or `keep` on merge), `work.path` (gitignored local working folder), `task.path` (folder of per-task files such as `RESEARCH.md`), `task.keep` (`true` keeps the task folder after the merge, `false` removes it in the cleanup PR), `spec.storage` (where the spec lives: `local`, `issue_comment`, or `both`, where the file is the source), `templates.*` (the templates of issue bodies and task files, which `playbooks/add_templates.md` copies in).
5. Delivery path: `specs.delivery` (`pr` puts each spec on its own Spec PR for review, `direct` commits it with no PR after the person approves it in chat), `specs.build_after` (`review` builds on an open Spec PR once it is reviewed, `merge` builds only after its merge; ignored with `direct`; Build now after the spec review of `produce` always merges first), `specs.author` (`produce` writes the specs, `person` writes them by hand and runs `produce <spec-path>`), `review.checks` (the reviews that run: any subset of `spec` and `code`, in any order, `[]` allowed; written in the order `spec`, `code`), `docs.before_merge` (`true` updates the docs on the PR before the merge, `false` skips that step).
   - Tell the person that the defaults keep the full path: the Spec PR, the spec review, the code review, the docs before the merge and Official QA.
   - No value of this group skips the PR approval, the typed `merge` or Official QA. `review.checks` takes only `spec` and `code`. Refuse any other value, such as `qa`, or an answer that asks to skip the approval, the `merge` or Official QA. Say why and ask the key again.
6. Review: `review.resolve` (who resolves a fixed thread: `reviewer` or `author`), `review.prefix` (the mark on agent replies), `review.max_rounds` (reply rounds on one review thread before `produce` hands it to the person, and the fix or repair rounds before an unattended `produce` run stops).
7. Retro and research: `retro.scope` (which chats the feature retro reads: `worktree` or `repo`), `research.engine`.
8. Autonomy: `autonomy.level`, then `autonomy.full_repos`. These keys set how far `/misc:autonomous` goes.
   - `autonomy.level`: `step` runs one skill and stops at each open question and at merge-ready. `roles` runs `plan-work`, `produce` and `qa` as a chain and waits for the person at each hand-off. `full` takes a brief to a merged PR with no person. `ask` asks the person for one of these three levels on each `/misc:autonomous` run, and uses `step` when no person can answer. Propose `ask` as the default answer. A missing key still reads as `step` in `/misc:autonomous`.
   - Give this warning with the `full` value: "the run decides open questions itself and merges PRs with no person; use it only in scratch or side projects".
   - Ask `autonomy.full_repos` only when the level is `ask` or `full`, kept or answered. Whenever it is asked, ask it even when detection found the repo, and give the `full` warning again. Offer the detected repo, and let the person add or remove `owner/repo` names. Say that `full` runs only in a listed repo, and that `ask` offers `full` only there.
   - When the level is `step` or `roles`, do not ask `autonomy.full_repos`. Keep a valid list, and give a missing one its default `[]`.
   - Allowed values: `autonomy.level` takes `ask`, `step`, `roles` or `full`. `autonomy.full_repos` takes a list of `owner/repo` names, and `[]`.
   - `full` is the only level that lets a run give the PR approval and the typed `merge`, also when the person picks it at the question of `ask`. It skips no check: Official QA still runs.
