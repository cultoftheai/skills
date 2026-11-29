# Linear

Do each operation with the Linear tool that is connected in the session. If no Linear tool is connected, ask the person to connect one, and go on after they have. With `--auto`, go to step 8 and name the missing tool.

## Read

Get the issue with its title, description, state and comments.

An issue is open when its state type is not `completed` or `canceled`.

## Create

Create the issue in the team `issue.project`. Linear has no issue types. To create it under the story, set its parent issue. For each blocker, add a `blocks` relation from the blocker to the new issue.

## Edit

Update the description of the issue.

## Comment

Add a comment to the issue. To update a comment, edit your own last comment.

## Size

Rewrite the `## Size` line in the description, or append a `## Size` section when the description has none, and update the description.
