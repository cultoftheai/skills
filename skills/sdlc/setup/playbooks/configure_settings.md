# Configure the settings

State: `settings to write`. The input is the settings check of SKILL.md step 3 and the mode: `fresh`, `keep` or `reset`.

## Check the settings

Check each key of `.sdlc/settings.json` by reading. A key that is not in `references/settings.json` is unknown: name it. A key that is not in the file is missing. A key whose value is not one that `references/walkthrough.md` allows is invalid. Every other key is kept with its value. Leave `issue.stages` and `guides.labeling` out of the check, of detection and of the questions: keep an existing value as it is, and give a missing one its default from `references/settings.json` without asking. If the person asks in words to move to another tracker, such as "we are moving from GitHub to Jira", drop the `issue.tracker`, `issue.project` and `issue.types` values.

## Steps

1. **Pick the keys** - With `fresh`, pick every key. With `keep`, pick each missing, invalid and dropped key. With `reset`, pick every key, and show its current value next to the detected value or the default. Pick a missing `autonomy.full_repos` only as group 8 of `references/walkthrough.md` says.
2. **Detect values** - Read `references/walkthrough.md`. Detect each key that step 1 picked.
3. **Ask the groups** - Ask the eight groups in `references/walkthrough.md` in order, one group for each turn, as `references/walkthrough.md` says. Show the detected value or the default in `references/settings.json` for each key. Ask only the picked keys that detection could not answer, and always ask `issue.tracker` when it is picked, and `autonomy.full_repos` whenever group 8 says to ask it. Skip a group that has no key left to ask. When step 4 sends the run back, ask only the keys that the person rejected and keep every other answer. For a rejected `issue.tracker`, also ask all of group 2 again.
4. **File approved?** - Show the finished file and get a yes. On a no, ask which keys to change, write nothing and go back to step 3. A rejected `issue.tracker` is a move to another tracker: drop it and its mapping keys as `## Check the settings` says. On a yes, go to step 5.
5. **Write the settings** - Copy `references/settings.json` to `.sdlc/settings.json` when it does not exist. Write the answers into `.sdlc/settings.json`, then check it as `## Check the settings` says. Fix each key that the check names and check again. Go to SKILL.md step 6.

## Output

- `.sdlc/settings.json`, and for the report: each key as kept, detected, default or chosen, and each unknown key.
