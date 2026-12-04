# Local review

The folder is `<work.path>/<task>/` (fallback `.sdlc/work/<task>/`), or `<work.path>/fix/` for a no-ticket fix. `<ref>` is `<task>`, or `-` for a no-ticket fix. Ensure the folder exists (`mkdir -p`) and never stage or commit it.

Start each review and each verify in one fresh subagent as `orchestrator` says. When `orchestrator` is not installed, start a subagent with an empty context, not a copy of this conversation (in Claude Code a new `Agent` call that does not fork, in Codex a new `codex exec "<brief>"` session, which has no history), give it only the command, and take its final message as its result.

- The review runs `/sdlc:verify <ref> --local` when `../verify/playbooks/code_review.md` exists. Otherwise it runs `review <ref> --local`.
- The verify runs `/sdlc:verify <ref> --local` when `../verify/playbooks/recheck.md` exists. Otherwise it runs `review <ref> --local --verify`.
- `verify --local` writes no file in the repository and posts nothing. It reads `self-review.md` to choose its check. The review returns the paths of its findings files, and the verify the path of one results file. So write the `Fix` column before a verify, and its results in the `Verify` column after it, or `verify` names the same check again.

1. **Review** - Start one fresh subagent that runs the review. Ask it for its report and the paths of the findings files. Read each findings file.
2. **Recommend** - Give each finding one recommendation: `fix` for `blocking` and `should-fix`, `skip` for `nit`, `stop` when the fix needs a decision that the spec does not cover. Change a recommendation only to `stop`, and write the reason in the Finding cell.
3. **Decide** - Show every finding in one table: number, severity, location, finding, and recommendation. Ask the person to choose `fix` or `skip` for each row, or to take the recommendations. A `stop` row stays `stop`.
4. **Record** - Write `<folder>/self-review.md` in the format below without committing it. With no finding, write it with no row and `Status: passed`, and the local review passes. Otherwise set `Status` to `open`.
5. **Stop?** - If any row is `stop`, make no fix, set `Status` to `stopped`, name the decision in the report, and stop for review.
6. **Fix** - Apply each `fix` row with an empty `Fix` column as one unit: where a seam exists, write the test first and see it fail; when something breaks, apply `root-cause`; commit the unit only when its check passes. Write the short commit SHA in the `Fix` column of `self-review.md`.
7. **Verify** - With at least one `fix` row, start one fresh subagent that runs the verify, and read the results file it names. Write each result in the `Verify` column, add each new finding as a new row with Axis `verify`, its recommendation from step 2, and a Decision (`skip` when its recommendation is `skip`, `stop` otherwise), and write the short head SHA after `Verified:`.
8. **Result** - If a `fix` row is not `fixed`, or a row that verify added has the Decision `stop`, set `Status` to `stopped`, name them in the report, and stop for review. Otherwise set `Status` to `passed`: the local review passes.

Run one review and one verify per round.

## self-review.md

```markdown
# Local review
Reviewed: <short sha>. Verified: <short sha or "no">. Status: <open, stopped or passed>.

| # | Axis | Severity | Location | Finding | Recommendation | Decision | Fix | Verify |
|---|------|----------|----------|---------|----------------|----------|-----|--------|
| 1 | <axis> | <severity> | <path:line> | <the finding in your own words> | <fix, skip or stop> | <fix, skip or stop> | <short sha> | <fixed, not fixed or partly fixed> |
```

Leave `Fix` empty for a row that is not fixed yet, and `Verify` empty for a row with no `Fix`.
