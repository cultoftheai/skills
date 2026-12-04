# Spec: Open the PR of a proven branch with `produce`

Task: #278. Story: #268. Epic: #264.
Shared design: `.sdlc/task/264/DESIGN.md` §1 (`playbooks/open_pr.md`, `assets/pr_body.md`), §2 row 9 `proven`, §6 (ADRs 0059–0061), §7. The file arriving switches row 9 on (ADR 46); the state table does not change.

## Data shape
- Input: the task (or none for a no-ticket fix), the task branch, its head and its work folder, as step 2 of `produce` read them with `references/evidence.md`.
- Output: one open Code PR from the task branch to `<default_branch>` and its link, or a stop with the cause and no PR.
- PR body: `assets/pr_body.md`, a copy of `open-pr`'s (Goal, Spec, Visual, Evidence, Risk, Assumptions, `Closes #<task>`).

## Seam
- `produce/SKILL.md` step 5 reads `playbooks/open_pr.md` when the state is `proven`. The steps are `open-pr` steps 2 to 6, with the task branch named instead of the checked-out HEAD.
- No test runner (`TESTING.md`). File checks and a desk run on this repo hold it.

## Files
- `skills/sdlc/produce/playbooks/open_pr.md` (new) - load context, work files committed?, evidence for head?, write body, open PR.
- `skills/sdlc/produce/assets/pr_body.md` (new) - copy of `skills/sdlc/open-pr/assets/pr_body.md`.
- `docs/adr/0059`, `0060` (new).

## Test plan
- AC1: a desk run of the playbook on a proven task branch: it pushes the branch, opens one PR whose body has the goal, the spec line, the evidence of the newest `self-qa.md` run, the risk and `Closes #<task>`, and gives the link. With no task, the body has no `Closes` line.
- AC2: a branch with a committed file under `<work.path>/` stops at step 2: no push, no PR, "remove them from git".
- Create-skill lint on `produce`; every `references/` and `assets/` path in the playbook exists; the playbook has no frontmatter; `rg -- '--auto' skills/sdlc/produce` finds nothing.

## Assumptions
- The playbook pushes and opens the PR from the task branch by name (`git push -u origin <branch>`, `gh pr create --head <branch>`), so it works from any worktree.
- The playbook checks the evidence for the head again. A no-ticket fix reaches it with no state check, and the check is cheap.
- The `Local review: ran before QA.` line is kept only when the `Reviewed` commit counts for the head (`references/evidence.md`). `open-pr` accepts any ancestor of HEAD; the stricter rule is the one `produce` uses for its states.
- A branch only on `origin` is not pushed again, and `git status` is skipped (no worktree).
- `gh pr create` gets `--title`, so it runs without a terminal.
- A no-ticket fix uses the branch it is on and the work folder `<work.path>/fix/`, as `open-pr` does. #277 decides how a fix reaches this playbook.

## Open questions
- None.
