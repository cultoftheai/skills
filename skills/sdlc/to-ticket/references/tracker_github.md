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

`gh issue edit <issue> --body-file <file>`.

## Comment

`gh issue comment <issue> --body-file <file>`. Update your own last comment with `--edit-last`.

## Size

Rewrite the `## Size` line in the body, or append a `## Size` section when the body has none, with `gh issue edit <issue> --body-file <file>`.
