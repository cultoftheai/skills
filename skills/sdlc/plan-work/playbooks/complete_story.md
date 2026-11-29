# Complete a story

State: `story without criteria`. The input is an open story with no `## Acceptance criteria` section, framed again in place.

## Steps

1. **Find duplicates** - Search open and closed issues for the key terms of the story, as the tracker reference says. Skip the story itself.
2. **Duplicate?** - An open issue with the same outcome is a duplicate. If there is one, name it and go to SKILL.md step 6. If not, go to step 3.
3. **Ask questions** - Suggest a depth from the input: light (1 to 5 questions), medium (6 to 10) or deep (more than 10). Ask the person to confirm or change it. Then ask questions up to that depth, only those whose answer changes the scope or an acceptance criterion. Stop early when no open question changes the scope. Read the code only to learn how the system behaves now, never to design.
4. **Write the story** - Write the body of the story:
   - Fill in the template at `templates.story`. If that file does not exist, use the skill's `assets/templates/story.md` and say so in the report.
   - At most about 30 lines. Use the project's own terms from the request and the code. Every acceptance criterion is behaviour that someone can observe without reading the code.
   - Test each criterion: could someone who did not write the story say if it holds? If not, rewrite it.
5. **Criteria written?** - If no acceptance criterion can be written as observable behaviour, say what is missing and go to SKILL.md step 6. If not, go to step 6 of this playbook.
6. **Approved?** - Show the story. If the person corrects it, go to step 3. If the person approves, go to step 7.
7. **Edit the story** - Rewrite the story in place by editing its body, as the tracker reference says. Go to SKILL.md step 6.

## Rules

1. Never put implementation detail in a story: no class names, files, schema or how to build it.

## Output

- The edited story, and for the report: its link and the duplicates found.
