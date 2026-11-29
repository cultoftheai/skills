# Spec: Create missing stories under an epic

Task: #165 (a story with no tasks, built as one task). Story: #165. Epic: #162.
Written against `163-plan-work-skill` at 610cfbb (the open Code PR #171 of #163). The playbook is run by `skills/sdlc/plan-work/SKILL.md` step 5 for the state `epic with missing stories` (routing table row 4).

## Data shape
- Missing line: a story line of the epic (SKILL.md step 2, the text after the `- ` of its bullet) that neither holds the number or key of a child issue as a whole reference (such as `#42` or `ABC-12`, so `#42` does not hold `#4`) nor is the whole title of a child issue, ignoring case (so the line "Login with SSO" is not the title "Login"). This is the rule of routing row 4, word for word, so routing and playbook agree on which lines are missing. A child counts open or closed.
- Draft story, one for each missing line: the title is the story line; the body has exactly two sections, `## Problem` and `## Outcome`, written from the epic's title, body and comments; blockers are other stories of the epic, drafts or existing children.
- A body with `## Problem` reads as a story by the kind rule of SKILL.md step 2 even with no tracker type (Linear), and with no `## Acceptance criteria` it routes to `story without criteria`, which #166 owns.

## Seam
- `playbooks/create_missing_stories.md` is the only change. It keeps the format #163 set: `# Create missing stories`, the `State:` line, `## Steps` (the last returns to SKILL.md step 6), `## Rules`, `## Output`. It creates issues only through `## Create` of the tracker reference SKILL.md step 1 loaded (GitHub: `gh issue create --title --body-file --type --parent --blocked-by`; Jira: parent and `Blocks` links; Linear: parent issue and `blocks` relations).
- No test runner (`TESTING.md` is a stub): a dry run of `/plan-work` holds it, as the Test plan says.

## Files
- `skills/sdlc/plan-work/playbooks/create_missing_stories.md` - new steps, rules and output:
  1. **Find the missing lines** - as now.
  2. **Draft the stories** - one draft for each missing line, as the Data shape says. No other section, no implementation detail (the rule of the other playbooks), and no questions to the person. Blocked-by: a draft gets another story of the epic as a blocker only when it cannot start before that one merges; stories that can be built in parallel get none. Only drafts get blockers.
  3. **Approved?** - Show each draft's title, problem, outcome and blockers. If the person changes one, go to step 2. If the person declines, create nothing and go to SKILL.md step 6. If the person approves, go to step 4.
  4. **Create the stories** - In blocking order, so each blocker exists first: create each draft under the epic, with the type `issue.types.story` when it is set, and its blockers, as `## Create` in the tracker reference says. Go to SKILL.md step 6.
  - Rules: create one story for each missing line and none for a line that names a child; edit or comment on no existing issue, so the epic and its children keep their title, body and blocked-by links; never put implementation detail in a story.
  - Output: the new child stories of the epic with their native blocked-by links, and for the report: each story's link with its blockers, and the next step: run `plan-work` on each new story to complete it.

## Test plan
Dry run: a fresh agent runs `/plan-work <epic>` by the text of `plan-work/SKILL.md` and this playbook on a described tracker state, reports each tracker call it would make, and makes none.
- Epic with three lines, one naming child `#10` and two with no child: the draft and the planned creates are two stories with `--parent <epic>` and `--type Story`, none for the `#10` line (AC1).
- A line `- frame a RAW description` with a child titled "Frame a raw description" and no number on the line: no story for it (AC2).
- A line `- Login with SSO` with a child titled "Login", and a line holding `#42` with only a child `#4`: both lines are missing and get a story (AC1, AC2).
- Each planned body has only `## Problem` and `## Outcome`, each from the epic text (AC3).
- No planned `gh issue edit` or `gh issue comment` on the epic or a child; no planned `--blocked-by` on an existing child (AC4).
- Two lines where the second needs the first merged, and a third that does not: only the second gets `--blocked-by`, on the first, which is created first (AC5).
- The run shows the drafts with their blockers and stops for approval before the first create; a decline plans no create (AC6).
- The report lists each story with its link and blockers, and names `plan-work` on each new story as the next step (AC7).
- File checks: `git diff --name-only origin/163-plan-work-skill...HEAD` lists only the playbook; `grep -c '^---' playbooks/create_missing_stories.md` is 0; `grep -nE -- '--auto|to-ticket|to-tasks' playbooks/create_missing_stories.md` finds nothing; the last step names SKILL.md step 6.

## Assumptions
- Stacked delivery (orchestrator decision): no PR of epic #162 is merged yet, and this run may not merge or approve. This branch starts from `origin/163-plan-work-skill`, not `origin/main`, and the Spec PR targets `163-plan-work-skill`.
- Orchestrator decisions: this story owns only `create_missing_stories.md`; `plan-work/SKILL.md`, the other playbooks, the tracker references, the templates and the README stay unchanged (#164 to #168 each build one playbook in parallel, #169 owns the README). The playbook keeps #163's format and carries what it needs itself. No `--auto` flag, no unattended mode, no pointer to `to-ticket` or `to-tasks`.
- "Already has a child issue with the same title" uses routing row 4's rule (the line is the whole title of a child ignoring case, or holds the child's number or key as a whole reference), so the playbook never disagrees with the router. Changing the rule would need a SKILL.md change.
- The two-section body stays apart from `templates.story` and `assets/templates/story.md` (five sections), as AC3 asks; the playbook carries it.
- A new story may be blocked by an existing child, set on the new story when it is created. The tracker then also shows that child as blocking the new story; that is the new story's link. The child's title, body and own blocked-by links stay, which is how AC4 is read. An existing child never gets a new blocker.
- The title is the line text, so the epic's line then names its child and a second run finds nothing missing.
- No duplicate search: the issue asks only for the child-title check.

## Open questions
- None.
