# Linear

Do each operation with the Linear tool that is connected in the session. If no Linear tool is connected, ask the person to connect one, and go on after they have. With `--auto`, go to step 10 and name the missing tool.

## Search

Search the team `issue.project` with the key terms as the query.

- An issue is open when its state type is not `completed` or `canceled`.
- Report each match by its identifier, such as `ENG-12`, its title and its state.

## Create

Create the issue in the team `issue.project`. Linear has no issue types. To create it under an epic, set its parent issue.

## Edit

Update the description of the issue.

## Comment

Add a comment to the issue. To update a comment, edit your own last comment.

## Size

Rewrite the `## Size` line in the description, or append a `## Size` section when the description has none, and update the description.
