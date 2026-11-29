# Spec: Move research to misc and run it without settings

Task: #157. Epic: #151 (story line "Move `root-cause`, `orchestrator` and `research` from sdlc to misc").

## Data shape
- No new type or setting. The skill name stays `research`; its folder moves, so its slash command becomes `/misc:research` (was `/sdlc:research`).
- `research` reads two settings, both optional now: `research.engine` (fallback `null`, the built-in web search) and `task.path` (fallback `.sdlc/task`, as `to-spec` and `verify-spec` use). Each key falls back on its own when the file exists without it.
- With no `.sdlc/settings.json`, `research` writes no file, even when an issue is given; it returns the entry and says why no file was written.
- `research.engine` stays in `setup` and in `skills/sdlc/setup/references/settings.json` unchanged. `setup` still asks for it and `research` reads it when `.sdlc/settings.json` exists. No existing settings file needs a change.

## Seam
- Each plugin manifest (`skills/<plugin>/.claude-plugin/plugin.json`, `skills/<plugin>/.codex-plugin/plugin.json`) lists `./`, so the folder decides the plugin: `git mv skills/sdlc/research skills/misc/research` moves the skill and its slash command. No manifest names a skill.
- `.claude/skills/research` and `.agents/skills/research` are symlinks to `../../skills/sdlc/research`; they must point at `../../skills/misc/research`.
- The one sdlc pointer to `research` is `skills/sdlc/to-spec/SKILL.md` step 5. No sdlc skill lists it under `## Dependencies`. `setup` names only the `research.engine` key, not the skill.
- The repo has no test runner (`TESTING.md` is a stub). File checks, `claude plugin validate` and a read of each changed file hold the change.

## Files
- `skills/sdlc/research/` -> `skills/misc/research/` (`git mv`, with `references/harness.md`).
- `skills/misc/research/SKILL.md`:
  - `description`: says it uses the search engine set in the SDLC settings file, or the built-in web search when there is none, returns the findings, and writes `RESEARCH.md` only with an issue and the settings file. The rest stays.
  - Flow Graph node A and step 1 become **Read settings**: if `.sdlc/settings.json` exists, read `research.engine` (fallback `null`) and `task.path` (fallback `.sdlc/task`). If it does not exist, use `null`, note that no file will be written, and go on. It no longer stops with `Run /setup first.`
  - Step 3: also give the subagent the engine from step 1. Step 4 uses that engine, not `.sdlc/settings.json`; a missing settings file is a fallback reason. Step 7 goes to step 8 only when an issue is given and the settings file exists. Step 8 uses `task.path` from step 1. Step 9 says why no file was written when an issue was given without a settings file. The `issue` arg says it needs the settings file.
- `.claude/skills/research`, `.agents/skills/research` - relink to `../../skills/misc/research`.
- `skills/sdlc/to-spec/SKILL.md`: add `## Dependencies` with `- **(skill) \`research\`** [Optional] - From the misc plugin. Answers one question from outside the code. Without it, read the primary source yourself.` (the house pattern, as `skills/sdlc/handle-review/SKILL.md` lists `qa` [Optional]). Step 5: run `research` when it is in your skill list; if not, read the primary source yourself and link it in the spec.
- `skills/misc/.claude-plugin/plugin.json`, `skills/misc/.codex-plugin/plugin.json`, `.claude-plugin/marketplace.json` (misc entry) - no change. #155 already set the misc description to "General skills that also work outside the delivery workflow, and skills for writing skills in the house format of this repository.", which names no skill and covers `research`.
- `README.md`:
  - Plugins table: drop `research` from the `sdlc` row; the `misc` row lists `create-skill, root-cause, research` and keeps its purpose (the misc description above).
  - Skill order diagram: the `research` helper node reads `research<br/>misc, outside facts`, like `root-cause`.
  - "What each skill does", `research` row: "`plan-work` or `to-spec` needs a fact from outside the code. Ships in `misc` and runs without `.sdlc/settings.json`."
  - "Renamed skills": after the `root-cause` sentence, add "`research` moved from `sdlc` to `misc`, so it is now `/misc:research`. Install `misc` to keep it. `to-spec` runs without it."

## Test plan
- `test -f skills/misc/research/SKILL.md && test -f skills/misc/research/references/harness.md && test ! -e skills/sdlc/research`; `readlink .claude/skills/research .agents/skills/research` print `../../skills/misc/research`; `find -L .claude/skills .agents/skills -maxdepth 1 -type l` prints nothing; `claude plugin validate skills/misc` lists `misc:research` and `claude plugin validate skills/sdlc` does not list `research` (AC1).
- `git grep -n research -- skills/sdlc` shows no `[Must]` on `research`; the only skill pointer is the optional one in `to-spec` step 5 (AC2). The `setup` lines about `research.engine` stay.
- A fresh agent runs `skills/misc/research/SKILL.md` with one question in a temp git repository without `.sdlc/settings.json`, once without an issue (returns an entry, `Engine: <web search>, fallback: no settings file`, writes no file) and once with an issue (returns the entry, writes no file and says why). A second run in a repository with `.sdlc/settings.json` and an issue writes `<task.path>/<issue>/RESEARCH.md`. It never stops with `Run /setup first.` (AC3).
- The frontmatter of `skills/misc/research/SKILL.md` parses as YAML; the description is 1024 characters or fewer, starts with "Use when", has no `<`, `>` or `: `.
- The three misc manifests are unchanged and name no skill; a read of the README rows above shows the new text; `git diff --stat origin/main` touches no skill of #155, #156 or #158.

## Assumptions
- `research.engine` stays in `setup` (conservative: no migration, and `research` still honours it in an sdlc repository). A repo without misc keeps a key that nothing reads; that is harmless.
- With no settings file and an issue, no file is written: a repository that does not use SDLC gets no `.sdlc/` folder. The entry is returned to the caller.
- In `to-spec` the pointer stays and becomes optional, rather than being removed, so an sdlc repository with misc installed keeps today's behaviour.
- The README skill-order diagram keeps its `research` helper node; it is still an optional helper of `to-spec`. The diagram, `root-cause` and `orchestrator` are left to their own tasks (#155, #156).
- The move gets a sentence under "Renamed skills", as #155 did for `root-cause`, not a table row, because the skill name does not change. After the rebase onto #155 this replaces the "## Moved to misc" section and the new misc description that the first version of this spec named. The `research` description and README row keep naming `plan-work` as a caller (decided in #169).

## Open questions
- None.
