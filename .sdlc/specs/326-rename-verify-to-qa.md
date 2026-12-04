# Spec: Rename `verify` to `qa`

Task: #326. Story: #317.
The checking skill takes the factory name of `plan-work` and `produce`: `/sdlc:verify` becomes `/sdlc:qa`. Written against `main` at 0f82dfd.

## Data shape
- Name: the skill `verify` → `qa`. The command `/sdlc:verify` → `/sdlc:qa`, also in `/misc:autonomous sdlc:qa` and in each `Hand-off:` line.
- Unchanged, so open PRs keep their state: the comment markers `[spec]`, `[verify]`, `[qa]`, `[approval]`, `[docs] none:`; the check ids `spec review`, `fix check`, `code review`, `official QA`, `local review`, `local fix check`, `all checked`; the settings keys; the `Verify` column, the `Verified:` line and the Axis `verify` of `self-review.md`.

## Seam
- `git mv skills/sdlc/verify skills/sdlc/qa`, and `name: qa` in its `SKILL.md`. Replace the links `.claude/skills/verify` and `.agents/skills/verify` with `qa`. The plugin manifests list `./`, so they need no edit.
- Every other hit of `rg -i verify` in `skills/`, `README.md`, `TESTING.md`, `CONTRIBUTING.md`, `REVIEWING.md`, `.sdlc/templates` and `.claude-plugin` that names the skill. The repo has no test runner (`TESTING.md`); grep and desk runs hold it.

## Files
- `skills/sdlc/qa/` (moved) - `name:`, the command in `references/unattended.md`.
- `skills/sdlc/produce/{SKILL.md,references/pr_state.md,references/gates.md,references/local_review.md,references/unattended.md}` - the skill name in rows, briefs, hand-offs and the stop "Hand-off to qa".
- `skills/sdlc/setup/references/{walkthrough.md,guides.md}`, `TESTING.md` - the skill name.
- `README.md` - the plugin row, the mermaid node, the skill table, the section "Checking with `qa`", the recipes, and the "Renamed skills" table.
- `.claude/skills/qa`, `.agents/skills/qa` - links.
- `docs/adr/0111-the-checking-skill-verify-is-renamed-qa.md`.

## Test plan
- AC1: `ls skills/sdlc/qa/SKILL.md .claude/skills/qa .agents/skills/qa` succeeds, `ls skills/sdlc/verify .claude/skills/verify .agents/skills/verify` fails, `name: qa`, `claude plugin validate skills/sdlc` passes.
- AC2: `rg -n '/sdlc:verify|sdlc:verify|\bverify\b' skills README.md TESTING.md` lists only what Assumptions keeps.
- AC3: `git diff origin/main` changes no marker, check id or settings key: each `[verify]` and `fix check` line is untouched.
- AC4: the "Renamed skills" table maps `verify`, `review`, `verify-spec` and `prove` to `qa`, and has no `qa` → `verify` row.
- AC5: `git diff origin/main --stat` touches no file in `.sdlc/specs/archived/` and no ADR below 0111; ADR 111 records the rename.
- Lint of `create-skill` on `qa` and `produce`, every named path exists, desk run of `/sdlc:qa` on a real PR of this repo.

## Assumptions
- These stay because they are not the skill name: the verb "verify" in prose and step names ("Verify findings"), `verify_brief.md` and its verifier, the step "Verify" of the local review and its run "a verify", `git rev-parse --verify`, the trigger phrases "verify this" and "verify the PR" in the description, and the old forms `review <pr> --verify` and `verify-spec` in the README.
- The specs of merged tasks in `.sdlc/specs/` (311 to 324) keep the old name, as archived specs do: they record what was built.

## Open questions
- None.
