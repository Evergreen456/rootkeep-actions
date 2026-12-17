# Rootkeep Actions

Scheduled GitHub Actions that warn before Soroban contract storage is archived and extend its time-to-live (TTL). They wrap the [Rootkeep CLI](https://github.com/Evergreen456/rootkeep-cli).

## Why it matters for Stellar

Soroban entries (instance, Wasm code, persistent and temporary data) expire. Archived persistent data costs a restore fee and breaks user flows; expired temporary data is gone. A daily workflow catches this without running any service. Bring your own RPC URL and signing secret; nothing is hosted for you.

## How it gets the CLI

By default each action clones [rootkeep-cli](https://github.com/Evergreen456/rootkeep-cli) at `cli-ref`, runs `npm ci --ignore-scripts` from its lockfile and builds it on the runner. The install step runs without `ROOTKEEP_SECRET`. Set `cli-ref` to a commit SHA to pin what runs next to your key. `cli-version` selects an npm release of `rootkeep` instead (no release is published yet).

## Use

```yaml
- uses: Evergreen456/rootkeep-actions/check@main # pin to a commit SHA
  with: { config: rootkeep.yaml, fail-on: expired }
```

No release tag exists yet, so reference a commit SHA (or `main`).

## 5-minute quick start (testnet)

1. Add `rootkeep.yaml` to your repository (see [examples/rootkeep.yaml](examples/rootkeep.yaml)).
2. Copy [examples/testnet-workflow.yml](examples/testnet-workflow.yml) to `.github/workflows/rootkeep.yml`.
3. For extension, add a repository secret `ROOTKEEP_SECRET` (dedicated low-balance testnet key) and set the variable `ROOTKEEP_AUTO_EXTEND=true`.
4. Leave `dry-run: "true"` until the estimated fees look right, set `max-fee` a little above them, then set `dry-run` to `"false"`. The default cap of `100000` stroops (0.01 XLM) is deliberately low.

## `check`

| Input | Default | Meaning |
|---|---|---|
| `config` | | path to `rootkeep.yaml` |
| `contract` | | limit to one `C...` contract |
| `rpc-url` | | Stellar RPC URL (overrides config) |
| `warn-days` | config `warnDays`, else `30` | warn threshold; overrides the config when set |
| `fail-on` | `warn` | `warn`, `expired` or `never` |
| `cli-ref` | `main` | rootkeep-cli branch, tag or commit SHA to build |
| `cli-version` | | npm release to use instead of a source build |

Outputs: `exit-code` (`0` ok, `1` warn, `2` expired, archived/missing or error) and `report-path` (the JSON report file). The JSON report is added to the job summary.

## `extend`

| Input | Default | Meaning |
|---|---|---|
| `config`, `contract`, `rpc-url` | | as above |
| `to-days` | | target lifetime; default is `targetDays` from the config, else 180 |
| `max-fee` | `100000` | per-transaction simulated fee cap in stroops |
| `dry-run` | `true` | set `"false"` to submit |
| `cli-ref` | `main` | rootkeep-cli branch, tag or commit SHA to build |
| `cli-version` | | npm release to use instead of a source build |

The signing key is read only from the `ROOTKEEP_SECRET` environment variable. There is no input for it.

## Compatibility

`ubuntu-latest` runners (bash, Node 24 through `actions/setup-node@v4`). Protocol and SDK compatibility follow the CLI.

## Verification

| What | How |
|---|---|
| Argument mapping, `fail-on` policy, secret handling, install step | `bash test/run-tests.sh` with stubbed `npx`, `git` and `npm` |
| `check` through `scripts/run.sh` against testnet | run locally with a CLI built from source (native XLM asset contract) |
| Composite actions on GitHub-hosted runners | the `testnet` CI job (scheduled or manual); not yet run |
| `extend` against testnet | covered by the end-to-end script in rootkeep-cli, not through this action |

## Current limitations

No `restore` action, GitHub issue creation or webhook alerts yet; see [docs/wave-issues.md](docs/wave-issues.md). Linux runners are the supported target.

## Development

```sh
bash test/run-tests.sh
```

Full documentation lives in [rootkeep-cli/docs](https://github.com/Evergreen456/rootkeep-cli/tree/main/docs).

## Security, contributing, license

[SECURITY.md](SECURITY.md), [CONTRIBUTING.md](CONTRIBUTING.md). Apache-2.0.

## Maintainer

[@Evergreen456](https://github.com/Evergreen456)

## Contributors

[![Contributors](https://contrib.rocks/image?repo=Evergreen456/rootkeep-actions)](https://github.com/Evergreen456/rootkeep-actions/graphs/contributors)
