# Spec: Review the code of a PR or a branch with `verify`

Task: #283. Story: #269. Epic: #264.
Written against `main` at 51e7d49 (with #282). Follows `.sdlc/task/264/DESIGN.md` §3 (rows V2, V3, V5, V6) and §6 (ADRs 0074–0076).

## Data shape
- `verify/playbooks/code_review.md` runs V3 (`code review`) and, with `--local`, V6 (`local review`). It starts one fresh reviewer per axis in one message, `criteria`, `guide` and `consistency`, with no level. `criteria` does not start with no task; `guide` does not start when `guides.code_review` is null. The report names each axis that did not start.
- A reviewer brief = `references/reviewer_brief.md` (common part) + one of `playbooks/code_review/{criteria,guide,consistency}.md` (the axis part). Each finding keeps the keys of today's brief.
- On a PR: one `COMMENT` review with `commit_id` = head; each comment `<prefix> [<axis>] <severity>:`. With `--local`: findings files in a temp folder outside the repo, nothing posted, paths given to the caller.
- `verify/playbooks/recheck.md` runs V2 (`fix check`) and, with `--local`, V5 (`local fix check`), with `references/verify_brief.md` (copy). On a PR: one `<prefix> [verify] <result>: <path>:<line>` reply per checked thread, then one review whose body starts `<prefix> [verify] pass|fail`. With `--local`: the `fix` rows of `self-review.md` with a Fix SHA and an empty Verify; posts nothing, writes no repo file.

## Seam
- `review/playbooks/code.md` steps 2–6 are split: the full review parts go to `code_review.md`, the `--verify` parts to `recheck.md`. Step 1 is dropped: `references/checks.md` already picks the check, and ADR 73 drops the round question. `--level` is dropped: all axes always run.
- `review/references/reviewer_brief.md` is split into the common part and the three axis files; `verify_brief.md` is copied unchanged.
- `verify/SKILL.md` and `checks.md` stay as they are: the files arriving switch V2, V3, V5 and V6 on (interim rule). `review` stays untouched until #272. No test runner; file checks and desk runs hold it.

## Files
- `skills/sdlc/verify/playbooks/code_review.md`, `playbooks/code_review/criteria.md`, `guide.md`, `consistency.md`, `playbooks/recheck.md`, `references/reviewer_brief.md`, `references/verify_brief.md` (new).
- `docs/adr/0074-…`, `0075-…` (new). No README change.

## Test plan
- AC1: `code_review.md` step 3 starts the three axis reviewers in one message; step 5 posts one `COMMENT` review, each finding `<prefix> [<axis>] <severity>:`.
- AC2: `code_review.md` step 2 drops `criteria` (no task) and `guide` (null guide); Output names each axis that did not start.
- AC3: `recheck.md` takes only threads with a fix reply, replies `[verify] <result>` in each, posts one review that starts `<prefix> [verify] pass|fail`; a desk run on this repo's PRs names V2 only where `checks.md` says.
- AC4: `code_review.md` with `--local` diffs `origin/<default_branch>...HEAD`, skips step 5 and gives the findings paths.
- Create-skill lint holds for `verify`; every path a changed playbook names exists; no frontmatter in playbooks; `rg -n 'max_rounds|--level' skills/sdlc/verify/playbooks` finds nothing.

## Assumptions
- The local fix check takes only `fix` rows with a Fix SHA and an empty Verify (the V5 rule), not every `fix` row as `review --local --verify` does.
- A reviewer gets the issue and the guide path only when its axis reads them.

## Open questions
- None.
