# Spec: Ask for the delivery path in `/sdlc:setup`

Task: #285. Story: #270. Epic: #264.
Settings contract: §4 of `.sdlc/task/264/DESIGN.md`. #286 and #287 read these keys; this task only asks for them and writes them.

## Data shape
- Four new keys in `skills/sdlc/setup/references/settings.json`, each with the default that keeps the delivery of today:
  - `specs.build_after`: `review` or `merge`. Default `review`.
  - `specs.author`: `produce` or `person`. Default `produce`.
  - `review.checks`: a subset of `["spec","code"]`. Default `["spec","code"]`. `qa` is not an allowed value.
  - `docs.before_merge`: `true` or `false`. Default `true`.
- `specs.delivery` (`pr` or `direct`, default `pr`) keeps its meaning and moves from group 4 to the new group 5.
- Groups: 1 Repository, 2 Tracker, 3 Guides, 4 Specs and work, 5 Delivery path (new), 6 Review, 7 Retro and research.

## Seam
- `setup` step 3 already asks a missing key and a key whose value `walkthrough.md` does not allow, and keeps every other key. A repository with a settings file is therefore asked only the new keys.
- `walkthrough.md` lists the allowed values of each key. It is where a value that skips the PR approval, the typed `merge` or Official QA is refused.
- The repo has no test runner (`TESTING.md`). File checks and an interactive `setup` run on a scratch repo hold it.

## Files
- `skills/sdlc/setup/references/settings.json` - the four keys with their defaults.
- `skills/sdlc/setup/references/walkthrough.md` - group 5 "Delivery path", groups renumbered, the refused values.
- `skills/sdlc/setup/SKILL.md` - "seven groups" in the description and step 5, a rule that no answer skips the approval, the typed `merge` or Official QA.
- `docs/adr/0080-*.md`, `docs/adr/0081-*.md` - the decisions.
- `README.md` - section "Choosing the delivery path in `setup`" after "Writing the guides".

## Test plan
- `/sdlc:setup` on a scratch repo with no settings file asks group 5 with five keys, shows each default, and writes the answers to `.sdlc/settings.json` (AC1).
- `/sdlc:setup` on a scratch repo whose settings file lacks the four new keys asks only group 5 for those keys and keeps every other value (AC2).
- Every default in `references/settings.json` equals the path of today: `specs.delivery: pr`, `build_after: review`, `author: produce`, `checks: ["spec","code"]`, `before_merge: true` (AC3).
- An answer `review.checks: ["qa"]` or any value that skips the approval, `merge` or Official QA is refused and asked again; no key in `settings.json` names them (AC4).
- Create-skill lint holds on `setup`; each `references/` and `assets/` path in its SKILL.md exists.

## Assumptions
- `specs.build_after` is asked also with `specs.delivery: direct`, where it is ignored. Asking it always keeps step 3 simple: a key is never missing.
- An empty `review.checks` (`[]`) is allowed. Official QA and the approval still run.

## Open questions
- None.
