# Spec: Run Official QA on a Code PR with `verify`

Task: #284. Story: #269. Epic: #264.
Written against `main` at 51e7d49. Follows `.sdlc/task/264/DESIGN.md` §3 (check V4) and §6 (ADRs 0077–0079). `verify/SKILL.md` and `references/checks.md` of #282 already name V4 and run `playbooks/official_qa.md` once the file exists.

## Data shape
- One PR comment per run, as `qa` posts today:
  `<review.prefix> [qa] <pass|fail>`, then `Commit: <full headRefOid>`, `Date: <ISO date>`, `### Checks` with one `<command or action> -> <what you saw>` line per check, and `## Assumptions` when there are any.
- The QA subagent writes `{"commit", "result", "checks": [{"action", "observed", "passed"}], "assumptions"}` to a temp file (the brief of `qa`, unchanged).

## Seam
- The Official PR QA path of `qa/SKILL.md` (steps 2–5 without `--local`) is copied into `verify/playbooks/official_qa.md` in the playbook format of `plan-work`. Changes: settings and target come from `verify` (SKILL.md steps 1–3), the Spec-only PR stop is dropped (`verify` gives a Spec PR only V1 or V7), and the last step goes to SKILL.md step 6.
- `qa/references/official_qa_brief.md` is copied unchanged to `verify/references/official_qa_brief.md`.
- `verify/SKILL.md`, `checks.md`, `qa` and `README.md` stay untouched. No test runner; file checks and a desk run hold it.

## Files
- `skills/sdlc/verify/playbooks/official_qa.md`, `skills/sdlc/verify/references/official_qa_brief.md` (new).
- `docs/adr/0077-…`, `0078-…` (new).

## Test plan
- AC1: desk run of V4 on a Code PR with a code review and no `[qa]` result for its head: `official_qa.md` checks out the head clean (step 3), starts one fresh subagent with `official_qa_brief.md` that checks each acceptance criterion (step 4), compares the commit with the head (step 5) and posts one comment that starts with `<prefix> [qa] pass` or `fail` and has a `Commit:` line (step 6). The V4 row of `checks.md` matches only after V3 found a code review that counts for the head.
- Create-skill lint holds for `verify`; every `references/` path named in the playbook exists; no frontmatter in the playbook; `claude plugin validate skills/sdlc` passes.

## Assumptions
- A fail is posted like a pass and counts for its head (`checks.md` V4: "no result"); `verify` does not run QA again on the same head. Rejected: retry until a pass.
- When the head moves during the run, nothing is posted. Rejected: post for the old commit.
- QA always runs in a detached worktree of the head outside the repo, and the test plan is read from it (the spec ships in the Code PR). Rejected: reuse the current checkout as `qa` does, which writes build output in the person's repository.

## Open questions
- None.
