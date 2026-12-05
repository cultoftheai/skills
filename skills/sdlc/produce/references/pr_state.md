# PR state

Name the state of `<pr>`, the open Code PR of the task. `<spr>` is the open Spec PR of the task, when there is one. A PR of another author is not refused: the person may act on it.

## Read the PR

- The PR: `git fetch origin pull/<pr>/head`, then `gh pr view <pr> --json headRefOid,comments,commits`.
- The reviews with their commit: `gh api repos/{owner}/{repo}/pulls/<pr>/reviews`. The commit of a review is its `commit_id`.
- The threads: list all threads as `## List` of `references/threads.md` says.
- The checks: `gh pr checks <pr> --json name,bucket,link`.
- The gates: as `references/gates.md` says, with `headRefOid` as the head. Check nothing out, and skip line 1 of the `qa` gate.
- A full review is a review whose body starts with `:robot:`, but not with `:robot: [verify]` or `:robot: [spec]`. The finding threads are the threads of each `blocking` or `should-fix` finding of the newest full review, and of each new finding of a `:robot: [verify]` review that is newer than it.
- A fix reply is a thread reply that starts with `:robot: fixed in <sha>`.
- A docs commit is a PR commit with the trailer `SDLC-Docs-Only: true`. A docs-skip comment is a PR comment that starts with `:robot: [docs] none:`.

## States

Take the first row that matches.

| # | State | Matches when | Playbook |
| --- | --- | --- | --- |
| R1 | `threads to answer` | An unresolved thread with `needs_reply` true, on `<pr>` or on `<spr>` | `answer_review.md` on that PR |
| R2 | `not reviewed` | No full review, or a PR commit after the commit of the newest full review is named in no fix reply, is no docs commit, and changes files outside `.sdlc/specs/` | qa `code_review.md` |
| R3 | `finding without thread` | The newest full review, or a newer `:robot: [verify]` review, has a `blocking` or `should-fix` finding only in its body, with no thread | none, next: the person answers the finding on PR #<pr> |
| R4 | `findings open` | A finding thread is not fixed: its newest `[verify]` reply is not `fixed`, or it has none, no fix reply comes after it, and its newest reply is not a `:robot: declined:` or `:robot: follow-up:` reply | `answer_review.md` |
| R5 | `fixes to check` | The newest reply of a finding thread is a fix reply | qa `recheck.md` |
| R6 | `not documented` | The PR has no docs commit and no docs-skip comment | `document.md` |
| R7 | `checks failed` | A check has the bucket `fail` or `cancel`, or the newest comment that starts with `:robot: [qa]` is `:robot: [qa] fail` and its `Commit:` counts for the head by the QA-for-head rule of `references/gates.md` | `repair.md` |
| R8 | `no official QA` | The newest comment that starts with `:robot: [qa]` is not a pass that counts for the head by the same rule, or there is none | qa `official_qa.md` |
| R9 | `checks running` | A check has the bucket `pending` | none, next: wait for the checks, then `/sdlc:produce <pr>` |
| R10 | `spec PR to merge` | `<spr>` is open | `merge.md` on `<spr>` |
| R11 | `waits for approval` | Only the `approval` gate fails | none, next: the person approves PR #<pr>. When a reviewer requested changes, that reviewer approves or the review is dismissed. In a solo repository: `merge.md` |
| R12 | `merge-ready` | All four gates pass | `merge.md` |

- A no-ticket PR skips R6.
- `<spr>` gets only R1 and R10. `merge.md` checks its own gates and runs no QA of the app on it.
- R11 also matches when the `threads` gate fails only on threads that the gh user answered last, on a PR of another author. Then the next step also says that the PR author answers those threads.
- Give the facts that matched with the state: the thread URLs, the commits, the findings, the checks or the gate lines.
