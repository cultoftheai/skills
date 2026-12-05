# Write the spec

State: `no spec`. The input is an open task, or a story with no tasks, that has no merged spec and no open Spec PR.

## Steps

1. **Load context** - Read `CONTRIBUTING.md`. If it is missing or empty, say that you run without one. Read the parent story of the task, if there is one, as the tracker reference says.
2. **Create the branch** - Read `references/spec_delivery.md`. Fetch `origin <default_branch>` and switch to `spec/<task>-<slug>` from `origin/<default_branch>` (or create it).
3. **Read the code** - Read the code that the work touches. When a decision needs an outside fact that the code cannot give, run the `research` skill with that one question when it is in your skill list. If it is not, read the primary source yourself. Link the source in the spec.
4. **Ask the open questions** - List the open questions: each point the spec must settle that the issue, the story, the code and the sources of step 3 do not answer. Drop a question whose answer changes nothing in the spec. With no open question, say so, show no depth and go to step 5. Else suggest the smallest depth that holds the open questions: light (up to 5 questions), medium (up to 10) or deep (up to 20). Ask the person to confirm or change it. Ask one question in each message, with a suggested answer: the questions on the data model or a public contract first, then the others by how much they change the spec. Drop a question that an earlier answer settles. Ask no more questions than the depth. For each question left after the depth, take the smallest choice that meets the acceptance criteria, except a question on the data model or a public contract: that one stays open and is a hard stop, as `references/spec.md` says. Go to step 5.
5. **Write the spec** - Read `references/spec.md` and write `.sdlc/specs/<task>-<slug>.md` from `.sdlc/templates/spec.md` (or `assets/templates/spec.md` if missing, and note that in the report). Write each question of step 4 and its answer as one line under `## Decisions`, and work each answer into the sections it settles. With no question asked, write `- None.` under `## Decisions`. Write each choice that step 4 took under `## Assumptions`, and add the section when it is missing. On a hard stop that `references/spec.md` names, write no spec and go to SKILL.md step 6. Else go to step 6.
6. **Deliver the spec** - Follow `references/spec_delivery.md`: commit `.sdlc/specs/<task>-<slug>.md`, push `spec/<task>-<slug>`, and open a Spec PR (`Spec for #<task>`) as `## Open Spec PR` of `references/tracker_github.md` says. Then read `playbooks/review_spec.md` and run it on that Spec PR.

## Rules

1. Never restate requirements. Link to the issue and the story.
2. Never use `Closes #<task>`, `Fixes #<task>`, or `Resolves #<task>` in a Spec PR body; use `Spec for #<task>`.
3. The Spec PR is the review of the spec.

## Output

- `.sdlc/specs/<task>-<slug>.md`, the depth and the number of questions asked, or that no question was open, the Spec PR link when one was opened, the fallback template when it was used, and any stop with its cause.
- Next step: the next step of `review_spec.md` when it ran, else review the spec on the Spec PR, with its link.
