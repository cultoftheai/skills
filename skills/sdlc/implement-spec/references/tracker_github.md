# GitHub

## Read

`gh issue view <issue> --json title,body,labels,comments`

## Comment

`gh issue comment <issue> --body-file <file>`. Update your own last comment with `--edit-last`.

## Stage

Set it with `gh issue edit <issue> --add-label <stage> --remove-label <other stage labels on the issue>`. Read the labels with `gh issue view <issue> --json labels`, and leave out `--remove-label` when the issue has no other stage label. The stage of an issue is its stage label: `ready`, `shaped`, `in-progress`, `review`, `done`, `blocked`.
