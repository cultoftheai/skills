# Spec: Move root-cause to misc

Task: #155. Story: #151 (epic; this task sits directly under it).

## Data shape
- No type, record or setting changes. One skill folder moves, two symlinks change target, and text changes.
- Names: `/sdlc:root-cause` becomes `/misc:root-cause`. The skill name `root-cause` and its `SKILL.md` stay the same.

## Seam
- Each plugin manifest (`skills/<plugin>/.claude-plugin/plugin.json`, `skills/<plugin>/.codex-plugin/plugin.json`) lists `./`, so each folder under `skills/<plugin>/` with a `SKILL.md` is a skill of that plugin. Moving the folder from `skills/sdlc/` to `skills/misc/` moves the slash command; no manifest names a skill.
- `.claude/skills/<name>` and `.agents/skills/<name>` are relative symlinks to `../../skills/<plugin>/<name>`, as `.claude/skills/create-skill` -> `../../skills/misc/create-skill`.
- `skills/sdlc/implement-spec/SKILL.md` is the only skill that names `root-cause` (`git grep -n root-cause -- skills ':!skills/*/root-cause'`): the Dependencies line (`[Must]`) and flow steps 4 and 8.
- The repo has no test runner (`TESTING.md` is a stub). File checks, `claude plugin validate` and a read of each changed file hold the change.

## Files
- `skills/sdlc/root-cause/` -> `skills/misc/root-cause/` - `git mv`; `SKILL.md` is unchanged.
- `.claude/skills/root-cause`, `.agents/skills/root-cause` - point at `../../skills/misc/root-cause`.
- `skills/sdlc/implement-spec/SKILL.md` - the Dependencies line becomes `- **(skill) \`root-cause\`** [Optional] - Applied when a test, a check, the build, or local QA fails. Ships in the \`misc\` plugin. When it is not installed, trace the failure to the first place where it went wrong and fix it there.` Steps 4 and 8 keep "apply `root-cause`".
- `README.md`:
  - Plugins table: drop `root-cause` from the `sdlc` row. The `misc` row lists `create-skill, root-cause`, and its purpose reads "General skills that also work outside the delivery workflow, and skills for writing skills in the house format of this repository."
  - Skill order diagram, helpers subgraph: `rootcause[root-cause<br/>misc, fix at the source]`.
  - "What each skill does": the `root-cause` row reads "Something breaks and you are about to fix it. Ships in `misc`. `implement-spec` applies it when it is installed."
  - "Renamed skills": after the last paragraph before "Existing repositories must run", add "`root-cause` moved from `sdlc` to `misc`, so it is now `/misc:root-cause`. Install `misc` to keep it."
- `.claude-plugin/marketplace.json` (`misc` entry), `skills/misc/.claude-plugin/plugin.json`, `skills/misc/.codex-plugin/plugin.json` - `description`: "General skills that also work outside the delivery workflow, and skills for writing skills in the house format of this repository." `.agents/plugins/marketplace.json` has no description and does not change.

## Test plan
- `test -f skills/misc/root-cause/SKILL.md && test ! -e skills/sdlc/root-cause`; `readlink .claude/skills/root-cause .agents/skills/root-cause` prints `../../skills/misc/root-cause` twice; `find -L .claude/skills .agents/skills -maxdepth 1 -type l` prints nothing; `git diff -M --stat origin/main...HEAD` shows the folder as a rename with no content change; `claude plugin validate skills/misc` passes and lists `misc:root-cause`; `claude plugin validate skills/sdlc` passes and does not list `root-cause` (AC1).
- `git grep -n root-cause -- skills/sdlc` finds only `implement-spec`, and its Dependencies line is `[Optional]`; `git grep -n '\`root-cause\`\*\* \[Must\]' -- skills` finds nothing (AC2).
- A fresh agent given only the `sdlc` skills (no `misc`) and `implement-spec` reports no missing `[Must]` dependency and says what it does when a check fails (AC2, sdlc runs without misc).
- `jq -e .` parses the three changed JSON files; each `misc` description no longer says misc is only for writing skills.
- `grep -n root-cause README.md`: the `sdlc` Plugins row has no hit, the `misc` row lists it, the diagram node and the skill row name `misc`, and the "Renamed skills" section tells users it moved; the mermaid block parses.

## Assumptions
- The reference in `implement-spec` stays as `[Optional]` with a one-line fallback instead of being removed, so the debugging rule still applies when `misc` is installed. Steps 4 and 8 stay as they are; the Dependencies line says what to do without it.
- `root-cause` stays in the diagram's helpers subgraph with `misc` in its label; no new subgraph.
- No "Renamed skills" table row: the name `root-cause` does not change, only its plugin. One sentence in that section tells existing users that the command moved and that they need `misc`.
- `.sdlc/specs/archived/`, `.sdlc/task/` and closed issues keep the old path.
- Sibling tasks of epic #151 (#156 `orchestrator`, #157 `research`, #158 `review`) edit the same README, plugin manifests and `.agents/skills` symlinks; this task changes no file of their skills. On a rebase conflict both sides' changes are kept.

## Open questions
- None.
