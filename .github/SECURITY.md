# Security Policy

## Supported versions

This repository has no versioned releases or backport branches. Security
fixes to repository tooling, workflows, documentation, and port recipes are
applied on the `main` branch.

The individual OpenBSD ports in this overlay track selected upstream releases
and the official OpenBSD ports tree. They do not have an independent security
support window in this repository. Use the upstream project and the supported
OpenBSD release for long-term security maintenance of installed packages.

## Scope

This policy covers repository-owned material:

- Perl and Python tools, tests, and validation scripts under `scripts/`, `tools/`, and
  `tests/`.
- Shell and Korn shell helpers, including `fetch-ports.ksh` and port `files/`
  helpers.
- GitHub Actions workflows, Dependabot configuration, and repository
  configuration under `.github/`.
- Port recipes, patches, service scripts, and documentation in this overlay.

Vulnerabilities in upstream software packaged by a port should also be
reported to the upstream project following its security process. For issues
in OpenBSD itself or in the official ports tree, follow the
[OpenBSD security process](https://www.openbsd.org/security.html). Report a
problem here as well if it is caused by an overlay patch, recipe, or helper.

## Reporting a vulnerability

Use GitHub Private Vulnerability Reporting as the preferred private channel:

[Report a vulnerability privately](https://github.com/daviduhden/wip-openbsd-ports/security/advisories/new)

You can also open the repository's **Security** tab, select **Advisories**,
and choose **Report a vulnerability**. This creates a private draft advisory
that is visible only to the reporter and the repository maintainers.

Do not report security vulnerabilities through public issues, pull requests,
discussions, commit messages, or CI logs. If private reporting is unavailable,
open a minimal public issue asking for a private reporting channel without
including vulnerability details, affected versions, or reproduction steps.

## What to include

A useful report includes:

- The affected path, port, or workflow, and the affected commit or branch.
- A clear description of the vulnerability and the security impact.
- Prerequisites and a minimal reproduction or proof of concept.
- Whether the issue is already public or known upstream.
- Any suggested fix, mitigation, or relevant references.
- Whether you want credit in a published advisory.

Remove live credentials, private keys, tokens, personal data, and other
sensitive values from reports, screenshots, and logs. Use placeholders and
redacted examples instead. If a live credential was exposed, revoke or rotate
it immediately; deleting it from Git history does not make it safe.

## Coordinated disclosure

Reports are handled privately through GitHub Security Advisories. The
maintainer will review the report, confirm the affected scope, and coordinate
a fix and disclosure timing with the reporter where practical. This project is
maintained on a best-effort basis and does not guarantee a specific response
time, embargo period, or paid bounty.

Please do not publish vulnerability details publicly before a fix or
mitigation is available and disclosure has been coordinated. Published
security advisories are listed at:

- [Repository security advisories](https://github.com/daviduhden/wip-openbsd-ports/security/advisories)
- [GitHub Advisory Database](https://github.com/advisories)

## External dependencies

Port sources are downloaded from upstream locations and pinned by checksums in
each port's `distinfo`. Generated dependency metadata in `crates.inc`,
`modules.inc`, and `cabal.inc` is maintained through the OpenBSD ports
tooling, not edited by hand.

Vulnerabilities in an external dependency should be reported to its upstream
maintainer and tracked through the OpenBSD port update process. GitHub
Dependabot alerts are enabled for ecosystems discovered by GitHub's
dependency graph, including checked-in Cargo lockfiles; see
[docs/GITHUB-SECURITY.md](../docs/GITHUB-SECURITY.md) for how repository
security settings and maintainer procedures are managed.
