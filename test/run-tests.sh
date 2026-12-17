#!/usr/bin/env bash
# Tests scripts/run.sh with a stub `npx` that records its arguments and returns a chosen exit code.
set -uo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
cat >"$tmp/bin/npx" <<'STUB'
#!/usr/bin/env bash
echo "$@" >"$STUB_ARGS"
echo '{"schemaVersion":1}'
exit "${STUB_EXIT:-0}"
STUB
chmod +x "$tmp/bin/npx"
export PATH="$tmp/bin:$PATH" STUB_ARGS="$tmp/args"
fails=0
expect() { # name expected_code actual_code
  if [ "$2" != "$3" ]; then echo "FAIL $1: expected $2 got $3"; fails=$((fails + 1)); else echo "ok   $1"; fi
}
contains() { grep -q -- "$2" "$STUB_ARGS" && echo "ok   $1" || { echo "FAIL $1: args '$(cat "$STUB_ARGS")' lack '$2'"; fails=$((fails + 1)); }; }

run() { env INPUT_CLI_VERSION="${CLI_VERSION-0.1.0}" "$@" "$BASH" "$here/scripts/run.sh" "${CMD}" >/dev/null 2>&1; echo $?; }

CMD=check
expect "check passes through ok" 0 "$(run INPUT_CONFIG=e.yaml STUB_EXIT=0)"
contains "check args" "rootkeep@0.1.0 check --config e.yaml --format json"
expect "check fails on warn by default" 1 "$(run STUB_EXIT=1)"
expect "fail-on expired tolerates warn" 0 "$(run STUB_EXIT=1 INPUT_FAIL_ON=expired)"
expect "fail-on expired fails on 2" 2 "$(run STUB_EXIT=2 INPUT_FAIL_ON=expired)"
expect "fail-on never" 0 "$(run STUB_EXIT=2 INPUT_FAIL_ON=never)"
expect "rejects bad fail-on" 2 "$(run INPUT_FAIL_ON=bogus)"

CMD=extend
expect "extend requires secret" 2 "$(run INPUT_CONFIG=e.yaml)"
expect "extend dry run" 0 "$(run ROOTKEEP_SECRET=x INPUT_DRY_RUN=true INPUT_TO_DAYS=90 INPUT_MAX_FEE=5000)"
contains "extend args" "extend --to-days 90 --max-fee 5000 --dry-run"
expect "extend propagates failure" 2 "$(run ROOTKEEP_SECRET=x STUB_EXIT=2)"
grep -q "ROOTKEEP_SECRET\|=x" "$STUB_ARGS" && { echo "FAIL secret leaked to args"; fails=$((fails + 1)); } || echo "ok   secret not in args"

# Source build: run.sh executes the built CLI with node.
CMD=check
cat >"$tmp/cli.js" <<'STUB'
require("fs").writeFileSync(process.env.STUB_ARGS, process.argv.slice(2).join(" "));
process.exit(Number(process.env.STUB_EXIT || 0));
STUB
CLI_VERSION=""
expect "source build is run with node" 1 "$(run INPUT_CLI_PATH="$tmp/cli.js" STUB_EXIT=1)"
contains "source build args" "check --format json"
expect "no CLI configured" 2 "$(run INPUT_CONFIG=e.yaml)"

# install-cli.sh with stub git and npm.
cat >"$tmp/bin/git" <<'STUB'
#!/usr/bin/env bash
echo "git $*" >>"$STUB_LOG"
STUB
cat >"$tmp/bin/npm" <<'STUB'
#!/usr/bin/env bash
echo "npm $* secret=${ROOTKEEP_SECRET:-unset}" >>"$STUB_LOG"
STUB
chmod +x "$tmp/bin/git" "$tmp/bin/npm"
install() { : >"$tmp/log"; : >"$tmp/output"; env STUB_LOG="$tmp/log" GITHUB_OUTPUT="$tmp/output" RUNNER_TEMP="$tmp" "$@" "$BASH" "$here/scripts/install-cli.sh" >/dev/null 2>&1; echo $?; }
logged() { grep -q -- "$2" "$3" && echo "ok   $1" || { echo "FAIL $1: missing '$2'"; fails=$((fails + 1)); }; }
expect "install from ref" 0 "$(install INPUT_CLI_REF=v0.1.0 ROOTKEEP_SECRET=x)"
logged "fetches the requested ref" "rootkeep-cli.git v0.1.0" "$tmp/log"
logged "installs without scripts or secret" "ci --ignore-scripts --no-audit --no-fund secret=unset" "$tmp/log"
logged "writes the CLI path" "^path=.*/dist/cli.js$" "$tmp/output"
expect "rejects option-like ref" 2 "$(install INPUT_CLI_REF=--upload-pack=x)"
expect "npm release skips the source build" 0 "$(install INPUT_CLI_VERSION=0.1.0)"
expect "nothing installed for a release" "" "$(cat "$tmp/log")"

[ "$fails" -eq 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
