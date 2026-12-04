# Spec: Build and prove a task from its ready spec with `produce`

Task: #275. Story: #267. Epic: #264.
Shared design: `.sdlc/task/264/DESIGN.md` §0, §1, §2 (row 7 `spec ready`), §3 (local review through `verify --local`), §6, §7. Written on `main` at 0645f99, where `produce` names `spec ready` and runs `playbooks/implement_spec.md` once the file exists.

## Data shape
- New playbook `skills/sdlc/produce/playbooks/implement_spec.md`, state `spec ready`. Steps, moved from `implement-spec` steps 2–9: prepare the branch → name the data shape → build one unit → covered by the spec? → units left? → local review → local QA → proven? → go to SKILL.md step 6.
- Branch: switch to `<task>-*` or create `<task>-<slug>` from `origin/<default_branch>`. A ready open Spec PR, or a spec delivered direct on `spec/<task>-*`, is merged into it with `git merge --no-edit`. No flag.
- `references/local_review.md`: copy of `implement-spec`'s without step 1 "Settled?" and the settle paragraph. The review subagent runs `/sdlc:verify <ref> --local` when `../verify/playbooks/code_review.md` exists (`recheck.md` for the verify of fixes), else `review <ref> --local` (`--verify`).
- `references/local_qa.md`: the Local self-QA mode of `qa` (steps 2–5, rules) and the `self-qa.md` run format.
- Proven: `self-review.md` is `passed` and its Verified commit (or Reviewed when Verified is `no`) is HEAD, and the newest `self-qa.md` run is a pass whose Commit is HEAD.

## Seam
- `produce` SKILL.md step 5 reads the playbook; step 4 switches the row on when the file exists (ADR 46). SKILL.md is not changed.
- No test runner (`TESTING.md`). File checks and a desk run hold it.

## Files
- `skills/sdlc/produce/playbooks/implement_spec.md`, `references/local_review.md`, `references/local_qa.md` (new).
- `docs/adr/0050`–`0052` (new). No README change (DESIGN §7).

## Test plan
- AC1: playbook step 1 creates `<task>-<slug>` from `origin/<default_branch>`; no flag is named anywhere in the playbook.
- AC2: step 2 shows the data shape and waits for a yes; step 3 builds one unit per test plan item, test first, commits only on a passing check.
- AC3: step 4 stops and names an uncovered decision; Rule 1.
- AC4: steps 6–7 run `local_review.md` then `local_qa.md`; `local_review.md` asks `fix`/`skip` per row or the recommendations, and verifies each fix.
- AC5: a local QA fix goes back to step 6; step 8 calls the task proven only when review and QA pass for the same HEAD.
- AC6: step 1 merges the open Spec PR head; the report says to merge it before the Code PR.
- AC7: Rule 3; both references write only to the uncommitted work folder.
- AC8: the Output section lists commits, checks, findings with decision and result, QA result and stops, also when the app cannot run.
- Every `references/` path named exists; no frontmatter in the playbook; `claude plugin validate skills/sdlc`; `rg -- '--auto' skills/sdlc/produce` finds nothing.

## Assumptions
- A hand-written spec path is committed first by #286; this playbook builds from the spec as it finds it.
- The dependencies `root-cause`, `orchestrator`, `review` and `verify` are named in the playbook with their fallback, so `produce/SKILL.md` stays as #273 left it.

## Open questions
- None.
