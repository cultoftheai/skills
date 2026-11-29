# Spec: Remove all scripts

Task: #135. Story: none. Design: none.
Size: M, kept by the owner. Re-size signals are over (15 skill folders, about 50 files, about 6,000 deleted and 300 added lines). The owner ruled that no shared design is needed. The deletions are mechanical, so review covers only the added Markdown. No risk path.

## Data shape
- New `skills/sdlc/setup/references/settings.json`: every key with its default value, taken from today's `settings.schema.json`, plus `task.path` (`.sdlc/task`) and `task.keep` (`true`), which skills read but the schema does not list. It replaces the schema as the list of keys and defaults. The allowed values of the 9 enum keys move into `setup/references/walkthrough.md`, next to each question. It already lists most of them. Add `issue.size_field`, `spec.storage`, `review.resolve` and `retro.scope`.
- The `Next:` line and the `--after`/`--result` hand-off are removed. Each skill's Output ends with its report. `--auto` goes from `submit` and `document`, where it only changed the `Next:` line. In other skills, only the "adds `--auto` to the `Next:` line" part goes.
- Labels keep today's names, colors and descriptions. They move from `label_lib.sh` into a table in `setup/references/trackers.md`.

## Seam
- Each script is replaced by one short Markdown instruction in the skill that called it. The one exception is the review thread queries: `review` and `handle-review` both read `handle-review/references/threads.md`, which `review` finds as `<skill-dir>/../handle-review/references/threads.md`.
- Load settings in every skill checks only `.sdlc/settings.json`, no longer `.sdlc/scripts/`.
- Size and stage (`tracker_github.md` in to-ticket, to-tasks, to-spec, design, build): `gh issue edit <n> --add-label <label> --remove-label <other labels of the same family on the issue>`.
- QA-for-head rule (ship, prove, submit): the run counts for HEAD when its commit is HEAD, or an ancestor followed only by commits that touch only the work folder or `specs.path`, or carry the trailer `SDLC-Docs-Only: true` or `SDLC-Spec-Archive: true`.

