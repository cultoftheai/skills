# Talk to the person

Follow this file in each message to the person, in SKILL.md and in each playbook and reference that it reads. When no person can answer, as in an unattended run, ask nothing: answer each question as the skill says for that run.

## Ask

- Ask with the interactive question tool when the harness has it: `AskUserQuestion` in Claude Code, `request_user_input` in Codex. Else ask in plain text, as `## Plain text` says.
- Give each question an ID: `Q1`, `Q2` and so on. Count up through the whole run, across the playbooks. Never give a new question an ID that the run already used.
- When an answer is not one that the question takes, ask the question again with the same ID.
- Put the ID at the start of the question text, for example `Q3. Build now or later?`. Keep the header a short topic word, such as `Build`, with no ID.
- Give each question of one tool call its own ID, in order. The tool takes up to 4 questions in one call. Ask the rest in the next call.
- Give 2 to 4 options. Put the suggested answer first and add `(Recommended)` to its label. Give an option no ID. The person can always type another answer.
- When no option fits, such as for a path or a name, ask in plain text with the ID.
- Before the question, give only the facts that the person needs to answer, such as a draft, a table or a finding. Do not write the question or its options in that text.
- Ask a typed-word gate, such as the typed `merge`, in plain text. Never make it an option to click.

## Plain text

- Write each question on its own line as `Q<n>. <question>`.
- Under the question, write each option on its own line as `a) <label> - <what it does>`. Add `(Recommended)` to the suggested option.
- Tell the person to answer by ID, for example `Q1: a` or `Q1: a, Q2: yes`.

## Words

- Write short sentences with common words.
- Put one idea in each sentence.

## Next step

End each answer with this block, after a blank line:

```
---

**Next step**

`/<plugin>:<skill> <target>`
```

- Write a command in backticks, so the person can run it as written. Write a thing that only the person can do as a plain sentence.
- Write each of several next steps as a bullet, in the order to run them.
- When there is no next step, write `None - <reason>.`
- When a skill runs inside another skill, as `produce` runs `qa`, give no block. Only the outer skill ends its answer with one.
- Put nothing of the answer after the block. Lines for a machine that a brief asks for, such as `result:`, stay after the block.
