---
name: github-repository-security
description: Audit and maintain GitHub repository security settings, security policies, vulnerability reporting, Dependabot, dependency review, code scanning, secret scanning, and workflow hardening.
---

# GitHub repository security

Use this skill when changing `.github/` security policy, vulnerability
reporting forms, Dependabot configuration, dependency review, code scanning or
SARIF integration, secret-scanning hygiene, Actions hardening, or repository
protection guidance. Also use it when documenting administrative GitHub
settings. This skill does not authorize remote repository changes, publishing
security advisories, requesting CVEs, committing, or pushing without explicit
authorization.

## Prerequisites

Read [AGENTS.md](../../../AGENTS.md), [.github/SECURITY.md](../../../.github/SECURITY.md),
[CONTRIBUTING.md](../../../CONTRIBUTING.md), and
[docs/GITHUB-SECURITY.md](../../../docs/GITHUB-SECURITY.md). Inspect the existing
workflow files, `.github/` templates, repository ownership, tracked
manifests, and `git status`. Use read-only GitHub CLI queries to establish the
current remote state when access is available; never assume that a local file
enables a remote setting. Verify action releases and immutable commit SHAs
from the official upstream repository before editing pins. Preserve
unrelated work and keep documentation, comments, and commit messages in US
English.

## Procedure

1. Inventory the repository before editing. Distinguish repository-owned
   code and tooling from upstream port content and patches. Identify real
   dependency manifests, lockfiles, package managers, workflows, existing
   security policy or templates, release/artifact publication, and the
   existing agent knowledge files. Do not treat upstream files inside port
   `files/` directories or ignored audit trees as repository-owned source.
2. Confirm current GitHub state when authorized and available. Query
   private vulnerability reporting, security policy publication, Dependabot
   alerts and security updates, dependency graph/SBOM, code scanning setup,
   secret scanning and push protection, Actions permissions, branch
   protection, rulesets, environments, and open PRs. Record the date and
   distinguish verified remote state from local configuration and pending
   changes.
3. Maintain the security policy and private reporting path. Keep
   `.github/SECURITY.md` aligned with actual support and release practices;
   do not invent email addresses, supported versions, response deadlines,
   bounties, or guarantees. Link to GitHub Private Vulnerability Reporting
   using the real owner/repo. Keep the custom `.github/VULNERABILITY_REPORT.yml`
   form and `.github/ISSUE_TEMPLATE/config.yml` security contact link
   consistent with the policy, while preserving ordinary public issue
   reporting. Never publish advisories or request CVEs without explicit
   authorization.
4. Configure Dependabot using only ecosystems with real supported manifests
   or lockfiles. Distinguish alerts, security updates, and version updates.
   Use reasonable frequencies, open pull request limits, grouped updates, and
   existing labels; omit labels when the repository has none. Do not hide
   security updates with `ignore`. Do not add Cargo version updates for port
   lockfiles whose accompanying generated metadata can only be refreshed by
   the OpenBSD ports module unless the task explicitly coordinates native
   regeneration.
5. Review dependency graph coverage. Confirm which manifests and lockfiles
   GitHub can parse and which OpenBSD ports dependencies remain invisible.
   Do not create artificial manifests, incomplete dependency submissions, or
   stale committed SBOM files. Document how to export the GitHub SPDX SBOM
   and why Dependency Submission is not used when it cannot produce reliable
   supported-ecosystem data.
6. Add or review dependency review. Use a pull request workflow with minimal
   permissions, no PR comment writes unless required, and an explicit severity
   threshold. Do not enable license checks unless the repository has an
   established license policy. Remember that dependency review covers only
   dependency-graph-supported ecosystems and is not a required status check
   until a ruleset requires it.
7. Evaluate code scanning and static analysis. Query CodeQL default setup
   before adding an advanced workflow; never enable both for CodeQL. Use only
   officially supported CodeQL languages. For unsupported first-party
   languages, use maintained linters or compilers and integrate SARIF only
   when output is valid and diagnostics do not duplicate existing tools. Use
   independent SARIF categories, pin downloaded tools with reviewed SHA-256
   checksums, and do not present a linter as a specialized security analyzer.
   Third-party SARIF uploads coexist with CodeQL default setup, but CodeQL
   SARIF uploads are blocked while default setup is enabled.
8. Review secret scanning and push protection. Scan tracked files and paths
   for credential material without reproducing values, keep `.gitignore`
   defensive without hiding intentional fixtures, and avoid committing test
   secrets. Report suspected credentials with their location, recommend
   revocation and replacement, and never rewrite history or dismiss alerts.
   Recommend custom or non-provider patterns only when the repository has a
   concrete need and plan support.
9. Harden every workflow. Set explicit least-privilege `permissions`, avoid
   repository write access and secrets on untrusted pull request code, do not
   use `pull_request_target` without a reviewed necessity, use intermediate
   environment variables for untrusted expressions, set `persist-credentials:
   false`, add reasonable `timeout-minutes` and concurrency controls, and pin
   external actions to full-length commit SHAs from official stable releases
   with a trailing version comment compatible with Dependabot. Verify
   downloaded tool checksums and avoid unnecessary third-party actions or
   caches shared across trust boundaries.
