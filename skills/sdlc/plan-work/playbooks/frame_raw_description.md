# Frame a raw description

State: `raw description`. The input is loose text, or an issue with no kind that is framed again in place.

## Steps

1. **Find duplicates** - Before you draft or write anything, search open and closed issues for the key terms of the input, as `## Search` in the tracker reference says. Skip the issue that you frame again.
2. **Duplicate?** - An open issue with the same outcome is a duplicate. If there is one or more, name each one and go to SKILL.md step 6. If not, go to step 3.
3. **Ask questions** - Ask only questions whose answer changes how many outcomes there are or what each one covers. When there is no such question, ask none. Stop early when no open question changes the outcomes. Read the code only to learn how the system behaves now, never to design.
4. **Write the story** - Decide between one story and an epic, and write the issue bodies:
   - Story or epic: two outcomes are separate only when either one can be released without the other and still help someone. One outcome gives one story. Two or more outcomes give an epic with one child story for each.
   - Story:
     - Fill in the template at `.sdlc/templates/story.md`. If that file does not exist, use the skill's `assets/templates/story.md` and say so in the report.
     - Keep every section of the template and fill each one. Leave no `<...>` placeholder.
     - At most about 30 lines. Use the project's own terms from the request and the code. Every acceptance criterion is behaviour that someone can observe without reading the code.
     - Test each criterion: could someone who did not write the story say if it holds? If not, rewrite it.
   - Epic:
     - Fill in the template at `.sdlc/templates/epic.md`. If that file does not exist, use the skill's `assets/templates/epic.md` and say so in the report.
     - Write no acceptance criteria for the epic.
     - Give each child story only a title and a body with the `## Problem` and `## Outcome` sections of the story template. Its own `plan-work` run adds the rest.
     - Write each story line under `## Stories` as the exact title of its child story.
5. **Criteria written?** - For an epic, go to step 6 of this playbook. For a single story, if no acceptance criterion can be written as observable behaviour, say what is missing and go to SKILL.md step 6. Otherwise go to step 6 of this playbook.
6. **Approved?** - Show the whole draft: the story, or the epic and every child story. For an issue that you frame again, say that it is the issue edited in place and that it keeps its title. If the person corrects the draft, go to step 3 and show a new draft. If the person approves, go to step 7.
7. **Create issues** - Write the approved draft to the tracker, as the tracker reference says:
   - Loose text: create the story, or create the epic and then each child story under it (`## Create`).
   - An issue that you frame again: edit its body in place (`## Edit`), so that it becomes the story or the epic. Create no copy of it. For an epic, create each child story under that issue, with that issue as its parent (`## Create`).
   - Add no blocked-by links.

   Go to SKILL.md step 6.

## Rules

1. Never put implementation detail in a story: no class names, files, schema or how to build it.
2. Create or edit nothing on the tracker before the person approves the draft.
3. Never create a copy of an issue that you frame again.

## Output

- The issues created or edited, and for the report: a link to each issue with whether it was created or edited, each duplicate found or that none was found, each fallback template used, and the next step: after one story is written, run `plan-work` on the story, which splits it into tasks; after an epic is written, run `plan-work` on each child story to complete it; after a stop for a duplicate or for missing criteria, or after a decline, nothing was written, so run `plan-work` again when the input changes.