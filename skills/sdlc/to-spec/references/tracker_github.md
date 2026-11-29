# GitHub

## Read

`gh issue view <issue> --json title,body,labels,parent,subIssues,comments`

## Comment

`gh issue comment <issue> --body-file <file>`. Update your own last comment with `--edit-last`.

## Open Spec PR

`gh pr create --base <default_branch> --title "Spec for #<issue>: <title>" --body-file <file>` (include `Spec for #<issue>`, never `Closes #<issue>`).

## Size

`gh issue edit <issue> --add-label size:<XS|S|M|L|XL> --remove-label <other size labels on the issue>`. The other size labels are the `size:XS` to `size:XL` labels that the issue has now, read with `gh issue view <issue> --json labels`. Leave out `--remove-label` when there are none.

## Stage

Set it with `gh issue edit <issue> --add-label <stage> --remove-label <other stage labels on the issue>`. Read the labels with `gh issue view <issue> --json labels`, and leave out `--remove-label` when the issue has no other stage label. The stage of an issue is its stage label: `ready`, `shaped`, `in-progress`, `review`, `done`, `blocked`.
