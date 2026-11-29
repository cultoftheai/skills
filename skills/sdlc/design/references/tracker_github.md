# GitHub

## Read

`gh issue view <story> --json title,body,labels,parent,subIssues,comments`

## Comment

`gh issue comment <story> --body-file <file>`. Update your own last comment with `--edit-last`.

## Open Design PR

`gh pr create --base <default_branch> --title "Design for #<story>: <title>" --body-file <file>` (include `Design for #<story>`, never `Closes #<story>`).

## Size

`gh issue edit <story> --add-label size:<XS|S|M|L|XL> --remove-label <other size labels on the issue>`. The other size labels are the `size:XS` to `size:XL` labels that the issue has now, read with `gh issue view <story> --json labels`. Leave out `--remove-label` when there are none.

## Stage

Set it with `gh issue edit <story> --add-label <stage> --remove-label <other stage labels on the issue>`. Read the labels with `gh issue view <story> --json labels`, and leave out `--remove-label` when the issue has no other stage label. The stage of an issue is its stage label: `ready`, `shaped`, `in-progress`, `review`, `done`, `blocked`.
