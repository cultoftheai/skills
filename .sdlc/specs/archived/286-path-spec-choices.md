# Spec: Follow the spec choices of the path in `produce` and `verify`

Task: #286. Story: #270. Epic: #264.
Settings contract: §4 of `.sdlc/task/264/DESIGN.md`. #285 writes `specs.delivery`, `specs.build_after` and `specs.author`; this task reads them. #287 reads `review.checks` and `docs.before_merge`.

## Data shape
- `produce` reads `specs.author` (`produce` or `person`, fallback `produce`). It already reads `specs.delivery` and `specs.build_after`.
- `verify` reads `specs.delivery` (fallback `pr`).
- With `specs.delivery` `direct`: `produce` and `verify` keep no Spec PR of the task, and a Spec PR as the target is an invalid target. So no Spec PR state (row 6, R1 on `<spr>`, R10) and no V1 on a PR is ever named.
- With `specs.build_after` `merge`: an open Spec PR is never ready (already in step 3), so row 6 `spec in review` builds nothing. The report says that the build waits for the merge of Spec PR #<spr>.
- With `specs.author` `person`: row 5 `no spec` runs no playbook. Next: write `<specs.path>/<task>-<slug>.md`, then `/sdlc:produce <specs.path>/<task>-<slug>.md`.
- On a spec path target, `implement_spec.md` step 1 commits the spec file alone on the task branch before any unit (DESIGN §8.13).

## Seam
- `produce/SKILL.md` steps 1 to 3, `verify/SKILL.md` steps 1 and 2. The states and checks keep their order; only their inputs change.
- `evidence.md` counts a commit that changes only `<specs.path>/` as no code commit, so the spec commit keeps the task in `spec ready` until the first unit.
- The repo has no test runner (`TESTING.md`). File checks and desk runs on issues of this repo hold it.

## Files
- `skills/sdlc/produce/SKILL.md` - `specs.author`, no Spec PR with `direct`, row 5 with `person`, the wait-for-merge line.
- `skills/sdlc/produce/playbooks/implement_spec.md` - commit a hand-written spec first.
- `skills/sdlc/verify/SKILL.md` - `specs.delivery` and `specs.author`, no Spec PR with `direct`, a spec found on `spec/<n>-*` or `<n>-*`.
- `skills/sdlc/verify/references/checks.md`, `skills/sdlc/verify/playbooks/spec.md` - a spec found on a branch is read at that branch head.
- `docs/adr/0083-*.md`, `docs/adr/0084-*.md` - the decisions.

## Test plan
- Desk run with `specs.delivery: direct`: `produce` on a task with an open Spec PR names no `spec in review` and no Spec PR command; `produce <spr>` and `verify <spr>` are invalid targets; `verify <issue>` takes the spec, also one on `spec/<n>-*`, not the Spec PR (AC1).
- Desk run with `specs.build_after: merge`: `produce` on a task with an open, reviewed Spec PR names `spec in review`, runs no `implement_spec.md`, and names the merge of the Spec PR (or its approval first) as the next step (AC2).
- Desk run with `specs.author: person`: `produce` on a task with no spec writes no file and names the spec path, with its slug from the issue title, and `/sdlc:produce <spec-path>`; that run is `spec ready` and `implement_spec.md` commits the spec first (AC3).
- Desk run with `specs.author: person` after that commit: `produce <task>` reads the hand-written spec on the task branch, so it names `spec ready`, `built` or `proven`, never `no spec`; `verify <task>` takes that spec at the branch head (AC3).
- Create-skill lint holds on `produce` and `verify`; each `references/` and `assets/` path in the changed files exists.

## Assumptions
- A Spec PR as the target with `direct` is an invalid target, in both skills. Rejected: read it as the spec file it adds.
- The approval row of `spec in review` stays before the merge row: `merge.md` needs the approval. The next step then names the approval and the merge after it.

## Open questions
- None.
