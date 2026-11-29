# GitHub

## Read

`gh issue view <story> --json title,body,state,parent,subIssues,comments`

## Comment

`gh issue comment <story> --body-file <file>`. Update your own last comment with `--edit-last`.

## Open Design PR

`gh pr create --base <default_branch> --title "Design for #<story>: <title>" --body-file <file>` (include `Design for #<story>`, never `Closes #<story>`).

## Size

Rewrite the `## Size` line in the body, or append a `## Size` section when the body has none, with `gh issue edit <story> --body-file <file>`.
