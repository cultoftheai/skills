# Spec: Write the spec of a task with `produce`

Task: #266. Story: #266 (no tasks). Epic: #264.
Shared design: `.sdlc/task/264/DESIGN.md` §0, §1, §2 (row 5 `no spec`, interim rule), §6, §7. Built on `produce` of #273 (`0645f99`).

## Data shape
- New playbook `produce/playbooks/write_spec.md`, state `no spec`. Its input: the task, its issue and parent story, and the settings SKILL.md step 1 read.
- Steps, copied from `to-spec` steps 3 to 8: 1 Load the spec settings (`spec.review` fallback `manual`, `templates.spec`, `guides.development`) → 2 Create the branch → 3 Read the code → 4 Write the spec → 5 Approved? → 6 Deliver the spec → go to SKILL.md step 6.
- No new settings key. `specs.delivery`, `spec.storage` and `spec.review` keep their meaning. The approval rule stays as ADR 29.
- The file arriving switches row 5 on (ADR 46). `produce/SKILL.md` does not change.

## Seam
- `produce` step 4 runs `playbooks/write_spec.md` when it exists. Row 5 already matches only with no merged, direct-delivered or open-PR spec, so the playbook never writes a second spec.
- No test runner (`TESTING.md`). File checks and a desk run on a task of this repo hold it.

## Files
- `skills/sdlc/produce/playbooks/write_spec.md` (new).
- `skills/sdlc/produce/references/spec.md`, `references/spec_delivery.md`, `assets/templates/spec.md` (new, copies of `to-spec`'s `spec.md`, `delivery.md` and template).
- `docs/adr/0038` (new): the playbook reads its own settings and names `research` itself.

## Test plan
- AC1: `/sdlc:produce 266` before this PR names `no spec`; with the file, step 4 runs `write_spec.md`, no other skill or flag.
- AC2: `references/spec.md`: one flat file `<specs.path>/<task>-<slug>.md`, about 40 lines, links issue and story.
- AC3: playbook step 4: `templates.spec`, else `assets/templates/spec.md`, said in the report.
- AC4: playbook step 3: `research` or the primary source, linked in the spec.
- AC5: `references/spec.md` hard stop; playbook step 4 writes nothing and goes to SKILL.md step 6.
- AC6: playbook step 5: no approval only with `spec.review` and `specs.delivery` both `pr`; a change gives a new draft.
- AC7, AC8: playbook step 6 and `references/spec_delivery.md`.
- AC9: SKILL.md row 5 conditions; the playbook runs only from row 5.
- AC10: playbook `## Output`.
- Create-skill lint on `produce`; every path the playbook names exists; no frontmatter; `claude plugin validate skills/sdlc`; `rg -- '--auto' skills/sdlc/produce` finds nothing.

## Assumptions
- `research` is named in the playbook as optional, not under `## Dependencies` of `produce/SKILL.md`, which #266 does not own (DESIGN §1).
- The playbook reads `spec.review`, `templates.spec` and `guides.development` itself, so SKILL.md step 1 stays as #273 left it.
- `spec.review` falls back to `manual`, the safe side: the person sees the spec.

## Open questions
- None.
