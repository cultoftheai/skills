# Spec: Close the gaps of the first `full` run

Task: #329. Story: #317.
Shared contract: the autonomy contract of story #317 (§2: at `full` the run decides open questions and merges with no person). Found on scratch task #2, PR jakubtobiasz/sdlc-autonomous-scratch#7. Written against `main` at f40b2b5.

## Data shape
- Cleanup PR: the open PR `sdlc/<issue>-cleanup` of each issue that the merged Code PR closes, as `references/after_merge.md` opens or finds it. At `full`, step 6 of `merge.md` then merges it, after the full guard, when the `gh` user wrote it, each file is under `<specs.path>/` or `<task.path>/`, and its checks pass. It waits up to 2 minutes for checks to be reported, and takes `no checks reported` only when the base has no workflow file. It posts the `[approval]` comment first. Else the run stops with "cleanup PR #<n> not merged: <cause>".
- Nit thread: an unresolved thread of a `nit` finding of the newest full review, or of a newer `[verify]` review, or on a Spec PR of the newest `[spec]` review, with no reply after the finding. At `full`, step 2 of `answer_review.md` keeps it. Step 3 gives it `fix` when the fix changes only files of `gh pr diff <pr> --name-only`, else `decline` with the reason. Step 7 replies to it. At `full`, step 3 of the run also takes a step on each later state (`not documented` to `merge-ready`, and the merge row of `spec in review`, not `checks running`) where a finding thread of any severity has no reply: `/sdlc:produce <ptarget>` runs `answer_review.md` on the PR of that thread in place of the state's playbook. It is no fix round, so a nit after the last fix round does not stop the run, and a review with only nits gets replies too.
- Confirmed thread: an unresolved thread whose newest `<prefix> [verify]` reply starts with `<prefix> [verify] fixed:`. At `full` with `review.resolve` `reviewer`, step 3 of `merge.md` first resolves each one as `## Resolve` of `references/threads.md` says, for the reviewer.
- Local review line: `references/evidence.md` counts the `Verified` commit of `self-review.md` (its `Reviewed` commit when `Verified` is `no`), as step 2 of `prove_branch.md` reads it. `open_pr.md` step 4 follows it, and so does the `local review` check of `qa/references/checks.md`.

## Seam
- `skills/sdlc/produce`, and one line of `skills/sdlc/qa/references/checks.md`. The level rows go to `## Answers at full` and `## Hard stops` of `references/unattended.md`, as ADR 110 did. `step` and `roles` rows do not change. `qa` gets only the `Verified` reading. The repo has no test runner (`TESTING.md`); file checks and desk runs hold it.

## Files
- `skills/sdlc/produce/references/unattended.md` - three `## Answers at full` rows, one hard stop.
- `skills/sdlc/produce/playbooks/merge.md` - rule 5 and the output name the cleanup merge and the resolve.
- `skills/sdlc/produce/references/threads.md` - `## Resolve` names the `full` exception.
- `skills/sdlc/produce/references/evidence.md`, `skills/sdlc/produce/playbooks/open_pr.md` - the `Verified` commit.
- `skills/sdlc/qa/references/checks.md` - the `local review` check reads the `Verified` commit.
- `docs/adr/0113-at-full-the-run-merges-the-cleanup-pr-answers-nit-threads-and-resolves-confirmed-threads.md`.

## Test plan
- AC1: the cleanup row of `## Answers at full` merges each cleanup PR of step 6 once its checks pass; the new hard stop holds at `full` only; `merge.md` rule 5 names it. `git diff origin/main` changes no `## Answers` row.
- AC2: the nit row keeps each nit thread at step 2 and gives it `fix` inside the PR files, else `decline`; step 7 replies to every kept thread.
- AC3: the resolve row acts only at `full` with `review.resolve` `reviewer`, and only on `[verify] fixed:` threads; `skills/sdlc/qa` resolves nothing.
- AC4: desk run of `open_pr.md` step 4 on scratch #2 (Reviewed 318b56d, Verified 958fc58 = head) keeps the line.
- Lint of `create-skill` on `produce`, every named path exists, `claude plugin validate skills/sdlc`, desk run on an issue of this repo.

## Assumptions
- The fix check of `qa` does not check a nit fix, as today.

## Open questions
- None.
