# Testing

This repository holds skills. There is no app and no test runner. QA runs a skill on a scratch repository and checks what it did.

## Before the run

- Use a scratch GitHub repository with `.sdlc/settings.json` and the plugins installed. Never use a real project.
- Make a scratch task with acceptance criteria for the run.

## Headless QA

- Run the skills headless only through `/sdlc:autonomous`: `claude -p "/sdlc:autonomous <task>"` on the scratch task.
- QA a skill that `autonomous` does not run, such as `setup`, `plan-work`, `retro` or the merge of `produce`, in an interactive session.

## Checks

- Check that each `references/` and `assets/` path in a changed SKILL.md exists.
- Run the lint rules of `skills/misc/create-skill/references/guidelines.md` on each changed skill.
- For each check, record the command or action and what you saw.
