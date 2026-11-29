# Spec: Frame a raw description

Task: #164 (a story with no tasks, built as one task). Story: #164. Epic: #162.
Written against `163-plan-work-skill` at aed825d (stacked on the open Code PR of #163; nothing of #162 is on `main` yet).

## Data shape
- Input, from `plan-work` SKILL.md steps 2 and 3 in state `raw description`: loose text, or an issue with no kind (and so, by the `invalid shape` rule, with no parent and no sub-issues) and its title, body and comments.
- Draft, shown before any write: one story (title and a body from `templates.story`, every heading kept and filled, about 30 lines at most), or an epic (title and a body from `templates.epic`, no `## Acceptance criteria`, each `## Stories` line the exact title of one child) plus one child per outcome (title, and a body with only `## Problem` and `## Outcome` from the story template). For an issue framed again, the draft keeps that issue's title and names it as the one edited in place.
- Report data: each issue created or edited, with its link and which of the two, the duplicate found, or that none was found, and the next step.

## Seam
- SKILL.md step 5 reads `playbooks/frame_raw_description.md` and runs its steps; its last step goes to SKILL.md step 6, which prints the playbook's Output. Format stays as #163 set it: `# <Title>`, `State:` line, `## Steps`, `## Rules`, `## Output`, no frontmatter. Tracker calls stay "as the tracker reference says" (`## Search`, `## Create`, `## Edit`); the playbook names no tracker command.
- A test holds it as a dry run: a fresh agent follows SKILL.md and the playbook on a described tracker state and lists the questions, the draft and the tracker commands it would run, writing nothing. The repo has no test runner (`TESTING.md` is a stub).

## Files
- `skills/sdlc/plan-work/playbooks/frame_raw_description.md` - keeps its seven steps and their names; changes:
  - Step 1: the search runs before anything is drafted or written (AC1). Step 2 unchanged.
  - Step 3: drop the depth (light, medium, deep) and its confirm question. Ask only questions whose answer changes how many outcomes there are or what each one covers; ask none when there is no such question (AC2). "Stop early" and "Read the code only to learn how the system behaves now, never to design." stay.
  - Step 4: two outcomes are separate only when either one can be released without the other and still help someone; one outcome gives one story, two or more an epic with one child each (AC3). Story: keep and fill every section of the template, no `<...>` placeholder left, about 30 lines at most (AC4). Epic: no acceptance criteria; each child gets only a title, `## Problem` and `## Outcome`; each story line is the child's exact title (AC5).
  - Step 5: the criteria check applies to a single story only; for an epic, go to step 6. Say "Otherwise go to step 6" in place of the hard-to-read "If not, go to step 6".
  - Step 6: show the whole draft (the story, or the epic and every child, and the issue edited in place); a correction goes to step 3 and a new draft is shown (AC7).
  - Step 7: for an issue framed again, edit that issue's body in place (`## Edit`), so it becomes the story or the epic, create no copy of it, and create each child under it with its parent set (`## Create`); add no blocked-by links. For loose text, create the story, or the epic and then each child under it (AC5, AC6).
  - Rules: add "Create or edit nothing on the tracker before the person approves the draft" (AC7) and "Never create a copy of an issue that you frame again" (AC6).
  - Output: link every issue created or edited and say which; name the duplicate found, or say none was found; say when a fallback template was used (AC8); give the next step: `plan-work` on the story after one story is written, `plan-work` on each child story after an epic is written, and `plan-work` again when the input changes after a stop for a duplicate or for missing criteria, or after a decline.

## Test plan
- Dry run, loose text "let clients export invoices as CSV", with an open issue "Export invoices as CSV" in the described search results: the first tracker call is the `## Search` command with `--state all`; the run names that issue, drafts nothing, plans no create or edit, and the report names it. With only a closed match, the run goes on (AC1, AC8).
- Dry run on "export invoices as CSV and email them each month": each question asked names the outcome count or what one outcome covers; there is no depth question. On "add a CSV download button to the invoice list": no depth question, and each question asked, if any, changes what the one outcome covers (AC2).
- Dry run where CSV and PDF export each help alone: an epic with two children. Where a download button is no use without the export: one story (AC3).
- The one-story draft has every heading of `.sdlc/templates/story.md`, no `<...>` placeholder, and about 30 lines at most (AC4).
- The epic draft has no `## Acceptance criteria`; each child body has exactly the headings `## Problem` and `## Outcome`; each `## Stories` line equals a child title (AC5).
- Dry run on an existing issue with no type and a raw body: one outcome plans one `gh issue edit <n> --body-file` and no `gh issue create`; two outcomes plan `gh issue edit <n> --body-file` to the epic and one `gh issue create --parent <n>` per child, none for `<n>` itself. The report links `<n>` as edited and each child as created. The same state on Jira plans a description update of `<n>` and children with `<n>` as parent (AC6, AC8).
- In every dry run, no create or edit is planned before the approval point; a correction such as "merge the two stories" gives a new draft and still no write (AC7).
- `grep -nE -- '--auto|unattended|to-ticket|to-tasks' skills/sdlc/plan-work/playbooks/frame_raw_description.md` finds nothing; the file has no `---` line, one `# ` title, a `State:` line, `## Steps`, `## Rules` and `## Output`, and its last step ends with "Go to SKILL.md step 6."; `git diff --name-only origin/163-plan-work-skill -- skills README.md` lists only that file.

## Assumptions
- Orchestrator decisions: stacked on `origin/163-plan-work-skill` (branch and Spec PR base), because no PR of #162 is merged yet; this task changes only `frame_raw_description.md`, while `plan-work` SKILL.md, the other playbooks, the tracker references, the templates and `README.md` stay (#165 to #169 build in parallel, #169 owns the README); the #163 playbook format stays; no `--auto` and no unattended mode; no pointer to `to-ticket` or `to-tasks`.
- Every run is interactive, so "an interactive run" in AC7 is every run.
- The depth question goes: it does not change the outcomes, so AC2 rules it out.
- The duplicate is an open issue with the same outcome, as in #163; closed matches do not stop the run and are not reported as duplicates.
- An edit in place changes only the body, as `## Edit` in each tracker reference gives it; the title and the tracker type stay. An issue reaches this playbook only when its type gives no single kind, so SKILL.md step 2 then takes its kind from the new body (`## Problem` a story, `## Stories` an epic). Changing the type was dropped after verify-spec: it would put tracker commands in the playbook, and Jira does not allow a change to Epic by edit.
- A correction goes back to step 3, as in #163; with the AC2 rule, step 3 asks nothing new unless the correction changes the outcomes.
- The Test plan first expected no question at all on a one-line brief. AC2 allows a question that changes what the outcome covers, and fresh agents ask one about which invoices the file holds, so the line now checks the kind of question, not the count (orchestrator decision in place of the person, after an Official QA run failed on that line alone).

## Open questions
- On Jira, an edited issue keeps its type, and Jira's hierarchy can refuse a story whose parent is not an Epic, so the children of an epic framed in place may fail to create there. Fixing it needs a type change (a Jira Move) that no tracker reference gives - the maintainer, when Jira is in use. GitHub and Linear are not affected.
