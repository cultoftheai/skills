# Spec: Fold handle-review into review as the feedback playbook

Task: #161. Story: none (the task sits directly under epic #151). Epic: #151.
Written against `main` at 77f2f09 (after #159 merged and its spec was archived).

## Data shape
- No type, record or setting changes. `review` keeps its name, args and flags, and its `spec` and `code` rows as written; `handle-review` stops being a skill.
- A new row 1 in the playbook table of `skills/sdlc/review/SKILL.md` step 2, above `spec` and `code`: `feedback` - without `--local` and without `--verify`, `gh pr view <target>` finds a PR, and listing its threads as `references/threads.md` says gives one with `needs_reply` true (the test of today's `handle-review` step 2), and the `gh` user (`gh api user --jq .login`) is the PR author (`gh pr view <target> --json author`) - `playbooks/feedback.md`. The row only adds its own test: the `spec` and `code` rows keep their text and become rows 2 and 3. A PR with no thread to answer, a PR whose author is not the `gh` user, any `--local` run and any `--verify` run select a row exactly as today.
- New: `skills/sdlc/review/playbooks/feedback.md` in the format of `playbooks/code.md`: `# Feedback`, a `Target:` line (a PR with review threads to answer; `--level` does not apply, and the report names it when given), `## Steps`, `## Rules`, `## Output`.

## Seam
- Today's `handle-review/SKILL.md` steps 1 to 9 (lines 51 to 59) move word for word into `feedback.md` as steps 1 to 9. Only one edit is allowed: step 9 "Give the report from the Output section." becomes "Add the report from the Output section of this file. Go to SKILL.md step 5.", as `code.md` step 6 and `spec.md` step 7 hand off. Rules 1 to 3 and Output move unchanged; the Flow Graph is dropped, as `code.md` and `spec.md` have none.
- `handle-review/references/{threads,standalone,auto_mode,review_format}.md` and `handle-review/assets/templates/review.md` move unchanged to `skills/sdlc/review/references/` and `skills/sdlc/review/assets/templates/review.md`. The relative paths in `feedback.md` and `review_format.md` stay; router step 4 reads `references/` and `assets/` paths of a playbook against the review skill directory. `setup` step 7 still offers `review.md`, as it copies `<skill>/assets/templates/` of every skill.
- Standalone run kept: router step 1 today stops without `.sdlc/settings.json`. It changes to: without the file, only the `feedback` row can match (its step 1 reads `references/standalone.md`); if it does not, say `Run /setup first.` and stop. `code` and `spec` still stop without settings.
- The repo has no test runner (`TESTING.md` is a stub). File checks, a text diff of the moved steps and runs of the skill hold the change.

## Files
- `skills/sdlc/review/SKILL.md` - `description` (1024 characters or fewer, no `<`, `>` or `: `): adds "or your own PR has review threads to answer", the sentence "The feedback playbook triages each thread to answer, applies and verifies the accepted changes, and replies." and handle-review's triggers ("handle review, respond to review, address PR comments, fix review feedback, answer review threads"); to fit, it drops "one for each axis at the ultra level", "and at ultra for files that contradict each other" and the whole "Not for" clause, which `feedback` now covers. Dependencies: the `handle-review` line goes; `qa` [Optional] is added (feedback runs `qa --local` on a Code PR); `gh` also reads and answers the review threads (needs a logged-in user); `git` also commits and pushes the feedback fixes; the `orchestrator` line is not touched (#156). Args: a PR with review threads to answer runs `feedback`. Flags: `--level` is ignored by `feedback`; with `--local` or `--verify` the `feedback` row never matches; `--auto` adds handle-review's `--auto` for `feedback` (no triage confirmation, `references/auto_mode.md`); with `feedback`, the no-target assumption goes under `## Assumptions` of `review-triage.md`, not a review body, and the round-limit clause does not apply. Step 1 as in Seam. Step 2: the `feedback` row 1. Step 4: `<skill-dir>` goes, `assets/` paths are relative to the skill directory too, `code` reads `references/threads.md`, and `feedback` reads `references/threads.md`, `standalone.md`, `auto_mode.md`, `review_format.md` and `assets/templates/review.md`. Rules: a new rule 3, "Only the `feedback` playbook commits, pushes, opens an issue or resolves a review thread." (AC3).
- `skills/sdlc/review/playbooks/feedback.md` (new) - as in Data shape and Seam.
- `skills/sdlc/review/playbooks/code.md` steps 2 and 5 - `<skill-dir>/../handle-review/references/threads.md` becomes `references/threads.md`, and the "(`<skill-dir>` is the directory of the review `SKILL.md`)" note goes.
- `skills/sdlc/review/references/{threads,standalone,auto_mode,review_format}.md`, `skills/sdlc/review/assets/templates/review.md` - moved, unchanged.
- `skills/sdlc/handle-review/`, `.agents/skills/handle-review`, `.claude/skills/handle-review` - removed.
- `README.md` - drop `handle-review` from the `sdlc` row of Plugins and its row in "What each skill does"; the `review` row adds "`feedback` answers the review threads of a PR"; the diagram node `handleReview[handle-review]` becomes the `feedback` playbook of `review`; "Reviewing with `review`" adds the `feedback` row above `spec`; "Renamed skills" adds `handle-review` -> `review` and one note: it is now the `feedback` playbook, run `/sdlc:review <pr>` on a PR with review threads to answer.
- `.sdlc/specs/161-review-feedback-playbook.md` - this spec.
- `open-pr`, `merge-pr`, `qa` and `implement-spec` name no `handle-review` today (`git grep` at 77f2f09) and are not changed.

## Test plan
- `test ! -e` on `skills/sdlc/handle-review`, `.agents/skills/handle-review` and `.claude/skills/handle-review`; `claude plugin validate skills/sdlc` passes and lists no `sdlc:handle-review`; `git grep -n handle-review` outside `.sdlc/specs/`, `.sdlc/task/` and `docs/adr/` finds only the README "Renamed skills" row and note (AC4).
- `git diff -M --summary origin/main...HEAD` shows the five moved files as 100% renames; a script compares `handle-review/SKILL.md` steps 1 to 9, Rules and Output at 77f2f09 with `feedback.md`: the only difference is the step 9 handoff (AC2).
- Lint of `review/SKILL.md` (create-skill rules); each `references/` and `assets/` path it names exists (AC1).
- A fresh agent dry-runs router steps 1 to 3 from the branch, with the thread listing given as a fixture where a PR's listing must be faked (this repo has one GitHub account, so no real thread has `needs_reply` true): a PR of the `gh` user with a thread to answer selects `feedback`, also a Spec PR; the same PR when the `gh` user is not its author, the same PR with `--verify` or `--local` and a PR with no thread to answer select `code` or `spec` as today; without settings a PR with a thread to answer selects `feedback` and any other target gets `Run /setup first.` (AC1).
- `grep -n -E 'git commit|git push|gh issue create|resolveReviewThread'` finds nothing in `code.md` and `spec.md`; their Rules forbid commit, opening an issue and resolving a thread; router rule 3 says only `feedback` does (AC3).
- `git diff --stat origin/main...HEAD` touches only the files listed here.

## Assumptions
- Autonomous run (owner's order): the choices a person would make are the most conservative reading of #161.
- `feedback` goes first, so `review <pr>` answers open threads before it reviews again, as the README flow runs `handle-review` before the next `review`. It never matches with `--verify` (that run checks earlier fixes) or `--local` (`handle-review` had no local mode). Rejected: a `--feedback` flag or a playbook argument (the issue asks `review` to select by the target); putting the row after `code` (it could never match, as `code` matches every PR).
- The standalone run stays (`references/standalone.md`), so router step 1 lets only `feedback` run without settings. Rejected: stopping every run without settings, which drops today's standalone `handle-review`.
- The references keep their names in `review/references/` (a pure move); `auto_mode.md` is read only by `feedback`, as router step 4 says. Rejected: inlining them in `feedback.md`, which would change the moved text.
- `feedback` matches only on a PR of the `gh` user, as `handle-review` answered the threads of your own PR; a reviewer who runs `review <pr>` keeps getting `code` or `spec` and never commits to the author's branch.
- `review <pr>` with no thread to answer runs `code` or `spec` and posts a review, where `handle-review <pr>` reported and changed nothing; without settings it says `Run /setup first.`. The router selects by the target, not by the words of the request, so "handle review" on such a PR is a review request.
- When a run of the `feedback` playbook calls `review <spec-path> --local` or `qa --local`, that is a new run; router rule 1 (one playbook in a run) holds.
- ADRs 0013 and 0018 and the specs under `.sdlc/specs/` and `.sdlc/task/` name `handle-review` as history and stay.
- The `orchestrator` lines of `review` stay as they are (#156 moves orchestrator).

## Open questions
- None.
