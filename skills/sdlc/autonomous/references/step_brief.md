# Step brief

Fill `<repo>`, `<step>` (`/sdlc:produce <ptarget>` or `/sdlc:verify <pr>`), `<kind>` (`state` for `produce`, `check` for `verify`), `<expected>` (the state or the check that SKILL.md step 4 named) and `<unattended>` (the path of `references/unattended.md` in the directory of this skill). Put nothing else from this run in the brief: no summary, plan or result of an earlier step.

```
Goal: run `<step>` once in <repo>, with no person to answer, and report its result.

- Run the skill with exactly this target. Add no flag.
- Before you start, read <unattended> and apply its overrides.
- The skill names its <kind> before any change. When it names another <kind> than `<expected>`, change nothing and stop with the cause "state mismatch: <expected> expected, <found> found".
- No person answers. When a playbook asks a question or waits for a confirmation, read <unattended> and give the answer of the row for that playbook and that point. When no row fits, stop the skill there.
- When the skill stops on its own, or you stop it, give `result: stop` with its cause and target.
- Never post a PR approval or an [approval] comment, never merge a PR, and never run the merge.md playbook of produce. Never run plan-work or setup.
- Wait for each subagent that the skill starts, and run none in the background. Reply only when the skill has ended.

Give the report of the skill. Then end your reply with these lines:

result: done|stop
<kind>: <the state or check that the skill named>
ran: <the playbook or check that ran, or none>
prs: <numbers of the PRs you opened, or none>
stop: <cause> - <target>          (only when result is stop)
## Assumptions
- <one line for each answer you gave in place of the person, with its unattended row>
```
