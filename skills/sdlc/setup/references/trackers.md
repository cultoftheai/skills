# Tracker mapping

Fill the keys of `issue.project` and `issue.types` that step 3 did not keep (all of them after `issue.tracker` is rejected at step 6), for the tracker in `issue.tracker`. Show the mapping.

A move to another tracker sets up only the new one. It leaves the old tracker and its issues as they are and moves no issue. Say so in the report.

## GitHub

- `issue.project`: `null`.
- `issue.types`: run `gh api orgs/<owner>/issue-types --jq '.[].name'`. It fails for a repository that a user owns: then all `null`. Match epic to `Epic` or `Feature`, story to `Story` or `Feature`, task and subtask to `Task`. Anything unmatched is `null`.

## Jira

Use the Jira tool that is connected in the session. If none is connected, ask the person to connect one. With `--auto`, keep the defaults in `references/settings.json` and list these keys as assumptions.

- `issue.project`: list the projects. Take the only one, or ask which one.
- `issue.types`: read the issue types of the project. Match epic to `Epic`, story to `Story`, task to `Task`, subtask to `Sub-task` or `Subtask`.

## Linear

Use the Linear tool that is connected in the session. If none is connected, ask the person to connect one. With `--auto`, keep the defaults in `references/settings.json` and list these keys as assumptions.

- `issue.project`: list the teams and use the team key. Take the only one, or ask which one.
- `issue.types`: all `null`. Linear has no issue types. An epic or a story is a parent issue.

