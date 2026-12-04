# Spec: Plan a broad description into ready tasks unattended with `plan-work`

Task: #311. Story: #310.
Shared contract: the `unattended.md` shape, the `/misc:autonomous` CLI and the ADR blocks of #311, #312 and #313. Written against `main` at f32830e.

## Data shape
- New file `skills/sdlc/plan-work/references/unattended.md` with the fixed headings `# Unattended`, `## Run`, `## Answers`, `## Hard stops`, `## Parallel`, `## Report`. It names paths only in the `plan-work` folder.
- The run walks a queue of issues: the target first, then each issue that a playbook creates or that a state with no playbook points to (the stories of `epic complete`, the tasks of `story with tasks`). A loose description leaves the queue once its playbook reports the issue it created.
- End states of an issue: `task in place`, `story with tasks` with each task read, `closed`, or `story to split` after its split gave one task (`produce` takes such a story as its own task).
- Each playbook runs as `/sdlc:plan-work <issue|"description">` in one fresh subagent. Its reply ends with `result`, `state`, `ran`, `issues`, `stop` and `## Assumptions`.
- Answers: no question is asked; each "Approved?" step approves its own draft after a `## Assumptions` section is added at the end of each body it creates or edits.
- A hard stop holds the issue and the issues under it. The run goes on with the rest of the queue. A missing settings file, a missing tracker tool or a tracker error stops the whole run.

## Seam
- `plan-work/references/unattended.md` only. `SKILL.md` and the playbooks do not change, so the attended flow stays. The activator of #313 reads the file. The repo has no test runner (`TESTING.md`); file checks and a desk run hold it.

## Files
- `skills/sdlc/plan-work/references/unattended.md` - new.
- `docs/adr/0096`, `docs/adr/0097` - the self-approval with written assumptions, and the walk of the issue tree.

## Test plan
- AC1: the file has the six headings in order, one `## Answers` row for each "Approved?" and question point of the five playbooks, and the last row `any`; `rg '\.\./' ` on it finds nothing.
- AC2: desk run on a broad description: the queue ends with every leaf in an end state; the answer of each "Approved?" adds `## Assumptions` to each body written.
- AC3: the "Ask questions" rows and `## Hard stops` stop on a question that changes scope, the data model or a public contract, and name it.
- AC4: `git diff origin/main -- skills/sdlc/plan-work/SKILL.md skills/sdlc/plan-work/playbooks` is empty.
- Lint of `create-skill` on `plan-work`, every named path exists, `claude plugin validate skills/sdlc`.

## Assumptions
- `SKILL.md` does not load `unattended.md`; only the activator and the subagent brief do.
- The reply lines of the subagent belong to the brief, next to the four items the contract names.

## Open questions
- None.
