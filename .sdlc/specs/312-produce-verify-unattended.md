# Spec: Move the unattended run of `produce` and `verify` into the skills

Task: #312. Story: #310.
Shared contract: the unattended contract of story #310 (`references/unattended.md` shape, `--until`, ADRs 98 and 99). Written against `main` at f32830e.

## Data shape
- `produce/references/unattended.md` and `verify/references/unattended.md`, each with the headings `# Unattended`, `## Run`, `## Answers`, `## Hard stops`, `## Parallel`, `## Report`, in that order.
- `produce` run: the loop of `sdlc/autonomous` SKILL.md steps 1 to 10 and `step_brief.md`. A `produce` playbook runs as `/sdlc:produce <ptarget>`, a verify row as `/sdlc:verify <pr>`, each in one fresh subagent. At `spec PR to merge`, `waits for approval` and `merge-ready`, a `/sdlc:verify <pr>` subagent runs until it names `all checked`, in place of a read of the `verify` check table. `story with tasks` starts one loop per open task whose blockers are closed. Guards: state mismatch, no progress, `review.max_rounds` fix and repair rounds.
- `until` of `produce`: a state of its SKILL.md step 3 or `references/pr_state.md`. The run stops before the playbook of that state, and also at a state later in the flow order.
- `until` of `verify`: a check of its `references/checks.md`. The run stops before that check runs.
- `verify` run: one check per subagent, `/sdlc:verify <target>`, until `all checked`. A check with result `fail` stops with the next step `/sdlc:produce <target>`.
- The answers table of `sdlc/autonomous/references/unattended.md` moves as `## Answers` of `produce`. `verify` has only the last row.

## Seam
- New files only. `produce` and `verify` SKILL.md and their playbooks stay as they are. `sdlc/autonomous`, README, TESTING.md and the skill links move with the activator task #313.

## Files
- `skills/sdlc/produce/references/unattended.md`, `skills/sdlc/verify/references/unattended.md` - new.
- `docs/adr/0098`, `docs/adr/0099`.

## Test plan
- AC1: `produce/references/unattended.md` `## Run` holds the verify subagent, the task loop, `review.max_rounds`, "no progress" and "state mismatch"; `## Answers` holds each row of today; `## Hard stops` ends at merge-ready.
- AC2: desk run of `--until "spec ready"` on a task in `no spec`: `write_spec.md` runs, the next read names `spec ready`, the run stops before `implement_spec.md`.
- AC3: `verify/references/unattended.md` loops one check per subagent to `all checked` and stops a `fail` with `/sdlc:produce <target>`.
- AC4: `rg -n '\.\./' skills/sdlc/*/references/unattended.md` finds nothing; `git diff origin/main -- skills/sdlc/*/SKILL.md skills/sdlc/*/playbooks` is empty.
- Lint of `create-skill` on both skills, every named path exists, `claude plugin validate skills/sdlc`.

## Assumptions
- `sdlc/autonomous` stays until #313 deletes it, so both run for one merge.
- A `--local` target of `verify` is a hard stop: its findings go to a caller, and an unattended run has none.

## Open questions
- None.
