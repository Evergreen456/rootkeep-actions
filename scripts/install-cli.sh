#!/usr/bin/env bash
# Builds the Rootkeep CLI from source at INPUT_CLI_REF and writes `path=` to GITHUB_OUTPUT.
# Does nothing when INPUT_CLI_VERSION selects an npm release instead.
set -euo pipefail
# The signing key is only needed by the extend run, never while installing.
unset ROOTKEEP_SECRET

if [ -n "${INPUT_CLI_VERSION:-}" ]; then exit 0; fi

ref="${INPUT_CLI_REF:-main}"
case "$ref" in
  -* | *[!A-Za-z0-9._/-]*) echo "::error::invalid cli-ref" >&2; exit 2 ;;
esac

dir="$(mktemp -d "${RUNNER_TEMP:-/tmp}/rootkeep-cli.XXXXXX")"
git init -q "$dir"
git -C "$dir" fetch -q --depth 1 https://github.com/Evergreen456/rootkeep-cli.git "$ref"
git -C "$dir" checkout -q FETCH_HEAD
(cd "$dir" && npm ci --ignore-scripts --no-audit --no-fund && npm run build)
echo "path=$dir/dist/cli.js" >>"$GITHUB_OUTPUT"
