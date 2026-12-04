# Spec: Document a Code PR with `produce`

Task: #280. Story: #268. Epic: #264.
Shared design: `.sdlc/task/264/DESIGN.md` §1 (`playbooks/document.md`), §2 R6 `not documented`, §6 (ADRs 0065–0067), §8 item 4. The file arriving switches R6 on (ADR 46); the state tables do not change.

## Data shape
- Input: the open Code PR `<pr>` of the task, its `headRefName` and `headRefOid`, as `references/pr_state.md` read them. R6 matched: `docs.before_merge` is true, no docs commit, no docs-skip comment.
- Output, one of:
  - One commit on the PR branch with the changed docs and ADRs, the spec differences in its body and the trailer `SDLC-Docs-Only: true`, pushed to `origin <headRefName>`.
  - One PR comment `<prefix> [docs] none: <reason>` and no commit (the docs-skip comment of ADR 48).
  - A stop with the cause, and no commit and no comment.

## Seam
- `produce/SKILL.md` step 5 reads `playbooks/document.md` in the state `not documented`. Its steps are `document` steps 2 to 7. The PR head is read from the fetched PR; the spec and QA evidence are read where `produce` finds them.
- No test runner (`TESTING.md`). File checks and a desk run on this repo hold it.

## Files
- `skills/sdlc/produce/playbooks/document.md` (new) - load context, find the worktree, worth documenting?, compare with spec, edit docs, write ADRs, commit and push or comment.
- `docs/adr/0065`, `0066`, `0067` (new).

## Test plan
- AC1: a desk run of the playbook on an open Code PR of this repo: the docs and ADR edits go into one commit with the trailer, pushed to the PR branch; on a PR with nothing worth documenting, no commit, one `[docs] none:` comment with the reason, and `references/pr_state.md` R6 then no longer matches.
- Create-skill lint on `produce`; every `references/` and `assets/` path in the playbook exists; the playbook has no frontmatter; `rg -- '--auto' skills/sdlc/produce` finds nothing.

## Assumptions
- The commit is made in the worktree of the PR branch when it is clean and at the PR head, else in a temporary detached worktree at the head, pushed with `git push origin HEAD:<headRefName>`. A worktree that is dirty or not at the head stops the run.
- When steps 5 and 6 change no file, the playbook also writes the docs-skip comment, with that reason.
- The spec comes from `<specs.path>/<task>-*.md` at the PR head or on `origin/<default_branch>`, the legacy `SPEC.md` or the `## SPEC.md` comment. The QA facts come from the newest `[qa]` PR comment, else the newest `self-qa.md` run, else from the diff alone.

## Open questions
- None.