## Files
- Delete: `skills/sdlc/next/`, every `skills/*/*/scripts/` and `skills/sdlc/*/tests/`, `setup/assets/settings.schema.json`, `ship/assets/sdlc-on-merge.yml`, the `next` links in `.claude/skills/` and `.agents/skills/`, and this repo's `.sdlc/scripts/`.
- `setup/SKILL.md` - steps 3 and 6: no validation script. Copy `references/settings.json` to `.sdlc/settings.json` when none exists. A key counts as kept only when `.sdlc/settings.json` existed before this run, the key is present, and its value is valid. On a first run, the copied values are shown as defaults and every group is asked. Write the answers into the file. Step 8: copy each skill's `assets/templates/*` into `.sdlc/templates/`. When a template already exists, ask whether to keep or override it, as today and create the specs, archive and work folders and `.sdlc/.gitignore`. Rule 2 points at `references/settings.json`. The description drops "ends with Next /setup" and "add the scripts". Drop the `jq` dependency. Keep `references/harness.md` for detecting `research.engine`, and remove only its hand-off bullets.
- `setup/references/walkthrough.md:5,27`, `auto_mode.md:5,10`, `trackers.md`, `setup/SKILL.md` step 5 - "schema default" becomes "the default in `references/settings.json`". Validation without the schema: a key that is not in `references/settings.json` is reported as unknown, a missing key is asked, and an enum value must be one that `walkthrough.md` allows. Type and minimum checks are dropped on purpose.
- `setup/references/trackers.md` - label table; check with `gh label list`, create with `gh label create`.
- `ship/SKILL.md` - gates as a checklist with `gh` commands, the same rules as `ship_gates.sh` today. Approval: a person who is not a bot and not the author approved (or, when the author is the only non-bot user with push access, left a solo approval comment), nobody asks for changes, and the review decision is not blocking. Checks: none failed, cancelled or pending. Threads: every unresolved thread ends with a reply from the author. QA: local HEAD is the PR head, and either every PR file is under `specs.path` (Spec or Design PR, no QA comment needed) or the newest `<review.prefix> [qa]` comment is a pass for the head by the QA-for-head rule. After merge, as `on_merge.sh` does today: a Spec or Design PR sets `shaped` on each issue named in `Spec for #N` or `Design for #N` in its body. A Code PR sets `done` on each issue it closes. Only a Code PR that changes files outside `specs.path` gets one cleanup PR `sdlc/<issue>-cleanup` per closed issue, for `specs.on_ship` and `task.keep`. Skip it when one is already open. Drop the on-merge Action branch. Drop the `jq` dependency.
- `review/SKILL.md` - steps 3 and 6: list the threads and post `[verify]` replies with the queries in `handle-review/references/threads.md`.
- `submit/SKILL.md` - step 5: set the stage to `review` with the `gh issue edit` label command from the Seam.
- `prove/SKILL.md`, `submit/SKILL.md` - replace `qa_check.sh` with: the newest `## Run` in `self-qa.md` (or legacy `QA.md`) is a pass for HEAD by the QA-for-head rule.
- `handle-review/SKILL.md` and new `references/threads.md` - the `gh api graphql` queries to list, reply to and resolve threads. `needs_reply` and `rounds` are worked out as today, with `gh --jq`. Drop the `jq` dependency. Delete `references/standalone.md`'s script and hand-off bullets.
- `retro/SKILL.md`, `references/harness.md` - transcript paths per harness, plus a `jq` filter for user messages after an agent action. Keep `zstd` for compressed Codex transcripts.
- `create-skill/SKILL.md`, `references/guidelines.md` - step 9 checks each **(lint)** rule by reading. Remove the `scripts/` rule at `guidelines.md:61`, the lint script mention at `:3`, and `scripts/` from `:60`. Remove the `python3` dependency.
- Every SDLC `SKILL.md`, `build/references/local_review.md` and `to-tasks/references/slicing.md:20` - remove the hand-off step, `next_step.sh` and the `Next:` line. Stops for missing settings say `Run /setup first.`, with no `Next:` prefix.
- `orchestrator/SKILL.md` - description: drop "which is what next does".
- `README.md` - remove `next` (plugin row, step 3, mermaid node, table row), the scripts mention in step 1, and the "Every skill ends with a `Next:` line" sentence at `:37`. Replace the `next_step.sh` migration note with: rerun `/sdlc:setup`, and delete `.sdlc/scripts/` and `.github/workflows/sdlc-on-merge.yml`.

## Test plan
- `grep -rnE 'sdlc:next|/next\b|next_step|skills/sdlc/next|what next does' skills README.md .claude .agents` prints nothing (AC2, AC9).
- `find skills -path '*/scripts/*' -o -path '*/tests/*'` prints nothing (AC1).
- `grep -rnE '\.sh\b|\.py\b|scripts/|next_step|sdlc:next|Next:' skills` prints nothing, and in `README.md` it matches only the migration note (AC1-3, AC9).
- `/sdlc:setup` in a scratch GitHub repo with no `.sdlc/`: it writes settings with every key, creates the labels and templates (AC4, AC5).
- `/to-ticket` on a scratch issue sets one size and one stage label, and removes the old ones (AC5).
- `/handle-review` on a PR with one bot thread: lists, replies, resolves when `review.resolve` is `author` (AC7).
- `/ship` on an approved scratch PR: gate lines, merge, stage `done`, cleanup PR (AC6).
- `/prove --local` on a branch where a docs-only commit (`SDLC-Docs-Only: true`) follows a passing QA run: the run still counts for HEAD, and `/submit` accepts it (AC7, QA-for-head rule).
- `/retro` on a shipped task: it reads the Claude Code transcripts of the worktree and lists repeated corrections (AC7).
- `/create-skill` lint step flags a missing `references/` path (AC8).

## Assumptions
- Open specs #127 and #128 edit `next_step.sh`. Whichever task merges second drops those edits. Issue #130 becomes obsolete.
- `.sdlc/specs/archived/` and `.sdlc/task/` stay as they are.

## Open questions
- None.
