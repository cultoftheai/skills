# 116. A second setup run asks to keep, reset or stop

## Status

Accepted. Amends Rule 1 of `setup`: a reset may ask valid keys again.

## Context

A second run of `setup` asked only missing and invalid keys. A person who wanted to redo the setup had to delete the settings file or edit it by hand.

## Decision

When `.sdlc/settings.json` exists and no `file` arg is given, `setup` shows what it found and asks for `keep`, `reset` or `stop`. `keep` fills only the gaps. `reset` asks every key again with its current value shown, offers every template again, and offers to draft every offered helper file again, also one with content. `stop` changes nothing. Each playbook still writes only after a yes.

## Rejected alternatives

- A `--reset` flag. The person must know it before the run, and the question costs one answer.
- Delete the settings file on reset. The current values are lost before the person approves the new ones.

## Consequences

- Each run on a set-up repository asks one more question.
- The `file` arg skips the question and drafts that file again.
