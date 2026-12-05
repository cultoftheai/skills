# Spec: Remove the line limits from the setup helper file briefs

Task: #335. Story: none.
Written against `main` at e2671b4.

## Data shape
- Brief: `skills/sdlc/setup/references/files/<kind>.md` keeps the sections Sections, Scan, Overlaps, Questions, Good and bad rules and Checks. It has no `## Size` section.
- `codeowners.md`: the rule "There is no generic file: with no owner from the history or an answer, there is nothing to write." moves to the end of its intro paragraph. "As many lines as there are areas." is dropped, because the Areas row of its Sections table already gives one line for each folder.
- `write_file.md` step 7 drafts every rule that the answers, the current file, the repository and the generic file give, with no line limit.

## Seam
- `skills/sdlc/setup` only. The repo has no test runner (`TESTING.md`). File checks and `grep` hold it.

## Files
- `skills/sdlc/setup/references/files/development.md`, `code_review.md`, `qa.md`, `agents.md`, `pr_template.md` - remove `## Size`.
- `skills/sdlc/setup/references/files/codeowners.md` - remove `## Size`, move the no-owner rule to the intro.
- `skills/sdlc/setup/playbooks/write_file.md` - step 7 drops "Keep to `## Size` of the brief."
- `docs/adr/0118-setup-briefs-have-no-line-limit.md` - amends ADR 115.

## Test plan
- AC1: `grep -rn "## Size" skills/sdlc/setup` finds nothing.
- AC2: `codeowners.md` holds the no-owner rule in its intro.
- AC3: `grep -rniE "size|lines" skills/sdlc/setup` finds no line limit and no line count check.
- AC4: ADR 118 exists and names ADR 115 in its Status line.
- Lint of `create-skill` on `setup`, every named path exists, `claude plugin validate skills/sdlc` and `skills/misc`.

## Assumptions
- "Keep it short" in the intros of `agents.md` and `pr_template.md` stays. It is no line limit, and each gives its reason: every line costs context, and a long template gets deleted. Rejected: remove it, or reword it, which goes past the acceptance criteria.
- The no-owner rule goes in the intro, next to "each owner comes from the history or from an answer". Rejected: a line under `## Checks`, which checks a written file, and a new section for one line.
- The README names no line limit, so it does not change.

## Open questions
- None.
