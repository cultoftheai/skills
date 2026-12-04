# 71. Verify names the check from the head and runs one

## Status

Accepted

## Context

Story #269 asks for one command for the independent checks. Today `review` and `qa` hold them, with four flags between them (`--playbook`, `--level`, `--verify`, `--local`). The person must pick the check and the flags. The state of a target already tells which check is missing: the reviews and comments on a PR carry the commit they checked.

## Decision

`/sdlc:verify` takes one target and one flag, `--local`. It reads which checks the head commit has (`skills/sdlc/verify/references/checks.md`), tells the person, and runs the first missing one: spec review, fix check, code review or Official QA, or the local fix check or local review with `--local`. It runs one check in a run, and reads the state again on the next run. When the head has every check, it runs nothing and posts nothing. Each check is a playbook in `skills/sdlc/verify/playbooks/`. Until a check has its playbook, `verify` runs nothing and names the `review` or `qa` command of today.

## Rejected alternatives

- Keep the flags of `review` in `verify`. The person would still pick the check, which the story rules out.
- Run every missing check in one run. A failed check must go back to `produce` before the next one is worth running, and one check per run keeps each report short.
- Store which checks ran in a file. The reviews and comments on the PR already hold it, and a file could go stale.

## Consequences

- A check counts for a later head only as `references/checks.md` allows (docs, spec and fixed commits). Any other new commit asks for the check again.
- `review` and `qa` stay until #272 removes them.
