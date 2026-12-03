# Spec: [scratch #211] Add scratch note A

Task: #228. Story: none (standalone scratch task for the QA of #211).

## Data shape
- No type, record or message changes. The task adds one Markdown file with one line of text.

## Seam
- `docs/` holds only `docs/adr/` today. The new file goes in a new folder `docs/scratch/`, so it does not mix with the ADRs.
- No code reads the file. The test is a file check on the branch.

## Files
- `docs/scratch/211-a.md` - new file. Its content is the one line from the acceptance criterion in #228, followed by a newline.

## Test plan
- `test "$(cat docs/scratch/211-a.md)" = "Scratch note for the QA of #211."` passes, and `wc -l < docs/scratch/211-a.md` gives `1` (AC).

## Open questions
- None.
