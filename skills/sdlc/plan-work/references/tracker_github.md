# GitHub

## Read state

`gh issue view <issue> --json title,body,state,comments,issueType,parent,subIssues,blockedBy`. Then run `gh issue view <issue> --json title,body,state,issueType` for the parent and for each sub-issue.

- `state` is `OPEN` or `CLOSED`. An `OPEN` issue is open.
- `issueType` is `null` when the issue has no type.

## Search

```sh
gh issue list --state all --search "<terms>" --json number,title,state,url --limit 20
```

- Run one search for each group of key terms when one search returns nothing useful.

## Create

`gh issue create --title "<title>" --body-file <file>`. Add `--type <type>` when `issue.types` has a type for the kind of issue: `epic`, `story`, `task`, or `subtask` for a task under a story. Add `--parent <issue>` to create it under an epic or a story. Add `--blocked-by <numbers>` for its blockers.

## Edit

`gh issue edit <issue> --body-file <file>`.

## Comment

`gh issue comment <issue> --body-file <file>`. Update your own last comment with `--edit-last`.
