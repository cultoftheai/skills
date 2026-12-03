# Spec: Help write the guide files from `setup`

Task: #160 (a story with no tasks).

## Data shape
- No settings key is added, renamed or removed. `guides.labeling` stays as it is.
- New assets: `skills/sdlc/setup/assets/guides/development.md`, `code_review.md` and `qa.md`. Each is a short generic guide with plain rules and no placeholders. They sit outside `assets/templates/`, so step 7 does not copy them.
- New reference `skills/sdlc/setup/references/guides.md`: for each guide, three or four short questions, the repository files to read, and the order of sources (answers, then the repository, then the asset).
- New report line for each guide key that is not `null`: `written`, `kept` or `declined`. A `null` key gets no line, no file and no path.

## Seam
- New flow step 8 **Offer guides** after step 7 **Offer templates**; **Report** becomes step 9. Step 3 already sends a run where every key is kept to step 7, and 7 goes to 8, so the offer also runs then. No new branch in the graph.
- Step 8, for each of `guides.development`, `guides.code_review`, `guides.qa` that is not `null` in `.sdlc/settings.json`: name the path and whether the file is missing, empty or TODO-only, or has content, and ask yes or no. No: `declined`. Yes: read `references/guides.md`, ask that guide's questions in one message, read the repository sources it lists (the current file content counts as one), fill the rest from the asset, and show the finished file. On a yes, write it and do not commit it: `written`. On a no, ask what to change and show it again; when the person stops, write nothing: `kept` (the file stays as it was, also when it is missing). A file is missing only when step 3 kept an old path.
- Rule 3 becomes: set a guide with no file to `null`; write a guide file only at step 8 after a yes; never write a file or add a path for a `null` guide. Rules 4 and 5 already cover the yes and the uncommitted file.
- `--auto`: `references/auto_mode.md` says only that step 8, the guide offer, is skipped. The flag goes away later (#154, #216).
- Test seam: the skill is text, so the checks are reads of the files and a run of `/setup` in a scratch repository.

## Files
- `skills/sdlc/setup/SKILL.md` - description ("offers to add the templates and to write the guide files"), Flow Graph (node 8 Offer guides, node 9 Report), step 2 (`go to step 9`), new step 8, Rule 3, Output (guide files and their report line).
- `skills/sdlc/setup/references/guides.md` - new: questions, sources and source order per guide.
- `skills/sdlc/setup/assets/guides/development.md`, `code_review.md`, `qa.md` - new generic guides.
- `skills/sdlc/setup/references/auto_mode.md` - "Skip step 8. The guide offer is skipped."; `step 8 report` becomes `step 9 report`.
- `skills/sdlc/setup/references/walkthrough.md:24` - the hard stop goes to step 9.
- `README.md` - line 34 also names the guide offer; a short "Writing the guides with `setup`" section after "What each skill does".

## Test plan
- `rg -n "step 8|step 9" skills/sdlc/setup` shows every jump on the new numbers; each `references/` and `assets/` path in SKILL.md exists; graph nodes match the steps (house lint).
- `/setup` in a scratch repo with a `package.json`, a TODO-only `CONTRIBUTING.md` and `TESTING.md`, and no review guide: groups set `guides.code_review` to `null`; step 8 offers two files only (AC1, AC4).
- Same repo, second run with every key kept: step 8 still offers both (AC1).
- Yes to `guides.development`: questions come first, the draft uses the answers and `package.json` scripts, the rest is from the asset; the file is written only after a yes and `git status` shows it uncommitted (AC2, AC3).
- No to the offer for `guides.qa`, and no to a finished file: the report says `written`, `kept` and `declined` where each happened (AC3).
- README names the offer (AC5).

## Open questions
- None.
