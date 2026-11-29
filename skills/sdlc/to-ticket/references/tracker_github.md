# GitHub

## Search

```sh
gh issue list --state all --search "<terms>" --json number,title,state,url --limit 20
```

- `state` is `OPEN` or `CLOSED`. An `OPEN` issue is open.
- Run one search for each group of key terms when one search returns nothing useful.

## Create

`gh issue create --title "<title>" --body-file <file>`. Add `--type <type>` when `issue.types` has a type for the kind of issue: `epic`, `story`, `task`. Add `--parent <issue>` to create it under an epic.

## Edit

`gh issue edit <issue> --body-file <file>`. Add labels with `gh issue edit <issue> --add-label <names>`.

## Comment

`gh issue comment <issue> --body-file <file>`. Update your own last comment with `--edit-last`.

## Size

`gh issue edit <issue> --add-label size:<XS|S|M|L|XL> --remove-label <other size labels on the issue>`. The other size labels are the `size:XS` to `size:XL` labels that the issue has now, read with `gh issue view <issue> --json labels`. Leave out `--remove-label` when there are none.

## Stage

Set it with `gh issue edit <issue> --add-label <stage> --remove-label <other stage labels on the issue>`. Read the labels with `gh issue view <issue> --json labels`, and leave out `--remove-label` when the issue has no other stage label. The stage of an issue is its stage label: `ready`, `shaped`, `in-progress`, `review`, `done`, `blocked`.
