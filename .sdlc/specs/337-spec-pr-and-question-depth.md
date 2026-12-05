# Spec: Open a Spec PR for review and ask questions up to a chosen depth in write_spec

Task: #337.
Written against `main` at e2671b4.

## Data shape
- Depth: light (up to 5 questions), medium (up to 10) or deep (up to 20). The playbook suggests the smallest depth that holds the open questions it found. The person confirms or changes it. With no open question, the playbook says so and shows no depth.
- Open question: a point the spec must settle that the issue, the story, the code and the sources do not answer, and whose answer changes the spec.
- `## Decisions`: a new section of the spec template, one line for each question asked, `<question> - <answer>`, or `- None.`. Each answer is also worked into the sections it settles.
- `## Assumptions`: each choice the playbook took in place of an answer: a question past the depth, or every question in an unattended run. Added when missing.
- `spec.review` is gone. `specs.delivery` alone decides the review: `pr` opens the Spec PR with no chat approval, `direct` keeps the chat approval.

## Seam
- `skills/sdlc/produce/playbooks/write_spec.md`: step 2 always creates `spec/<task>-<slug>`; a new step 4 asks the questions; the chat approval (now step 6) runs only with `direct`. The repo has no test runner (`TESTING.md`): file checks and a desk run hold it.

## Files
- `skills/sdlc/produce/playbooks/write_spec.md` - the steps, rule 3 and the output.
- `skills/sdlc/produce/references/spec.md` - the line limit leaves out `## Decisions` and `## Assumptions`; the hard stop holds for a question still open after the questions.
- `skills/sdlc/produce/assets/templates/spec.md`, `.sdlc/templates/spec.md` - `## Decisions`.
- `skills/sdlc/produce/references/unattended.md` - rows for the depth and the questions; the approval row names `direct`.
- `skills/sdlc/setup/references/settings.json`, `skills/sdlc/setup/references/walkthrough.md`, `.sdlc/settings.json` - no `spec.review`.
- `docs/adr/0119-write-spec-asks-up-to-a-chosen-depth-and-opens-a-spec-pr-for-review.md`.
- `README.md` - the `no spec` row and the `specs.delivery` row.

## Test plan
- AC1: step 2 has no condition before the switch to `spec/<task>-<slug>`.
- AC2, AC3, AC4: step 4 suggests the depth, skips it with no open question, stops at the depth and asks only what the issue, the story and the code leave open; step 5 writes `## Decisions`; both templates have it.
- AC5, AC6: step 5 goes to step 7 with `pr` and to step 6 with `direct`; rule 3 names `direct`.
- AC7: `grep -rn "spec.review" skills README.md .sdlc/settings.json .sdlc/templates` finds nothing.
- AC8: the output gives the Spec PR link as the next step.
- AC9: `unattended.md` has the depth and question rows; the approval row names step 6 and `direct`.
- AC10: ADR 119 exists and says why the depth is back after ADR 4.
- `claude plugin validate skills/sdlc` and `skills/misc`, every named path exists, the lint of `create-skill` on `produce` and `setup`.

## Decisions
- How is the depth suggested? - The smallest depth that holds the open questions found.
- How are the questions asked? - One for each message, data model and public contract first, then by impact, each with a suggested answer. Drop a question that an earlier answer settles.
- What happens to the questions past the depth? - The playbook takes the smallest choice that meets the acceptance criteria and writes it under `## Assumptions`.
- Does `## Decisions` count toward the 40 lines? - No. Neither does `## Assumptions`. Each decision is one line.
- Does the hard stop stay? - Yes, for a question on the data model or a public contract that is still open after the questions, attended or not.
- What happens to an old `spec.review` key? - `setup` names it as an unknown key, as for any key not in its settings file.
- Do the questions run with `direct`? - Yes. Only the review differs.
- Does the template get `## Assumptions`? - No. It is added when missing, as `## Answers at full` already says.

## Assumptions
- With `direct` and `spec.storage` `issue_comment`, the branch is created and stays empty.

## Open questions
- None.
