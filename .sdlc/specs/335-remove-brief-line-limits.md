# Spec: Remove the line limits from the setup helper file briefs

Task: #335. Story: none.

## Data shape
A brief in `skills/sdlc/setup/references/files/<kind>.md` loses its `## Size` section. Its other sections stay as they are. ADR 115 lists "a size" among the parts of a brief. The new ADR amends that.

## Seam
`skills/sdlc/setup/playbooks/write_file.md` step 7 (Draft) is the only place that reads `## Size`. No other file of `setup` names a size or a line count. `grep -rn "Size" skills/sdlc/setup` holds the change.

## Files
- `skills/sdlc/setup/references/files/development.md` - remove `## Size`.
- `skills/sdlc/setup/references/files/code_review.md` - remove `## Size`.
- `skills/sdlc/setup/references/files/qa.md` - remove `## Size`.
- `skills/sdlc/setup/references/files/agents.md` - remove `## Size`.
- `skills/sdlc/setup/references/files/pr_template.md` - remove `## Size`.
- `skills/sdlc/setup/references/files/codeowners.md` - remove `## Size`. Add "There is no generic file: with no owner from the history or an answer, there is nothing to write." to the end of the intro paragraph. Drop "As many lines as there are areas.": the Areas row already says one line for each folder.
- `skills/sdlc/setup/playbooks/write_file.md` - remove "Keep to `## Size` of the brief." from step 7.
- `docs/adr/0118-the-setup-helper-file-briefs-have-no-line-limit.md` - new. Status amends ADR 115. Decision: a draft holds every rule that the repository and the answers give. Rejected: raise the limits; keep the limit as a soft hint.

## Test plan
- `grep -rn "## Size" skills/sdlc/setup` prints nothing - criteria 1 and 3.
- `grep -rni "line count\|at most about" skills/sdlc/setup` prints nothing - criterion 3.
- `grep -n "no generic file" skills/sdlc/setup/references/files/codeowners.md` prints the line in the intro - criterion 2.
- `docs/adr/0118-*.md` exists, has Status, Context, Decision, Rejected alternatives and Consequences, and names ADR 115 in its Status - criterion 4.
- `claude plugin validate skills/sdlc` passes, and the lint rules of `skills/misc/create-skill/references/guidelines.md` pass on `setup`.
- On a scratch repository, `/sdlc:setup` drafts `AGENTS.md` with no size check in step 7, as `TESTING.md` says.

## Open questions
- None.
