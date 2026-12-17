# Wave issues

Scoped tasks, each sized to be completed and verified within one Wave. `scripts/create-issues.sh` turns each `##` section into a GitHub issue. Complexity: trivial (100), medium (150), high (200).

## 1. feat(check): open and close a GitHub issue for entries near expiry

- Complexity: medium
- Type: feature

### Summary

A failed scheduled run is easy to miss. Add an `open-issue` input to `check`: when the exit code is 1 or 2, create one issue labelled `rootkeep` or update the existing one; close it when every entry is healthy again.

Affected files: `check/action.yml`, new `scripts/issue.sh`, `test/run-tests.sh`, `README.md`.

### Acceptance Criteria

- [ ] Only one open `rootkeep` issue exists per contract set.
- [ ] Tests with a stubbed `gh` cover create, update and close.
- [ ] README documents the `issues: write` permission.
- [ ] `bash test/run-tests.sh` passes.

### Tech Stack

Bash, GitHub CLI, jq, GitHub Actions.

## 2. feat(check): webhook alerts for Slack and Discord

- Complexity: medium
- Type: feature

### Summary

Add a `webhook-url` input to `check` that posts `{ "text": ..., "content": ... }` on exit codes 1 and 2. The URL is a secret and must not appear in logs or process arguments.

Affected files: `check/action.yml`, new `scripts/notify.sh`, `test/run-tests.sh`, `README.md`.

### Acceptance Criteria

- [ ] The URL is passed to `curl` through a config file or stdin, never as an argument.
- [ ] Tests with a stubbed `curl` cover the alert and the healthy case.
- [ ] `bash test/run-tests.sh` passes.

### Tech Stack

Bash, curl, jq.

## 3. test(extend): testnet job that extends a freshly deployed contract

- Complexity: medium
- Type: test

### Summary

The scheduled CI job runs `check` on testnet. Add a job that generates a throwaway Friendbot-funded key, deploys the fixture contract from `rootkeep-cli`, then runs the `extend` action with `dry-run: "false"` and verifies the result with `check`.

Affected files: `.github/workflows/ci.yml`, new `scripts/testnet-setup.mjs`.

### Acceptance Criteria

- [ ] The key is created in the job, masked and never stored.
- [ ] The job runs on `schedule` and `workflow_dispatch`.
- [ ] A passing run is linked in the pull request.

### Tech Stack

GitHub Actions, Node.js, `@stellar/stellar-sdk`.

## 4. ci: reuse the CLI build between check and extend

- Complexity: medium
- Type: ci

### Summary

With the default source install, each action clones and builds the CLI. Cache the build by resolved commit SHA so a job that runs both actions builds once.

Affected files: `check/action.yml`, `extend/action.yml`, `scripts/install-cli.sh`, `test/run-tests.sh`.

### Acceptance Criteria

- [ ] The cache key contains the resolved commit SHA, never a branch name.
- [ ] The second action in a job logs a cache hit.
- [ ] `bash test/run-tests.sh` passes.

### Tech Stack

GitHub Actions (`actions/cache`), Bash.

## 5. feat(check): render the job summary as a table

- Complexity: trivial
- Type: feature

### Summary

The job summary shows the raw JSON report. Render it with `jq` as a Markdown table (contract, entry, remaining days, status).

Affected files: `scripts/run.sh`, `test/run-tests.sh`.

### Acceptance Criteria

- [ ] Missing entries show `-` for remaining time.
- [ ] A test asserts the summary file content.
- [ ] `bash test/run-tests.sh` passes.

### Tech Stack

Bash, jq.

## 6. ci: lint workflows and examples with actionlint

- Complexity: trivial
- Type: ci

### Summary

Workflow and example files are checked by YAML parsing only. Add a version-pinned actionlint step for `.github/workflows` and `examples/*.yml`.

Affected files: `.github/workflows/ci.yml`.

### Acceptance Criteria

- [ ] The actionlint version is pinned and its download is checksum-verified.
- [ ] CI passes with the new step.

### Tech Stack

GitHub Actions, actionlint.
