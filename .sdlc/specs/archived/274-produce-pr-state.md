# Spec: Name the state of an open Code PR with `produce`

Task: #274. Story: #265. Epic: #264.
Shared design: `.sdlc/task/264/DESIGN.md` §1, §2 (PR states R1–R12), §6, §7, §8.4. The rows come from `autonomous/references/pr_point.md`. No PR playbook exists yet, so each row gives the skill of today.

## Data shape
- Row 4 of `produce` step 3 changes from `PR open` to "an open Code PR": its state comes from `references/pr_state.md`.
- `pr_state.md`: how to read the Code PR (head, reviews with `commit_id`, commits, comments, threads, checks, gates) and a table, first match: `threads to answer`, `not reviewed`, `finding without thread`, `findings open`, `fixes to check`, `not documented`, `checks failed`, `no official QA`, `checks running`, `spec PR to merge`, `waits for approval`, `merge-ready`. Each row has a playbook or a person step, and a today command.
- New read key `docs.before_merge` (fallback `true`). The docs-skip marker is a PR comment `<prefix> [docs] none: <reason>` (DESIGN §8.4).
- A no-ticket PR skips `not documented`. A PR of another author is not refused.

## Seam
- `produce/SKILL.md` steps 1–4 and row 4; `references/pr_state.md` and `references/gates.md` (copy of `merge-pr`'s).
- No test runner (`TESTING.md`). File checks and desk runs on PRs of this repo hold it.

## Files
- `skills/sdlc/produce/SKILL.md` - row 4, steps 1, 2 and 4.
- `skills/sdlc/produce/references/pr_state.md`, `references/gates.md` (new).
- `docs/adr/0047`–`0049` (new).
- `README.md` - the PR rows in "Delivering with `produce`".

## Test plan
- AC1: the task, its spec path, its Spec PR and its open Code PR all reach row 4 before rows 5–9, so each names the same `pr_state.md` state. Desk run on a merged PR of this repo and its task.
- AC2: `pr_state.md` gives a distinct row for each point, in the order of the criterion: thread to answer, no review, finding not fixed or not checked, no docs, failed check or QA, no QA pass for the head, only approval missing, merge-ready.
- Create-skill lint on `produce`; every `references/` path exists; `claude plugin validate skills/sdlc`; `rg -- '--auto' skills/sdlc/produce` finds nothing.

## Assumptions
- `threads.md` already exists from #273; it is not added again.
- `gates.md` is an exact copy. `produce` reads it on the fetched PR head with no checkout, so line 1 of the `qa` gate does not apply.
- The `review.checks` skip of R2–R5 is left to #287.
- A `threads` gate fail on a thread the gh user answered last (a PR of another author) is `waits for approval` with the PR author as the person to answer.

## Open questions
- None.
