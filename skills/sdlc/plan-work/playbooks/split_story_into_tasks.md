# Split a story into tasks

State: `story to split`. The input is an open story with acceptance criteria and no sub-issues.

## Steps

1. **Draft tasks** - From the title, body and comments of the story in the state read, draft the tasks with their blocking edges:
   - A good task:
     - It is a small, independent vertical slice A–Z. It cuts through every layer needed for one narrow outcome, so someone can deliver, use, and demo it alone even before full feature completeness.
     - A task that covers one layer only (such as backend-only or UI-only) is allowed only as a shared foundation or a prefactoring that another task builds on.
     - One developer can build it in one context window and ship it as one PR.
     - It does not depend on a later task to be useful. It can depend on an earlier foundation or blocker through a blocking edge.
   - Criteria:
     - Put each acceptance criterion of the story, word for word, in exactly one task.
     - Never split, merge or add a criterion.
     - A shared foundation or a prefactoring may take no criterion.
   - Order:
     - Shared data model or schema foundation comes first as its own task whenever multiple slices share new or changed entities, schemas, or migrations. Each task that needs it is blocked by it through a native blocked-by.
     - Prefactoring that makes the change easy comes first, as its own task. It changes no behaviour. Each task that needs it is blocked by it through a native blocked-by.
     - Add a blocking edge only when a task cannot start before the other one merges. Independent vertical slices have no edge between them and can run in parallel.
   - Task body:
     - Fill in the template at `templates.task`. If that file does not exist, use the skill's `assets/templates/task.md` and say so in the report.
     - Put the goal under `## Goal`: what the task delivers, or for a shared foundation or a prefactoring, what it makes possible. Put its criteria under `## Acceptance criteria`, or the line `None: it prepares the tasks it blocks.` when it takes none.
     - No title or goal names a file, class, schema or build step. A criterion keeps the words of the story.
     - The blocking edges are native tracker links, not text in the body.
   - Check: before step 2, check that every criterion of the story is in exactly one task and no task has a criterion that the story lacks, that each task that covers one layer only is a shared foundation or a prefactoring that blocks another task, and that each blocking edge joins two tasks where one cannot start before the other merges. Redraft until all of them hold.
2. **One task?** - If the breakdown has one task, create no task, say in the report to run `to-spec` on the story, and go to SKILL.md step 6. If not, go to step 3.
3. **Approved?** - Show the breakdown: each task's title, goal, criteria and blockers, with each blocker named by its title. If the person changes it, go to step 1. If the person declines it, create nothing, say in the report that the breakdown was declined, and go to SKILL.md step 6. If the person approves, go to step 4.
4. **Create tasks** - Create each task as a sub-issue of the story, with the type of the `subtask` kind and its blocked-by links, as `## Create` in the tracker reference says. Create the blockers first, so that each blocker exists before the tasks it blocks. Keep the link of each new task for the report. If a create fails, create no more tasks. Go to SKILL.md step 6.

## Rules

1. Never write how to build a task: no files, class names, schema or steps. That is the spec, and `to-spec` writes it when the task is picked up. A criterion copied from the story keeps its words.
2. Put each acceptance criterion of the story in exactly one task, and add no criterion that the story lacks.
3. Create nothing on the tracker before the person approves the breakdown.

## Output

- Task sub-issues of the story, with native blocked-by links.
- For the report: each task with its link and its blockers, or the one-task result, or the declined breakdown, or after a failed create the tasks created with their links and the tasks not created with their criteria and blockers. Name the fallback template when it was used. Give the next step: `to-spec` on each task, `to-spec` on the story for one task, or `plan-work` on the story again after a decline.
