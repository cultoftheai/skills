# Complete a story

State: `story without criteria`. The input is an open story with no `## Acceptance criteria` section, framed again in place.

## Steps

1. **Find duplicates** - Search open and closed issues for the key terms of the story, as the tracker reference says. Skip the story itself.
2. **Duplicate?** - An open issue with the same outcome is a duplicate. If there is one, name it and go to SKILL.md step 6. If not, go to step 3.
3. **Ask questions** - Ask only questions whose answer changes an acceptance criterion or the out-of-scope list. Ask none when there is no such question. Stop early when no open question changes a criterion or the out-of-scope list. Read the code only to learn how the system behaves now, never to design.
4. **Write the story** - Write the new body of the story. The title stays.
   - Fill in every section of the template at `.sdlc/templates/story.md`, and leave no `<...>` placeholder. If that file does not exist, use the skill's `assets/templates/story.md` and say so in the report.
   - Keep the meaning of an existing Problem and Outcome, and reword them only to fit the template. Write a missing Outcome from the Problem and the title and body of the parent epic, or from the Problem alone when the story has no epic. Write a missing Problem, Who it is for or Out of scope from the title, body and comments of the story, its epic and the answers. Put other text of the old body into the section where it belongs.
   - Use the project's own terms from the story, its comments, its epic and the code. Every acceptance criterion is behaviour that someone can observe without reading the code, with no class names, files, schema or how to build it.
   - Test each criterion: could someone who did not write the story say if it holds? If not, rewrite it.
   - When the story has a parent epic, read the state of the epic as `## Read state` in the tracker reference says. Its other stories, open or closed, are the sibling stories. Drop or rewrite each criterion that checks the same behaviour as a criterion of a sibling story.
   - At most about 30 lines.
5. **Criteria written?** - If no acceptance criterion can be written as observable behaviour, or another section cannot be filled from the sources that step 4 gives for that section, change nothing on the tracker, say what is missing and go to SKILL.md step 6. If not, go to step 6 of this playbook.
6. **Approved?** - Show the whole draft, and name each part of the old body that the draft leaves out. If the person corrects it, go to step 3, and write and show a new draft in steps 4 to 6. If the person approves, go to step 7.
7. **Edit the story** - Rewrite the story in place by editing its body, as `## Edit` in the tracker reference says. The title stays and no issue is created. Go to SKILL.md step 6.

## Rules

1. Never put implementation detail in a story: no class names, files, schema or how to build it.
2. Create no issue, and edit nothing on the tracker before the person approves the draft.
3. Never repeat a criterion of a sibling story.

## Output

- The edited story, and for the report: its link, the duplicate found or none, what is missing when nothing was edited, the fallback template when it was used, and the next step: after an edit, run `plan-work` on the story, which splits it into tasks when it has none; after a stop, settle the duplicate or add what is missing to the story, then run `plan-work` on it again.
