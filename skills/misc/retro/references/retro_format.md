# retro.md format

Path: `.sdlc/work/<task>/retro.md` for a feature retro, never staged or committed. Ensure `.sdlc/work/<task>/` exists (`mkdir -p`; warn if `git check-ignore -q .sdlc/work` fails). If the file exists, put the new run at the top, under the title, and keep the older runs.

Fill in the template at `.sdlc/templates/retro.md`. If that file does not exist, use `assets/templates/retro.md` and say so in the report.

- Start each lesson line with its status in brackets. The next retro finds the rejected lessons with `grep -rh '^- \[rejected\]' .sdlc/work` (and `.sdlc/task` when present).
- A person changes `proposed` to `accepted` or `rejected` later.
