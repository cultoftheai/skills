# Jira

Do each operation with the Jira tool that is connected in the session. If no Jira tool is connected, ask the person to connect one, and go on after they have.

## Read

Get the issue with its title, description, status, parent, sub-issues and comments.

An issue is open when its status category is not `done`.

## Read state

Get the issue with its summary, description, status, comments, issue type and parent. Get the parent with its summary, description, status and issue type. Get the children with this JQL, each with its summary, description, status and issue type:

```
parent = <key>
```

Get the issue links of the type `Blocks` where another issue blocks this one.

- An issue is open when its status category is not `done`.

## Comment

Add a comment to the issue. To update a comment, edit your own last comment.