10. Evaluate additional supply chain features against actual artifacts.
    Artifact attestations, SBOM attestations, and release provenance require
    meaningful built artifacts to verify; do not add them to a recipe-only
    repository. Prefer native GitHub features over external services,
    telemetry, paid dependencies, and score chasing such as unverified
    OpenSSF Scorecard adoption. Preserve existing checksum, signing, and
    publication mechanisms unless explicitly authorized to change them.
11. Document repository protection recommendations separately from local
    files. Consider single-maintainer operation: protect the default branch
    from deletion and force pushes without blocking ordinary direct pushes,
    and add bypass rules before requiring pull requests or status checks.
    Provide exact verification and administrative commands in
    `docs/GITHUB-SECURITY.md`, clearly marked as not executed, and never
    modify remote settings without explicit authorization.
12. Validate and report. Run `yamllint --strict .github`,
    `actionlint .github/workflows/*.yml`, `zizmor --no-progress
    .github/workflows`, ShellCheck on tracked shell files, `perl -c` and the
    existing test suites, SARIF schema validation when SARIF is generated,
    `perl scripts/validate-agent-knowledge.pl --scope worktree`, and
    `git diff --check`. Report local validation separately from remote
    behavior that remains unverified.

## Repository-specific guardrails

- Keep the agent knowledge validation workflow manually dispatched; the
  security workflows use the minimal pull request, default-branch push, or
  manual triggers documented in their files.
- Keep [metadata candidates](../../../docs/UPDATE.md#manual-metadata-candidates)
  manual on `main` and isolate each recipe. Disable workspace synchronization
  for generation. Recheck bounded, named text files on the runner before a
  one-day upload. Never forward secrets or import artifacts automatically.
  Keep Swival's in-memory request fixture in the unprivileged guest.
  Use an empty environment and isolated Python with no site packages.
- Keep `.github/dependabot.yml` limited to `github-actions` unless a real
  supported manifest and maintenance workflow are added.
- Keep dependency review license checking disabled while no repository
  license policy exists.
- Do not add a CodeQL advanced workflow while repository default setup is
  configured for `actions`.
- Pin downloaded workflow tools such as `actionlint` and `shellcheck-sarif`
  by version and SHA-256, and update the recorded checksums together with
  version changes.
- Keep separate nonempty inventories for sh, ksh and OpenBSD services.
  Pass [the rc.subr input](../../../tools/shellcheck/etc/rc.d/rc.subr) to
  ShellCheck with `-P tools/shellcheck`. Check new service variable names
  against [rc.subr(8)](https://man.openbsd.org/rc.subr) before adding them.
  Do not enable unrestricted sourcing or suppress unused variable checks.
- ShellCheck status 0 requires one empty JSON array and 1 requires findings.
  Abort on higher statuses or malformed output. Match SARIF rule IDs and
  locations against the input, wait for processing and fail the job on
  findings even when upload is skipped for a fork pull request.
- Treat OpenBSD ports metadata (`distinfo`, `crates.inc`, `modules.inc`,
  `cabal.inc`, and `pkg/PLIST*`) as native OpenBSD-generated material; do not
  hand-edit it to satisfy GitHub tooling.

## Acceptance and diagnosis

The expected result is a minimal configuration that matches actual repository
languages, ecosystems, publication practices, and maintainer capacity.
Partial or unsupported coverage is documented instead of simulated. Failures
such as missing permissions for SARIF uploads from fork pull requests, absent
license policy, or unsupported OpenBSD port ecosystems must be handled
explicitly and honestly. Static checks never prove that a remote GitHub
feature, workflow run, advisory, or ruleset is working.

## References

- [GitHub security documentation](https://docs.github.com/en/code-security)
- [Coordinated disclosure](https://docs.github.com/en/code-security/concepts/vulnerability-reporting-and-management/coordinated-disclosure)
- [Dependabot options reference](https://docs.github.com/en/code-security/dependabot/working-with-dependabot/dependabot-options-reference)
- [Dependency review](https://docs.github.com/en/code-security/concepts/supply-chain-security/dependency-review)
- [Code scanning and CodeQL](https://docs.github.com/en/code-security/concepts/code-scanning/codeql/codeql-code-scanning)
- [SARIF support for code scanning](https://docs.github.com/en/code-security/reference/code-scanning/sarif-files/sarif-support)
- [Secure use of GitHub Actions](https://docs.github.com/en/actions/reference/security/secure-use)
- Repository record: [docs/GITHUB-SECURITY.md](../../../docs/GITHUB-SECURITY.md)

## Maintenance & Continuous Learning

When this skill is used to change repository security configuration, review
the policy, templates, Dependabot file, workflows, administrative record, and
applicable `AGENTS.md` instructions together. Update pinned versions and
checksums from verified upstream releases, remove obsolete guidance, correct
commands that fail validation, and add reusable lessons without recording
one-off execution details. Revalidate all local references and run
`perl scripts/validate-agent-knowledge.pl --scope worktree` after editing
instructions. Include the synchronization result in the final report.
