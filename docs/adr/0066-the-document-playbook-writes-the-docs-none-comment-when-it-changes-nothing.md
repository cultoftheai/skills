# 66. The document playbook writes the docs none comment when it changes nothing

## Status

Accepted

## Context

ADR 48 lets the PR state `not documented` stop matching after a PR comment that starts with `<prefix> [docs] none:`. `produce` only reads that comment. Story #268 asks that a run with nothing to document pushes nothing, says why, and that the next run does not ask again.

## Decision

`playbooks/document.md` posts one comment `<prefix> [docs] none: <reason>` when the diff has nothing a reader would look up, and also when the edit and ADR steps changed no file. The reason is in the comment. It posts the comment only when it pushed no commit.

## Rejected alternatives

- Post nothing, as `document` does. The next run asks for the document step again (ADR 34).
- Post the comment only for the first case. A run that looked but changed no page would then come back each time.
- Ask the person if the PR needs docs. The step must run without a person, as `document` does.

## Consequences

- Each PR leaves the docs state with a commit or with a reason in plain view.
- A person who disagrees deletes the comment, and the next run documents the PR.
