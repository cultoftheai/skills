# Create missing stories

State: `epic with missing stories`. The input is an open epic with a story line that names no child issue.

## Steps

1. **Find the missing lines** - Take each story line of the epic from the state read. A line is missing when it neither holds the number or key of a child issue as a whole reference (such as `#42` or `ABC-12`, so `#42` does not hold `#4`) nor is the whole title of a child issue, ignoring case (so the line "Login with SSO" is not the title "Login").
2. **Name them** - Name each missing line as the epic writes it. Go to SKILL.md step 6.

## Rules

1. Create, edit or comment on no issue.

## Output

- For the report: each story line of the epic that has no child issue.
