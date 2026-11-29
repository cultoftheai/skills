# 17. Review names a spec by its path when --local is set

## Status

Accepted

## Context

`verify-spec` became the `spec` playbook of `review`. `verify-spec` took a Spec PR, an issue number or a spec path, and with `--local` it read an issue number as the issue whose spec it verifies. `review` already reads a number with `--local` as a task, and `implement-spec` runs `review <task> --local` for its local code review. Every task that `implement-spec` builds has a spec, so one number with `--local` cannot mean both.

## Decision

The `spec` row of the router comes before `code`. It matches a target that is a file path ending in `.md`, with or without `--local`. Without `--local` only, it also matches a Spec PR, or an issue that is not a PR and has a spec. A number with `--local` stays a `code` task. To verify a spec locally, give its path: `review <spec-path>`.

## Rejected alternatives

- Send an issue number with `--local` to `spec` when the issue has a spec. `review <task> --local` from `implement-spec` would then verify the spec, not review the code.
- Match any target that holds a `/` as a path. A PR URL or a branch name would then select `spec`.
- Match only a path that exists. A mistyped spec path with `--local` would then fall to `code` and run as a task, not stop in `spec.md` step 2, which checks that the file exists.

## Consequences

- `verify-spec <issue> --local` has no exact equivalent. The README note under "Renamed skills" points to `review <spec-path>`.
- An issue number with a spec and no `--local`, which got the no-match message before, now runs the `spec` playbook.
