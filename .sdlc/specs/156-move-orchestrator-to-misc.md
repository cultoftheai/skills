# Spec: Move orchestrator to misc

Task: #156. Story: none (the task sits directly under epic #151, story line "Move `root-cause`, `orchestrator` and `research` from sdlc to misc").
Written against `main` at 77f2f09 (after #155, #157, #158 and #159 merged and their specs were archived).

## Data shape
- No type, record or setting changes. One skill folder moves, two symlinks change target, and text changes.
- Names: `/sdlc:orchestrator` becomes `/misc:orchestrator`. The skill name `orchestrator`, its `SKILL.md` and `references/harness.md` stay the same.

## Seam
- Each plugin manifest (`skills/<plugin>/.claude-plugin/plugin.json`, `skills/<plugin>/.codex-plugin/plugin.json`) lists `./`, so the folder decides the plugin: `git mv skills/sdlc/orchestrator skills/misc/orchestrator` moves the skill and its slash command. No manifest names a skill, and the misc description ("General skills that also work outside the delivery workflow, ...") names none, so no manifest changes.
- `.claude/skills/orchestrator` and `.agents/skills/orchestrator` are symlinks to `../../skills/sdlc/orchestrator`; they must point at `../../skills/misc/orchestrator`, as `.claude/skills/root-cause` -> `../../skills/misc/root-cause`.
- `git grep -n orchestrator -- skills ':!skills/*/orchestrator'` finds three `[Must]` Dependencies lines (`implement-spec/SKILL.md` line 12, `qa/SKILL.md` line 9, `review/SKILL.md` line 9) and five step pointers that say "Follow `orchestrator`" (`implement-spec/references/local_review.md` steps 2 and 8, `qa/SKILL.md` step 4, `review/playbooks/code.md` step 3, `review/playbooks/spec.md` step 4). Outside `skills/` only `README.md` names it.
- The pattern is ADR 0012 (`docs/adr/0012-root-cause-is-an-optional-dependency-of-implement-spec.md`): the Dependencies line becomes `[Optional]`, says it ships in `misc` and holds the fallback; the steps keep their pointer.
- The repo has no test runner (`TESTING.md` is a stub). File checks, `claude plugin validate` and a fresh agent reading the skills hold the change.

## Files
- `skills/sdlc/orchestrator/` -> `skills/misc/orchestrator/` - `git mv`, with `references/harness.md`; no content change.
- `.claude/skills/orchestrator`, `.agents/skills/orchestrator` - relink to `../../skills/misc/orchestrator`.
- `skills/sdlc/implement-spec/SKILL.md`, `skills/sdlc/qa/SKILL.md`, `skills/sdlc/review/SKILL.md` - the `orchestrator` Dependencies line becomes `[Optional]`. It keeps its first sentence ("Says how to start `review` in a fresh subagent.", "Says how to start and brief the fresh-context Official QA subagent on a PR.", "Says how to start and brief the reviewers.", which becomes "Says how to start and brief the reviewers and the spec verifier." because the line now covers both playbooks) and adds the same fallback: "Ships in the `misc` plugin. When it is not installed, start a subagent with an empty context, not a copy of this conversation (in Claude Code a new `Agent` call that does not fork, in Codex a new `codex exec "<brief>"` session, which has no history), give it only the brief, and take its final message as its result. If you cannot start one, stop and say so." The line stays where it is in the list.
- `README.md`:
  - Plugins table: drop `orchestrator` from the `sdlc` row; the `misc` row lists `create-skill, root-cause, research, orchestrator` and keeps its purpose.
  - Skill order diagram, helpers subgraph: `orchestrator[orchestrator<br/>misc, subagent rules]`.
  - "What each skill does", `orchestrator` row: "A skill hands work to a subagent. Ships in `misc`. `implement-spec`, `qa` and `review` follow it when it is installed."
  - "Renamed skills": after the `research` sentence, add "`orchestrator` moved from `sdlc` to `misc`, so it is now `/misc:orchestrator`. Install `misc` to keep it. `implement-spec`, `qa` and `review` run without it."
- `.sdlc/specs/156-move-orchestrator-to-misc.md` - this spec.

## Test plan
- `test -f skills/misc/orchestrator/SKILL.md && test -f skills/misc/orchestrator/references/harness.md && test ! -e skills/sdlc/orchestrator`; `readlink .claude/skills/orchestrator .agents/skills/orchestrator` prints `../../skills/misc/orchestrator` twice; `find -L .claude/skills .agents/skills -maxdepth 1 -type l` prints nothing; `git diff -M --summary origin/main...HEAD` shows both files as 100% renames; `claude plugin validate skills/misc` passes and lists `misc:orchestrator`; `claude plugin validate skills/sdlc` passes and does not list `orchestrator` (AC1).
- `git grep -n orchestrator -- skills/sdlc` finds only the three Dependencies lines, each `[Optional]` with the fallback, and the five step pointers; `git grep -n -E 'orchestrator.*\[Must\]' -- skills` finds nothing (AC2).
- A fresh `claude -p` session, run from an empty temporary folder with `--plugin-dir <clone>/skills/sdlc` only (a clone of the branch; no `misc`, no project symlinks), first confirms that `orchestrator` is not in its skill list, then reads `implement-spec`, `qa` and `review`, reports no missing `[Must]` dependency, and says how it starts the fresh subagent of `review --local`, of Official PR QA and of the reviewers (AC2, sdlc runs without misc).
- `grep -n orchestrator README.md`: the `sdlc` Plugins row has no hit, the `misc` row lists it, the diagram node and the skill row name `misc`, and "Renamed skills" says it moved; the mermaid block parses. The three misc manifests are unchanged.

## Assumptions
- The reference stays as `[Optional]` with a fallback instead of being removed, as #155 did for `root-cause` (ADR 0012), so the delegation rules still apply when `misc` is installed.
- Only the Dependencies lines change. The five step pointers keep "Follow `orchestrator`"; the Dependencies line of the skill (for the playbooks, `review/SKILL.md`, which the router reads first) says what to do without it. ADR 0012 rejected repeating the condition in each step.
- The fallback names both harnesses in one line (the two ways `skills/sdlc/orchestrator/references/harness.md` gives for a fresh context) instead of a new reference file in each skill. It does not say what `codex exec` prints, which `harness.md` marks unverified; it only says to take the final message as the result. When the session cannot start a subagent (`skills/misc/research/references/harness.md` says a Claude Code subagent cannot start another one), the fallback stops instead of running the brief in this session, because a fresh view is the point of these subagents.
- No "Renamed skills" table row: the name does not change, only its plugin. One sentence in that section says it moved, as for `root-cause` and `research`.
- `orchestrator` stays in the diagram's helpers subgraph with `misc` in its label; no new subgraph.
- `.sdlc/specs/archived/`, `.sdlc/task/`, `docs/adr/` and closed issues keep the old path.
- Sibling #161 folds `handle-review` into `review` and edits `review/SKILL.md`. This task does not touch `handle-review`. If #161 merges first, the Code PR merges `origin/main` in, keeps both sides, and gives any `orchestrator` pointer in the new `feedback` playbook the same treatment.

## Open questions
- None.
