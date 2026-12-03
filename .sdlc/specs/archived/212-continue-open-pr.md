# Spec: Continue an open PR with `/sdlc:autonomous`

Task: #212. Story: #209. Epic: #154.
Written against `skills/sdlc/autonomous` of PR #225 at b44bb9b (#211, not yet on `main`). #213 adds the story target to the same step 3 table; #216 removes `--auto`.

## Data shape
- The arg `task` also takes an open PR. `argument-hint` becomes `"<task|pr>"`. No flag.
- Step 2 runs `gh pr view <task> --json number,state,author,files,body,closingIssuesReferences,headRefOid,reviews,comments,commits` first. A PR that is not open stops with "PR <n> is not open". A Spec PR (the files test of `review` step 2) stands for the task in its `Spec for #<n>` line. Any other PR is a Code PR to continue. Then step 2 reads `<task>` as now.
- Step 3 row 1 becomes: the target is a Code PR to continue, or an open Code PR has `<task>` in `closingIssuesReferences` → the start step that `references/pr_point.md` gives; `<pr>` is that PR. First, `<task>` becomes the one issue in its `closingIssuesReferences`: none stops with "the PR closes no task", more than one with "the PR closes more than one task". A PR whose author is not the `gh` user stops with "PR of another author". That file is a table, first match wins, read from the PR, its threads (as `../review/references/threads.md` lists them) and its checks:
  1. A thread with `needs_reply` true → `review <pr>` (the `feedback` playbook).
  2. No full review (body starts with `review.prefix`, not with `<prefix> [verify]` or `<prefix> [spec]`) → `review <pr>`.
  3. A PR commit after the commit of the newest full review is not named in a `<prefix> fixed in <sha>` reply, has no `SDLC-Docs-Only: true` trailer, and changes files outside `<specs.path>/` → `review <pr>`.
  4. The newest full review, or a newer `[verify]` review, has a `blocking` or `should-fix` finding only in its body → stop, "finding with no thread".
  5. A `blocking` or `should-fix` thread of those reviews is not fixed: its newest `[verify]` reply is not `fixed`, or it has none, and no `<prefix> fixed in <sha>` reply comes after it → the fix step, then `review <pr> --verify`.
  6. Such a thread's newest reply is `<prefix> fixed in <sha>` → `review <pr> --verify`.
  7. No PR commit has the trailer `SDLC-Docs-Only: true` → `document <task>`.
  8. A check has the bucket `fail` or `cancel`, or the newest `<prefix> [qa]` comment is `fail` for the head commit → the repair step.
  9. No `<prefix> [qa] pass` comment counts for the head by the QA-for-head rule of `../merge-pr/references/gates.md` → `qa <pr>`.
  10. None of these → step 7.
- `references/fix_brief.md` step 2 takes the row 5 test, so a fix step skips a thread that already has a fix reply.
- Repair step: the fix step with a second input section in `references/fix_brief.md`: in place of the threads, each failed check (`gh pr checks <pr> --json name,bucket,link`, and `gh run view <run-id> --log-failed` with the run id from its `link`) and the newest `[qa] fail` comment for the head. Checkout, `root-cause`, `qa <task> --local`, push and the stop on a decision the spec does not cover stay; no thread reply.
- After a repair step, the next step is `review <pr>`, and the step list goes on from there (`document <task>`, `qa <pr>`). Step 6: `qa <pr>` that failed → the repair step. Step 7: a failed `checks` gate → the repair step. When `review.max_rounds` repair steps ran and the newest `qa <pr>` or `checks` gate did not pass, stop with "repair rounds used up". Fix rounds count apart, as now.
- Each stop above is a stop the run cannot settle alone (story #209, last criterion): it names the cause and the target.

## Seam
- `autonomous/SKILL.md`: description and Args (an open PR), Dependencies (`root-cause` and `qa` also serve the repair step), step 2, step 3 row 1 and the `<pr>` line, step 4 (repair step), step 6, step 7 (failed `checks`), Output (the row of `pr_point.md` that matched).
- `references/step_brief.md`: a repair step takes `fix_brief.md` with its repair section, as a fix step does.
- No other skill changes. The repo has no test runner (`TESTING.md` is a stub); file checks and headless runs on scratch PRs hold it.

## Files
- `skills/sdlc/autonomous/SKILL.md`, `references/step_brief.md`, `references/fix_brief.md` - as above.
- `skills/sdlc/autonomous/references/pr_point.md` (new).
- `README.md` - the `autonomous` row names an open PR; the `root-cause` row names the repair step.

## Test plan
- Create-skill lint rules hold; each `references/` path in SKILL.md and the briefs exists; `claude plugin validate skills/sdlc` passes; `grep -rn -- '--auto' skills/sdlc/autonomous` finds no new line.
- `claude -p "/sdlc:autonomous <pr>"` on a scratch Code PR at each row of `pr_point.md` (no review; failed review with threads; fixed threads; reviewed, no docs; docs, no QA; failed QA; QA pass): the report names the row and its start step, runs only the steps from there, and ends merge-ready (gate lines pass but `approval`), asking nothing (AC1). Row 1 (a thread by a second account) runs `feedback`; row 4 stops with "finding with no thread".
- `/sdlc:autonomous <task>` on a task with an open Code PR continues that PR and opens no new PR. A scratch PR with a commit pushed after its review starts at `review <pr>` (row 3).
- A closed PR, a PR that closes no issue, a PR of another author, and a QA that keeps failing stop and name the cause; a Spec PR target runs from `implement-spec <task> --spec-pr`.

## Assumptions
- A failed check or a failed Official QA is fixed in the repair step, also on the task path. A new ADR replaces that part of ADR 32. A repair puts the PR back before `review <pr>`, so no commit reaches merge-ready unreviewed; at the round limit of the `code` playbook the run takes its recommended option. Rejected: stop on them; only `qa <pr>` after a repair.
- The docs point is read from the `SDLC-Docs-Only: true` trailer. A `document` run that changed nothing leaves none, so the run starts it again and it skips again. Rejected: a marker comment on the PR.
- Fix and repair rounds count from 0 in each run; the person starts each run. Rejected: counting the rounds of earlier runs from the PR.
- A no-ticket PR and a PR of another author stop, on a PR target and on a task target alike: the run pushes only to its own PRs for approved tasks. A Spec PR target only names the task; the run pushes nothing to it.

## Open questions
- None.
