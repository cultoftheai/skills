# Spec: Define one way for each skill to talk to the person

Task: #340.
Builds on #339 (ADR 120). Written against `339-auto-spec-review-and-build-choice` at e3266d5.

## Data shape
- One run-time reference, `references/talk.md`, with four parts: `## Ask`, `## Plain text`, `## Words` and `## Next step`. It holds the five rules of the issue.
- One copy in each plugin, the two files the same: `skills/sdlc/produce/references/talk.md` and `skills/misc/create-skill/references/talk.md`. Each plugin installs on its own, so neither can read the other.
- Question ID: `Q<n>` at the start of the question text, as `Q3. Build now or later?`. The header of an interactive question stays a short topic word with no ID. IDs count up through the whole run. A question asked again keeps its ID. Options get no ID.
- Plain-text fallback: `Q<n>. <question>`, then one option on each line as `a) <label> - <what it does>`. The person answers `Q1: a`.
- Next-step block, at the end of each answer, after a blank line:

  ```
  ---

  **Next step**

  `/<plugin>:<skill> <target>`
  ```

  Several next steps are bullets in run order. No next step is `None - <reason>.`. Machine lines that a brief asks for, such as the `result:` lines of an unattended brief, stay after the block.
- A question with no fitting option, such as a path or a name, goes in plain text with its ID.
- A typed-word gate, such as the typed `merge`, stays a plain-text question with an ID. It never becomes an option to click.
- A skill run inside another skill, as `produce` runs `qa` in `review_spec.md`, gives no block. Only the outer skill does.
- A group of the `setup` walkthrough is one turn: up to 4 interactive questions in each call, and each key with no fitting option in plain text with its ID.
- A run with no person to answer asks nothing, as today.

## Seam
- Step 1 of each skill that talks to the person reads its plugin copy of `talk.md`: `plan-work`, `produce`, `qa`, `setup`, `autonomous`, `create-skill` and `retro`. Its playbooks and references follow it from the context.
- The `## Output` section of each of these skills ends with the next-step block. The repo has no test runner (`TESTING.md`): file checks and a read of each skill hold it.

## Files
- `skills/sdlc/produce/references/talk.md`, `skills/misc/create-skill/references/talk.md` - new, the same text.
- `skills/sdlc/{plan-work,produce,qa,setup}/SKILL.md`, `skills/misc/{autonomous,create-skill,retro}/SKILL.md` - step 1 reads `talk.md`; `## Output` ends with the next-step block.
- `skills/sdlc/produce/playbooks/review_spec.md` step 1 - takes no next-step block from `qa`.
- `skills/sdlc/setup/references/walkthrough.md`, `skills/sdlc/setup/playbooks/configure_settings.md` - a group is one turn, not one message.
- `skills/misc/autonomous/SKILL.md` step 2 - what each level does goes in its option, not in text before the question.
- `skills/misc/create-skill/references/guidelines.md` - the Output rules point to `talk.md`.
- `skills/misc/create-skill/references/templates/SKILL_TEMPLATE.md` - the Output of the template and the example ends with the next-step block, and the example reads `talk.md` in step 1.
- `skills/{sdlc/plan-work,sdlc/qa,sdlc/setup,misc/autonomous,misc/retro}/SKILL.md` - a read-only dependency on the host skill of `talk.md`.
- `CONTRIBUTING.md` - a section with the rules for authors and the two copies.
- `REVIEWING.md` - a check for the rules.
- `TESTING.md` - a check that the two copies are the same.
- `docs/adr/0121-one-way-for-each-skill-to-talk-to-the-person.md`.
- `README.md` - one paragraph on how the skills ask and give the next step.

## Test plan
- AC1: `CONTRIBUTING.md` has the section; each talking skill reads `talk.md` in step 1 and copies no rule.
- AC2: `talk.md` `## Ask` names the tool of each harness, `## Plain text` gives the fallback.
- AC3: `talk.md` says to give only the context before a question, and `autonomous` step 2 puts what each level does in the options.
- AC4: `talk.md` gives the ID format and the count through the run.
- AC5: each changed `## Output` ends with the block of `talk.md`.
- AC6: `REVIEWING.md` has the check.
- AC7: `talk.md` says a run with no person asks nothing; no `references/unattended.md` changes.
- AC8: `claude plugin validate skills/sdlc` and `skills/misc` pass.
- `diff` of the two `talk.md` copies is empty, every named path exists, the lint of `create-skill` on each changed skill.

## Decisions
- Where does the shared reference live? - One copy in each plugin, in a host skill (`produce`, `create-skill`), read by its siblings as `../<host>/references/talk.md`. Rejected: a principle skill in `misc`, since `sdlc` would then get only a fallback line, copied into each skill; a file at the plugin root, since a path to it does not resolve through the skill links of the working copy; a copy in each skill, which the issue rules out; only `CONTRIBUTING.md`, which no run reads.
- What is the next-step block? - A `---` line, a `**Next step**` label and the command or action, always present, with `None - <reason>.` when there is none. Rejected: a `## Next step` heading, which clashes with the headings of a report; a blockquote, which holds lists and code badly; no block when there is no next step, which makes the format uneven.
- Where does the ID go in an interactive question? - At the start of the question text only. Rejected: in the header only, since the header is about 12 characters and the answer echoes the question text; in both, which repeats the ID.
- Why is the dependency on the host skill [Must]? - A dependency on a sibling skill in the same plugin is [Must], as `produce` already names `plan-work` and `qa`: the plugin always ships both skills, so the read cannot fail. `CONTRIBUTING.md` asks for optional dependencies on other skills because a skill of the other plugin may be missing.
- Was an advisor used? - Yes, one advisor subagent on these three questions. Its recommendation was taken.

## Assumptions
- `research`, `orchestrator` and `root-cause` never talk to the person at run time, so they do not change. `research` hands its entry to the calling skill.
- `qa` names no next step today. Its block gives `/sdlc:qa <target>` when a check passed and another is still missing, else `/sdlc:produce <target>`, and after a stop the cause to fix first, such as `/sdlc:setup`.
- The typed `merge` of `merge.md` stays a plain-text question, because a click must not replace the typed word.

## Open questions
- None.
