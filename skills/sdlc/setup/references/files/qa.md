# QA guide

Kind `qa`. `qa` gives this file to a fresh QA agent that has never seen the repository, and `produce` starts the app as this file says in the local QA. So the file must let a stranger start the app, reach each surface and know what evidence to keep.

## Sections

| Section | What goes in | Suggestions |
| --- | --- | --- |
| Before the run | A clean checkout, the install and the environment | The install command, the copy of `.env.example`, the services from `docker compose`, the seed command |
| Start the surface | How to start the app, reach an endpoint or run a command | The start command, the port, the base URL, a health check URL, the CLI entry point |
| Test data and accounts | The accounts, fixtures and seed data for a run | The seed commands, the test users of the fixtures. Never a real password. |
| The run | The order of the checks | The main path first, then the edge cases and the errors, then the parts next to the change |
| Automated tests | The commands for each test suite | Unit, integration and end-to-end suites |
| Evidence | What a QA report must hold | A screenshot for a screen, the request and the response for an endpoint, the output for a command |
| Never | What a QA run must not touch | Production data, real payments, real emails or messages to people |

## Scan

- Manifests: the `start`, `dev`, `serve`, `test` and `e2e` scripts, and the build file targets.
- `docker-compose*.yml` and `compose*.yml`: the services and their ports.
- `.env.example`: the variable names only.
- `Procfile`, and the start commands in a `Dockerfile`.
- CI: the test jobs and their `services`.
- Test setup: `tests/`, `e2e/`, `playwright.config.*`, `cypress.config.*`, `phpunit.xml*`, `pytest.ini`, the seed and fixture files.
- The run and test sections of the README.

## Overlaps

The run and test sections of the README and of the development guide, and `QA.md` and `TESTING.md` when they are not this file.

## Questions

1. How do you start the app, or reach the endpoint or command that a change touches?
2. Which test accounts, data or environment variables does a run need?
3. What evidence must a QA report hold?
4. What must a QA run never touch?

## Good and bad rules

- Good: "Run `docker compose up -d db`, then `npm run dev`. The app answers on `http://localhost:3000/health`." Bad: "Start the app."
- Good: "Log in as `qa@example.test` from `fixtures/users.yml`." Bad: "Use a test account."

## Checks

- Each port and URL matches a config file or an answer.
- The file names environment variables only, never their values.

## Size

At most about 60 lines.
