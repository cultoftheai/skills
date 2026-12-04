# Code review guide

Kind `code_review`. The `guide` reviewer of `qa` checks a diff against each rule of this file, and `produce` reads it when it answers a review. Write each rule so that a reviewer can say pass or fail for one diff.

## Sections

| Section | What goes in | Suggestions |
| --- | --- | --- |
| Block the merge | The faults that stop a merge | A failed acceptance criterion, a missing test for a change in behaviour, data loss, a security hole, a broken public contract, a migration with no way back |
| Needs extra care | The risky areas and what to check in each | The paths with an owner in `CODEOWNERS`, and folders such as `migrations/`, `auth/`, `billing/` or the public API |
| Comment, do not block | What a reviewer can raise without a block | Names, structure, duplicates, a missing doc update |
| Do not comment | What a tool or a check already covers | Each linter, formatter and CI check by its name |
| How to comment | The severity words and the form of a comment | The severities `blocking`, `should-fix` and `nit` that `produce` and `qa` use. Cite the line and the rule. |
| Approval | Who approves and how many approvals a PR needs | The branch protection of the default branch |

## Scan

- The PR template and `CODEOWNERS`.
- CI: the job names in `.github/workflows/*.yml` or `.gitlab-ci.yml`.
- Branch protection: `gh api repos/{owner}/{repo}/branches/<default_branch>/protection`, for the required checks and the number of approvals. It can fail without admin rights. Then ask.
- Past reviews: `gh pr list --state merged --limit 20 --json number`, then `gh api repos/{owner}/{repo}/pulls/<n>/comments --jq '.[].body'` for each. A theme in two or more PRs is a proposed rule. Cite the PR numbers.
- Risky paths: folders with names such as `migrations`, `auth`, `security`, `billing`, `payment`, `api` or `public`.
- The lint configs, and the ADR folder for decisions that a reviewer enforces.

## Overlaps

A review section of `CONTRIBUTING.md` or the README, and `CODE_REVIEW.md`, `REVIEW.md` and `REVIEWING.md` when they are not this file.

## Questions

1. What must block a merge in this repository?
2. What should a reviewer not comment on?
3. Which parts of the code need extra care, and what should a reviewer check there?
4. Who must approve a change, and how many approvals does it need?

## Good and bad rules

- Good: "Block a change in `migrations/` that has no down migration." Bad: "Be careful with the database."
- Good: "Do not comment on the order of imports. `ruff` checks it." Bad: "Ignore style."
- Good: "Block a new endpoint that has no access check test." Bad: "Check security."

## Checks

- Each rule under Block the merge can be checked on one diff.
- Each severity word is `blocking`, `should-fix` or `nit`.

## Size

At most about 60 lines.
