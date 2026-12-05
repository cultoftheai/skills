# SDLC

This file records the default flow of the `sdlc` skills. The skills do not read this file. The values are fixed in the skills. Edit this file to note how your team differs, and change the skills to match.

## Tracker

- GitHub issues hold the work. The skills use `gh`.
- The kind of an issue (epic, story, task) comes from the heading of its body. The skills set no GitHub issue type.
- The default branch is the one `gh repo view --json defaultBranchRef --jq .defaultBranchRef.name` names.

## Files

| Path | What it holds | Committed |
| --- | --- | --- |
| `CONTRIBUTING.md` | The development guide. `produce` reads it before it writes a spec, builds, proves a branch, makes a fix or answers a review. `qa` reads it in the spec check. | yes |
| `REVIEWING.md` | The code review guide. `produce` reads it when it answers a review. `qa` checks the diff against it in the code review. | yes |
| `TESTING.md` | The QA guide. `produce` reads it in the local QA. `qa` gives it to the Official QA agent to start the app. | yes |
| `.sdlc/templates/` | The templates of issue bodies and task files: `epic.md`, `story.md`, `task.md`, `spec.md`, `review.md`, `retro.md`. A skill uses its own template when the file is missing. | yes |
| `.sdlc/specs/` | One spec for each task: `<issue>-<slug>.md`. | yes |
| `.sdlc/specs/archived/` | The specs of merged tasks. | yes |
| `.sdlc/task/<issue>/` | Files of one task, such as `RESEARCH.md`. Kept after the merge. | yes |
| `.sdlc/work/` | Local working files, such as `self-review.md`, `self-qa.md`, `review-triage.md` and `retro.md`. | no, gitignored |

A skill runs without a guide when the file is missing or empty, and says so.

## Flow

1. `/sdlc:setup` makes the files above.
2. `/sdlc:plan-work` turns a request into a story, an epic of stories, or tasks.
3. `/sdlc:produce <task>` asks the open questions up to a depth the person picks, writes the spec on a branch `spec/<issue>-<slug>` and opens a Spec PR with `Spec for #<issue>` in its body.
4. `produce` runs the spec review of `qa` on the Spec PR in a fresh subagent. On a pass it asks **Build now**, which merges the Spec PR and builds, or **Later**.
5. Once the spec review has no open finding, a later `produce` run builds on the task branch `<issue>-<slug>`. It does not wait for the merge of the Spec PR.
6. `produce` proves the branch with a local review and a local QA, then opens the Code PR.
7. `qa` runs the code review, then Official QA.
8. `produce` answers the review threads, repairs failed checks, and updates the docs on the PR before the merge.
9. The person approves the PR and types `merge`. `produce` merges it.
10. After the merge, a cleanup PR moves the spec to `.sdlc/specs/archived/`.

A fix that changes no behaviour skips the ticket, the spec and the docs: `/sdlc:produce "<edit>"` works on a branch `fix/<slug>`.

## Review

- Every agent comment and reply starts with `:robot:`.
- The reviewer resolves a fixed thread. The author does not.
- After 2 reply rounds on one thread, `produce` hands the thread to the person. An unattended run stops after 2 fix or repair rounds.
- Both reviews run: the spec review and the code review. Official QA always runs.

## People

People approve the story, approve the PR, and confirm the merge. In a solo-maintainer repository, the merge step asks the maintainer to approve the PR in chat and records that approval on the PR.

## Unattended runs

`/misc:autonomous` asks the level on each run, unless `--level` gives it:

- `step` runs one skill and reports the next command.
- `roles` asks before each hand-off to the next skill.
- `full` decides open questions itself and goes on to merged PRs with no person. Use it only in scratch or side projects.

When no person can answer, as in a headless run, the level is `step`.

## Other skills

- `research` uses the built-in web search.
- `retro` reads the chats of the task worktree.
