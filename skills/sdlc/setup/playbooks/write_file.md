# Write a helper file

State: `file to write`. The input is one kind from `references/files.md`, its path, its status from SKILL.md step 3, and the mode. With the `file` arg, the mode for this file is `reset`.

## Steps

1. **Offer** - Name the file, its path, its status and who reads it, as `references/files.md` says. For a file with content, say that the draft keeps each current rule unless the person changes it. Ask yes or no. On no, the file is declined: go to step 10. With the `file` arg, do not ask.
2. **Load the brief** - Read `references/files/<kind>.md`, and the generic file `assets/files/<kind>.md` when it exists.
3. **Audit** - Read the current file. List its rules, one line each, and each line that is a TODO, a placeholder or an empty heading. Read each overlap file that the brief names. Note each part that covers a topic of this file, with its path and line.
4. **Scan the repository** - Collect a fact for each item in `## Scan` of the brief. Note the source of each fact: `<path>:<line>`, a command, or a PR number. Run only commands that read. In an env file, read only `.env.example` and only the variable names.
5. **Suggest an outline** - Show each section of the brief in its order. Under each, give one line on what the section is for, then each proposed line with its source tag: `repo <source>`, `current`, `generic` or `needs answer`. Mark a section with no line as `drop`. Name each overlap from step 3, and suggest a link to it in place of a copy. Ask the person to drop, add or change sections, and take the changes.
6. **Ask the questions** - In one message, ask each question in `## Questions` of the brief that step 4 did not answer, and each line marked `needs answer`. Show the facts from step 4 as the proposed answer. The person can skip any question. For a skipped question, take the generic line, or drop the line when there is none.
7. **Draft** - Write the whole file in the section order of the brief. Take each line from the answers first, then the current file, then the repository, then the generic file. Keep each current rule unless an answer changes it, and name each rule you drop. Write commands, paths and tool names as the repository has them. Write one rule on each line, in the imperative. Link to an overlap file. Do not copy it. Leave no TODO and no `<...>` placeholder. Keep to `## Size` of the brief.
8. **Check the draft** - Run each check in `## Checks` of the brief, and these checks: each command exists as a manifest script, a build target or a CI step; each path exists; no rule contradicts a config file; each line has a source from step 7; no secret value is in the file. Fix each failure and check again. When a fix needs an answer, ask it.
9. **Approved?** - Show the whole draft and the result of step 8. For a file with content, also show the diff against the current file. On a yes, write the file and create its folder: the file is written. On a change, take it and go to step 7. When the person stops, write nothing: the file is kept.
10. **Close** - When a guide kind ends declined or kept and its file does not exist, set its `guides.<key>` to `null` in `.sdlc/settings.json` and say so. Go to SKILL.md step 6 for the next file.

## Rules

1. Write only the file of this run. Never edit an overlap file or any other file.
2. Never write a line without a source: an answer, the current file, a repository fact or the generic file.
3. Never copy a secret, a token, a password or a personal email address into the file.
4. Change no setting except the `null` of step 10.

## Output

- The helper file, and for the report: the file as written, kept or declined, the number of lines from each source, each dropped rule, each overlap linked, and each guide set to `null`.
