# Tracker mapping

Fill the keys of `issue.project`, `issue.stages`, `issue.size_field` and `issue.types` that step 3 did not keep (all of them after `issue.tracker` is rejected at step 6), for the tracker in `issue.tracker`, so that the skills leave each tracker in about the same state. Show the mapping, and ask about each new stage that maps to `null`: keep the label, or name a status. On a run with a kept mapping, step 7 only creates the labels that are still missing. It never changes or recreates a label, a status or a type that exists.

A move to another tracker sets up only the new one. It leaves the old tracker and its issues as they are and moves no issue. Say so in the report.

## GitHub

- `issue.project`: `null`. `issue.stages`: all `null`, so the stage labels hold the stage. `issue.size_field`: `label`.
- `issue.types`: run `gh api orgs/<owner>/issue-types --jq '.[].name'`. It fails for a repository that a user owns: then all `null`. Match epic to `Epic` or `Feature`, story to `Story` or `Feature`, task and subtask to `Task`. Anything unmatched is `null`.
- Labels: `gh label list --limit 1000 --json name --jq '.[].name'` lists the labels that exist. A label in the table below is missing when no name matches it without case. Create each missing one with `gh label create <name> --color <color> --description "<description>"`. Never edit or delete a label that exists.

## Jira

Use the Jira tool that is connected in the session. If none is connected, ask the person to connect one. With `--auto`, keep the defaults in `references/settings.json` and list these keys as assumptions.

- `issue.project`: list the projects. Take the only one, or ask which one.
- `issue.stages`: read the statuses of the project. Match without case: ready to `Ready` or `To Do`, shaped to `Shaped`, in-progress to `In Progress`, review to `In Review` or `Review`, done to `Done`, blocked to `Blocked`. Anything unmatched is `null`.
- `issue.size_field`: `label`. Jira has no T-shirt field.
- `issue.types`: read the issue types of the project. Match epic to `Epic`, story to `Story`, task to `Task`, subtask to `Sub-task` or `Subtask`.
- Labels: Jira creates a label when an issue first gets it. Nothing to create.

## Linear

Use the Linear tool that is connected in the session. If none is connected, ask the person to connect one. With `--auto`, keep the defaults in `references/settings.json` and list these keys as assumptions.

- `issue.project`: list the teams and use the team key. Take the only one, or ask which one.
- `issue.stages`: read the workflow states of the team. Match without case: ready to `Ready` or `Todo`, shaped to `Shaped`, in-progress to `In Progress`, review to `In Review`, done to `Done`, blocked to `Blocked`. Anything unmatched is `null`.
- `issue.size_field`: `estimate` when the team uses the T-shirt estimate scale. If not, `label`.
- `issue.types`: all `null`. Linear has no issue types. An epic or a story is a parent issue.
- Labels: the team needs the stage label of each stage that maps to `null`, and `size:XS` to `size:XL` when `issue.size_field` is `label`. Their names, colors and descriptions are in the table below. List the missing ones, and create them in the team with the tool.

## Labels

| Name | Color | Description |
|---|---|---|
| `ready` | `0E8A16` | The what is agreed. Anyone can pick it up. |
| `shaped` | `1D76DB` | The how is agreed. |
| `in-progress` | `FBCA04` | Code is being written. |
| `review` | `5319E7` | A pull request is open. |
| `done` | `0B6E2E` | Merged and closed. |
| `blocked` | `B60205` | Cannot move. The reason is on the issue. |
| `size:XS` | `EDEDED` | One obvious edit. Nothing to plan. |
| `size:S` | `C2E0C6` | One outcome, one module, one PR. |
| `size:M` | `FEF2C0` | One outcome in two or three tasks. |
| `size:L` | `F9D0C4` | Tasks share a decision. Needs a design. |
| `size:XL` | `D93F0B` | More than one outcome. An epic. |
