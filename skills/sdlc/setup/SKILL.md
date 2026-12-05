---
name: setup
description: Use when a repository has no SDLC files yet, or some are missing, and the sdlc skills should run in it. Creates SDLC.md, CONTRIBUTING.md, REVIEWING.md, TESTING.md, the templates in .sdlc/templates/ and the .sdlc folders from basic files that are easy to change. Never overwrites a file and asks no questions about configuration. Triggers - set up sdlc, run setup, create the sdlc files, add the sdlc templates. Not for changing a guide or a template that exists.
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
    D{4. Anything missing?}
    E{5. Create the files?}
    F[6. Create the files]
    G[7. Report]

    A --> B
    B -->|No| G
    B -->|Yes| C
    C --> D
    D -->|No| G
    D -->|Yes| E
    E -->|No| G
    E -->|Yes| F
    F --> G
```

## Flow steps

1. **Check prerequisites** - Read `../produce/references/talk.md` and follow it in each message to the person. Run `git rev-parse --show-toplevel`. Its output is the repo root.
2. **Is a Git repo?** - If the command fails, go to step 7 and say that setup needs a Git repo. If not, go to step 3.
3. **Read the state** - For each row of the table, record each path as present or missing. A path is relative to the repo root.

   | Path | Source |
   | --- | --- |
   | `SDLC.md` | `assets/SDLC.md` |
   | `CONTRIBUTING.md` | `assets/files/development.md` |
   | `REVIEWING.md` | `assets/files/code_review.md` |
   | `TESTING.md` | `assets/files/qa.md` |
   | `.sdlc/templates/<name>.md` | Each file `<skill>/assets/templates/<name>.md` of the skills next to this one, and of `retro` in the `misc` plugin when it is installed |
   | `.sdlc/specs/`, `.sdlc/specs/archived/`, `.sdlc/task/`, `.sdlc/work/` | Empty folders |
   | `.sdlc/.gitignore` | The line `work/` |

   Find the `retro` folder as the harness names it when the skill loads, or in the installed plugin `misc`. When `misc` is not installed, record that `retro` uses its own template.
4. **Anything missing?** - If every path is present and `.sdlc/.gitignore` has the line `work/`, go to step 7 and say that the setup is complete. If not, go to step 5.
5. **Create the files?** - List each missing path and its source, and each present path as kept. Ask one yes or no question. On yes, go to step 6. On no, go to step 7 and say that nothing was created.
6. **Create the files** - Copy each missing file from its source. Create each missing folder. Add the line `work/` to `.sdlc/.gitignore`, and create that file when it is missing. Go to step 7.
7. **Report** - Give the report from the Output section.

## Rules

1. Never overwrite, change or delete a file that exists. The one exception is the line `work/` that step 6 adds to `.sdlc/.gitignore`.
2. Change nothing before the yes of step 5.
3. Copy each file as it is. Do not fill it from the repository and ask no question about its content.
4. Leave every change uncommitted.

## Output

- When accepted, the missing files and folders of step 3.
- A report: whether the repo is a Git repo, each path as created or kept, and whether `retro` uses its own template.
- At the end, the next step in the block of `../produce/references/talk.md`: review and commit the changes, then `/sdlc:plan-work` on a description or an issue. After a stop, the cause to fix first.
