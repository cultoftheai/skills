# Spec: Remove `to-ticket` and `to-tasks` as skills

Task: #169 (a story with no tasks, built as one task). Story: #169. Epic: #162.
Written against `163-plan-work-skill` at 610cfbb (the open Code PR #171 of #163), not `main`.

## Data shape
- No type, record or setting changes. Only skill folders, symlinks and text go.
- Names: `to-ticket` and `to-tasks` → `plan-work` (`/sdlc:plan-work`). `frame` and `slice` → `plan-work`.

## Seam
- Both plugin manifests (`skills/sdlc/.claude-plugin/plugin.json`, `skills/sdlc/.codex-plugin/plugin.json`) list `./`, so each folder under `skills/sdlc/` with a `SKILL.md` is a skill and a slash command. Deleting the folder removes both; the manifests and `.claude-plugin/marketplace.json` name no skill and need no edit.
- `setup` step 7 copies `<skill>/assets/templates/` of every skill, so after the delete it offers `epic.md`, `story.md` and `task.md` only from `skills/sdlc/plan-work/assets/templates/`. `setup` is unchanged.
- The repo has no test runner (`TESTING.md` is a stub). File checks and a read of each changed file hold the change.

## Files
- `skills/sdlc/to-ticket/`, `skills/sdlc/to-tasks/` (deleted) - each `SKILL.md`, `references/` and `assets/templates/`.
- `.claude/skills/to-ticket`, `.claude/skills/to-tasks`, `.agents/skills/to-ticket`, `.agents/skills/to-tasks` (deleted) - the four symlinks.
- `skills/sdlc/plan-work/SKILL.md` - only the `description` frontmatter line: it still starts with "Use when", says a raw request (a client email, meeting notes, a one-line idea, a bug report) or an existing issue is planned by reading the tracker state and running the one matching playbook, carries the trigger phrases of the removed skills (ticket this, turn this into a story, write a user story, new feature request, turn this story into tasks, split the story into tasks, break this down, plan the tasks) next to its own, and keeps "Not for writing a spec or for coding a task". 1024 characters or fewer, no angle brackets, no colon followed by a space (`skills/misc/create-skill/references/guidelines.md`). Nothing else in the file and nothing under `skills/sdlc/plan-work/playbooks/` changes.
- `skills/sdlc/research/SKILL.md` - `description`: "a skill such as to-ticket or to-spec" becomes "a skill such as plan-work or to-spec". It is the only pointer left in a skill, manifest or reference outside the two folders.
- `README.md`:
  - Plugins table, `sdlc` row: drop `to-ticket` and `to-tasks`.
  - "How we use it" step 2: "Give a raw request to `/sdlc:plan-work`. It writes the story."
  - Skill order diagram: one node takes the place of `toTicket` and `toTasks`. Lines 44, 47, 48 and 64 become `setup([setup]) --> planWork[plan-work<br/>stories, tasks]`, `planWork -->|epic| planWork`, `planWork --> toSpec[to-spec<br/>SPEC.md]` and `retro -->|next task| planWork`; line 49 (`toTasks --> toSpec[...]`) goes.
  - "What each skill does": drop the `to-ticket` and `to-tasks` rows; the `plan-work` row reads "A raw request or an issue must become a story, an epic of stories, or tasks. Names the tracker state and runs the one playbook for it."; the `research` row reads "`plan-work` or `to-spec` needs a fact from outside the code."
  - "Planning with `plan-work`": the last sentence ends at "so `setup` offers them." (drop "with or without `to-ticket` and `to-tasks`").
  - "Renamed skills": `frame` and `slice` map to `plan-work`; add rows `to-ticket` → `plan-work` and `to-tasks` → `plan-work`.

## Test plan
- `test ! -e skills/sdlc/to-ticket && test ! -e skills/sdlc/to-tasks && test ! -L .claude/skills/to-ticket && test ! -L .claude/skills/to-tasks && test ! -L .agents/skills/to-ticket && test ! -L .agents/skills/to-tasks`; `find -L .claude/skills .agents/skills -maxdepth 1 -type l` prints no broken link; `claude plugin validate skills/sdlc` passes; after `/plugin` install from this branch, `/sdlc:to-ticket` and `/sdlc:to-tasks` are not offered and `/sdlc:plan-work` is (AC1).
- `git grep -n -E 'to-ticket|to-tasks' -- skills .claude .agents .claude-plugin` finds nothing; a read of `skills/sdlc/research/SKILL.md` shows its description names `plan-work` (AC2).
- `grep -n -E 'to-ticket|to-tasks' README.md` finds only the two "Renamed skills" rows; a read of the Plugins row, "How we use it" step 2 and the `plan-work` row of "What each skill does" shows `plan-work` takes the raw request (AC3).
- A read of "Renamed skills" shows `frame`, `slice`, `to-ticket` and `to-tasks` each map to `plan-work` (AC4).
- `grep -n -E 'toTicket|toTasks' README.md` finds nothing; the diagram has the four lines in Files, `toSpec` keeps its `to-spec<br/>SPEC.md` label, and it renders on GitHub (AC5).
- `git diff origin/163-plan-work-skill...HEAD -- skills/sdlc/plan-work/SKILL.md` changes only the `description` line; the frontmatter still parses as YAML; the description is 1024 characters or fewer, starts with "Use when", has no `<`, `>` or `: `, and holds the eight trigger phrases of the removed skills; `claude plugin validate skills/sdlc` passes; a fresh agent given "write a user story for X" and the skill list picks `plan-work`.
- `git diff --stat origin/163-plan-work-skill...HEAD -- skills/sdlc/plan-work/playbooks skills/sdlc/plan-work/assets .sdlc/specs/archived .sdlc/task` is empty; `ls skills/sdlc/plan-work/assets/templates` lists `epic.md`, `story.md`, `task.md`.

## Assumptions
- Stacked delivery (orchestrator decision): no PR of this epic may be approved or merged in this run, so this branch is based on `origin/163-plan-work-skill` and the Spec PR targets `163-plan-work-skill`. When #171 merges, the PR retargets `main`.
- Orchestrator decisions: this story owns the removal of both folders, their four symlinks, every pointer in another skill, manifest or reference, and the README parts listed above, including the "Planning with `plan-work`" section #163 added. Under `skills/sdlc/plan-work/` it changes only the frontmatter `description` of `SKILL.md`, so `plan-work` takes over the triggers of the removed skills; the playbooks stay untouched (#164 to #168 change them in parallel; nothing there points at the old skills). This replaces the earlier decision that this task changes no file under `skills/sdlc/plan-work/` (orchestrator decision after the local review found the README sends every raw request to `plan-work` while its description only named "which planning step comes next"). `setup` keeps offering the epic, story and task templates from `plan-work/assets/templates/`. The skill is `plan-work`. `.sdlc/specs/archived/`, `.sdlc/task/` and closed issues keep the old names. The Test plan uses file checks and a read of each changed skill.
- `.sdlc/specs/163-plan-work-skill.md` names both skills; it is the spec of another story, archived when #163 ships, so it stays.
- The diagram node label `stories, tasks` replaces the two labels `story` and `tasks`; the `-->|epic|` self-loop stays, as one `plan-work` run per story follows an epic.
- The `plan-work` row of "What each skill does" is reworded so it takes a raw request (AC3); the `plan-work` SKILL.md description is reworded to match (see Files).
- `research` points at `plan-work` because AC2 asks that each pointer name the planning skill, though no playbook calls `research` yet.

## Open questions
- None.
