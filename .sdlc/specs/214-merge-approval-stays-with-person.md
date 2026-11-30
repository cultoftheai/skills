# Spec: Keep merge approval and confirmation with the person

Task: #214. Story: #210.
Written against `main` at 4fad692.

## Data shape
- No type, record or setting changes. `merge-pr` loses its only flag, `--auto`; its arg `pr` stays.
- The solo chat approval comment stays as it is: `<review.prefix> [approval] approved in chat by @<author>`. The `approved by --auto for @<author>` comment is no longer posted.
- The `## Assumptions` comment "merged without a typed confirmation" on the issue (or PR) is no longer posted.

## Seam
- `skills/sdlc/merge-pr/SKILL.md` steps 3 and 4 and Rules 1 to 3. The Flow Graph keeps its nodes and edges: `C -->|Solo approved| B` now has one path (chat approval), and `D -->|No| F` is the only way past a missing `merge`.
- `skills/sdlc/merge-pr/references/gates.md` is not changed (story #210, Out of scope: "Any other change to the merge gates").
- The repo has no test runner (`TESTING.md` is a stub). Text checks, the create-skill lint rules and a dry run of the skill hold the change.

## Files
- `skills/sdlc/merge-pr/SKILL.md`:
  - Frontmatter: `argument-hint` becomes `"[pr]"`. `description` is not changed (it names no `--auto`).
  - `## Flags` section removed, as in `open-pr` and `document`, which have no flags.
  - Step 3: drop "and `--auto` is absent" from the solo condition, and drop the whole "If the same conditions hold and `--auto` is passed ..." sentence. "Post it at most once per run" and the rest stay.
  - Step 4: "Without `--auto`, show ..." becomes "Show the gate lines and the method, and ask the person to type `merge`. Any other answer goes to step 6." The "With `--auto`, do not ask ..." sentences go.
  - Rule 1: the `--auto` sentence becomes "No flag or argument skips the chat approval of step 3 or the typed `merge` of step 4."
  - Rule 2: drop ", or the `--auto` approval comment only when `--auto` is passed".
  - Rule 3: "do not pass this skill's `--auto` to `gh pr merge`" becomes "do not pass `--auto` to `gh pr merge`" (GitHub auto-merge would merge after the confirmation, on a later head).
- `README.md` line 38: replace both sentences with: "People stay in the loop at these points: they approve the story, approve the PR, and confirm the merge. These three always stay with the person, and no flag skips them. In a solo-maintainer repository, `merge-pr` asks the maintainer to approve the PR in chat and records that approval on the PR."
- `.sdlc/specs/214-merge-approval-stays-with-person.md` - this spec.

## Test plan
- `git grep -n -- --auto skills/sdlc/merge-pr` finds only Rule 3 (`gh pr merge`); `git grep -n "approved by --auto\|typed confirmation\|unless \`--auto\`\|merge-pr --auto"` outside `.sdlc/` finds nothing (AC1, AC2).
- README line 38 names story approval, PR approval and the merge confirmation as always with the person (AC2).
- Lint of `merge-pr/SKILL.md` against the **(lint)** rules of `skills/misc/create-skill/references/guidelines.md`; `claude plugin validate skills/sdlc` passes.
- A fresh agent dry-runs `merge-pr` steps 3 and 4 from the branch with gate lines given as fixtures, also with `--auto` typed by the person: a solo PR whose only failed gate is `no solo approval from <author>` asks in chat and posts the chat comment only on yes; with every gate passing, it asks for `merge` and stops on any other answer (AC1).
- `git diff --stat origin/main...HEAD` touches only the files listed here.

## Assumptions
- `--auto` is removed from `merge-pr` here, not only made inert, because the criterion is "always asks". #216 removes it from every other skill and from the `review` line of the README (line 113).
- An `approved by --auto` comment already on an open PR still passes the `approval` gate (`gates.md` item 5 matches the `[approval]` prefix). Changing that is a gate change, out of scope for #210.

## Open questions
- None.
