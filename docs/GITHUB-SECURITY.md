# GitHub Security Configuration

This document records the repository's GitHub security configuration, the
maintainer procedures around it, and the administrative actions that must be
performed in GitHub settings rather than in Git.

The repository is a public OpenBSD ports overlay maintained by a single
repository owner. It contains OpenBSD port recipes, upstream patches, Perl
repository tools, shell/Korn shell helpers, tests, and documentation. It does
not build or publish release artifacts.

## Local configuration

| Path | Purpose |
| --- | --- |
| `.github/SECURITY.md` | Security policy and private reporting instructions |
| `.github/VULNERABILITY_REPORT.yml` | Custom GitHub Private Vulnerability Reporting form |
| `.github/ISSUE_TEMPLATE/config.yml` | Routes security reports to the private channel while keeping ordinary issues available |
| `.github/dependabot.yml` | Dependabot version updates for GitHub Actions |
| `.github/workflows/dependency-review.yml` | Pull request dependency review |
| `.github/workflows/static-analysis.yml` | Repository checks and ShellCheck SARIF upload |
| `.github/workflows/agent-knowledge-validation.yml` | Manually dispatched agent knowledge validator |
| `.github/workflows/port-metadata.yml` | Manual native metadata checks and optional single-port generation |
| `.yamllint` | Tracked YAML style configuration used by local and CI checks |
| `.gitignore` | Ignores local work trees and local credential material |

The agent knowledge validation workflow remains manually dispatched. The
security workflows run only on pull requests targeting `main`, pushes to
`main`, or manual dispatch as documented in their workflow files.

## Remote state verified on 2026-12-19

The following state was observed with read-only GitHub CLI queries and was not
modified by the repository update:

- Repository: `daviduhden/wip-openbsd-ports`, public, default branch `main`.
- Private vulnerability reporting: enabled.
- Security policy: not yet published because the policy file is not on `main`.
- Dependabot alerts: enabled, with eight open alerts for packages in
  `devel/py-litellm/files/Cargo.lock`.
- Dependabot security updates: enabled.
- Dependabot version updates: not configured before this change; the
  `github-actions` configuration is now tracked locally and takes effect when
  merged to `main`.
- Dependency graph: enabled. GitHub exported an SPDX SBOM with 590 packages
  from the two checked-in Cargo lockfiles.
- Code scanning default setup: configured for the `actions` language with the
  default query suite and weekly schedule.
- Secret scanning and push protection: enabled. Non-provider patterns and
  validity checks are disabled.
- GitHub Actions: enabled, default workflow permissions are `read`, workflows
  cannot approve pull requests, all actions are allowed, SHA pinning is not
  remotely enforced, and fork pull requests from first-time contributors
  require approval.
- Branch protection and rulesets: none.
- Environments: none.
- Repository license: none declared. Do not enable dependency license
  policies until the project establishes a license policy.

## Vulnerability reporting and advisories

