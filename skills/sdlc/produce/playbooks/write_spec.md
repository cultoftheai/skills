# Write the spec

State: `no spec`. The input is an open task, or a story with no tasks, that has no merged spec and no open Spec PR.

## Steps

1. **Load context** - Read `CONTRIBUTING.md`. If it is missing or empty, say that you run without one. Read the parent story of the task, if there is one, as the tracker reference says.
2. **Create the branch** - Read `references/spec_delivery.md`. Fetch `origin <default_branch>` and switch to `spec/<task>-<slug>` from `origin/<default_branch>` (or create it).
3. **Read the code** - Read the code that the work touches. When a decision needs an outside fact that the code cannot give, run the `research` skill with that one question when it is in your skill list. If it is not, read the primary source yourself. Link the source in the spec.
4. **Write the spec** - Read `references/spec.md` and write `.sdlc/specs/<task>-<slug>.md` from `.sdlc/templates/spec.md` (or `assets/templates/spec.md` if missing, and note that in the report). On a hard stop that `references/spec.md` names, write no spec and go to SKILL.md step 6.
5. **Deliver the spec** - Follow `references/spec_delivery.md`: commit `.sdlc/specs/<task>-<slug>.md`, push `spec/<task>-<slug>`, and open a Spec PR (`Spec for #<task>`) as `## Open Spec PR` of `references/tracker_github.md` says. Go to SKILL.md step 6.

## Rules

1. Never restate requirements. Link to the issue and the story.
2. Never use `Closes #<task>`, `Fixes #<task>`, or `Resolves #<task>` in a Spec PR body; use `Spec for #<task>`.

## Output

- `.sdlc/specs/<task>-<slug>.md`, the Spec PR link when one was opened, the fallback template when it was used, and any stop with its cause. Next step: `/sdlc:produce <task>`, which reads the new state.
