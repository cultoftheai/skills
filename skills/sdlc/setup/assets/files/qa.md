# QA guide

## Before the run

- Start from a clean checkout of the change.
- Install the dependencies and start the app as the README says.
- Use test data. Never use production data or production accounts.

## The run

- Check each acceptance criterion on the real surface: the screen, the endpoint or the command.
- Check the main path first, then the edge cases and the errors.
- Check that the change did not break the parts next to it.

## Evidence

- For each check, record what you did and what you saw.
- Add a screenshot for a screen, the request and the response for an endpoint, or the output for a command.
- A check without evidence did not pass.
