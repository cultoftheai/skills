# Jira

Do each operation with the Jira tool that is connected in the session. If no Jira tool is connected, ask the person to connect one, and go on after they have.

## Read state

Get the issue with its summary, description, status, comments, issue type and parent. Get the parent with its summary, description, status and issue type. Get the children with this JQL, each with its summary, description, status and issue type:

```
parent = <key>
```

Get the issue links of the type `Blocks` where another issue blocks this one.

- An issue is open when its status category is not `done`.

## Search

Search with this JQL:

```
project = <issue.project> AND text ~ "<terms>" ORDER BY updated DESC
```

- Report each match by its key, such as `ABC-12`, its summary and its status.

## Create

Create the issue in the project `issue.project`, with the type that `issue.types` gives for its kind: `epic`, `story`, `task`, or `subtask` for a task under a story. To create it under an epic or a story, set its parent to that key. For each blocker, add an issue link of the type `Blocks` from the blocker to the new issue.

## Edit

Update the description of the issue.

## Comment

Add a comment to the issue. To update a comment, edit your own last comment.
