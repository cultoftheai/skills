# Checks

Read which checks the head commit of the target has, and name the check to run now. `<prefix>` is `review.prefix`.

## Read the head

- A spec path: the head is `git rev-parse HEAD`, or the head of the branch where SKILL.md step 2 found the spec. A spec path keeps no record of a check, so the spec check always runs.
- A PR: run `git fetch origin pull/<pr>/head`. The head is `headRefOid`. Read the reviews with their commits: `gh api --paginate repos/{owner}/{repo}/pulls/<pr>/reviews --jq '[.[] | {html_url, body, commit_id, submitted_at}]'`. Read the comments with `gh pr view <pr> --json comments`. List all threads with the List command of `threads.md`, without the `select(.isResolved | not)` filter.
- A local target: the head is `git rev-parse HEAD`. Read `<folder>/self-review.md` when it exists.

## Terms

- A full review is a review whose body starts with `<prefix>`, but not with `<prefix> [verify]` or `<prefix> [spec]`. The commit of a review is its `commit_id`.
- A fix reply is a thread reply that starts with `<prefix> fixed in <sha>`.
- The commits after a review are `git rev-list <commit_id>..<head>`.
- A docs or spec commit carries the trailer `SDLC-Docs-Only: true` in any case (`git log -1 --format='%(trailers:key=SDLC-Docs-Only,valueonly)' <sha>`), or changes only files under `<specs.path>/` (`git diff --name-only <sha>^1 <sha>`).
- The newest full review counts for the head when each commit after it is named in a fix reply or is a docs or spec commit. With no commit after it, it counts.
- An Official QA result is the newest comment that starts with `<prefix> [qa]`. Its result is the first word after `<prefix> [qa]`, and its commit is the value of its `Commit:` line. It counts for the head when its commit is the head, or when `git merge-base --is-ancestor <commit> <head>` succeeds and each commit in `git rev-list <commit>..<head>` touches only files under `<work.path>/` or `<specs.path>/`, or carries the trailer `SDLC-Docs-Only: true` or `SDLC-Spec-Archive: true` in any case.

## Checks of a target

Name these checks in SKILL.md step 3, each `done` or `missing`:

- A spec path: `spec review`, always `missing`.
- A Spec PR: `spec review`, done when a review that starts with `<prefix> [spec]` has the head as its commit.
- A Code PR: `code review` (the newest full review counts for the head), `fix check` (only when a fix reply exists; done when a review that starts with `<prefix> [verify]` has the head as its commit) and `official QA` (an Official QA result, pass or fail, counts for the head).
- A local target: `local review` (`self-review.md` exists and its `Reviewed` commit is the head) and `local fix check` (only when a `fix` row exists; done when no `fix` row has a Fix SHA and an empty Verify).

Leave out each check that `review.checks` turns off. Without `spec`, a Spec PR, or an issue that step 2 reads as its spec, has no check. Without `code`, a Code PR has only `official QA`, and a local target has no check. A `.md` path typed as the target always has `spec review`.

## Check to run

Take the first row that matches and that `review.checks` does not turn off. A Spec PR only gets V1 or V7.

| # | Check | Matches when | Playbook | Interim command |
| --- | --- | --- | --- | --- |
| V1 | `spec review` | A spec path, or a Spec PR with no review that starts with `<prefix> [spec]` and has the head as its commit | `spec.md` | `/sdlc:review <target>` |
| V2 | `fix check` | A Code PR where a commit after the newest full review is named in a fix reply, each commit after it is named in a fix reply or is a docs or spec commit, and no review that starts with `<prefix> [verify]` has the head as its commit | `recheck.md` | `/sdlc:review <pr> --verify` |
| V3 | `code review` | A Code PR with no full review, or a newest full review that does not count for the head | `code_review.md` | `/sdlc:review <pr> --level ultra` |
| V4 | `official QA` | A Code PR with no Official QA result that counts for the head | `official_qa.md` | `/sdlc:qa <pr>` |
| V5 | `local fix check` | A local target, and `self-review.md` has a `fix` row with a Fix SHA and an empty Verify | `recheck.md` with `--local` | `/sdlc:review <task> --local --verify` |
| V6 | `local review` | Any other local target | `code_review.md` with `--local` | `/sdlc:review <task> --local` |
| V7 | `all checked` | None of these | none | none |

- Without `spec` in `review.checks`, skip V1, except on a `.md` path typed as the target.
- Without `code` in `review.checks`, skip V2, V3, V5 and V6. V4 always stays.
