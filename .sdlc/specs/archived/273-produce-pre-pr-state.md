# Spec: Name the state of a task or spec before its PR with `produce`

Task: #273. Story: #265. Epic: #264.
Shared design: `.sdlc/task/264/DESIGN.md` §1, §2 (pre-PR states, interim rule), §6, §7. No playbook exists yet, so every state gives the skill of today.

## Data shape
- New skill `skills/sdlc/produce`, arg `<task|spec-path|pr>`, flow as `plan-work`: 1 Load settings → 2 Read the target → 3 Name the state → 4 Anything to run? → 5 Run the playbook → 6 Report.
- Target: a `.md` path (task = leading `<n>-`), a PR (Spec PR → `Spec for #<n>`; Code PR → its one closing issue; none → no-ticket PR; more → invalid), another number or key (an issue), else invalid.
- States, first match: `not planned`, `story with tasks`, `done`, `PR open`, `no spec`, `spec in review` (five sub-steps), `spec ready`, `built`, `proven`. Each has a playbook file name and a today command.
- Interim rule: a playbook runs only when `playbooks/<file>` exists; a verify step names `/sdlc:verify` only when `../verify/playbooks/<file>` exists. Else the today command, and nothing changes.
- Read keys: `specs.delivery` (`pr`), `specs.build_after` (`review`), `review.checks` (`["spec","code"]`), with defaults as DESIGN §4.

## Seam
- `produce/SKILL.md` with `references/tracker_*.md` (copies of `to-spec`'s), `references/threads.md` (copy of `review`'s), `references/evidence.md` (task branch, code commit, work folder, the counts-for-head rule of `open-pr` step 3).
- No test runner (`TESTING.md`). File checks and desk runs on issues of this repo hold it.

## Files
- `skills/sdlc/produce/SKILL.md`, `references/{tracker_github,tracker_jira,tracker_linear,threads,evidence}.md` (new).
- `docs/adr/0044`–`0046` (new): shape A, state never stored, interim rule.
- `README.md`: Plugins row, `produce` row, section "Delivering with `produce`".

## Test plan
- AC1: a desk run on #273 (issue), on this spec path and on a PR names one state and one next step before any change (step 3, Rule 1).
- AC2: the table gives `no spec`, `spec in review`, `spec ready`, `built`, `proven` distinct conditions.
- AC3: an epic (#264) gives `not planned`; a story with tasks (#265) gives `story with tasks`; a closed task gives `done` with no next step.
- AC4: each next step is a filled command or a person step (step 4, Rule 4).
- AC5: with no `playbooks/` folder, every state gives its today command and changes nothing (step 4).
- AC6: Rule 2. AC7: Rule 3; nothing is stored. AC8: step 1 and step 2 name no state.
- Create-skill lint on `produce`; every `references/` path exists; `claude plugin validate skills/sdlc`; `rg -- '--auto' skills/sdlc/produce` finds nothing.

## Assumptions
- A closed issue is `done`, also when plan-work names it `closed`: row 1 leaves `closed` out, as AC3 asks.
- The `PR open` row stands until #274 adds `references/pr_state.md`; the lint forbids naming a missing reference.
- `threads.md` is an exact copy of `review`'s, so #274 adds the same file with no conflict.
- A code commit changes a file outside `<specs.path>/`, so a Spec PR merged in by `--spec-pr` is not `built`.
- An open finding on a Spec PR gives `/sdlc:review <spr> --playbook feedback` when it has a thread, else the person answers it; today's `autonomous` does not answer a spec finding. DESIGN §2 row 6 names `autonomous`.
- A spec path that does not exist is an invalid target.
- An open finding on a Spec PR gives `/sdlc:review <spr> --playbook feedback` when it has a thread, else the person answers it on the Spec PR. Today's `autonomous` does not answer a spec finding, so this differs from DESIGN §2 row 6.
- A spec path that does not exist is an invalid target.
- A no-ticket PR: open → `PR open`, merged → `done`, closed → invalid target.

## Open questions
- None.