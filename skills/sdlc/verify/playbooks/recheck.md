# Fix check

State: `fix check`, or `local fix check` with `--local`. Input: a Code PR, or with `--local` a task number or `-` for a no-ticket fix, and the head commit from SKILL.md step 3. It checks only that the findings with a fix were fixed and that the fixes broke nothing, from a fresh context. On a PR it replies in each checked thread and posts one `[verify]` review. It advises only.

## Steps

1. **Read settings** - Read `work.path` (fallback `.sdlc/work`) and `review.prefix` (default `:robot:`). With `--local`, the local folder is `<work.path>/<task>/`, or `<work.path>/fix/` for `-`.
2. **Collect inputs** - Make a temporary folder outside the repository. On a PR, save `all.json` with all threads, listed as `references/threads.md` says, and the head SHA. Save the threads to check as `threads.json`: each thread whose newest reply that is not a `[verify]` reply names a commit SHA, and whose first comment does not mark it `nit` (`nit:` or `[nit]`). The other threads are declined, needs-you or follow-up threads. The fix commits are the SHAs named in the replies after the newest `[verify]` reply of each kept thread, or in all its replies when it has none. Save the threads with `resolved` false as `open.json`. With `--local`, read the rows of `<folder>/self-review.md` whose Decision is `fix`, whose Fix column has a SHA and whose Verify column is empty. Save `threads.json` with one item per row, with `path` and `line` split from the `path:line` of its Location column: `{id: "<#>", path, line, comments: [{body: "<severity>: <finding>"}, {body: "fixed in <Fix sha>"}]}`, `open.json` as `[]`, and the head SHA from `git rev-parse HEAD`. The fix commits are the SHAs in the Fix column of those rows.
3. **Brief verifier** - Read `references/verify_brief.md`. Follow `orchestrator` to start one verifier with a fresh context and that brief, with a results path in the temporary folder. If no thread is left to check, start none, say in the report that there was nothing to verify, and take the result `pass`. On a PR, go to step 5 and post only the review, with the body `<prefix> [verify] pass` and a note that nothing was left to verify. With `--local`, go to step 6.
4. **Verify results** - Read the results file. Check that each cited thread, file and line exists. Drop a result or finding only when its citation does not exist, and say so in the report.
5. **Post review** - With `--local`, skip this step. On a PR, first reply in each checked thread, if any, as `references/threads.md` says: `<prefix> [verify] <result>: <path>:<line>`. Then post one review with `gh api repos/{owner}/{repo}/pulls/<pr>/reviews --input <file>`, also when no finding is new. Set `event` to `COMMENT` and `commit_id` to the head SHA. Its body starts with `<prefix> [verify] <pass|fail>`, and each new finding starts with `<prefix> [verify] <severity>:`. Put each new finding with a line in the diff as an inline comment, and the others in the body.
6. **Report** - Add the report from the Output section of this file, with the result: `pass` when every thread to check has a result, every result is `fixed` and no blocking or should-fix finding is left, `fail` otherwise. A thread with no result counts as not fixed. Nits do not fail the round. Go to SKILL.md step 6.

## Rules

1. Put nothing from this session in the brief: no summary, plan, reasoning or opinion about the fixes. Give only the paths and SHAs that the brief asks for.
2. Check only the threads or rows that have a fix. Do not review the whole change again.
3. Do not drop or soften a result or finding because you disagree with it. A person decides.
4. Advise only. Never approve, request changes, merge, commit, push, open an issue, resolve a review thread, edit the code or write a file in the repository. With `--local`, do not write `self-review.md`: the caller writes the results.

## Output

- On a PR: one `[verify]` reply in each checked thread, and one review of type comment whose body starts with `<prefix> [verify] pass` or `fail`.
- A report: the result, the result of each checked thread or row with its line, and the new findings by severity, blocking first, each with its location and evidence. Give the review link on a PR. With `--local`, give the path of the results file instead, for the caller.
