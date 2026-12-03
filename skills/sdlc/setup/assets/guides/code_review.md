# Code review guide

## Block the merge

- The change does not meet an acceptance criterion of the issue.
- A test is missing for a change in behaviour, or a test fails.
- The change can lose or corrupt data.
- The change opens a security hole, such as an injection, a leaked secret or a missing access check.
- The change breaks a public contract without a migration path.

## Comment, but do not block

- A name, a structure or a duplicate that makes the code harder to read.
- A missing doc update.

## Do not comment

- Format and style that a tool already checks.
- A personal preference that no rule supports.

## How to comment

- Cite the line and the rule.
- Say what is wrong and why. Suggest a fix when you have one.
- Mark each comment with its severity.
