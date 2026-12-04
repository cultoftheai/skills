# 56. produce checks that a fix in words changes no behaviour before it makes a branch

## Status

Accepted

## Context

`implement-spec` takes a no-ticket fix as the edit in words. Story #267 asks that `/sdlc:produce "<the edit in words>"` makes the same fix with no issue and no spec, on a branch from the default branch, with the same local review and local QA. When the edit would change behaviour, it must change nothing and say that the edit needs a task. DESIGN §2 gives the fix in words one state, `fix to make`, and the playbook `make_fix.md`.

## Decision

Text of two or more words that is no spec path, PR, issue number or key is a fix in words. It names `fix to make` and runs `playbooks/make_fix.md`. Step 1 of the playbook reads the files that the edit touches and decides if the edit changes behaviour before any change. If it does, the run changes nothing and gives `/sdlc:plan-work "<edit>"`. If the edit turns out to change behaviour while it is made, the run commits nothing and deletes the new branch. Otherwise the fix goes on `fix/<slug>` from `origin/<default_branch>` and runs `references/local_review.md` and `references/local_qa.md` with `-` and `<work.path>/fix/`. A new fix removes the `self-review.md` and `self-qa.md` of an earlier fix from that folder.

## Rejected alternatives

- A state `fix needs a task` in the table of SKILL.md. The check needs the files that the edit touches, and DESIGN §2 gives the fix one state. The playbook makes the same check again while it edits, so it lives there once.
- Name the branch `<slug>` with no prefix. `produce` could then not tell a fix branch from any other branch, and a later run could not find the fix again.
- Keep the evidence of earlier fixes. The folder `<work.path>/fix/` is shared by every fix (#278), and an old `Status: passed` would sit beside the new fix.

## Consequences

- A no-ticket fix needs no other skill and no flag.
- `implement-spec` still takes a fix in words until #272 removes it.
- Only one fix at a time keeps its local evidence.
