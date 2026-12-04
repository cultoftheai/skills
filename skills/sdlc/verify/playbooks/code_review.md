# Code review

State: `code review`, or `local review` with `--local`. Input: a Code PR, or with `--local` a task number or `-` for a no-ticket fix, and the head commit from SKILL.md step 3. It reviews the code diff from a fresh context with one reviewer per axis, posts one comment review on a PR, and reports the findings by severity. It advises only.

## Steps

1. **Read settings** - Read `default_branch`, `work.path` (fallback `.sdlc/work`), `task.path`, `guides.code_review` and `review.prefix` (default `:robot:`). With `--local`, the local folder is `<work.path>/<task>/`, or `<work.path>/fix/` for `-`.
2. **Collect inputs** - Make a temporary folder outside the repository. On a PR, save the diff from `gh pr diff <pr>` and the body of the issue that the PR closes, and note the head SHA. With `--local`, run `git fetch origin <default_branch>`, and save the diff from `git diff origin/<default_branch>...HEAD -- . ':!<work.path>'` (also excluding `':!<task.path>'` when set) and the head SHA from `git rev-parse HEAD`; the issue is the task. Take the guide path from `guides.code_review`. Name the axes that start: `criteria` only when the change has a task (the PR closes an issue, or the local target is not `-`); `guide` only when `guides.code_review` is not null; `consistency` always.
3. **Brief reviewers** - Read `references/reviewer_brief.md`. For each axis that starts, read its axis part, `playbooks/code_review/<axis>.md`, and build one brief with its own findings path in the temporary folder. Give the issue path only to `criteria` and the guide path only to `guide`; the others get `none`. Follow `orchestrator` to start one reviewer per axis with a fresh context, all in one message. The reviewers only read the repository, so they need no worktree.
4. **Verify findings** - Read each findings file. Take the criteria results from the `criteria` reviewer. Check that each cited file, line and criterion exists. Drop a finding only when its citation does not exist, and say so in the report.
5. **Post review** - With `--local`, skip this step. On a PR, post one review with `gh api repos/{owner}/{repo}/pulls/<pr>/reviews --input <file>`. Set `event` to `COMMENT` and `commit_id` to the head SHA. Put each finding with a line in the diff as an inline comment. Put the other findings, the criteria table and each axis that did not start in the review body. Start each comment and the body with `review.prefix`. Put the axis and the severity of each finding after the prefix, for example `:robot: [consistency] should-fix:`.
6. **Report** - Add the report from the Output section of this file, with the result: `pass` when no finding is left, `fail` when one is. Go to SKILL.md step 6.

## Rules

1. Put nothing from this session in the brief: no summary, plan, reasoning or opinion about the change. Give only the paths and SHAs that the brief asks for.
2. Do not drop or soften a finding because you disagree with it. A person decides.
3. Start every axis that has something to check. Do not start an axis with nothing to check.
4. Advise only. Never approve, request changes, merge, commit, push, open an issue, resolve a review thread, edit the code or write a file in the repository.

## Output

- On a PR: one review of type comment, with the findings as inline comments.
- A report: the findings by severity, blocking first, each with its axis, location and evidence, and the result of each acceptance criterion. Name each axis that did not start and why: `criteria` with no task, `guide` with no code review guide. Give the review link on a PR. With `--local`, give the path of each findings file instead, for the caller.
