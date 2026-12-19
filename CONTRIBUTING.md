# Contributing

All contributions are welcome, including those created or assisted by artificial intelligence (AI).

**The use of AI is explicitly permitted**, without any requirement to disclose its use.

All changes must be appropriately tested and verified before submission, regardless of whether they were produced manually or with AI assistance.

Contributors are responsible for ensuring that their changes work as intended and do not introduce regressions.

## Plan the change

Read [AGENTS.md](AGENTS.md), [README.md](README.md),
[docs/BUILDING.md](docs/BUILDING.md), [docs/UPDATE.md](docs/UPDATE.md),
[docs/GITHUB-SECURITY.md](docs/GITHUB-SECURITY.md), and
[docs/agent-knowledge-validation.md](docs/agent-knowledge-validation.md).
Load the narrowest relevant skill under `.agents/skills/*/SKILL.md` before
working on a port or repository security configuration.

Use `./fetch-ports.ksh --list` as the authoritative inventory. Ports use
`category/port` paths, with nested `category/group/port` subports where
appropriate; distinguish directory subports from `MULTI_PACKAGES` ports. Do
not rely on a hard-coded port list.

For an update, follow the integral procedure in
`.agents/skills/openbsd-port-update/SKILL.md` and
[docs/UPDATE.md](docs/UPDATE.md): review local, upstream, and official-port
sources; keep or retire patches with a recorded reason; bump version carriers
only after source review; and regenerate dependency metadata with the matching
OpenBSD module. Every patch must target one file, have a relative `Index:`
header and a rationale wrapped to 72 columns, and apply with zero fuzz. Check
patch style with
`.agents/skills/openbsd-port-patches/scripts/check-patch-style.ksh`.

Do not hand-edit generated `distinfo`, `pkg/PLIST*`, `crates.inc`,
`modules.inc`, or `cabal.inc` files. Regenerate them in a matching OpenBSD
tree or record them as deferred with the required validation. Keep unrelated
ports and overlay files unchanged.

## Report security issues

Do not open public issues, pull requests, or discussions for security
vulnerabilities. Follow [.github/SECURITY.md](.github/SECURITY.md) and use
[GitHub Private Vulnerability Reporting](https://github.com/daviduhden/wip-openbsd-ports/security/advisories/new)
as the preferred private channel. Ordinary bugs and feature requests remain
welcome through public GitHub issues.

## Validate changes

Static preflight is available with:

```sh
perl tools/port-preflight.pl --official-tree /path/to/ports category/port
```

Use `ksh fetch-ports.ksh --copy-only` only with a matching OpenBSD ports tree
and review destination permissions before copying. Patch regeneration and
`make update-patches` require a matching tree; review the generated patches
and verify the complete series against a pristine extraction with zero fuzz.
Run `prove -v tools/t/perl-tools.t` after changing Perl tools, and
`actionlint`/`yamllint` after workflow or tracked YAML changes.

Real `make fetch`, `checksum`, `extract`, `patch`, `configure`, `build`,
`fake`, `port-lib-depends-check`, `package`, and test runs require a matching
OpenBSD environment with a separate package environment. Report only checks
that actually ran; do not use `bulk-build.pl` or `gen-manifests-and-test.pl` as
a substitute for reviewing a change. If a matching environment is unavailable,
report static validation and the outstanding native checks.

Every change requires reviewing and updating the applicable `AGENTS.md` or
`.agents/skills/*/SKILL.md` knowledge. Run:

```sh
perl scripts/validate-agent-knowledge.pl --scope worktree
```

Keep local Markdown links and referenced paths valid, review
`git diff --check`, and report the **Agent & Skills Synchronization** result
in your final summary.

## Commits, artifacts, and conduct

Commit only files needed for the task, with an imperative subject usually
prefixed by `category/port:` for port-specific changes. Do not commit
`audit/`, `logs/`, work directories, packages, or downloaded distfiles. Use
US English for documentation, comments, and user-facing output, preserve
unrelated local changes, and do not add AI author/co-author attribution.
Follow [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md), keep the agent knowledge
validation workflow manual-only, keep security workflows on their documented
minimal triggers, and pin external actions to immutable commit SHAs. Validate
changed YAML with `yamllint --strict .github` and `actionlint
.github/workflows/*.yml`.
