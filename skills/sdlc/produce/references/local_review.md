# Local review

The folder is `<work.path>/<task>/` (fallback `.sdlc/work/<task>/`), or `<work.path>/fix/` for a no-ticket fix. `<ref>` is `<task>`, or `-` for a no-ticket fix. Ensure the folder exists (`mkdir -p`) and never stage or commit it.

Start each review and each verify in one fresh subagent that runs in the worktree of the task branch, as `orchestrator` says. When `orchestrator` is not installed, start a subagent with an empty context, not a copy of this conversation (in Claude Code a new `Agent` call that does not fork, in Codex a new `codex exec "<brief>"` session, which has no history), give it only the command and the path of that worktree, and take its final message as its result.

- The review runs `/sdlc:verify <ref> --local` when `../verify/playbooks/code_review.md` exists. Otherwise it runs `review <ref> --local`.
- The verify runs `/sdlc:verify <ref> --local` when `../verify/playbooks/recheck.md` exists. Otherwise it runs `review <ref> --local --verify`.
- `verify --local` writes no file in the repository and posts nothing. It reads `self-review.md` to choose its check. The review returns the paths of its findings files, and the verify the path of one results file. So write the `Fix` column before a verify, and its results in the `Verify` column after it, or `verify` names the same check again.
- Without `code` in `review.checks`, start no review and no verify. Write `<folder>/self-review.md` with no row, the head as `Reviewed`, `Verified: no` and `Status: skipped`. The local review passes.

1. **Settled?** - Read `<folder>/self-review.md` when it exists. With no file, or a `Status` that is not `stopped`, go to step 2. When its `Reviewed` commit is not an ancestor of HEAD (`git merge-base --is-ancestor`), the file was written for another history: make no change, say to delete `self-review.md` to start a new review, and stop for review. Otherwise it is settled when no row has the Decision `stop` and no `fix` row has the Verify `not fixed` or `partly fixed`: a person settled it after a stop. Then skip steps 2 to 6 and go to step 7 with its rows. When it is not settled, make no change, name each row that the person must settle, and stop for review.
2. **Review** - Start one fresh subagent that runs the review. Ask it for its report and the paths of the findings files. Read each findings file.
3. **Recommend** - Give each finding one recommendation: `fix` for `blocking` and `should-fix`, `skip` for `nit`, `stop` when the fix needs a decision that the spec does not cover. Change a recommendation only to `stop`, and write the reason in the Finding cell.
4. **Decide** - Show every finding in one table: number, severity, location, finding, and recommendation. Ask the person to choose `fix` or `skip` for each row, or to take the recommendations. A `stop` row stays `stop`.
5. **Record** - Write `<folder>/self-review.md` in the format below without committing it. With no finding, write it with no row and `Status: passed`, and the local review passes. Otherwise set `Status` to `open`.
6. **Stop?** - If any row is `stop`, make no fix, set `Status` to `stopped`, name the decision in the report, and stop for review.
7. **Fix** - Apply each `fix` row with an empty `Fix` column as one unit: where a seam exists, write the test first and see it fail; when something breaks, apply `root-cause`; commit the unit only when its check passes. Write the short commit SHA in the `Fix` column of `self-review.md`.
8. **Verify** - When a `fix` row has a `Fix` SHA and an empty `Verify`, start one fresh subagent that runs the verify, and read the results file it names. Write each result in the `Verify` column, add each new finding as a new row with Axis `verify`, its recommendation from step 3, and a Decision (`skip` when its recommendation is `skip`, `stop` otherwise), and write the short head SHA after `Verified:`.
9. **Result** - If a `fix` row is not `fixed`, or a row that verify added has the Decision `stop`, set `Status` to `stopped`, name them in the report, and stop for review. Otherwise set `Status` to `passed`: the local review passes.

Run one review and one verify per round.

To settle `self-review.md` after a stop, a person changes the Decision of each `stop` row to `fix` or `skip`. For each row that is not `fixed` after a verify, they change the Decision to `skip`, or keep `fix` and clear its `Fix` and `Verify` to try again. They make no code commit while they settle; after one, they delete `self-review.md` so that a new review covers it. Then they run `produce` again. To start over with a new review, they delete `self-review.md`.

## self-review.md

```markdown
# Local review
Reviewed: <short sha>. Verified: <short sha or "no">. Status: <open, stopped, passed or skipped>.

| # | Axis | Severity | Location | Finding | Recommendation | Decision | Fix | Verify |
|---|------|----------|----------|---------|----------------|----------|-----|--------|
| 1 | <axis> | <severity> | <path:line> | <the finding in your own words> | <fix, skip or stop> | <fix, skip or stop> | <short sha> | <fixed, not fixed or partly fixed> |
```

Leave `Fix` empty for a row that is not fixed yet, and `Verify` empty for a row with no `Fix`.
