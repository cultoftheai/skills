# Branch, spec file, and delivery

- File path: `.sdlc/specs/<issue>-<slug>.md`, directly under `.sdlc/specs/`.
- Branch: `git fetch origin <default_branch>`, then `git switch -c spec/<issue>-<slug> origin/<default_branch>`. If the branch already exists, switch to it.
- Spec PR: commit `.sdlc/specs/<issue>-<slug>.md`, push `spec/<issue>-<slug>`, and open a PR whose body contains `Spec for #<issue>` (never `Closes #<issue>`, `Fixes #<issue>`, or `Resolves #<issue>`, so merging the spec does not close the task).
