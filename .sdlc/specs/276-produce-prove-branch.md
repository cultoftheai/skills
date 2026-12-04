# Spec: Resume a built but unproven branch with `produce`

Task: #276. Story: #267. Epic: #264.
Shared design: `.sdlc/task/264/DESIGN.md` §1 (`playbooks/prove_branch.md`, the settle text of `references/local_review.md`), §2 row 8 `built`, §6 (ADRs 0053–0055), §7, §8.7. Written on `main` at 6327d34, where `produce` names `built` and runs `playbooks/prove_branch.md` once the file exists.

## Data shape
- New playbook `skills/sdlc/produce/playbooks/prove_branch.md`, state `built`. Steps: prepare the branch → review passed for head? → local review → local QA → proven? → go to SKILL.md step 6. No data shape step, no build step.
- `references/local_review.md` gets step 1 **Settled?** back from `implement-spec`: a `stopped` `self-review.md` whose `Reviewed` commit is an ancestor of HEAD, with no `stop` Decision and no `fix` row `not fixed` or `partly fixed`, goes on at the Fix step with its rows. A `stopped` file that is not settled stops again and names the rows. It also gets the settle paragraph, which ends with "run `produce` again".
- The verify of the local review runs only when a `fix` row has a `Fix` SHA and an empty `Verify`, so a settled file with nothing new to fix starts no review (verify V5, not V6).

## Seam
- `produce` SKILL.md step 5 reads the playbook; step 4 switches row 8 on when the file exists (ADR 46). SKILL.md is not changed.
- No test runner (`TESTING.md`). File checks and a desk run hold it.

## Files
- `skills/sdlc/produce/playbooks/prove_branch.md` (new).
- `skills/sdlc/produce/references/local_review.md` - step 1 Settled?, renumbered steps, verify only for new fixes, settle paragraph.
- `docs/adr/0053`, `0054` (new). No README change (DESIGN §7).

## Test plan
- AC1: `prove_branch.md` has no data shape step and no build step; it switches to the task branch and starts at the local review (or at local QA when the review already passed for HEAD).
- AC2: `local_review.md` step 1 takes a settled `self-review.md` to the Fix step and skips the review; the verify runs only for rows fixed in this run; the settle paragraph says how the person settles.
- Every `references/` path named in the playbook exists; no frontmatter in the playbook; `claude plugin validate skills/sdlc`; `rg -- '--auto' skills/sdlc/produce` finds nothing; a desk run of `built` on this branch.

## Assumptions
- A local review that passed for HEAD (the proven rule of ADR 52) is not run again; the run goes on to local QA.
- A `stopped` file that is not settled stops the run again. A new review would drop the open decisions. To start over, the person deletes `self-review.md`.

## Open questions
- None.
