# Spec: Merge an approved PR with `produce`

Task: #281. Story: #268. Epic: #264.
Shared design: `.sdlc/task/264/DESIGN.md` §1 (`playbooks/merge.md`, `references/after_merge.md`, `references/harness.md`), §2 rows R10, R11, R12 and the last rows of `spec in review`, §6 (ADRs 0068–0070), §8 item 6. The file arriving switches those rows on (ADR 46); the state tables do not change.

## Data shape
- Input: the open PR `<pr>` of the row: the Code PR of the task in `merge-ready` or `waits for approval` (solo repository), or its open Spec PR in `spec PR to merge` or `spec in review` with `specs.build_after` `merge`.
- Settings read by the playbook: `specs.on_ship` (fallback `archive`) and `task.keep` (fallback `true`). The rest comes from SKILL.md step 1.
- Output, one of:
  - The PR merged at the head the gates checked, the cleanup PR `sdlc/<issue>-cleanup` that `specs.on_ship` and `task.keep` ask for, the remote branch, the local branch and its worktree deleted.
  - Nothing merged, and the failed gates with who can clear each. In a solo repository, at most one `<prefix> [approval] approved in chat by @<author>` comment after a yes in chat.

## Seam
- `produce/SKILL.md` step 5 reads `playbooks/merge.md`. Its steps are `merge-pr` steps 2 to 5. The gates are `references/gates.md` (ADR 49), run on a checkout of the head.
- No test runner (`TESTING.md`). File checks and a desk run on this repo hold it.

## Files
- `skills/sdlc/produce/playbooks/merge.md` (new) - load context, check out the head, run gates, gates pass?, merge confirmed?, merge and clean up, finish.
- `skills/sdlc/produce/references/after_merge.md`, `references/harness.md` (new) - copies of the `merge-pr` ones.
- `docs/adr/0068`, `0069` (new).

## Test plan
- AC1: desk run of the playbook on an open PR of this repo: four gate lines and the method shown; only the typed `merge` runs `gh pr merge --match-head-commit`.
- AC2: desk run on a PR with no approval: `approval: fail` named, nothing merged; the solo branch asks in chat and posts one approval comment; the playbook has no flag.
- AC3: `references/after_merge.md` is the `merge-pr` copy; step 6 deletes the remote branch, the local branch and its worktree.
- AC4: the `qa` gate passes a spec-only PR with no app QA; `references/pr_state.md` gives the Spec PR only R1 and R10, so `document.md` never runs on it.
- Create-skill lint on `produce`; every `references/` and `assets/` path in the playbook exists; no frontmatter; `rg -- '--auto' skills/sdlc/produce` adds nothing.

## Assumptions
- The gates run in the worktree of the PR branch, fast-forwarded to the head, else in a temporary detached worktree at the head. Local commits that are not pushed then fail the `qa` gate before the worktree is removed.
- A branch checked out in the main worktree is switched to `<default_branch>` before the local branch is deleted.
- A worktree with uncommitted changes is not force-removed; the report gives its path. A local branch ahead of the PR head is kept.

## Open questions
- None.
