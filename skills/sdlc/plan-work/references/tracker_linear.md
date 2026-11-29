# Linear

Do each operation with the Linear tool that is connected in the session. If no Linear tool is connected, ask the person to connect one, and go on after they have.

## Read state

Get the issue with its title, description, state, comments, parent and sub-issues, and the `blocks` relations where another issue blocks this one. Get the parent and each sub-issue with its title, description and state.

- Linear has no issue types.
- An issue is open when its state type is not `completed` or `canceled`.

## Search

Search the team `issue.project` with the key terms as the query.

- Report each match by its identifier, such as `ENG-12`, its title and its state.

## Create

Create the issue in the team `issue.project`. To create it under an epic or a story, set its parent issue. For each blocker, add a `blocks` relation from the blocker to the new issue.

## Edit

Update the description of the issue.

## Comment

Add a comment to the issue. To update a comment, edit your own last comment.
