#!/usr/bin/env bash
# Runs the Rootkeep CLI for the check/extend actions. Inputs arrive as INPUT_* env vars.
# Usage: run.sh check|extend
set -euo pipefail

cmd="${1:?usage: run.sh check|extend}"
# The CLI is either a source build (INPUT_CLI_PATH, set by install-cli.sh) or an npm release.
if [ -n "${INPUT_CLI_VERSION:-}" ]; then
  cli=(npx --yes "rootkeep@${INPUT_CLI_VERSION}")
elif [ -n "${INPUT_CLI_PATH:-}" ]; then
  cli=(node "$INPUT_CLI_PATH")
else
  echo "::error::No Rootkeep CLI: set cli-version or INPUT_CLI_PATH." >&2
  exit 2
fi
args=("$cmd")

[ -n "${INPUT_CONFIG:-}" ] && args+=(--config "$INPUT_CONFIG")
[ -n "${INPUT_CONTRACT:-}" ] && args+=(--contract "$INPUT_CONTRACT")
[ -n "${INPUT_RPC_URL:-}" ] && args+=(--rpc-url "$INPUT_RPC_URL")

case "$cmd" in
  check)
    [ -n "${INPUT_WARN_DAYS:-}" ] && args+=(--warn-days "$INPUT_WARN_DAYS")
    args+=(--format json)
    ;;
  extend)
    [ -n "${INPUT_TO_DAYS:-}" ] && args+=(--to-days "$INPUT_TO_DAYS")
    [ -n "${INPUT_MAX_FEE:-}" ] && args+=(--max-fee "$INPUT_MAX_FEE")
    [ "${INPUT_DRY_RUN:-false}" = "true" ] && args+=(--dry-run)
    if [ -z "${ROOTKEEP_SECRET:-}" ]; then
      echo "::error::ROOTKEEP_SECRET is not set. Pass it via env from a repository secret." >&2
      exit 2
    fi
    ;;
  *) echo "unknown command: $cmd" >&2; exit 2 ;;
esac

out="$(mktemp)"
set +e
"${cli[@]}" "${args[@]}" >"$out"
code=$?
set -e
cat "$out"

if [ "$cmd" = "check" ]; then
  [ -n "${GITHUB_OUTPUT:-}" ] && {
    echo "exit-code=$code"
    echo "report-path=$out"
  } >>"$GITHUB_OUTPUT"
  if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    { echo "### Rootkeep TTL check"; echo '```json'; cat "$out"; echo '```'; } >>"$GITHUB_STEP_SUMMARY"
  fi
  # fail-on: warn (default) fails on exit 1 or 2, expired fails only on 2, never never fails.
  case "${INPUT_FAIL_ON:-warn}" in
    warn) exit "$code" ;;
    expired) [ "$code" -ge 2 ] && exit "$code" || exit 0 ;;
    never) exit 0 ;;
    *) echo "invalid fail-on: ${INPUT_FAIL_ON}" >&2; exit 2 ;;
  esac
fi
exit "$code"
