# Spec: Follow the review and docs choices of the path in `produce` and `verify`

Task: #287. Story: #270. Epic: #264.
Settings contract: §2 (PR states), §3 (checks) and §4 of `.sdlc/task/264/DESIGN.md`. #285 writes `review.checks` and `docs.before_merge`; this task reads them. #286 reads the spec keys.

## Data shape
- `verify` reads `review.checks` (fallback `["spec","code"]`). `produce` already reads it and `docs.before_merge`.
- `verify/references/checks.md`: without `spec`, a Spec PR or an issue has no `spec review`; a spec path given as the target still has it. Without `code`, `fix check`, `code review`, `local fix check` and `local review` are never named. `official QA` always stays.
- `produce/references/pr_state.md`: without `code`, skip R2 to R5. R6 already matches only when `docs.before_merge` is true.
- `produce/references/local_review.md`: without `code`, no review and no verify; `self-review.md` gets `Status: skipped` with the head as `Reviewed`. `implement_spec.md` step 8 and `prove_branch.md` steps 2 and 5 take `passed` or `skipped`.

## Seam
- `verify` SKILL.md step 1 and the tables of `checks.md`; `produce` `pr_state.md` and `local_review.md`. The order of the states and checks does not change; turned-off rows are skipped.
- No test runner (`TESTING.md`). File checks and desk runs on PRs of this repo hold it.

## Files
- `skills/sdlc/verify/SKILL.md` - read `review.checks`.
- `skills/sdlc/verify/references/checks.md` - leave out and skip the turned-off checks.
- `skills/sdlc/produce/references/pr_state.md` - skip R2 to R5 without `code`.
- `skills/sdlc/produce/references/local_review.md`, `skills/sdlc/produce/playbooks/implement_spec.md`, `skills/sdlc/produce/playbooks/prove_branch.md` - the skipped local review.
- `docs/adr/0086-*.md`, `docs/adr/0087-*.md` (new). No README change (DESIGN §7).

## Test plan
- AC1: with `review.checks` `[]`, a desk run of `verify` on a Code PR names only `official QA`, on a Spec PR names `all checked`; `produce` on that Code PR skips R2 to R5, and a local review writes `Status: skipped` and starts no subagent.
- AC2: with `docs.before_merge` false, `pr_state.md` R6 does not match, so a reviewed PR takes the next row that matches (R7 to R12) as its state and next step.
- Create-skill lint on `produce` and `verify`; every `references/` path exists; `claude plugin validate skills/sdlc`; `rg -- '--auto' skills` adds nothing.

## Assumptions
- An issue target that resolves to its spec counts as "on the tracker", not as a spec path given by hand: without `spec` it gets no spec review.
- With the code review off, the local review is off too (DESIGN §3 drops V5 and V6), and `self-review.md` records the skip so the PR body leaves out "Local review: ran before QA.".
- R1 stays: a thread with `needs_reply` comes from a person and is no review that the settings turn off.

## Open questions
- None.
