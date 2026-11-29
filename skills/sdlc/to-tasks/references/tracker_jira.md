# Jira

Do each operation with the Jira tool that is connected in the session. If no Jira tool is connected, ask the person to connect one, and go on after they have. With `--auto`, go to step 8 and name the missing tool.

## Read

Get the issue with its title, description, status and comments.

An issue is open when its status category is not `done`.

## Create

Create the issue in the project `issue.project`, with the type that `issue.types` gives for its kind: `epic`, `story`, `task`, or `subtask` for a task under the story. To create it under the story, set its parent to the story key. For each blocker, add an issue link of the type `Blocks` from the blocker to the new issue.

## Edit

Update the description of the issue.

## Comment

Add a comment to the issue. To update a comment, edit your own last comment.

## Size

Rewrite the `## Size` line in the description, or append a `## Size` section when the description has none, and update the description.
