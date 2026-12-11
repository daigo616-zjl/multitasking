---
name: verify-after-build
description: Manually verify a completed web change with the project's static checks and tests, real browser journeys, and risk-driven edge cases. Save evidence and a verdict.
disable-model-invocation: true
---

# Verify after build

Run only on explicit invocation. Use the requested scope or infer it from the current task and relevant Git changes. Report findings by default. If the user asks for fixes in this run, preserve the failing evidence, fix defects within scope, and rerun the failing scenario and related checks.

## Find the scope and verification entry points

1. Read the task, relevant diff (including staged and untracked changes when relevant), project instructions, scripts and existing tests. Identify affected user journeys and entry points, including callers or state that can change outside the diff. Record the revision and any working-tree changes in scope.
2. Discover the documented startup and teardown commands, browser harness, URL and port, required authentication, seed data and test integrations. Reuse an existing feature map or test setup if present. Identify expected behavior from requirements, tests or established contracts. Note any expectation that still needs confirmation.
3. Create a distinct run directory on the local D drive and record the plan in the report. Follow [the evidence and verdict format](references/report.md). Report a storage blocker if the chosen directory is unavailable, and continue feasible checks.

## Run applicable checks and drive the app

- Run the project's applicable lint, type checks, build and focused unit or integration tests using verified repository commands. Include other relevant checks already configured in the project. Record the command, working directory, exit result and any test skips or zero-test runs. Continue independent checks when one fails. A project without a web surface can still use the applicable checks.
- Verify that the browser instance serves the intended build and shows a usable page. Confirm the origin, instance, expected login and data where applicable. Reuse an identified compatible local or test instance, or start an isolated instance with project-documented settings. Use disposable fixtures and test integrations for actions that save, delete, send or otherwise change state. If safe state or required access is missing, continue feasible read-only browser cases and other checks. Record the particular journey that could not run and why.
- Prefer existing real-browser tests or harnesses such as Playwright or Cypress. When a flow they do not cover needs hands-on driving, use the Playwright MCP browser tools: `browser_navigate` to open the route, `browser_snapshot` to read the accessibility tree and pick locators, `browser_click`, `browser_type` and `browser_fill_form` for the action, `browser_press_key` for keyboard paths, `browser_wait_for` for the expected state, `browser_console_messages` and `browser_network_requests` for failure evidence, and `browser_take_screenshot` for the artifact. When those tools are not registered yet, load them with ToolSearch before the first browser step. Fall back to the project's documented preview or browser debug entry only when no browser tool is available, and say so in the report. Follow the browser tool's own instructions. Locate elements by role and accessible name from the snapshot, or by project test IDs, never by CSS position or coordinates. Open the user-facing route and perform the actual click, typing, navigation or keyboard action. Wait for the expected state to appear.
- Check the changed happy path and meaningful alternate entry points. Assert visible results and, when relevant, read back persistence after reload or reopening, and check that a side effect occurred once. Use a test double at a documented boundary when needed for a controlled failure. Keep the UI journey real and record what was simulated. See [how to derive boundary cases](references/scenarios.md).
- Capture evidence tied to the scenario. Save screenshots with `browser_take_screenshot` into the run directory for visible effects, and save console and network output from `browser_console_messages` and `browser_network_requests` for related failures. Keep command output for automated checks. Stop only processes started by this run, and close only the browser pages this run opened or the browser instance it started. Remove only scratch data and browser state it created. Leave the report and evidence in the run directory.

## Deliver the result

Write the final report and give the user the overall verdict, confirmed defects, scope gaps and the report path. For each failure, give the starting state, steps, expected and actual results, and evidence. For a fix requested by the user, retain the original failure and show the result of the rerun.
