---
name: setup
description: Use when a repository has no .sdlc/settings.json, when an SDLC skill says to run /setup first, when the SDLC settings need new keys, or when the team moves to another tracker. Detects the default branch, tracker, guide files, risk paths and search tools, asks seven short groups of questions, then validates and writes the settings file. After that it offers to create the stage and size labels and add the templates. Triggers - set up sdlc, configure the sdlc skills, create the sdlc settings, run setup again, we are moving from Jira to Linear. Not for adding labels to one issue or for changing one setting by hand.
argument-hint: "[--auto]"
---

## Dependencies

- **(cli tool) git** [Must] - Reads the repository and its remote.
- **(cli tool) gh** [Must] - Reads the default branch and the labels, and creates labels.

## Flags

- **--auto** [Optional] - Accept every detected value and default, and write the settings file only. If absent, ask each group and each change outside the settings file.

## Flow Graph

```mermaid
flowchart TD
    A[1. Check prerequisites]
    B{2. Can continue?}
    C[3. Read current settings]
    D[4. Detect values]
    E[5. Ask the groups]
    F{6. File approved?}
    G[7. Offer labels]
    H[8. Offer templates]
    I[9. Report]

    A --> B
    B -->|No| I
    B -->|Yes| C
    C --> D
    D --> E
    E --> F
    F -->|No| E
    F -->|Yes| G
    G --> H
    H --> I
```

## Flow steps

1. **Check prerequisites** - Record each result for the report: `git rev-parse --show-toplevel` (a Git repo), `gh auth status` (an authenticated `gh`), `git remote get-url origin` (the tracker). If `--auto` is passed, read `references/auto_mode.md`.
2. **Can continue?** - If there is no Git repo, go to step 9 and name the cause. If not, go to step 3.
3. **Read current settings** - If `.sdlc/settings.json` does not exist, keep no key and go to step 4. The values in `references/settings.json` are the defaults that step 5 shows. If it exists, check each key by reading. A key that is not in `references/settings.json` is unknown: name it. A missing key is asked. A key whose value is not one that `references/walkthrough.md` allows is asked. Keep every other key and its value. If the person asks in words to move to another tracker, such as "we are moving from GitHub to Jira", drop the `issue.tracker`, `issue.project`, `issue.stages`, `issue.size_field` and `issue.types` values. If every key is kept and nothing was dropped, go to step 7.
4. **Detect values** - Read `references/walkthrough.md`. Detect each key that step 3 did not keep.
5. **Ask the groups** - Ask the seven groups in `references/walkthrough.md` in order, one group for each message. Show the detected value or the default in `references/settings.json` for each key. Ask only what detection could not answer, each key that the person rejected at step 6 (for a rejected `issue.tracker`, also group 2, detected again as `references/trackers.md` says), and always ask `issue.tracker` unless step 3 kept it. Skip a group that has no key left to ask.
6. **File approved?** - Show the finished file and get a yes. On a no, ask which keys to change, write nothing and go back to step 5. A rejected `issue.tracker` is a move to another tracker: drop it and its mapping keys as step 3 does, and keep every other answer. On a yes, copy `references/settings.json` to `.sdlc/settings.json` when it does not exist. Write the answers into `.sdlc/settings.json`, then check it as step 3 does. Fix each key that the check names and check again.
7. **Offer labels** - Find the missing labels as `references/trackers.md` says for `issue.tracker`. If any are missing, ask yes or no. On yes, create them as it says.
8. **Offer templates** - Ask yes or no. On yes, copy the templates of every skill next to this one, the files in `<skill>/assets/templates/`, into `.sdlc/templates/`. When a template already exists, list it and ask whether to keep it or override it. Create the `specs.path`, `specs.archive_path` and `work.path` folders. When `work.path` is under `.sdlc/`, add it without the `.sdlc/` part and with a trailing `/` to `.sdlc/.gitignore`, unless that line is there. When it is outside `.sdlc/`, say to add it to the gitignore by hand.
9. **Report** - Give the report from the Output section.

## Rules

1. Never change, drop or ask again about a value that is in the settings file and valid, unless the person rejects it at step 6. A kept tracker and its mapping stay as they are, unless the person asks in words to move to another tracker or rejects `issue.tracker` at step 6. Never infer a move from the remote or from detection.
2. Take keys and defaults only from `references/settings.json`, and allowed values only from `references/walkthrough.md`.
3. Set a guide with no file to `null`. Never create a guide file.
4. Change nothing outside `.sdlc/settings.json` without a yes for that step.
5. Leave every change uncommitted.

## Output

- `.sdlc/settings.json`, and, when accepted, the labels, `.sdlc/templates/`, the specs, archive and work folders, and `.sdlc/.gitignore`.
- A report: each prerequisite and its result (Git repo, `gh` login, tracker, whether a tool for a Jira or Linear tracker is connected, and whether the `research.engine` tool is connected), each key as kept, detected, default or chosen, and each offer as done, declined, left to do or not available for the tracker.
