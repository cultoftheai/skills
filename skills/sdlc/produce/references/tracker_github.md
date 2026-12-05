# GitHub

## Read

`gh issue view <issue> --json title,body,state,parent,subIssues,comments`

## Read state

`gh issue view <issue> --json title,body,state,comments,parent,subIssues,blockedBy`. Then run `gh issue view <issue> --json title,body,state` for the parent and for each sub-issue.

- `state` is `OPEN` or `CLOSED`. An `OPEN` issue is open.

## Open Spec PR

`gh pr create --base <default_branch> --title "Spec for #<issue>: <title>" --body-file <file>` (include `Spec for #<issue>`, never `Closes #<issue>`).
