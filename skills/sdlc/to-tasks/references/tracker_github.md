# GitHub

## Read

`gh issue view <issue> --json title,body,state,comments`

## Create

`gh issue create --title "<title>" --body-file <file>`. Add `--type <type>` when `issue.types` has a type for the kind of issue: `epic`, `story`, `task`, or `subtask` for a task under the story. Add `--parent <issue>` to create it under the story. Add `--blocked-by <numbers>` for its blockers.

## Edit

`gh issue edit <issue> --body-file <file>`.

## Comment

`gh issue comment <issue> --body-file <file>`. Update your own last comment with `--edit-last`.

## Size

Rewrite the `## Size` line in the body, or append a `## Size` section when the body has none, with `gh issue edit <issue> --body-file <file>`.
