---
name: setup
description: Use when a repository has no .sdlc/settings.json, when an SDLC skill says to run /setup first, when the SDLC settings need new keys, when the team moves to another tracker, or when the repository needs helper files such as CONTRIBUTING.md, REVIEWING.md, TESTING.md, a PR template, CODEOWNERS or AGENTS.md. Reads what the repository has, then in one run runs a playbook for each missing part - write the settings, add the templates, and draft each helper file from the repository with a suggestion for each section. On a second run it asks whether to keep the setup and fill the gaps, or to reset it. Triggers - set up sdlc, configure the sdlc skills, create the sdlc settings, run setup again, reset the setup, we are moving from Jira to Linear, write CONTRIBUTING.md, draft the review guide, write the QA guide, add a PR template, add CODEOWNERS, write AGENTS.md. Not for changing one setting by hand.
argument-hint: "[file]"
---

## Dependencies

- **(cli tool) git** [Must] - Reads the repository, its remote and its history.
- **(cli tool) gh** [Must] - Reads the default branch, the PRs and their reviews.
- **(skill) `produce`** [Must] - Read only: `../produce/references/talk.md` says how to ask the person and how to give the next step. Never run it.

## Args

- **file** [Optional] - One helper file to write on its own: a kind from `references/files.md`, such as `qa`, or its path, such as `TESTING.md`. Default: none. Then the run covers the settings, the templates and every helper file.

## Flow Graph

```mermaid
flowchart TD
    A[1. Check prerequisites]
    B{2. Can continue?}
    C[3. Read the state]
    D{4. Set up before?}
    E{5. Keep or reset?}
    F[6. Run the playbooks]
    G[7. Report]

    A --> B
    B -->|No| G
    B -->|Yes| C
    C --> D
    D -->|Yes| E
    D -->|No| F
    E -->|Stop| G
    E -->|Keep or reset| F
    F --> G
```

## Flow steps

1. **Check prerequisites** - Read `../produce/references/talk.md` and follow it in each message to the person. Record each result for the report: `git rev-parse --show-toplevel` (a Git repo), `gh auth status` (an authenticated `gh`), `git remote get-url origin` (the tracker and the host).
2. **Can continue?** - If there is no Git repo, go to step 7 and name the cause. If not, go to step 3.
3. **Read the state** - Read `references/files.md` and `playbooks/configure_settings.md`. Record:
   - The settings: no file, or each key as kept, missing, invalid or unknown, as `## Check the settings` of `playbooks/configure_settings.md` says.
   - The templates: each file in `<skill>/assets/templates/` of the skills next to this one, and of `retro` in the `misc` plugin when it is installed, present or missing in `.sdlc/templates/`. The `specs.path`, `specs.archive_path` and `work.path` folders, present or missing.
   - Each helper file of `references/files.md`: its path, whether its offer condition matches, and its status.

   With the `file` arg, find its kind in `references/files.md` by kind or by path. If no kind matches, say so and go to step 7.
4. **Set up before?** - If `.sdlc/settings.json` exists and no `file` arg was given, go to step 5. If not, the mode is `fresh` when there is no settings file, else `keep`. Go to step 6.
5. **Keep or reset?** - Show what step 3 found: the settings keys that are not kept, the missing templates and folders, and each helper file with its status. Ask one question with three answers:
   - `keep`: keep every valid setting, every template and every helper file with content, and fill only the gaps.
   - `reset`: ask every settings key again, offer every template again, and offer to draft every helper file again whose offer condition matches. Each playbook still writes only after a yes.
   - `stop`: change nothing and go to step 7.

   The answer is the mode. Go to step 6.
6. **Run the playbooks** - Go down the table in order. For each row whose condition matches, read `playbooks/<file>` and run its steps with the mode and what step 3 read. Then go to the next row.

   | # | State | Runs when | Playbook |
   | --- | --- | --- | --- |
   | 1 | `settings to write` | No settings file, a missing or invalid key, a move to another tracker that the person asked for in words, or the mode `reset` | `configure_settings.md` |
   | 2 | `templates to add` | A template or a folder of step 3 is missing, or the mode `reset` | `add_templates.md` |
   | 3 | `file to write` | Once for each helper file, in the order of `references/files.md`, whose offer condition matches and whose status is not `has content`. With the mode `reset`, also a file with content | `write_file.md` |

   With the `file` arg, run only row 3, for that file, whatever its status. For a guide kind, run row 1 first when there is no settings file. When its `guides.<key>` is `null`, do not run row 3: say that the guide has no path and that `/sdlc:setup` asks it. Read the offer condition and the status again after row 1, because the settings can change them. When no row runs, say that the setup is complete.
7. **Report** - Give the report from the Output section.

## Rules

1. Never change, drop or ask again about a value that is in the settings file and valid, unless the person picks `reset` at step 5 or rejects the value in `playbooks/configure_settings.md`. A kept tracker and its mapping stay as they are, unless the person asks in words to move to another tracker, picks `reset`, or rejects `issue.tracker`. Never infer a move from the remote or from detection.
2. Take keys and defaults only from `references/settings.json`, and allowed values only from `references/walkthrough.md`. `issue.stages` and `guides.labeling` are left out, as `## Check the settings` of `playbooks/configure_settings.md` says.
3. Write a helper file only in `playbooks/write_file.md`, after a yes for that file. Never write a file for a `null` guide.
4. Change nothing outside `.sdlc/settings.json` without a yes for that step.
5. Run every row of step 6 in the same run. Never ask the person to run `setup` again to finish.
6. Leave every change uncommitted.
7. Never write a value or take an answer that skips the PR approval, the typed `merge` or Official QA. The one exception is `autonomy.level` `full` or `ask`, asked with the `full` warning: a run at `full` then gives the approval and the typed `merge` in the repos of `autonomy.full_repos`. Only the values that `references/walkthrough.md` allows are written.

## Output

- `.sdlc/settings.json`, and, when accepted, `.sdlc/templates/`, the specs, archive and work folders, `.sdlc/.gitignore`, and each helper file.
- A report: each prerequisite and its result (Git repo, `gh` login, tracker, whether a tool for a Jira or Linear tracker is connected, and whether the `research.engine` tool is connected), the mode (`fresh`, `keep`, `reset` or one file), each key as kept, detected, default or chosen, each playbook as run or not needed, the templates as added or declined, and each helper file as written, kept, declined or not offered, with the reason for a file that was not offered and each guide set to `null`.
- At the end, the next step in the block of `../produce/references/talk.md`: review and commit the changes, then `/sdlc:plan-work` on a description or an issue. After a stop, the cause to fix first.
