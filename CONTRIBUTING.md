# Contributing

1. Pick an issue (see `docs/wave-issues.md`).
2. Logic lives in `scripts/run.sh` and `scripts/install-cli.sh`; `*/action.yml` files only map inputs to `INPUT_*` variables.
3. Add cases to `test/run-tests.sh` (it stubs `npx`, `git` and `npm`, so no network is needed) and run `bash test/run-tests.sh`. Run `shellcheck` if you have it.
4. Use Conventional Commits and open a PR that says `Closes #<issue>`.

Never put secrets in inputs, logs or the repository.
