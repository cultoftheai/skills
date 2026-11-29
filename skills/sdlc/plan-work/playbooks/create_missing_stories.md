# Create missing stories

State: `epic with missing stories`. The input is an open epic with a story line that names no child issue.

## Steps

1. **Find the missing lines** - Take each story line of the epic from the state read. A line is missing when it neither holds the number or key of a child issue as a whole reference (such as `#42` or `ABC-12`, so `#42` does not hold `#4`) nor is the whole title of a child issue, ignoring case (so the line "Login with SSO" is not the title "Login"). A child counts whether it is open or closed.
2. **Draft the stories** - From the title, body and comments of the epic in the state read, draft one story for each missing line. Ask the person no questions.
   - Title: the story line.
   - Body: exactly two sections, `## Problem` and `## Outcome`, written from the epic. Add no other section. The `plan-work` run on each new story adds the rest.
   - Blockers: give a draft another story of the epic as a blocker only when the draft cannot start before that story merges. Stories that can be built in parallel get none. The blocker can be another draft or an existing child. Only drafts get blockers.
3. **Approved?** - Show each draft's title, problem, outcome and blockers. If the person changes a draft, go to step 2. If the person declines, create nothing and go to SKILL.md step 6. If the person approves, go to step 4.
4. **Create the stories** - Create the drafts under the epic in blocking order, so that each blocker exists first. Give each one the type `issue.types.story` when it is set, and its blockers. Do this as `## Create` in the tracker reference says. Go to SKILL.md step 6.

## Rules

1. Create one story for each missing line, and none for a line that names a child issue.
2. Edit or comment on no existing issue. The epic and its children keep their title, body and blocked-by links. When a new story has an existing child as a blocker, the link belongs to the new story and is set when the new story is created, even where the tracker also shows it on the child. An existing child never gets a new blocker.
3. Never put implementation detail in a story: no class names, files, schema or how to build it.

## Output

- The new child stories of the epic with their native blocked-by links, and for the report: each story's link with its blockers, and the next step: run `plan-work` on each new story to complete it. After a decline: no change, and for the report: that no story was created, and the next step: run `plan-work` on the epic again.
