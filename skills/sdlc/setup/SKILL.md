---
name: setup
description: Use when a repository has no .sdlc/settings.json, when an SDLC skill says to run /setup first, when the SDLC settings need new keys, or when the team moves to another tracker. Detects the default branch, tracker, guide files and search tools, asks eight short groups of questions, then validates and writes the settings file. After that it offers to add the templates and to write the guide files. Triggers - set up sdlc, configure the sdlc skills, create the sdlc settings, run setup again, we are moving from Jira to Linear. Not for changing one setting by hand.
---

## Dependencies

- **(cli tool) git** [Must] - Reads the repository and its remote.
- **(cli tool) gh** [Must] - Reads the default branch.

## Flow Graph

```mermaid
flowchart TD
    A[1. Check prerequisites]
    B{2. Can continue?}
    C[3. Read current settings]
    D[4. Detect values]
    E[5. Ask the groups]
    F{6. File approved?}
    G[7. Offer templates]
    I[8. Offer guides]
    H[9. Report]

    A --> B
    B -->|No| H
    B -->|Yes| C
    C --> D
    D --> E
    E --> F
    F -->|No| E
    F -->|Yes| G
    G --> I
    I --> H
```

## Flow steps

1. **Check prerequisites** - Record each result for the report: `git rev-parse --show-toplevel` (a Git repo), `gh auth status` (an authenticated `gh`), `git remote get-url origin` (the tracker).
2. **Can continue?** - If there is no Git repo, go to step 9 and name the cause. If not, go to step 3.
3. **Read current settings** - If `.sdlc/settings.json` does not exist, keep no key and go to step 4. The values in `references/settings.json` are the defaults that step 5 shows. If it exists, check each key by reading. A key that is not in `references/settings.json` is unknown: name it. A missing key is asked. A key whose value is not one that `references/walkthrough.md` allows is asked. Keep every other key and its value. Leave `issue.stages` and `guides.labeling` out of this check, of detection and of the questions: keep an existing value as it is, and give a missing one its default from `references/settings.json` without asking. Ask a missing `autonomy.full_repos` only as group 8 of `references/walkthrough.md` says. If the person asks in words to move to another tracker, such as "we are moving from GitHub to Jira", drop the `issue.tracker`, `issue.project` and `issue.types` values. If every key is kept and nothing was dropped, go to step 7.
4. **Detect values** - Read `references/walkthrough.md`. Detect each key that step 3 did not keep.
5. **Ask the groups** - Ask the eight groups in `references/walkthrough.md` in order, one group for each message. Show the detected value or the default in `references/settings.json` for each key. Ask only what detection could not answer, and always ask `issue.tracker` unless step 3 kept it, and `autonomy.full_repos` whenever group 8 says to ask it. Skip a group that has no key left to ask. When step 6 sends the run back, ask only the keys that the person rejected and keep every other answer. For a rejected `issue.tracker`, also ask all of group 2 again.
6. **File approved?** - Show the finished file and get a yes. On a no, ask which keys to change, write nothing and go back to step 5. A rejected `issue.tracker` is a move to another tracker: drop it and its mapping keys as step 3 does. On a yes, copy `references/settings.json` to `.sdlc/settings.json` when it does not exist. Write the answers into `.sdlc/settings.json`, then check it as step 3 does. Fix each key that the check names and check again.
7. **Offer templates** - Ask yes or no. On yes, copy the templates of every skill next to this one, the files in `<skill>/assets/templates/`, into `.sdlc/templates/`. When a template already exists, list it and ask whether to keep it or override it. Create the `specs.path`, `specs.archive_path` and `work.path` folders. When `work.path` is under `.sdlc/`, add it without the `.sdlc/` part and with a trailing `/` to `.sdlc/.gitignore`, unless that line is there. When it is outside `.sdlc/`, say to add it to the gitignore by hand.
8. **Offer guides** - For each of `guides.development`, `guides.code_review` and `guides.qa` that is not `null` in `.sdlc/settings.json`, name the path, say whether the file is missing, empty or TODO-only, or has content, and ask yes or no. On no, the guide is declined. On yes, read `references/guides.md`, ask the questions of that guide, read the repository files that it lists, and fill the rest from the guide in `assets/guides/`. Show the finished file. On a yes, write it: the guide is written. On a no, ask what to change and show it again. When the person stops, write nothing: the guide is kept as it was.
9. **Report** - Give the report from the Output section.

## Rules

1. Never change, drop or ask again about a value that is in the settings file and valid, unless the person rejects it at step 6. A kept tracker and its mapping stay as they are, unless the person asks in words to move to another tracker or rejects `issue.tracker` at step 6. Never infer a move from the remote or from detection.
2. Take keys and defaults only from `references/settings.json`, and allowed values only from `references/walkthrough.md`. `issue.stages` and `guides.labeling` are left out, as step 3 says.
3. Set a guide with no file to `null`. Write a guide file only at step 8, after a yes for that file. Never write a file or add a path for a `null` guide.
4. Change nothing outside `.sdlc/settings.json` without a yes for that step.
5. Leave every change uncommitted.
6. Never write a value or take an answer that skips the PR approval, the typed `merge` or Official QA. The one exception is `autonomy.level` `full` or `ask`, asked with the `full` warning: a run at `full` then gives the approval and the typed `merge` in the repos of `autonomy.full_repos`. Only the values that `references/walkthrough.md` allows are written.

## Output

- `.sdlc/settings.json`, and, when accepted, `.sdlc/templates/`, the specs, archive and work folders, `.sdlc/.gitignore`, and each guide file.
- A report: each prerequisite and its result (Git repo, `gh` login, tracker, whether a tool for a Jira or Linear tracker is connected, and whether the `research.engine` tool is connected), each key as kept, detected, default or chosen, each offer as done or declined, and each guide that is not `null` as written, kept or declined.
