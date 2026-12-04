# Spec: Make a no-ticket fix with `produce`

Task: #277. Story: #267. Epic: #264.
Shared design: `.sdlc/task/264/DESIGN.md` §1 (`playbooks/make_fix.md`, the fix-in-words edit of `produce/SKILL.md`), §2 (step 2 fix in words, row `fix to make`), §6 (ADRs 0056–0058), §7. Hand-off from #278: `open_pr.md` opens a no-ticket PR from the checked-out branch with the work folder `<work.path>/fix/`.

## Data shape
- New target in `produce` step 2: text of two or more words that is no spec path, PR, issue number or key, such as `"fix the typo in the README"`. It has no task. It reads the checked-out branch: its name, its commits ahead of `origin/<default_branch>`, its PRs and the newest run of `<work.path>/fix/self-qa.md`. A `fix/*` branch with an open PR makes that no-ticket PR the target.
- New state row 10 `fix to make` → `make_fix.md`, today `/sdlc:implement-spec "<edit>"`. A fix in words takes row 9 `proven` when the checked-out `fix/*` branch has commits, no PR and a `self-qa.md` pass that counts for its head.
- New playbook `skills/sdlc/produce/playbooks/make_fix.md`, state `fix to make`: changes behaviour? → prepare the branch `fix/<slug>` from `origin/<default_branch>` → make the edit → local review → local QA → proven? → SKILL.md step 6.

## Seam
- `produce/SKILL.md` step 2 names the target, step 3 the state, step 5 reads the playbook. `references/local_review.md` and `references/local_qa.md` already take `-` and `<work.path>/fix/`.
- No test runner (`TESTING.md`). File checks and a desk run hold it.

## Files
- `skills/sdlc/produce/playbooks/make_fix.md` (new).
- `skills/sdlc/produce/SKILL.md` - Args, `argument-hint`, step 2 (fix in words), step 3 (row 10 and the fix paragraph).
- `docs/adr/0056`, `0057` (new). No README change (DESIGN §7).

## Test plan
- AC1 (fix): `produce "<edit>"` names `fix to make`; `make_fix.md` opens no issue, writes no spec, creates `fix/<slug>` from `origin/<default_branch>`, and runs `local_review.md` and `local_qa.md` with `-` and `<work.path>/fix/`.
- AC1 (behaviour): `make_fix.md` step 1 changes nothing and says "the edit needs a task" with the next step `/sdlc:plan-work "<edit>"`; step 3 drops the branch when the edit turns out to change behaviour.
- Create-skill lint on `produce`; every `references/` path in the playbook exists; no frontmatter in the playbook; `rg -- '--auto' skills/sdlc/produce` adds nothing.

## Assumptions
- The branch is `fix/<slug>`. The prefix keeps it apart from a task branch `<task>-*` and lets `produce` find the fix again from the checked-out branch.
- A new fix clears the `self-review.md` and `self-qa.md` of an earlier fix in `<work.path>/fix/`. The folder is shared by every fix (#278).
- The description and triggers of `produce` stay as they are; #272 moves the triggers of `implement-spec`.

## Open questions
- None.
