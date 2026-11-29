# Spec: Fold verify-spec into review as the spec playbook

Task: #159. Story: none (the task sits directly under epic #151). Epic: #151.
Written against `main` at d7d081a (after #158 and #157 merged).

## Data shape
- No type, record or setting changes. `review` keeps its name, flags, dependencies and the `code` row; `verify-spec` stops being a skill.
- A new row in the playbook table of `skills/sdlc/review/SKILL.md` step 2, above `code` as its targets are narrower: `spec` - the target is a file path (it ends in `.md`, so a mistyped spec path still reaches `spec.md` step 2, which checks that it exists, and a PR URL or branch name does not match), or without `--local` a Spec PR or an issue that is not a PR and has a spec (`<specs.path>/<issue>-*.md`, `<task.path>/<issue>/SPEC.md`, or the `## SPEC.md` issue comment when `spec.storage` is `issue_comment`) - `playbooks/spec.md`. A Spec PR: `gh pr view <target> --json files` lists at least one file, every path is under `<specs.path>/` (the test of `handle-review` step 3), and, beyond that test, one path outside `<specs.archive_path>/` has `additions` above 0. So a spec cleanup PR of `merge-pr` (`references/after_merge.md`: it moves a spec into `<specs.archive_path>/` or deletes it, and may remove the task folder) still selects `code`, as today.
- Router step 2 reads `specs.path` (fallback `.sdlc/specs`), `specs.archive_path` (fallback `.sdlc/specs/archived`, as `qa` and `merge-pr` read it), `task.path` (fallback `.sdlc/task`) and `spec.storage` (default `local`) from `.sdlc/settings.json` to test the row.
- New: `skills/sdlc/review/playbooks/spec.md` in the format of `playbooks/code.md`: `# Spec`, a `Target:` line, `## Steps`, `## Rules`, `## Output`. It takes `--local` and `--auto` as `verify-spec` did; `--level` and `--verify` do not apply; its `Target:` line (outside the moved steps) says so, and that the report names one when it is given.

## Seam
- Today's `verify-spec/SKILL.md` steps 1 to 7 (lines 47 to 53) move word for word into `spec.md` as steps 1 to 7 (Read settings, Resolve target, Collect inputs, Brief verifier, Verify findings, Post review, Report). Only these edits are allowed: step 1 drops the "does not exist ... stop" sentence (the router's step 1 holds it) and is named "Read settings"; step 7 "Give the report from the Output section" becomes "Add the report from the Output section of this file. Go to SKILL.md step 5.", as `code.md` step 6 hands off.
- `verify-spec/references/spec_brief.md` moves unchanged to `skills/sdlc/review/references/spec_brief.md`; `spec.md` step 4 keeps the path `references/spec_brief.md`, which the router reads against the review skill directory (`review/SKILL.md` step 4).
- The repo has no test runner (`TESTING.md` is a stub). File checks, a text diff of the moved steps and real runs of the skill hold the change.

