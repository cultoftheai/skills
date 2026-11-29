# Spec: Remove sizing feature

Task: #145 (a story with no tasks, built as one task). Story: #145. Design: none.
Size: S, kept. The owner overrides the L triggers in the issue: 14 skills plus README, templates and plugin manifests, about 450 changed lines, mostly deleted (the `design` skill alone is 239). No risk path.
Written against `main` at 7636461. Blocked by #141 (owner, 2026-11-29): build this on #141's tree and re-check each cited step there. Delete the size work #141 adds too: the `## Size` line writes in each tracker `## Size` section, the `## Size` reads in `document` step 3, `retro` step 6 and the `design`/`to-tasks` L gates. Labels and stages stay as #141 leaves them.

## Data shape
- A no-ticket fix replaces XS everywhere. Its ref stays `-`; its work folder becomes `<work.path>/fix/` (was `xs/`). Its only condition is that it changes no behaviour. The file, line and risk-path limits go.
- A story with no task sub-issues is its own task. `to-spec` and `implement-spec` accept it as a task.
- Settings lose `sizing.*`, `issue.estimation`, `issue.size_field` and `templates.design`. `setup` names them as unknown keys when an old file still has them (its step 3 already does this).

## Seam
- `to-ticket` routes on outcomes only: one outcome is one story; outcomes that can ship alone are an epic with one story each. The "more than one outcome" test from `references/sizing.md` question 1 moves into `references/story.md`.
- Each stop that re-sized becomes a plain stop that names the cause in the report: an open question that changes the data model or a public contract (`to-spec`), a decision the spec does not cover (`implement-spec`).

## Files
- `to-ticket/SKILL.md`: description, `--auto`, steps 1, 5 (delete, renumber), 6, 7, 8, 9, Output. Delete `references/sizing.md`. `references/story.md` (headings without sizes, no `fibonacci` line), `auto_mode.md`, `## Size` in each `tracker_*.md` and in `assets/templates/{story,epic}.md`.
- `to-tasks/SKILL.md`: description, steps 1, 2 (no design read), 3 (any `ready` story), 5 (one task: create none, report "run `to-spec` on the story"), Output. `references/slicing.md`: delete `## Re-size`. `auto_mode.md`, `## Size` in each `tracker_*.md`.
- `to-spec/SKILL.md`: description, steps 1, 2, 3 (task or story with no tasks; no `design` hint), delete step 6 and the `F` node, renumber, Output (no size line). Delete `references/resize.md`. `references/spec.md`: hard stop goes to the report, no design patterns. `## Size` in each `tracker_*.md`. `assets/templates/spec.md`: drop the `Design:` part and the `Size:` line.
- `implement-spec/SKILL.md`: description, arg, steps 1, 2 (no-ticket fix condition, `fix/`), 5 (no diff check; rename "Covered by the spec?"), 8 (no diff check), Output (no diff size). `references/local_review.md` (`fix/`, step 7 diff check, `re-size` status), `auto_mode.md`.
- `document/SKILL.md`: description, gh dependency, steps 2 and 3: skip when the PR closes no issue (a no-ticket fix), no label read.
- `open-pr`, `qa`, `review` SKILL.md: XS becomes no-ticket fix, `xs/` becomes `fix/`. `qa`, `handle-review`, `merge-pr` (`SKILL.md`, `references/after_merge.md`, `gates.md`): Spec/Design PR becomes Spec PR, drop `Design for #<n>` and the `*-design.md` exclusions (also in `implement-spec` step 2 and `open-pr` step 2). `handle-review/references/{review_format,standalone}.md` likewise.
- `verify-spec/SKILL.md` and `references/spec_brief.md`: specs and Spec PRs only, no parent design.
- `retro/SKILL.md`: gh dependency, step 1 (no `sizing`), delete step 6 and its node, renumber. `references/retro_format.md`: drop the sizing proposal line.
- `setup/SKILL.md`: description ("six groups", no size labels, no risk paths), step 3 tracker-move list. `references/walkthrough.md`: drop `issue.estimation`, `issue.size_field`, `sizing.risk_paths` rows and group 6, renumber group 7. `references/trackers.md`: drop `issue.size_field` fills and the `size:*` rows. `references/settings.json`: drop the four keys above.
- Delete `skills/sdlc/design/`, the `design` symlinks in `.claude/skills/` and `.agents/skills/`, and `.sdlc/templates/design.md`. Drop `## Size` from `.sdlc/templates/{story,epic}.md` and the size/design lines from `.sdlc/templates/spec.md`. Drop the four keys from this repo's `.sdlc/settings.json`.
- `README.md` intro, skill list, setup steps 1-2, flow diagram (no size edges, no `design`), skill table. Descriptions in `skills/sdlc/.claude-plugin/plugin.json`, `.codex-plugin/plugin.json`, `.claude-plugin/marketplace.json`.

## Test plan
- `grep -rniE 'siz(e|ing)|\bXS\b|\bXL\b|re-size|review_limit|estimation|design' skills README.md .sdlc/templates .sdlc/settings.json .claude-plugin .agents/plugins` lists only lines unrelated to sizing or the design skill, such as "never to design" in `to-ticket` step 4 (AC1-5, AC7-9).
- `test ! -e skills/sdlc/design && test ! -e .claude/skills/design && test ! -e .agents/skills/design` (AC4).
- `/to-ticket` on a one-outcome and a two-outcome request in a scratch repo: one story, then an epic with two stories; no size line, section or label (AC1-3).
- `/to-tasks` on a one-slice story creates no task; `/to-spec` then runs on the story (AC4).
- `/implement-spec "<fix>"` writes `.sdlc/work/fix/`; `/open-pr` leaves out `Closes`; `/document` skips (AC6).
- `/setup` on a scratch repo asks six groups, no sizing; the written file has no `sizing` key (AC8).

## Open questions
- None.
