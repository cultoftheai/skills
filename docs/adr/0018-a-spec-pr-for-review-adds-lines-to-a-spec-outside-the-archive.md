# 18. A Spec PR for review adds lines to a spec outside the archive

## Status

Accepted

## Context

`review` selects the `spec` playbook for a Spec PR. `handle-review` step 3 and `qa` call a PR a Spec PR when every changed path is under `<specs.path>/`. The spec cleanup PR that `merge-pr` opens after a merge also changes only paths under `<specs.path>/`: it moves a spec into `<specs.archive_path>/` or deletes it. `review` on such a PR ran the `code` playbook before this change.

## Decision

For `review`, a Spec PR is a PR whose `gh pr view <pr> --json files` lists at least one file, every path under `<specs.path>/`, and one path outside `<specs.archive_path>/` (fallback `.sdlc/specs/archived`) with `additions` above 0. A cleanup PR (a rename into the archive with 0 additions, or a delete) still selects `code`.

## Rejected alternatives

- Use the test of `handle-review` step 3 alone. A cleanup PR would then verify an archived or deleted spec.
- Find cleanup PRs by their `SDLC-Spec-Archive: true` commit trailer or their "Clean up spec for" title. The router would then read commits or rely on a title that a person can edit.
- Use `<specs.path>/archived` as the archive fallback. `qa`, `merge-pr`, `open-pr` and `implement-spec` use `.sdlc/specs/archived`, so a custom `specs.path` would test another folder than the one `merge-pr` writes to.

## Consequences

- `review` and `handle-review` can classify a cleanup PR differently: `handle-review` treats it as a Spec PR and skips app QA, while `review` runs `code`.
- A Spec PR that only removes lines from a spec selects `code`.
