# Create missing stories

State: `epic with missing stories`. The input is an open epic with a story line that names no child issue.

## Steps

1. **Find the missing lines** - Take each story line of the epic from the state read. A line is missing when it holds neither the `#<n>` of a child issue nor the title of one, ignoring case.
2. **Name them** - Name each missing line as the epic writes it. Go to SKILL.md step 6.

## Rules

1. Create, edit or comment on no issue.

## Output

- For the report: each story line of the epic that has no child issue.
