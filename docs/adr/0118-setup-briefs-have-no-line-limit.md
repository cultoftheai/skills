# 118. Setup briefs have no line limit

## Status

Accepted. Amends ADR 115: a brief no longer gives a size.

## Context

Each brief in `skills/sdlc/setup/references/files/` ended with a `## Size` section, such as "At most about 60 lines.", and step 7 of `write_file.md` kept the draft to it. The draft takes each line from an answer, the current file, the repository or the generic file. A limit could only make it drop such a line. It added nothing.

## Decision

The `## Size` sections of `development.md`, `code_review.md`, `qa.md`, `agents.md`, `pr_template.md` and `codeowners.md` are removed. Step 7 of `write_file.md` no longer says "Keep to `## Size` of the brief.", and no step of `setup` checks a line count. The draft holds every rule that the repository and the answers give. The `codeowners.md` rule "There is no generic file: with no owner from the history or an answer, there is nothing to write." moves to the end of its intro, next to "each owner comes from the history or from an answer". Its line "As many lines as there are areas." is dropped, because the Areas row of its Sections table already gives one line for each folder.

## Rejected alternatives

- Keep the limits as a hint that the draft may pass. A hint still pushes the draft to drop rules, and no check reads it.
- Remove "Keep it short" from the intros of `agents.md` and `pr_template.md`. Neither is a line limit, and each gives its reason: every line of the agent file costs context, and a long template gets deleted.
- Put the no-owner rule of `codeowners.md` under `## Checks`. The checks test a written file, and this rule decides whether a file is written.
- Give the no-owner rule a section of its own. One line does not need a section.

## Consequences

- A draft can be longer than the old limits when the repository and the answers give more rules.
- A brief still keeps a file short through its checks and its overlaps: the agent file links to the guides and does not copy them.
