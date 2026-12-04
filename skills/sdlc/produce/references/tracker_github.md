# GitHub

## Read

`gh issue view <issue> --json title,body,state,parent,subIssues,comments`

## Read state

`gh issue view <issue> --json title,body,state,comments,issueType,parent,subIssues,blockedBy`. Then run `gh issue view <issue> --json title,body,state,issueType` for the parent and for each sub-issue.

- `state` is `OPEN` or `CLOSED`. An `OPEN` issue is open.
- `issueType` is `null` when the issue has no type.

## Comment

`gh issue comment <issue> --body-file <file>`. Update your own last comment with `--edit-last`.

## Open Spec PR

`gh pr create --base <default_branch> --title "Spec for #<issue>: <title>" --body-file <file>` (include `Spec for #<issue>`, never `Closes #<issue>`).
