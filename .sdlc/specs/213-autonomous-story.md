# Spec: Deliver an approved story with `/sdlc:autonomous`

Task: #213. Story: #209. Epic: #154.
Written against `main` at 725807d, with PR #225 (#211) read from its head 7e0dc35. Builds on #211 and #212 (`autonomous` row 1, continue an open PR); build it after both merge. #216 removes `autonomous` Rule 2.

## Data shape
- Arg `task` [Must] now takes a task, a story or an open PR. `argument-hint` stays `"<task>"`. No new flag.
- State of an issue target: the state that `plan-work` step 3 names, from the read that its step 2 makes. `autonomous` reads that table and never runs `plan-work`.
- Step 3 gets a paragraph before its table, read after row 1 has not matched (rows 1 to 4 keep their numbers):
  - The state is not `story with tasks`, `story to split` or `task in place` (an epic, an issue with no kind, a closed issue, an invalid shape, or a story without criteria) → stop with "plan and approve it with `plan-work` first", change nothing, go to step 8.
  - `story with tasks` → the task loop.
  - Else → rows 2 to 4, as today. A `story to split` stays its own task, as #211 has it.
- Task loop: take the task sub-issues in sub-issue order. For each one, step 3 skips it when it is closed or an open issue blocks it, and the report names a blocked one with "blocked by #<n>; start the run again on the story after #<n> merges". Else `<task>` is that task, `<pr>` and the fix-round count of step 6 start again for it, and step 3 takes rows 1 to 4 only (an open Code PR of the task continues as #212 says). Step 7 goes to step 3 with the next task. When no task is left, go to step 8. A stop in any task ends the run; the report names the tasks not started.

## Seam
- `skills/sdlc/autonomous/SKILL.md`:
  - Dependencies: add `plan-work` [Must], read only, for its kind rule and state table.
  - Step 1 also reads `issue.types`.
  - Step 2, for an issue target only: read the state as `plan-work` step 2 says, with `../plan-work/references/tracker_github.md` `## Read state`; for each task sub-issue also `gh issue view <n> --json blockedBy`, whose nodes carry each blocker's `state`.
  - Step 3: the paragraph and the loop above.
  - Step 7: the loop exit above.
  - Flow Graph: one edge `G -->|Next task| C`. No step or row is renumbered.
  - Output: one block for each task (its PRs, gate lines, merge-ready, "merge the Spec PR first"), then the skipped and not-started tasks.
- The description, Args and `README.md` row say "story or task" in place of "task, or a story with no tasks".
- No change to `references/*.md` or to another skill. The repo has no test runner (`TESTING.md` is a stub); file checks and headless runs on scratch issues hold it.

## Files
- `skills/sdlc/autonomous/SKILL.md` - description, Dependencies, Args, Flow Graph, steps 1, 2, 3 and 7, Output.
- `README.md` - the `autonomous` row in "What each skill does".

## Test plan
- Create-skill lint rules hold for `autonomous`; `claude plugin validate skills/sdlc` passes; `grep -rn -- '--auto' skills/sdlc/autonomous` finds only Rule 2, or nothing once #216 has merged.
- `claude -p "/sdlc:autonomous <story>"` on a scratch story with criteria and two free tasks ends with an open Spec PR and a merge-ready Code PR for each task (all gate lines pass but `approval`), and the report has a block for each task (AC1).
- A scratch story where task B is blocked by task A: the run gives A merge-ready PRs and names B with its blocker. Merge A, run again: B gets merge-ready PRs and A is skipped as closed (AC1 for chained tasks).
- `/sdlc:autonomous <n>` on a scratch story without `## Acceptance criteria`, on an epic and on an issue with no kind: the report says to plan and approve it with `plan-work` first; `gh pr list` and `git ls-remote` show no new PR or branch (AC2).

## Assumptions
- AC1's "each task of the story" is each task whose blockers have merged. A blocked-by link says "B waits for A to merge" (`plan-work` `split_story_into_tasks.md`), and the run never merges, so a blocked task is skipped and named, and a run again after the merge takes it. Rejected: stacking it on the blocker's Code PR (to-spec reads `main`, and a new `implement-spec` flag and review noise follow), building it on `main` anyway (ignores the link), stopping the run (loses the free tasks).
- A stop in one task ends the run, as #209's last criterion says. Rejected: going on with the other tasks.
- `plan-work`'s states decide what is planned, so the two skills agree. Rejected: a second kind rule in `autonomous`.
- A closed issue gets the same `plan-work` stop: it has nothing to deliver.

## Open questions
- None.
