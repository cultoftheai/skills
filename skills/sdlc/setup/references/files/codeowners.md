# CODEOWNERS

Kind `codeowners`. GitHub asks the owners of each changed path for a review. When branch protection requires a review from code owners, their approval is needed to merge. A wrong owner blocks merges, so each owner comes from the history or from an answer.

## Sections

| Section | What goes in | Suggestions |
| --- | --- | --- |
| Default owner | The `*` line | The people or the team that review most changes |
| Areas | One line for each folder with its own owners | The top folders with a clear main author in the history |

The last matching line wins, so the `*` line comes first.

## Scan

- The current file.
- The authors of each top folder: `git shortlog -sn --no-merges --since="1 year ago" HEAD -- <folder>`.
- The GitHub handles of those authors: `gh api "repos/{owner}/{repo}/commits?path=<folder>&per_page=30" --jq '.[].author.login'`.
- The teams: `gh api orgs/<owner>/teams --jq '.[].slug'`. It fails for a repository that a user owns.
- Branch protection, to say whether code owners must approve.

## Overlaps

The Needs extra care section of the code review guide.

## Questions

1. Who owns each area? Show the proposal from the history.
2. Should a team own an area in place of people?

## Good and bad rules

- Good: "`/migrations/ @acme/data-team`", from the teams list. Bad: "`/migrations/ @dba`", a handle that no source gives.

## Checks

- Each handle is a user or a team that `gh api users/<login>` or the teams list finds.
- Each path exists.
- The `*` line is the first rule.

## Size

As many lines as there are areas. There is no generic file: with no owner from the history or an answer, there is nothing to write.
