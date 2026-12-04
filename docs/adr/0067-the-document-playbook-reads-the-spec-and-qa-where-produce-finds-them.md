# 67. The document playbook reads the spec and QA where produce finds them

## Status

Accepted

## Context

`document` reads `<task.path>/<task>/SPEC.md` and `<task.path>/<task>/QA.md`. Under `produce`, the spec is a file in `<specs.path>/` on the PR branch or the default branch, and the local proof is `self-qa.md` in the work folder, which is not committed. The PR state `not documented` comes before Official QA, so the PR has no `[qa]` comment in most runs.

## Decision

`playbooks/document.md` reads the spec as `produce` step 2 finds it, also at the PR head, with the legacy `SPEC.md` and the `## SPEC.md` comment as fallbacks. It takes the QA facts from the newest `<prefix> [qa]` PR comment, else the newest run of `self-qa.md` that `references/evidence.md` finds, else from the diff alone. The diff leaves out the work, task and specs folders.

## Rejected alternatives

- Read only `QA.md` in the task folder. New tasks have none, so the step would have no QA facts.
- Wait for Official QA before the docs. The docs commit would then move the head after QA, and the order of the PR states would change.
- Stop when no QA facts are found. On another machine the work folder is missing (DESIGN item 14), and the diff is enough to document.

## Consequences

- Docs written on another machine rest on the diff and the spec only.
