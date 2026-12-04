# Write the spec

State: `no spec`. The input is an open task, or a story with no tasks, that has no merged spec, no spec delivered direct and no open Spec PR.

## Steps

1. **Load the spec settings** - Read `spec.review` (fallback `manual`), `templates.spec` and `guides.development` from `.sdlc/settings.json`. If `guides.development` is `null`, say that you run without one. Read the parent story of the task, if there is one, as the tracker reference says.
2. **Create the branch** - Read `references/spec_delivery.md`. When `specs.delivery` is `pr`, or `spec.storage` is `local` or `both`, fetch `origin <default_branch>` and switch to `spec/<task>-<slug>` from `origin/<default_branch>` (or create it).
3. **Read the code** - Read the code that the work touches. When a decision needs an outside fact that the code cannot give, run the `research` skill with that one question when it is in your skill list. If it is not, read the primary source yourself. Link the source in the spec.
4. **Write the spec** - Read `references/spec.md` and write `<specs.path>/<task>-<slug>.md` from `templates.spec` (or `assets/templates/spec.md` if missing, and note that in the report), storing it as `references/spec_delivery.md` and `spec.storage` say. On a hard stop that `references/spec.md` names, write no spec and go to SKILL.md step 6.
5. **Approved?** - If no Spec PR reviews the spec, show the spec to the person as for `manual`. If changes are requested, go to step 4 and write a new draft. If approved, or a Spec PR reviews the spec, go to step 6. A Spec PR reviews the spec only when `spec.review` is `pr` and `specs.delivery` is `pr`.
6. **Deliver the spec** - Follow `references/spec_delivery.md`: when `specs.delivery` is `pr`, commit `<specs.path>/<task>-<slug>.md`, push `spec/<task>-<slug>`, and open a Spec PR (`Spec for #<task>`) as `## Open Spec PR` of `references/tracker_github.md` says. When `specs.delivery` is `direct`, commit the file (if `local` or `both`) and post or update the `## SPEC.md` comment (if `issue_comment` or `both`) as `## Comment` in the tracker reference says. Go to SKILL.md step 6.

## Rules

1. Never restate requirements. Link to the issue and the story.
2. Never use `Closes #<task>`, `Fixes #<task>`, or `Resolves #<task>` in a Spec PR body; use `Spec for #<task>`.
3. Deliver nothing before the person approves, unless a Spec PR reviews the spec.

## Output

- `<specs.path>/<task>-<slug>.md`, the Spec PR link when one was opened, the fallback template when it was used, and any stop with its cause. Next step: `/sdlc:produce <task>`, which reads the new state.
