# GitHub

## Read

`gh issue view <issue> --json title,body,state,parent,subIssues,comments`

## Comment

`gh issue comment <issue> --body-file <file>`. Update your own last comment with `--edit-last`.

## Open Spec PR

`gh pr create --base <default_branch> --title "Spec for #<issue>: <title>" --body-file <file>` (include `Spec for #<issue>`, never `Closes #<issue>`).

## Size

Rewrite the `## Size` line in the body, or append a `## Size` section when the body has none, with `gh issue edit <issue> --body-file <file>`.
