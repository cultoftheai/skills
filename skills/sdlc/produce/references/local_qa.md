# Local QA

Show that the branch works on its real surface. The folder is `<work.path>/<task>/` (fallback `.sdlc/work/<task>/`), or `<work.path>/fix/` for a no-ticket fix. Ensure the folder exists (`mkdir -p`) and never stage or commit it.

1. **Load inputs** - Read `guides.qa` from `.sdlc/settings.json`. If it is `null`, say that the run has no QA guide. Read the acceptance criteria of the task with the tracker reference, and the test plan of its spec. A no-ticket fix has neither; check the edit it makes.
2. **Ready to run?** - Run `git status --porcelain -- . ":!<work.path>"`. If any file outside `<work.path>/` has changes, stop: "uncommitted changes". Start the app, endpoint or command as `guides.qa` says. If it does not run, stop and say what you tried and the error. On a stop, write nothing to `self-qa.md`.
3. **Run checks** - Check each acceptance criterion on the real surface. Record the exact command or action and what you saw.
4. **Record run** - Prepend the run below at the top of `<folder>/self-qa.md` without committing it. Its `Commit` is the full SHA of `git rev-parse HEAD`.

## self-qa.md run

```
## Run <ISO date>
Commit: <full sha of HEAD>
Result: pass|fail
### Steps
- <command or action> -> <what you saw>
```

## Rules

1. A check passes only on the real surface. A clean build and green tests are not a pass for behaviour that a user, API client or operator sees.
2. The run is a pass only when every check passed. A check that you skipped or could not run makes the run a fail.
3. Write what you saw, not what you expected. On a fail, write enough to reproduce it.
4. Change no code during the run. The playbook fixes what the run finds.
5. Never edit an older run. Describe screens in words.
6. Write each assumption, such as how you started the app without a QA guide, under `## Assumptions` directly below the run.
