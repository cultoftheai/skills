---
name: autonomous
description: Use when a skill that ships an unattended mode must run with no person at the keyboard, on one target or on a pasted list of targets, for example produce on a list of tasks or plan-work on a broad description. Reads the references/unattended.md file of that skill, follows its run for each target in fresh subagents, stops each target at its hard stops or at the state given with --until, and reports each target with its assumptions and stops. Triggers - run this unattended, run produce unattended, deliver these tasks unattended, write the specs of these tasks, plan this unattended, batch the specs, take these tasks to PRs on their own. Not for merging or approving a PR, for running one step yourself, or for a skill with no unattended mode.
argument-hint: "<plugin:skill> <targets> [--until <state>]"
disable-model-invocation: true
---

## Dependencies

- **(skill) the skill named in the `skill` arg** [Must] - Ships `references/unattended.md`. That file holds the whole run: the loop, the answers, the hard stops, the parallel rule and the report part.
- **(skill) `orchestrator`** [Optional] - Says how to start each step in a fresh subagent. When it is not installed, start a subagent with an empty context, not a copy of this conversation (in Claude Code a new `Agent` call that does not fork, in Codex a new `codex exec "<brief>"` session, which has no history), give it only the brief, and take its final message as its result.

## Args

- **skill** [Must] - The skill to run, as `<plugin:skill>`, for example `sdlc:produce`.
- **targets** [Must] - What the skill runs on: one or more issue numbers, keys, URLs, spec paths or PR numbers, or one quoted description. A pasted list works.

If a **Must** arg is missing, stop and name it. Do not ask for it.

## Flags

- **--until** [Optional] - A state that the skill names. Each target stops when the skill names this state, before its playbook runs. Without it, each target runs to the end of its `## Run`.

## Flow Graph

```mermaid
flowchart TD
    A{1. Args complete?}
    B{2. Unattended mode?}
    C{3. Known state?}
    D[4. Split the targets]
    E{5. Parallel?}
    F[6. Run side by side]
    G[7. Run one by one]
    H[8. Report]

    A -->|No| H
    A -->|Yes| B
    B -->|No| H
    B -->|Yes| C
    C -->|No| H
    C -->|Yes or no --until| D
    D --> E
    E -->|Yes| F
    E -->|No| G
    F --> H
    G --> H
```

## Flow steps

1. **Args complete?** - Take the first word as `<plugin:skill>`, `--until` with its quoted state, and the rest as the targets. When `skill` and `targets` are both given, go to step 2. Else name the missing arg and go to step 8. Change nothing.
2. **Unattended mode?** - Find the folder that `<skill>` loads from: the folder of its `SKILL.md`, as the harness names it when the skill loads, or in the installed plugin `<plugin>`. Read `references/unattended.md` in that folder. When the skill or the file does not exist, say "`<skill>` has no unattended mode" and go to step 8. Change nothing. Else read the `SKILL.md` of the skill and go to step 3.
3. **Known state?** - Without `--until`, go to step 4. The states of the skill are the names on the `Until states:` line of `## Run` in the unattended file. When the file has no such line, they are the names in the state or check tables of its `SKILL.md` and of the `references/` files that its `SKILL.md` loads. When the `--until` state is one of them, go to step 4. Else say "`<skill>` names no state `<state>`", list its states, and go to step 8. Change nothing.
4. **Split the targets** - A target in quotes is one target, with its spaces and new lines. Split the rest on spaces, commas and new lines, and drop empty items and repeats. Keep the order. Pass each target to the skill as it is. The skill decides if it is valid.
5. **Parallel?** - Read `## Parallel` of the unattended file. When it allows several targets at the same time and there is more than one target, go to step 6. Else go to step 7.
6. **Run side by side** - Run the loop of step 7 for each target at the same time. Never start two subagents for one target at the same time. Go to step 8.
7. **Run one by one** - For each target in order, follow `## Run` of the unattended file. Start each subagent that it names with `orchestrator`. Never fork, and never run a playbook or a command of the skill in this session. Pass `## Answers` of the file in the brief, as `## Run` says. When `--until` is given, stop the target when the skill names that state, before its playbook runs, with "reached <state>". Keep each state, what ran and its result for the target. Keep each answer the run gave as a line `<playbook> <point>: <answer>`, and each stop with its cause and target. A stop ends only its own target, unless `## Hard stops` says it ends the run. Go to step 8.
8. **Report** - Give the report from the Output section.

## Rules

1. Never ask the person a question. Answer each question from `## Answers` of the unattended file, or stop the target and name the question.
2. Never post a PR approval or an `[approval]` comment, never type `merge`, never run a `merge.md` playbook, and never run `setup`.
3. Run each playbook or command of the skill in its own fresh subagent.
4. Change no file, commit, PR or issue in this session. The subagents make every change.
5. Hold no knowledge of the skill. Take its states, answers, stops and report only from its files.

## Output

- A `## <target>` section for each target: each state in order, the playbook or command that ran for it, its result, and the part that `## Report` of the unattended file adds. A target stopped by `--until` says "reached <state>".
- `## Assumptions`: one line for each answer the run gave in place of the person, as `<playbook> <point>: <answer>`, with its target.
- `## Stops`: each stop with its cause and its target, and each target not started.
