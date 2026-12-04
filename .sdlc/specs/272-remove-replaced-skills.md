# Spec: Remove the skills that `produce` and `verify` replace

Story: #272. Epic: #264. No tasks: one PR.
Shared design: `.sdlc/task/264/DESIGN.md` §0, §1 (#272), §6, §7. Written on `main` at ee93876, where every playbook of `produce` and `verify` exists.

## Data shape
- Seven skill folders go: `skills/sdlc/{to-spec,implement-spec,open-pr,document,merge-pr,review,qa}/`, and their links in `.claude/skills/` and `.agents/skills/`.
- Triggers move into the descriptions: to-spec, implement-spec, open-pr, document, merge-pr and the thread phrases of `review` go to `produce`; the check phrases of `review` and `qa` go to `verify`.
- `produce`: no Today column, no interim rule in step 4, `references/pr_state.md` and `references/local_review.md` name only `verify`. New Dependencies: `verify`, `orchestrator`, `root-cause`, `research`.
- `verify`: no Interim command column in `references/checks.md`, no interim branch in step 4.
- Every pointer to the seven in `plan-work`, `setup`, `misc` skills and `TESTING.md` names `produce` or `verify`.

## Seam
- `setup` step 7 copies `<skill>/assets/templates/` of each skill. `produce/assets/templates/` already holds `spec.md` and `review.md`, the same files as the old copies, so the offer stays whole.
- `autonomous` waits for #289; its pointers are fixed after a rebase on it.
- No test runner (`TESTING.md`). File checks and `rg` hold it.

## Files
- Deleted: the seven folders and 14 links.
- `skills/sdlc/produce/SKILL.md`, `references/pr_state.md`, `references/local_review.md`; `skills/sdlc/verify/SKILL.md`, `references/checks.md`.
- `skills/sdlc/plan-work/SKILL.md`, `playbooks/split_story_into_tasks.md`; `skills/sdlc/setup/references/guides.md`; `skills/misc/research/SKILL.md`; `TESTING.md`.
- `README.md` (DESIGN §7: Plugins row, How we use it, Skill order, skill rows, `review` section, Renamed skills, flag forms).
- `docs/adr/0041`, `0042` (new).

## Test plan
- AC1: the seven folders and links are gone; `claude plugin validate skills/sdlc` passes.
- AC2: the `produce` description holds "spec this task", "implement the spec", "open the PR", "document this task", "merge the PR".
- AC3: the `verify` description holds "review this PR", "verify this spec", "QA the PR"; `produce` holds "address PR comments".
- AC4: `rg` for the seven names as skills in `skills/` (outside `autonomous` until #289) and guide files finds none.
- AC5: each playbook named in `produce` and `verify` exists; `setup` still finds `spec.md`, `review.md` under `produce/assets/templates/`.
- AC6–AC8: README tables, diagram, renamed-skills and flag-form tables as the story says.

## Assumptions
- Unarchived specs of #264 tasks and `.sdlc/task/*` records keep the old names; the cleanup PR archives them.
- `answer_review.md` already names the person step for a finding with no thread, so that row loses its old command only.

## Open questions
- None.
