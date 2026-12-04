# Official QA

State: `official QA`. Input: a Code PR and its head commit from SKILL.md step 3. It checks each acceptance criterion on a clean checkout of the head from a fresh context, and posts one Official QA comment, `pass` or `fail`, that names the commit. It changes no code.

## Steps

1. **Read settings** - Read `work.path` (fallback `.sdlc/work`), `specs.path` (fallback `.sdlc/specs`), `specs.archive_path` (fallback `.sdlc/specs/archived`), `task.path` (fallback `.sdlc/task`), `spec.storage` (default `local`), `review.prefix` (default `:robot:`) and `guides.qa`. If `guides.qa` is `null`, say that the run has no QA guide.
2. **Collect inputs** - Run `gh pr view <pr> --json number,headRefOid,closingIssuesReferences`. Take `<task>` from `closingIssuesReferences` (none for a no-ticket fix). Make a temporary folder outside the repository. When `<task>` exists, save the acceptance criteria from `gh issue view <task> --json title,body`.
3. **Check out the head** - Run `git fetch origin pull/<pr>/head`. Attach a clean detached worktree at `headRefOid` in the temporary folder, outside the repository, so the run writes nothing in the person's checkout. If the head cannot be checked out cleanly, post nothing, say what you tried and the error, and go to step 7. Save the test plan from the spec in that worktree: `<specs.path>/<task>-*.md` (excluding `<specs.archive_path>/`, fallback `<task.path>/<task>/SPEC.md`, or the issue comment that starts with `## SPEC.md` when `spec.storage` is `issue_comment`).
4. **Brief the QA agent** - Read `references/official_qa_brief.md`. Follow `orchestrator` to start one fresh-context subagent with that brief, the worktree path, the head commit, the saved paths, the `guides.qa` path (or `none`) and an output path in the temporary folder.
5. **Check the result** - Read the subagent's JSON output. Remove the worktree of step 3. Check that `commit` equals `headRefOid` and that `gh pr view <pr> --json headRefOid` still gives it. If the head moved, post nothing, say so, and go to step 7. Check that each check records the command or action and what was observed. A check without them makes the result `fail`.
6. **Post the result** - Write the comment below to a temporary file outside the repository. Check that `headRefOid` still matches, then post it with `gh pr comment <pr> --body-file <file>`.
7. **Report** - Add the report from the Output section of this file. Go to SKILL.md step 6.

Official QA PR comment:
```
<review.prefix> [qa] <pass|fail>
Commit: <full 40-char headRefOid>
Date: <ISO date>

### Checks
- <command or action> -> <what you saw>
```

## Rules

1. A check passes only on the real surface. A clean build and green tests are not a pass for behaviour that a user, API client or operator sees.
2. The run is a pass only when every check passed. A check that was skipped or could not run makes the run a fail.
3. Write what was seen, not what was expected. On a fail, write enough for `produce` to reproduce it.
4. Put nothing from this session in the brief: no summary, plan or opinion about the change. Give only the paths and SHAs that the brief asks for.
5. Do not change code, and never delete an older Official QA comment. Describe screens in words.
6. Write each assumption, such as how the app was started without a QA guide, under `## Assumptions` directly below `### Checks`.

## Output

- One PR comment that starts with `<review.prefix> [qa] pass` or `<review.prefix> [qa] fail` and has the `Commit:` line of the head, or nothing when the head moved or could not be checked out.
- A report: the result, the checks passed out of the total, the comment link, or why nothing was posted.
