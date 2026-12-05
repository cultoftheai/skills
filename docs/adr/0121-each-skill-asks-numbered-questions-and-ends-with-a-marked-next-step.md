# 121. Each skill asks numbered questions and ends with a marked next step

## Status

Accepted.

## Context

Each skill decided on its own how it asks the person a question and how it gives the next step. Questions got lost in long text, the same question showed up twice, and the next step blended into the rest of the answer. No skill named the interactive question tool of the harness. `CONTRIBUTING.md` said "Write in plain English" for the skill text, but nothing covered what a skill says to the person at run time.

The `sdlc` and `misc` plugins install on their own. A skill can read a file of another skill in its own plugin, as `produce` reads `../plan-work/SKILL.md`, but not a file of the other plugin.

## Decision

- One run-time file, `references/talk.md`, holds the rules. Each plugin has one copy in a host skill: `skills/sdlc/produce/references/talk.md` and `skills/misc/create-skill/references/talk.md`. The two files are the same. `TESTING.md` checks them with `diff`.
- Each skill that asks the person something or reports to the person reads the copy of its plugin in step 1: `plan-work`, `produce`, `qa`, `setup`, `autonomous`, `create-skill` and `retro`. Its playbooks and references follow it from the context. No skill copies the rules. A dependency on a sibling skill in the same plugin is [Must], as `produce` already names `plan-work` and `qa`: the plugin always ships both skills, so the read cannot fail. `CONTRIBUTING.md` asks for optional dependencies on other skills because a skill of the other plugin may be missing.
- The rules:
  - Ask with the interactive question tool when the harness has it: `AskUserQuestion` in Claude Code, `request_user_input` in Codex. Else ask in plain text.
  - Give each question an ID, `Q1`, `Q2` and so on, at the start of the question text, as `Q3. Build now or later?`. The header stays a short topic word with no ID. IDs count up through the whole run. A question asked again after an answer it does not take keeps its ID. Options get no ID. The suggested option comes first, with `(Recommended)`.
  - A question with no fitting option, such as a path or a name, goes in plain text with its ID.
  - The plain-text fallback is `Q<n>. <question>`, with one option on each line as `a) <label> - <what it does>`. The person answers `Q1: a`.
  - Before a question, give only the facts that the person needs to answer. Do not repeat the question or its options.
  - Write short sentences with common words, one idea in each sentence.
  - A typed-word gate, such as the typed `merge` of `merge.md`, stays a plain-text question with an ID. It never becomes an option to click.
  - End each answer with the next-step block: a blank line, a `---` line, a `**Next step**` label and the command in backticks or the action of the person. Several next steps are bullets in run order. No next step is `None - <reason>.`. Machine lines that a brief asks for, such as the `result:` lines of an unattended brief, stay after the block.
- A skill that runs inside another skill, as `produce` runs `qa` in `review_spec.md`, gives no block. Only the outer skill does.
- A group of the `setup` walkthrough is one turn: up to 4 interactive questions in each call, and each key with no fitting option in plain text with its ID.
- The `## Output` section of each of these skills ends with the block. `qa` names a next step for the first time: `/sdlc:qa <target>` when the check passed and the head still misses a check, else `/sdlc:produce <target>`, `None` with `--local`, and after a stop the cause to fix first, such as `/sdlc:setup`.
- A run with no person to answer asks nothing, as before. No `references/unattended.md` changes.
- `CONTRIBUTING.md` has a section for authors, `REVIEWING.md` a check, and the guidelines and the template of `create-skill` point to `talk.md`.
- An advisor subagent weighed the location of the file, the block format and the place of the ID. Its recommendation was taken.

## Rejected alternatives

- A principle skill in `misc` that `sdlc` names as an optional dependency. The plugin that talks most would get only a fallback line, and that line would be copied into each `sdlc` skill.
- One file at the root of each plugin, read as `../talk.md`. Only skill folders are linked in `.claude/skills/` and `.agents/skills/`, so the path does not resolve when the agent reads it through a link.
- A copy in the `references/` of each skill. The issue asks for one place, not a copy in each skill.
- Only a section in `CONTRIBUTING.md`. No run reads it, so the format would drift.
- A `## Next step` heading. It clashes with the headings that a report already has.
- A blockquote for the next step. It holds lists and code badly and reads as a quote.
- No block when there is no next step. The format becomes uneven and harder to review.
- The ID in the header of an interactive question. The header holds about 12 characters, and the answer echoes the question text, not the header.
- The ID in both the header and the question text. It repeats the ID.

## Consequences

- A person can answer each question by its ID, and sees where the answer ends and the next step starts.
- The two `talk.md` copies must change together. `TESTING.md` and `REVIEWING.md` catch a difference.
- `plan-work`, `qa` and `setup` read a file of `produce`, and `autonomous` and `retro` a file of `create-skill`. Moving or renaming a host skill moves these paths too.
- The tool takes up to 4 questions in one call, so a group of more questions takes more than one call.
- `research`, `orchestrator` and `root-cause` do not change. They never talk to the person at run time.
