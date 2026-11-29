# Standalone run

Read this file when the repo has no `.sdlc/settings.json`. Do not stop for the missing file. Do the changes below and run the rest of the flow as written.

- **Settings.** If the settings file does not exist, use the defaults: `review.prefix` is `:robot:`, `review.resolve` is `reviewer`, `guides.code_review` is `null`, `guides.development` is `null`, `specs.path` is `.sdlc/specs`, `work.path` is `.sdlc/work`.
- **review-triage.md.** Write `<work.path>/<id>/review-triage.md` locally without committing it. Give the user its path.
- **Verify.** On a Spec/Design PR (all diff paths under `<specs.path>/`), skip app QA (run `verify-spec --local` if available). On a Code PR, if `qa` is not available, run the checks that the repo defines for the changed code (test and lint commands, or the PR checks) and report each command and result.
