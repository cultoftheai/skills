# 22. Review playbooks read references and assets from the review skill

## Status

Accepted

## Context

ADR 0013 kept the briefs in `skills/sdlc/review/references/`, defined `<skill-dir>` in step 4, and kept paths other than `references/` relative to the repository root. The `code` playbook read `<skill-dir>/../handle-review/references/threads.md`. The `feedback` playbook also reads a template from `assets/`.

## Decision

`threads.md`, `standalone.md`, `auto_mode.md` and `review_format.md` moved unchanged to `skills/sdlc/review/references/`, and the review template to `skills/sdlc/review/assets/templates/review.md`. Step 4 of `review` says that a `references/` or `assets/` path in a playbook is relative to the directory of SKILL.md, and names each file that each playbook reads. `<skill-dir>` is gone.

## Rejected alternatives

- Inline the references in `feedback.md`. That changes the moved text and puts the thread queries, which `code` also reads, in one playbook.
- Keep `<skill-dir>`. No playbook reads a file outside the review skill now.

## Consequences

- This amends the path rule of ADR 0013.
- `setup` still offers the review template, as it copies `assets/templates/` of every skill.
