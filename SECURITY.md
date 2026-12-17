# Security policy

Report vulnerabilities privately through GitHub Security Advisories on this repository, not in public issues.

## Guidance for users

- Store the signing key as an encrypted secret named `ROOTKEEP_SECRET`. Use a dedicated key with a small balance.
- Keep `dry-run` on until you have reviewed the estimated fees, and always set `max-fee`.
- Do not run `extend` from `pull_request` workflows of forks.
- Pin this action and the `cli-ref` input (or `cli-version`) to commit SHAs or exact versions in production.
