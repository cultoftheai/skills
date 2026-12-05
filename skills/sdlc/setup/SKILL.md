---
name: setup
description: Use when a repository has no SDLC files yet, or some are missing, and the sdlc skills should run in it. Checks whether .sdlc/ exists, asks for each missing file (SDLC.md, CONTRIBUTING.md, REVIEWING.md, TESTING.md, the templates) whether to create it from a basic file, sums up what it created, then offers to fill the guides from the repository and asks only what the repository does not answer. Never overwrites a file the person did not approve. Triggers - set up sdlc, run setup, create the sdlc files, add the sdlc templates, fill the guides from the repo. Not for changing a template that exists.
---

## Dependencies

- **(cli tool) git** [Must] - Finds the repo root.
- **(skill) `produce`** [Must] - Read only: `../produce/references/talk.md` says how to ask the person and how to give the next step. Never run it.

## Flow Graph

```mermaid
flowchart TD
    A[1. Check prerequisites]
    B{2. Is a Git repo?}
    C[3. Read the state]
    D[4. Ask for each file]
    E[5. Create the files]
    F[6. Sum up]
    G{7. Fill the guides?}
    H[8. Fill the guides]
    I[9. Report]

    A --> B
    B -->|No| I
    B -->|Yes| C
    C --> D
    D --> E
    E --> F
    F --> G
    G -->|Yes| H
    G -->|No| I
    H --> I
```

## Flow steps

1. **Check prerequisites** - Read `../produce/references/talk.md` and follow it in each message to the person. Run `git rev-parse --show-toplevel`. Its output is the repo root.
2. **Is a Git repo?** - If the command fails, go to step 9 and say that setup needs a Git repo. If not, go to step 3.
3. **Read the state** - Record whether `.sdlc/` exists. For each row of the table, record each path as present or missing. A path is relative to the repo root.

   | Item | Path | Source |
   | --- | --- | --- |
   | Flow | `SDLC.md` | `assets/SDLC.md` |
   | Development guide | `CONTRIBUTING.md` | `assets/files/development.md` |
   | Code review guide | `REVIEWING.md` | `assets/files/code_review.md` |
   | QA guide | `TESTING.md` | `assets/files/qa.md` |
   | Templates | `.sdlc/templates/<name>.md` | Each file `<skill>/assets/templates/<name>.md` of the skills next to this one, and of `retro` in the `misc` plugin when it is installed |
   | Folders | `.sdlc/specs/`, `.sdlc/specs/archived/`, `.sdlc/task/`, `.sdlc/work/` | Empty folders |
   | Ignore | `.sdlc/.gitignore` | The line `work/` |

   Find the `retro` folder as the harness names it when the skill loads, or in the installed plugin `misc`. When `misc` is not installed, record that `retro` uses its own template. The Templates item is missing when any of its files is missing. For each guide that is present, record whether it is the same, byte for byte, as its source: a basic copy.
4. **Ask for each file** - Say whether `.sdlc/` exists, and list each present item as kept. Then ask one yes or no question for each missing item, in the order of the table, from Flow to Templates: "Create `<path>`?", with yes as the suggested answer. For Templates, list the missing files in the question. Ask nothing about Folders and Ignore.
5. **Create the files** - Copy each item that got a yes from its source. Copy only the missing files of Templates. Create each missing folder of Folders. Add the line `work/` to `.sdlc/.gitignore` when it is not there, and create that file when it is missing.
6. **Sum up** - List each path as created, kept or declined.
7. **Fill the guides?** - The guides to fill are the guides created at step 5, and the guides that step 3 found as a basic copy. With none, go to step 9. Else name them and ask one yes or no question: "Fill these guides from the repository?", with yes as the suggested answer. On yes, go to step 8. On no, go to step 9.
8. **Fill the guides** - Read `references/fill.md` and fill each guide to fill as it says. Go to step 9.
9. **Report** - Give the report from the Output section.

## Rules

1. Never overwrite, change or delete a file that exists. Two exceptions: the line `work/` that step 5 adds to `.sdlc/.gitignore`, and a guide that step 8 writes after a yes for that guide.
2. Create no item that did not get a yes at step 4, except Folders and Ignore.
3. Write no command, path or rule into a guide that the repository or an answer of the person does not support.
4. Leave every change uncommitted.

## Output

- The created files and folders, and the guides filled at step 8.
- A report: whether the repo is a Git repo, whether `.sdlc/` existed, each path as created, kept or declined, whether `retro` uses its own template, and each guide as filled, kept as the basic file, or not offered.
- At the end, the next step in the block of `../produce/references/talk.md`: review and commit the changes, then `/sdlc:plan-work` on a description or an issue. After a stop, the cause to fix first.
