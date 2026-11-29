# Jira

Do each operation with the Jira tool that is connected in the session. If no Jira tool is connected, ask the person to connect one, and go on after they have. With `--auto`, go to step 10 and name the missing tool.

## Search

Search with this JQL:

```
project = <issue.project> AND text ~ "<terms>" ORDER BY updated DESC
```

- An issue is open when its status category is not `done`.
- Report each match by its key, such as `ABC-12`, its summary and its status.

## Create

Create the issue in the project `issue.project`, with the type that `issue.types` gives for its kind: `epic`, `story`, `task`. To create it under an epic, set its parent to the epic key.

## Edit

Update the description of the issue.

## Comment

Add a comment to the issue. To update a comment, edit your own last comment.

## Size

Rewrite the `## Size` line in the description, or append a `## Size` section when the description has none, and update the description.
