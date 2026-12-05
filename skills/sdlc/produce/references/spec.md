# Task spec

At most about 40 lines, not counting `## Decisions` and `## Assumptions`. It says how this task is built. The issue says what and why, so link to it and do not repeat it.

Write `.sdlc/specs/<issue>-<slug>.md` from `.sdlc/templates/spec.md`. If that file does not exist, use `assets/templates/spec.md` and say so in the report.

- Follow the patterns in the development guide.
- `## Decisions` holds only questions the person answered. Choices taken with no person go under `## Assumptions`.
- An open question that changes the data model or a public contract, and that is still open after the questions, is a hard stop. Write no spec, and name the question in the report.
