# Frame a raw description

State: `raw description`. The input is loose text, or an issue with no kind that is framed again in place.

## Steps

1. **Find duplicates** - Before you draft or write anything, search open and closed issues for the key terms of the input, as `## Search` in the tracker reference says. Skip the issue that you frame again.
2. **Duplicate?** - An open issue with the same outcome is a duplicate. If there is one, name it and go to SKILL.md step 6. If not, go to step 3.
3. **Ask questions** - Suggest a depth from the input: light (1 to 5 questions), medium (6 to 10) or deep (more than 10). Ask the person to confirm or change it. Then ask questions up to that depth, only those whose answer changes the scope or an acceptance criterion. Stop early when no open question changes the scope. Read the code only to learn how the system behaves now, never to design.
4. **Write the story** - Decide between one story and an epic, and write the issue bodies:
   - Story or epic: is there more than one outcome that is worth shipping alone? Two outcomes are separate when either one can be released without the other and still help someone. No: write one story. Yes: write an epic with one story for each outcome.
   - Story:
     - Fill in the template at `templates.story`. If that file does not exist, use the skill's `assets/templates/story.md` and say so in the report.
     - At most about 30 lines. Use the project's own terms from the request and the code. Every acceptance criterion is behaviour that someone can observe without reading the code.
     - Test each criterion: could someone who did not write the story say if it holds? If not, rewrite it.
   - Epic:
     - Fill in the template at `templates.epic`. If that file does not exist, use the skill's `assets/templates/epic.md` and say so in the report.
     - Write each story line as the title of its story, so that the line names the child issue.
     - An epic has no acceptance criteria of its own. Each story under it gets only a title, its problem and its outcome. Its own `plan-work` run adds the rest.
5. **Criteria written?** - If no acceptance criterion can be written as observable behaviour, say what is missing and go to SKILL.md step 6. If not, go to step 6.
6. **Approved?** - Show the stories. If the person corrects a story, go to step 3. If the person approves, go to step 7.
7. **Create issues** - Create one story for one outcome. For outcomes that can ship alone, create an epic with one child issue for each story. Rewrite an existing issue in place by editing its body. Do each of these as the tracker reference says. Go to SKILL.md step 6.

## Rules

1. Never put implementation detail in a story: no class names, files, schema or how to build it.

## Output

- The issues, and for the report: the issue links and the duplicates found.
