# Spec: Restructure review into playbooks with code as the first

Task: #158. Story: none (the task sits directly under epic #151). Epic: #151.
Written against `main` at a0b63a8.

## Data shape
- No type, record or setting changes. `review` keeps its name, args, flags, `argument-hint` and dependencies.
- New: a playbook table in `skills/sdlc/review/SKILL.md`. Columns `#`, `Playbook`, `Matches when`, `File`; first matching row wins. One row now: `code` - `--local` is set, or `gh pr view <target>` finds a PR - `playbooks/code.md`. #159 (`spec`) and #161 (`feedback`) each add one row above `code`, as their targets are narrower.
- New: `skills/sdlc/review/playbooks/code.md`, a plain file with no frontmatter in the plan-work playbook format (`skills/sdlc/plan-work/playbooks/report_invalid_shape.md`): `# Code`, a `Target:` line (in place of `State:`), `## Steps`, `## Rules`, `## Output`.

## Seam
- `skills/sdlc/review/SKILL.md` becomes the router, as `skills/sdlc/plan-work/SKILL.md` steps 3 to 5: 1 Check settings (today's step 1), 2 Select playbook (reads the target: with `--auto`, no target and no `--local`, the PR of the current branch; then takes the first row of the table), 3 Playbook found? (`No`: say that `review` only reviews pull requests or `--local` branch diffs (use `verify-spec` for specs), the sentence moved from today's step 2 at line 51, and go to 5), 4 Run playbook ("Read the file of the row and run its steps with the target and the flags"; paths in a playbook are relative to the skill directory, and `<skill-dir>` is the directory of SKILL.md), 5 Report.
- Today's steps 2 to 7 (lines 51 to 56) move word for word into `code.md` as its steps 1 to 6 (Resolve target, Collect inputs, Brief reviewers, Verify findings, Post review, Report). Only these edits are allowed: "go to step 7" becomes "go to step 6"; the not-a-PR sentence leaves step 1 (it is the router's no-match case), and so does the `--verify` not-a-PR sentence, which the router makes unreachable; "(`<skill-dir>` is the directory of this SKILL.md)" becomes "(`<skill-dir>` is the directory of the review `SKILL.md`)"; step 6 "Give the report from the Output section" becomes "Add the report from the Output section of this file" and ends "Go to SKILL.md step 5.", so the run gives one report, as plan-work playbooks hand off.
- `references/reviewer_brief.md` and `references/verify_brief.md` stay where they are; `code.md` reads them. The `<skill-dir>/../handle-review/references/threads.md` paths stay.
- The repo has no test runner (`TESTING.md` is a stub). File checks, a text diff of the moved steps and a real run of the restructured skill hold the change.

## Files
- `skills/sdlc/review/SKILL.md` - `description`: after the first sentence, "Selects the playbook for the target and runs it." and "The code playbook starts up to three ..." in place of "Starts up to three ..."; the rest, Triggers and "Not for" stay (1024 characters or fewer, no `<`, `>` or `: `). Flow Graph and Flow steps become the five router steps. Rules: "Run at most one playbook in a run." and "Follow the Rules of the playbook that runs." Output: what the playbook gives, and a report naming the playbook that ran or none, with the playbook's report.
- `skills/sdlc/review/playbooks/code.md` (new) - the six steps above; Rules: today's rules 1 and 2, and rule 3 as "Advise only. Never approve, request changes, merge, commit, push, open an issue, resolve a review thread, edit the code or write a file in the repository." (AC3); Output: today's Output.
- `README.md` - the `review` row of "What each skill does" adds "Selects the playbook for the target; `code` reviews a code diff."; a new section "Reviewing with `review`" after "Planning with `plan-work`": one sentence on selection, a table `Target` / `Playbook` with the `code` row, and the sentence that playbooks are plain files in `skills/sdlc/review/playbooks/` with no frontmatter and no slash command. The diagram, the Plugins table and the other rows stay.

## Test plan
- `ls skills/sdlc/review/playbooks` lists only `code.md`; `grep -l '^---' skills/sdlc/review/playbooks/*` and `find skills/sdlc/review/playbooks -name SKILL.md` find nothing; `claude plugin validate skills/sdlc` passes and lists `sdlc:review` and no playbook skill (AC1).
- The create-skill lint rules hold for `review/SKILL.md` (frontmatter parses, description rules, numbered nodes match the steps, each `references/` path exists); `skills/sdlc/review/playbooks/code.md` exists.
- A script compares today's steps 2 to 7 with `code.md` steps 1 to 6: the only differences are the edits allowed in Seam; `git diff` shows `references/` unchanged; flags, args, `argument-hint` and dependencies unchanged (AC2).
- A fresh agent dry-runs `/review <pr>`, `/review <task> --local` and `/review <non-PR number>` from the branch: the first two select `code`, the third stops with the not-a-PR message; the real `review` round on the Code PR of this task runs the restructured skill and posts one comment review (AC1, AC2).
- `grep -n -E 'git commit|git push|gh issue create|resolveReviewThread|--add-label' skills/sdlc/review/playbooks/code.md` finds nothing, and a read of its Rules shows the line that forbids commit, push, opening an issue and resolving a thread (AC3).
- `git diff --stat origin/main...HEAD` touches only the files listed here (no `verify-spec`, `handle-review`, `root-cause` or `research` file).

## Assumptions
- Autonomous run (owner's order): the choices a person would make are taken as the most conservative reading of #158.
- The playbook names the target in a `Target:` line, as plan-work playbooks name the state.
- The flags stay in SKILL.md, as they are the slash-command interface; today they only apply to `code`.
- The briefs stay in `references/`, unlike plan-work playbooks that read no reference file, to keep today's paths and behaviour.
- The router's no-match message keeps pointing at `verify-spec` until #159 adds the `spec` row. `verify-spec` and `handle-review` are not changed.
- The README diagram keeps the `review` nodes; the new section holds the playbook table so #159 and #161 each add a row there too.

## Open questions
- None.
