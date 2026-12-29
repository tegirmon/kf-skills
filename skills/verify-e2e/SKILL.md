---
name: Unit and Local E2E Verifier
description: Write and run unit tests, boot the local application server, and verify end-to-end user flows
---

## Workflow
1. **Unit & Integration Tests**:
   - Add or update unit tests covering happy paths, boundary inputs, and error states for all changed modules.
   - Run the test suite (e.g., `npm test`, `vitest run`, `pytest`, or `./gradlew test`) and fix any failures before proceeding.
2. **Local Runtime E2E Check**:
   - Identify the dev/preview start command and port from `package.json` or project config.
   - Start the server in the background, wait until the port responds, and verify real flows:
     - **Web UI**: Run Playwright tests (`npx playwright test`) or headless browser checks verifying DOM rendering, console errors (`0` allowed), and network status codes.
     - **API**: Exercise endpoints with `curl -sf` checking status codes and JSON payloads.
   - **Cleanup**: Always terminate background server processes (`kill <pid>`) when verification completes.
3. **Report**: Output a compact pass/fail table (Unit Tests, Typecheck/Lint, Local E2E Flow, Console/Server Errors).
