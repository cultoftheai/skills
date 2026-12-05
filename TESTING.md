# Testing

This repository holds skills. There is no app and no test runner. QA runs a skill on a scratch repository and checks what it did.

## Before the run

- Use a scratch GitHub repository with the plugins installed, and run `/sdlc:setup` in it. Never use a real project.
- Make a scratch task with acceptance criteria for the run.

## Headless QA

- Run the skills headless only through `/misc:autonomous`: `claude -p "/misc:autonomous sdlc:produce <task>"` on the scratch task, or `sdlc:plan-work` or `sdlc:qa` in place of `sdlc:produce`.
- QA a skill that has no `references/unattended.md`, such as `setup` or `retro`, and the merge of `produce`, in an interactive session.

## Checks

- Run `claude plugin validate skills/sdlc` and `claude plugin validate skills/misc`. Each must end with "Validation passed".
- Check that each `references/` and `assets/` path in a changed SKILL.md exists.
- Run `diff skills/sdlc/produce/references/talk.md skills/misc/create-skill/references/talk.md`. It must print nothing.
- Run the lint rules of `skills/misc/create-skill/references/guidelines.md` on each changed skill.
- For each check, record the command or action and what you saw.