## Files
- `skills/sdlc/review/SKILL.md` - `description`: "a pull request, a spec or a branch", one sentence on the spec playbook, the verify-spec triggers ("verify this spec, check this spec PR, review this spec"), and "Not for" keeps only handle-review (1024 characters or fewer, no `<`, `>` or `: `). `argument-hint` adds `spec-path`; Args add `spec-path` and the issue with a spec. `--local`, `--level` and `--verify` say how they apply to `spec`. `--auto` adds that with `spec` it keeps verify-spec's `--auto`: at the round limit verify again only when commits landed after the latest `[spec]` review, else skip (`spec.md` step 2), and the `[spec]` review body gets no `## Assumptions`. Step 2 reads the settings the `spec` row needs. Step 2 adds the `spec` row. Step 3's no-match message: `review` only reviews pull requests, specs or `--local` branch diffs. Step 4 adds that `spec` reads `references/spec_brief.md`.
- `skills/sdlc/review/playbooks/spec.md` (new) - the seven steps above; Rules: today's rules 1 and 2, and rule 3 as "Advise only. Never approve, request changes, merge, commit, push, open an issue, resolve a review thread, edit the spec or write a file in the repository." (AC3); Output: today's Output.
- `.sdlc/specs/159-review-spec-playbook.md` - this spec.
- `skills/sdlc/review/references/spec_brief.md` - moved from `verify-spec/references/`, unchanged.
- `skills/sdlc/verify-spec/`, `.agents/skills/verify-spec`, `.claude/skills/verify-spec` - removed.
- `skills/sdlc/to-spec/SKILL.md` step 7 - "run `verify-spec` on the spec" becomes "run `review` on the spec file (its `spec` playbook)"; `references/auto_mode.md` - "run `verify-spec` even when" becomes "run `review` on the spec file (its `spec` playbook) even when".
- `skills/sdlc/handle-review/SKILL.md` step 6 - `verify-spec <spec-path> --local` becomes `review <spec-path> --local`. `references/standalone.md` - "run `verify-spec --local` if available" becomes "run `review <spec-path> --local` if available". A standalone run has no settings, and `review` stops without them as `verify-spec` did, so there it stays not available and the step is skipped, as today. Nothing else in handle-review changes (#161 folds it).
- `README.md` - drop `verify-spec` from the `sdlc` row of Plugins and its row in "What each skill does"; the `review` row adds "`spec` verifies a spec or a Spec PR"; "Reviewing with `review`" adds the `spec` row above `code` and the spec path to its command line; "Renamed skills" adds `verify-spec` -> `review` and one note: `verify-spec` is now the `spec` playbook, and a spec is verified locally by its path, as `review <task> --local` reviews the code of the branch.

## Test plan
- `test ! -e` on `skills/sdlc/verify-spec`, `.agents/skills/verify-spec` and `.claude/skills/verify-spec`; `claude plugin validate skills/sdlc` passes and lists no `sdlc:verify-spec`; `git grep -n verify-spec` outside `.sdlc/specs/` and `.sdlc/task/` finds only the README "Renamed skills" row and note (AC4).
- `ls skills/sdlc/review/playbooks` lists `code.md` and `spec.md`, neither with frontmatter; the create-skill lint rules hold for `review/SKILL.md`, and each `references/` path named in it exists (AC1).
- A script compares `verify-spec/SKILL.md` steps 1 to 7 at d7d081a with `spec.md` steps 1 to 7: the only differences are the edits allowed in Seam; `git diff -M --summary` shows `spec_brief.md` as a 100% rename (AC2).
- A fresh agent dry-runs the router from the branch: a spec path (with and without `--local`), a Spec PR and an issue with a spec select `spec`; a Code PR, the spec cleanup PR #197 and `<task> --local` select `code`; a number that is neither a PR nor an issue with a spec gets the no-match message (AC1).
- A real run of `review <spec-path> --local` verifies this spec with a fresh verifier and posts nothing; a real run on a Spec PR posts one `[spec]` comment review (AC1, AC2).
- `grep -n -E 'git commit|git push|gh issue create|resolveReviewThread|--add-label' skills/sdlc/review/playbooks/spec.md` finds nothing, and its Rules forbid commit, opening an issue and resolving a thread (AC3).
- `git diff --stat origin/main...HEAD` touches only the files listed here.

## Assumptions
- Autonomous run (owner's order): the choices a person would make are the most conservative reading of #159.
- An issue number still names a spec, as `verify-spec <issue>` did, but only without `--local`. `review <task> --local` is the local code review that `implement-spec` runs, so a number with `--local` must stay a `code` task; `verify-spec <issue> --local` becomes `review <spec-path>` (a path never resolves to a PR, so it is verified locally with or without `--local`). Step 2 of `spec.md` stays word for word: its "for an issue number" branch still runs for an issue without `--local` that is not a PR.
- `--level` and `--verify` do not apply to `spec` (`verify-spec` had neither); a Spec PR selects `spec` with `--level`, `--verify` or `--auto`.
- `verify-spec` mentions in shipped specs and task records under `.sdlc/specs/` and `.sdlc/task/` are history and stay; `code.md` already leaves `[spec]` reviews out of its round count and is not changed.
- The orchestrator dependency of `review` stays as it is (#156 moves orchestrator).

## Open questions
- None.
