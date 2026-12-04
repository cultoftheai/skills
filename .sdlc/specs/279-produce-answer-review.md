# Spec: Answer review threads and repair failed checks with `produce`

Task: #279. Story: #268. Epic: #264.
Shared design: `.sdlc/task/264/DESIGN.md` §0, §1, §2 (R1, R4, R7 and the `spec in review` sub-step), §4 (`review.max_rounds`), §6, §7. Written on `main` at 6327d34, where `produce` names these states and runs `playbooks/answer_review.md` or `playbooks/repair.md` once the file exists.

## Data shape
- New playbook `playbooks/answer_review.md`, states `threads to answer`, `findings open` and the answer rows of `spec in review`. Steps, moved from `review` `feedback` and the autonomous fix brief: load context → threads to answer? → triage → person confirms? → apply → change proven? → reply → resolve and re-request → go to SKILL.md step 6.
- The threads it answers: each unresolved thread with `needs_reply`, and each finding thread that is not fixed (the R4 test of `references/pr_state.md`), also when the `gh` user posted it. On a Spec PR, the finding threads come from the newest `<prefix> [spec]` review.
- Outcomes as `feedback`: `fix`, `fix differently`, `decline`, `needs-you`, `follow-up`. A thread with `rounds` at or above `review.max_rounds` (fallback 2) is `needs-you`.
- Replies: a fix reply starts `<prefix> fixed in <sha>`, a decline `<prefix> declined: <reason>`, so `pr_state.md` reads them (R4, R5).
- New playbook `playbooks/repair.md`, state `checks failed`, moved from the repair brief of `autonomous`: load context → read the failures → anything to fix? → fix → local QA → push.
- `references/review_format.md` and `assets/templates/review.md`: copies of `review`'s.

## Seam
- `produce` SKILL.md step 4 switches the rows on when the files exist (ADR 46). SKILL.md and `pr_state.md` are not changed.
- No test runner (`TESTING.md`). File checks and a desk run hold it.

## Files
- `skills/sdlc/produce/playbooks/answer_review.md`, `playbooks/repair.md`, `references/review_format.md`, `assets/templates/review.md` (new).
- `docs/adr/0062`–`0064` (new). No README change (DESIGN §7).

## Test plan
- AC1: `answer_review.md` shows one triage table, waits for a yes, makes one commit per accepted fix, runs `references/local_qa.md` on a code change, pushes, and replies on every thread; a fix reply names its commit.
- AC2: step 2 keeps an unfixed `blocking` or `should-fix` finding thread with `needs_reply` false.
- AC3: `repair.md` fixes each failed check in a commit, runs local QA until it passes, pushes; a cancelled GitHub Actions check is run again with no change.
- AC4: `repair.md` takes the failed checks of a `<prefix> [qa] fail` that counts for the head by the rule of `references/gates.md`.
- Every `references/` and `assets/` path named exists; no frontmatter in the playbooks; `claude plugin validate skills/sdlc`; `rg -- '--auto' skills/sdlc/produce` finds nothing.

## Assumptions
- On a Spec PR, the playbook runs no local spec review; the next run names `verify` `spec.md` for the new head (ADR 63).
- Repair runs no local review; R2 then names the code review of the new commits (ADR 64).

## Open questions
- None.
