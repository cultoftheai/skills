# 119. Write spec asks up to a chosen depth and opens a Spec PR for review

## Status

Accepted. Amends ADR 29 and ADR 38: `spec.review` is removed, and `specs.delivery` alone decides the review of a spec. Brings back the depth of ADR 4 for specs only.

## Context

`write_spec.md` of `produce` asked the person nothing before it wrote the spec. Its step 5 showed the spec in chat and waited for an approval, unless `spec.review` was `pr` and `specs.delivery` was `pr` (ADR 29, ADR 38). So the person settled the open points only after the spec was written, and with the default `manual`, a spec that went to a Spec PR was approved twice: in chat, then on the PR.

ADR 4 removed the depth (light, medium, deep) from `plan-work` `complete_story`, because a fixed depth pushed the run to ask questions that changed nothing.

## Decision

- Step 2 of `write_spec.md` always creates `spec/<task>-<slug>` from `origin/<default_branch>`.
- A new step 4 lists the open questions: what the spec must settle that the issue, the story, the code and the sources do not answer, and whose answer changes the spec. With none, it says so and shows no depth. Else it suggests the smallest depth that holds them: light (up to 5 questions), medium (up to 10) or deep (up to 20), and the person confirms or changes it.
- It asks one question in each message, with a suggested answer: the data model and public contracts first, then by how much the answer changes the spec. It drops a question that an earlier answer settles, and asks no more than the depth. For each question past the depth, it takes the smallest choice that meets the acceptance criteria.
- The spec gets `## Decisions`, one line for each question and its answer, or `- None.`. Each answer is also worked into the sections it settles. Each choice the playbook took goes under `## Assumptions`. The 40-line limit of `references/spec.md` leaves out both sections.
- The hard stop of `references/spec.md` holds for a question on the data model or a public contract that is still open after the questions.
- With `specs.delivery` `pr`, the playbook commits the spec, pushes the branch and opens the Spec PR with no chat approval, and gives the Spec PR link as the next step. With `direct`, the chat approval stays, now as step 6.
- `spec.review` is removed from the settings, `setup` and the skills.
- An unattended run shows no depth and asks no question. It writes each choice under `## Assumptions` of the spec, and opens the Spec PR with `pr`.

The depth is back for specs because it is now a ceiling set from the open questions found, not a fixed number of questions. A spec with no open question gets no question and no depth prompt, which answers the concern of ADR 4. The ceiling keeps a large task from turning into a long interview, and the person can lower it.

## Rejected alternatives

- Ask with no depth, as `complete_story` does since ADR 4. A large task can then have many open points, and the person has no say in how many get asked before the spec exists.
- Ask all the questions in one message. An early answer often settles a later question, so one message asks questions that change nothing.
- Put the questions past the depth under `## Open questions`. That section is for a question that someone else must answer, and the build would wait on it.
- Keep `spec.review` next to `specs.delivery`. The pair `manual` with `pr` asks for two approvals of one spec, and the pair `pr` with `direct` needed the rule of ADR 29.
- Make `setup` drop an old `spec.review` key. `setup` already names a key that its settings file does not have, and the person removes it.
- Add `## Assumptions` to the spec template. Most attended runs leave it empty. It is added when missing, as `## Answers at full` of `unattended.md` already says.

## Consequences

- A repository with `specs.delivery` `pr` gets no chat approval of the spec: the Spec PR is the review.
- A settings file that still holds `spec.review` works as before for `pr` with `pr` and `direct` with any value. With `manual` and `pr`, or with no key and `pr`, the chat approval is gone. `setup` names the key as unknown.
- With `direct` and `spec.storage` `issue_comment`, the spec branch is created and stays empty.
- With `specs.build_after` `review`, the build can start after the agent spec review alone. A person reviews the spec only when they review the Spec PR.
- The step 5 row of `unattended.md` is now the step 6 row, and holds only for `direct`.
