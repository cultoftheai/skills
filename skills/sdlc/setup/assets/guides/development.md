# Development guide

## Code

- Follow the style of the code around your change.
- Keep a change small. It does one thing.
- Use clear names. A name says what a thing is or does.
- Do not add code that nothing uses.

## Tests

- Add or change a test for each change in behaviour.
- Run the tests, the linter and the formatter before each commit.
- A test that fails blocks the commit.

## Commits and branches

- Work on a branch. Never commit to the default branch.
- Write each commit message in the imperative, for example "Add the export button".
- Each commit leaves the build green.

## Dependencies

- Add a dependency only when the code cannot do the job in a few lines.
- Pin its version in the lock file.

## Docs

- Update the docs in the same change as the code.