GitHub Private Vulnerability Reporting is the preferred channel. Reporters use
[the private report form](https://github.com/daviduhden/wip-openbsd-ports/security/advisories/new)
or the **Report a vulnerability** button on the repository's advisories page.
The custom form asks for the affected component, summary, technical details,
proof of concept, impact, and optional fix.

Maintainer workflow for a private report:

1. Triage the report in the private advisory. Do not move vulnerability
   details into public issues, pull requests, commit messages, logs, or
   documentation before coordinated disclosure.
2. Create or update a draft repository security advisory, confirm affected and
   fixed revisions, and collaborate with the reporter privately.
3. If a fix needs code changes, prepare them on a temporary private fork using
   the advisory workflow. Validate port changes on a matching OpenBSD host and
   keep generated metadata handling consistent with `docs/UPDATE.md`.
4. Request a CVE identifier through the GitHub advisory interface only when
   appropriate and authorized. Requesting an identifier does not publish the
   advisory. Never publish an advisory or request a CVE without explicit
   maintainer authorization.
5. Publish the advisory with accurate affected and fixed versions or commit
   references after the fix is available or the mitigation is documented. Use
   the advisory URL and commit history consistently; this repository has no
   release changelog or version tags.
6. Credit the reporter if they requested it and preserve any coordinated
   disclosure timing agreed with them.

If a report concerns upstream software packaged by a port, coordinate with the
upstream project or OpenBSD as appropriate while keeping any overlay-specific
problem private here.

## Dependabot and dependency management

Dependabot features are distinct:

- **Dependabot alerts** notify about vulnerable dependencies discovered by the
  dependency graph. They are a repository setting, not a `dependabot.yml`
  feature.
- **Dependabot security updates** create pull requests for vulnerable
  dependencies. They are enabled in repository settings.
- **Dependabot version updates** follow the `updates` entries in
  `.github/dependabot.yml`.

The configuration enables monthly `github-actions` version updates for `/` only.
Updates are grouped into one pull request for version updates and one for
security updates, with a limit of three open pull requests and `ci` commit
prefixes. The repository has no dependency-specific labels, so no `labels`
entry is configured; add existing labels only after creating them in GitHub.

Do not add a Cargo entry for `devel/py-litellm/files/Cargo.lock` or
`textproc/py-tiktoken/files/Cargo.lock`. Those lockfiles are copied into port
builds and their versions must stay synchronized with `crates.inc` and
`distinfo`, which can only be regenerated with the OpenBSD ports module. A
Dependabot pull request that edits only the lockfile would leave the port
metadata inconsistent. Track their open alerts through normal port updates and
native regeneration instead. Do not add `ignore` entries that hide security
updates.

## Dependency graph, SBOM, and supply chain features

GitHub detects the two checked-in `Cargo.lock` files and parses GitHub Actions
workflow dependencies. OpenBSD port dependencies declared in `Makefile`
variables, generated `crates.inc`, `modules.inc`, and `cabal.inc` files, and
upstream patches are not supported by the GitHub dependency graph or
Dependabot. Do not create artificial manifests or misleading dependency
submissions to fill that gap. Port dependency review remains part of the
OpenBSD ports update procedure and `tools/port-preflight.pl`.

GitHub provides an SPDX SBOM export through the dependency graph API when
needed:

```sh
gh api repos/daviduhden/wip-openbsd-ports/dependency-graph/sbom
```

No SBOM is committed because it would become stale and does not describe
OpenBSD port dependencies. Artifact attestations, SLSA build provenance, and
SBOM attestations are not configured because this repository publishes no
built artifacts. Revisit them if reproducible release artifacts are introduced.
OIDC is not used because no workflow authenticates to a cloud provider.
OpenSSF Scorecard is not added: it would add a third-party action and
telemetry or code-scanning noise while many checks depend on administrative
settings and the repository has no release artifacts.

## Dependency review

`.github/workflows/dependency-review.yml` runs on pull requests targeting
`main` with `contents: read`, no write permissions, a timeout, and concurrency
cancellation. It fails review findings at `high` or `critical` severity,
leaves license checks disabled because the repository has no license policy,
and does not post comments to pull requests. It reviews only ecosystems
supported by the dependency graph; changes to OpenBSD port Makefiles and
generated includes are outside its coverage.

The check is not a required status check until a repository ruleset requires
it after the workflow has run successfully on the default branch.

## Code scanning and static analysis

CodeQL default setup is already configured for GitHub Actions workflows.
Default setup automatically scans `actions` on pushes to the default branch,
pull requests from this repository, and a weekly schedule. Do not add a
`.github/workflows/codeql.yml` or `github/codeql-action/analyze` workflow while
default setup is enabled. To move to advanced setup, disable default setup
first and then add a reviewed workflow. CodeQL does not support Perl or shell
scripts, so no CodeQL language matrix is configured for them.

`.github/workflows/static-analysis.yml` provides complementary checks:

- `yamllint --strict .github` validates tracked YAML syntax and style.
- `perl -c` checks first-party Perl script syntax, followed by the existing
  validator and tool test suites.
- `actionlint` validates GitHub Actions workflows. Its release archive is
  pinned to version 1.7.12 and verified by SHA-256 before use.
- ShellCheck analyzes tracked `.sh` and `.ksh` files, extensionless sh and
  ksh launchers under `files/` and `pkg/*.rc` services. The read-only
  [list of service variables](../tools/shellcheck/etc/rc.d/rc.subr)
  documents inputs consumed by [rc.subr(8)](https://man.openbsd.org/rc.subr)
  for the Linux runner. It is never executed or packaged.
- Incomplete inventories, tool failures and inconsistent JSON stop the
  upload. ShellCheck status 1 keeps the diagnostics for conversion. The
  SHA-256-verified `shellcheck-sarif` 0.8.0 converter must preserve every
  rule ID, file, line and column. The workflow removes unsupported `fixes`
  entries and sets the SARIF schema URI. It waits for GitHub to process
  category `shellcheck` before failing on findings. Fork pull requests
  retain the finding gate without uploading SARIF.

ShellCheck and actionlint are maintained linters, not specialized security
analyzers. Perl has no maintained, reliable SARIF-producing security analyzer
suitable for this repository, so Perl coverage remains syntax checking and the
existing regression tests.

## Secret scanning and push protection

Secret scanning and push protection are enabled. The repository audit found no
tracked credential-like values, private keys, or environment files. The
`.gitignore` file excludes common local credential artifacts, but ignored files
must never be force-added. If a secret is discovered, rotate it immediately,
report its location without reproducing its value, and do not rewrite Git
history or dismiss alerts as a substitute for revocation.

Non-provider patterns and validity checks are currently disabled. They can be
enabled in repository settings if the account plan supports them. Custom
patterns are not needed for this repository and require GitHub Secret
Protection plan support where applicable.

## GitHub Actions hardening

OpenBSD port metadata runs only by manual dispatch on `main`. It verifies
the matching release archive with `signify` before applying the overlay.
The default `check` job returns no files. Both this check and the optional
[single-port job](UPDATE.md#manual-metadata-candidates) use a separate
unprivileged guest account and disable workspace synchronization and
caching. Send only the selected inputs over the action's local SSH alias.
Keep credentials, repository history and release products out of the VM.
Neither job builds packages or updates the checkout. The Swival candidate
uses the release Python package to check the patched request handler in
memory. Its temporary token exists only inside the isolated interpreter.
The check starts no service and imports neither the CLI nor a real session.

Anyone with repository read access can download workflow artifacts. Retain
only approved public metadata for one day. Enforce the file list and the
256 KiB per-file limit on the runner before uploading. Never consume a
candidate automatically or pass it to a privileged workflow.

All workflows use explicit minimal permissions, `persist-credentials: false`,
timeouts, and concurrency controls. They do not use `pull_request_target`,
untrusted expression interpolation in `run` scripts, repository secrets, or
cache/artifact sharing between untrusted jobs. External actions are pinned to
full-length commit SHAs with the reviewed release in a trailing comment.

| Action | Reviewed release | Commit SHA |
| --- | --- | --- |
| `actions/checkout` | `v7.0.1` | `3d3c42e5aac5ba805825da76410c181273ba90b1` |
| `actions/dependency-review-action` | `v5.0.1` | `bbc44d14a204704ccc493733616cd1e93a0321ec` |
| `github/codeql-action/upload-sarif` | `v4.39.7` | `536ab0cf61cdc964bbc218ac93b5274e7c297b2c` |
| `vmactions/openbsd-vm` | `v1.5.0` | `e134fcc94e49365caeaf8934e490b79381d4b1b4` |
| `actions/upload-artifact` | `v7.0.2` | `cf430e030ddbb5b0abf93d22962f4752f3646cd9` |

The pin for `actions/cache` (`v6.1.0`, commit
`55cc8345863c7cc4c66a329aec7e433d2d1c52a9`) is retained
for future workflows. Dependabot GitHub Actions version updates keep the
tracked workflow pins and comments current; review generated pull requests
before merging. GitHub notes that Dependabot alerts for actions do not cover
SHA-pinned references, so review workflow action advisories and Dependabot
version pull requests together.

## Administrative actions and verification

The commands below were not executed as part of this repository update. Run
them deliberately after reviewing the repository and plan capabilities.

Verify the current state read-only:

```sh
gh api repos/daviduhden/wip-openbsd-ports/private-vulnerability-reporting
gh api repos/daviduhden/wip-openbsd-ports/actions/permissions
gh api repos/daviduhden/wip-openbsd-ports/actions/permissions/workflow
gh api repos/daviduhden/wip-openbsd-ports/code-scanning/default-setup
gh api repos/daviduhden/wip-openbsd-ports/branches/main/protection
gh api repos/daviduhden/wip-openbsd-ports/rulesets
```

Enable non-provider secret patterns and validity checks where available:

```sh
gh api --method PATCH repos/daviduhden/wip-openbsd-ports --input - <<'JSON'
{
  "security_and_analysis": {
    "secret_scanning_non_provider_patterns": {"status": "enabled"},
    "secret_scanning_validity_checks": {"status": "enabled"}
  }
}
JSON
```

Restrict GitHub Actions to GitHub-owned actions and require SHA pinning:

```sh
gh api --method PUT repos/daviduhden/wip-openbsd-ports/actions/permissions \
  -F enabled=true -f allowed_actions=selected -F sha_pinning_required=true
gh api --method PUT \
  repos/daviduhden/wip-openbsd-ports/actions/permissions/selected-actions \
  --input - <<'JSON'
{
  "github_owned_allowed": true,
  "verified_allowed": false,
  "patterns_allowed": []
}
JSON
```

Protect the default branch from deletion and force pushes while still allowing
the sole maintainer to push ordinary commits. This ruleset does not require
pull requests or status checks, so it does not block direct maintenance:

```sh
gh api --method POST repos/daviduhden/wip-openbsd-ports/rulesets --input - <<'JSON'
{
  "name": "Protect default branch",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": {
      "include": ["~DEFAULT_BRANCH"],
      "exclude": []
    }
  },
  "rules": [
    {"type": "deletion"},
    {"type": "non_fast_forward"}
  ]
}
JSON
```

If release tags are introduced, add a tag ruleset with the same deletion and
non-fast-forward rules for `refs/tags/v*`. If pull request rules or required
status checks are added later, configure a repository-admin bypass first so
the maintainer can continue normal maintenance and emergency fixes. Candidate
status checks after successful workflow runs are `Dependency Review`,
`Repository Checks`, and `ShellCheck`.

If a future change needs advanced CodeQL setup:

```sh
gh api --method PATCH \
  repos/daviduhden/wip-openbsd-ports/code-scanning/default-setup \
  -f state=not-configured
```

Then add and validate the advanced workflow. Do not run this while default
setup remains enabled.

## Validation

Local validation of these files uses:

```sh
yamllint --strict .github
actionlint .github/workflows/*.yml
zizmor --no-progress .github/workflows .github/dependabot.yml
shellcheck -s sh <shell files>
shellcheck -s ksh <ksh files>
shellcheck -s ksh -P tools/shellcheck tools/shellcheck/etc/rc.d/rc.subr <service files>
perl -c <perl files>
prove -v tests/agent_knowledge_validator
prove -v tools/t
perl scripts/validate-agent-knowledge.pl --scope worktree
git diff --check
```

These are static checks. Remote workflow execution, SARIF upload, Dependabot
version update behavior, private reporting and advisory publishing, secret
scanning settings, and ruleset enforcement require changes to be pushed or
enabled on GitHub and cannot be confirmed from a local checkout.
