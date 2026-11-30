# 21. Review runs the feedback playbook without SDLC settings

## Status

Accepted

## Context

`handle-review` ran in a repository without `.sdlc/settings.json` with the defaults in `references/standalone.md`. `review` stopped without settings.

## Decision

Step 1 of `review` lets only the `feedback` row, or `--playbook feedback`, run without the settings file. Its playbook reads `references/standalone.md`. Any other target says `Run /setup first.` in step 3.

## Rejected alternatives

- Stop every run without settings. That drops the standalone `handle-review` run.

## Consequences

- The `code` and `spec` playbooks still need `.sdlc/settings.json`.
- In a standalone run on a Spec PR, `review <spec-path> --local` is not available, so the spec is not verified again.
