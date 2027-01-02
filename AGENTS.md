# AGENTS.md

This repository is a working overlay of OpenBSD ports maintained in Git. It is
not a complete ports tree: there is no root `Makefile`, no `infrastructure/`,
and no category `Makefile`. The authoritative inventory is:

```sh
./fetch-ports.ksh --list
```

Use that list instead of hard-coded counts. Ports live at `category/port`, with
`category/group/port` for a real subport group such as
`sysutils/uutils/awk`. Distinguish independent directory subports from one port
with `MULTI_PACKAGES` (`games/assaultcube`, `net/onionshare`). Never assume a
single build system or module: Python, Go, Cargo, Cabal, CMake, Meson,
autoconf, and custom make ports all exist here.

Read `docs/BUILDING.md` for setup and per-port workflows, `docs/UPDATE.md`
for version updates, and `docs/GITHUB-SECURITY.md` for GitHub security
configuration and maintainer administration. The specialized procedures are
in `.agents/skills/`:

| Skill | Use when |
| --- | --- |
| `openbsd-port-create` | Adding a port or subport that does not exist officially. |
| `openbsd-port-update` | Moving an existing port to a new upstream release or revision. |
| `openbsd-port-dependencies` | Changing dependencies or regenerating Cargo, Go, Cabal, or Python metadata. |
| `openbsd-port-patches` | Creating, rebasing, reviewing, or deleting patches. |
| `openbsd-port-validation` | Proving what was fetched, built, packaged, and actually tested. |
| `openbsd-port-packaging` | Editing `pkg/`, PLIST annotations, users, services, and installed files. |
| `openbsd-port-cvs` | Preparing CVS diffs or source archives for OpenBSD. |
| `openbsd-port-security` | Auditing crypto, sandboxing, privileges, or service exposure. |
| `openbsd-ports-sync` | Moving tested sources between this Git checkout and `/usr/ports`. |
| `github-repository-security` | Updating `.github/` security policy, reporting, Dependabot, scanning, or workflow hardening. |

## Mandatory integral update procedure

Every request to update a port, a group of ports, or the whole collection
must run the full procedure in
`.agents/skills/openbsd-port-update/SKILL.md`. Selecting a version is not an
update. The minimum policy is:

1. Read the authoritative inventory and record each port's current version,
   every version carrier, local patches, README and local behavior.
   Keep the source-identity and per-file disposition ledger required by the
   update skill; matching version strings do not establish matching inputs.
   Distinguish pristine archive contents from the module's assembled source
   layout. Locally extracted vendor files are separate inputs, not upstream
   additions between releases. When an earlier deferred pass left `distinfo`
   naming an older release, derive the selected archive from the Makefile's
   version, tag or commit, record a fresh digest and extraction root, and do
   not treat the stale `distinfo` name or hash as the selected input.
   For a repeated update, rebuild this baseline from the current checkout;
   follow the update skill's cache checks so recent fixes are not lost to an
   older patched work tree or release listing. Include pending changes and
   non-ignored untracked port files in that baseline.
2. Establish the newest stable upstream release from the project's own
   release source; do not infer it from a tag or a registry summary alone.
   `tools/detect-new-versions.pl` is only a discovery aid: verify manual,
   lookup-error, prerelease and capped entries individually and check
   official prerequisites outside this overlay. For a repeated collection
   update, refresh the official `-current` snapshot to an immutable commit
   and compare it with the previous snapshot before carrying forward earlier
   dispositions. A collection-wide
   latest-stable request supersedes an older local compatibility pin only
   when no maintained consumer bound or prerequisite blocks the update;
   record the blocker and retain the highest compatible release otherwise.
   When a port pins a commit, prefer a newly published stable tag and its
   manifest version. Check the matching port in official OpenBSD `-current`
   even when the local copy looks newer.
   Classify alpha, beta and release-candidate names against the project's
   documented release channel even when an API marks them as non-prereleases.
   Recheck earlier prerelease classifications; publishers can promote a tag.
   For SimpleX Chat and SimpleXMQ, classify published tags without `-beta`
   as stable regardless of GitHub's prerelease flag. When updating Chat,
   use its exact SimpleXMQ pin for both ports by default, following the
   update skill. An explicit independent standalone MQ selection leaves
   Chat's vendored source and patches at its own upstream pin. Use the
   exact source and dependency revisions for each replay, including when
   both ports declare the same Cabal version.
   Record a promotion separately from a source change, following the update
   skill's checks for tag identity and release status.
   If an earlier request explicitly selected a prerelease ahead of the
   stable channel, record that state and follow the update skill before
   changing the version or its coupled dependencies. Apply the same check
   to an explicitly selected development commit whose manifest version is
   ahead of the stable channel. A port that documents an upstream branch
   snapshot, such as `net/simplex-chat`, remains on that branch: advance its
   pinned commit to the reviewed branch tip and update the exact dependency
   pin from the new tip's own manifest (`cabal.project`), without downgrading
   to an older stable tag. Keep an independent `net/simplexmq` on its own
   highest stable tag and rebase its patches separately against that exact
   commit.
3. Compare upstream, official and local sources file by file, including
   `Makefile`, `patches/`, dependency subtrees and package `README`/`DESCR`.
   Integrate the official maintainer fixes that remain valid, and keep local
   behavior that upstream or official changes do not make obsolete. Record
   every adopted or declined official change with its reason. When the
   official `-current` port is newer than the local copy but older than the
   selected upstream release, use its corrections as reviewed input and
   continue to the selected upstream release; do not stop at the official
   version or replace the local directory with official files. For a repeated
   update, verify which comparisons the new official revision affects before
   carrying forward earlier decisions. When the refreshed official snapshot
   advances only unrelated paths, record the no-op comparison for the
   unaffected counterpart paths and carry forward their file dispositions;
   do not reopen or replace them. Check whether official fixes depend on
   a different archive layout before adopting them.
4. Resolve cross-port dependency bounds and check the official versions of
   prerequisites outside the overlay in the same snapshot before choosing a
   version. When a maintained port requires an older major (for example a capped
   `importlib-metadata`, `filelock`, `huggingface-hub`, `google-genai` or
   `websockets`), select the highest release inside that bound, keep the
   `PORTROACH` limit accurate, and document the excluded upstream release.
   Never break a sibling port by bumping past its declared requirement. When a
   sibling declares an exact pin, update that pin in the same change; prefer
   the packaged patch release unless the user requests upstream's exact pin.
   Follow the update skill's coupled-source selection and record deviations.
   Treat exact build-tool pins as version carriers in every file: keep a
   sibling `BUILD_DEPENDS` pin such as `devel/maturin=X` synchronized with
   the consumer's patched PEP 517 backend requirement and the sibling port
   version, and check both when either side changes. Mirror exact companion
   pins such as `net/py-boto3` with the official `net/py-botocore` version;
   when the official companion lags the newest release, retain the matching
   older release and record the excluded version and blocker.
5. Bump the version carriers only after the selected source and its
   compatibility changes have been reviewed. Remove `REVISION` for a new
   upstream version, bump it for packaging-only changes, and keep a customized
   overlay's `REVISION` above the official effective value. Preserve an
   explicit user-selected `REVISION = 0` or `EPOCH = 0` and record the
   package-name collision and ordering risk instead of overriding it. For an
   explicit collection-wide reset, set every inventoried port's `REVISION` and
   `EPOCH` to `0`, add missing declarations when requested, verify exactly one
   declaration of each per Makefile, and record the revision/epoch ordering
   risk in the handoff. Use nonzero `EPOCH` only when version ordering
   genuinely moves backwards.
6. Regenerate every retained patch in an integral update, even for unchanged
   releases, including dependency patches under `files/<dependency>/` against
   that dependency's exact extraction root. Use a pristine extraction of the
   selected source, `diff -u -p`, one target per `Index:` header and a
   rationale of at most 72 columns per line. Delete patches that upstream
   incorporated, that another retained change replaces, or that no longer
   apply. Verify the whole sorted series with zero fuzz against every selected
   archive, including patch releases, and record whether each regenerated
   patch was byte-identical or changed. A style check alone is not source
   regeneration.
   Preserve established smaller context widths and blank-context style; when
   upstream only shifted line numbers, update the affected hunk headers
   instead of rewriting otherwise unchanged patch bytes. The repository
   contains both empty-line and single-space blank-context conventions:
   detect the existing convention per patch and preserve it instead of
   applying one global normalization rule to a series. A patch may mix
   per-hunk context widths; do not expand a zero-context or shorter hunk to
   three-line context. Also avoid ending a patch with a newly exposed blank
   context line: either can add trailing whitespace or a blank line at EOF
   rejected by `git diff --check`. Do not normalize blank context or expand
   an established context width while regenerating; inspect each generated
   diff and run the complete sorted series against a pristine extraction
   with zero fuzz. When a local policy moves into a
   shared helper, replace the obsolete per-file patches with one patch on
   that helper. Account for byte-identical regenerated patches in the same
   evidence ledger as changed patches, following the update skill.
7. Review the port `Makefile` and installed `pkg/README` after each update:
   dependencies, `WANTLIB`, services, configuration, security notes and
   obsolete version statements must match the new source.
8. Reserve regeneration of `distinfo`, `pkg/PLIST*`, `crates.inc`,
   `modules.inc`, `cabal.inc` and other generated files for a matching
   OpenBSD host. When the request defers regeneration, preserve those files
   on every host, including when a newer official port already has matching
   generated files. Follow the update skill's deferred-metadata procedure.
   Name each stale file and the exact OpenBSD target that refreshes it in the
   handoff. Include the checks needed after regeneration to confirm that
   version-specific patches reached the selected dependencies.
   Record inherited metadata drift separately from changes introduced by
   this update, following the update skill's collection record.
   Treat checked-in port inputs such as `files/Cargo.lock` separately from
   reserved generated outputs: when upstream or a reviewed security update
   changes such an input, include the selected lock in the port diff and
   verify it against the patched build specification; when the selected
   upstream lockfile and patched manifests are unchanged, retain the reviewed
   lock instead of replacing it blindly. Never use it to replace native
   `crates.inc` or `distinfo` regeneration.
   Verify that the reserved files in the starting worktree are unchanged
   before delivering an update with native regeneration deferred.
   Record the order of native regeneration and validation when consumers
   depend on an updated port or an exact package version.
9. Continue through every inventoried port rather than stopping after the
   first update or an analysis pass. A port blocked by an official
   prerequisite or a maintained consumer bound stays in the report with the
   excluded upstream version, exact requirement and blocker, while independent
   ports proceed to completion in the same change. Report every inventoried
   port, including unchanged and blocked ones, with local, official and
   selected versions, patch dispositions, adopted and declined official
   changes with reasons, retained customizations, deferred files with exact
   OpenBSD regeneration targets, README review, and pending native checks.
   Include the immutable official snapshot revision and date, and separate
   static patch-style/replay evidence from configure, build, package and
   runtime evidence. Static inspection is not build, package or runtime
   evidence. Before removing scratch audit files, carry forward the source
   identities and verification results needed to reproduce pending work.

## Mandatory compatibility and sandbox review

Any change to source, patches, dependencies, service scripts, or build flags
must include a static OpenBSD compatibility review using
`.agents/skills/openbsd-port-security/SKILL.md`:

1. Map startup, configuration, key access, listeners, helpers, privilege
   changes, reload, and shutdown before changing a policy.
2. Check the cryptographic library actually linked and the target LibreSSL
   API surface; never disable validation or fake a version to compile.
3. Reject simultaneous `PROT_WRITE|PROT_EXEC`. Temporary RW-to-RX transitions
   do not require `USE_WXNEEDED`; reserve it for mappings that are genuinely
   writable and executable at the same time.
4. Replace Linux-only syscalls and procfs assumptions with a checked native
   path, not a stub that reports success.
5. Treat `pledge(2)` and `unveil(2)` as separate boundaries with separate
   inheritance rules. Verify the target kernel's fork/exec paths and concrete
   `execpromises`; a parent policy alone does not prove child confinement.
   Do not assume that unveil is always removed on exec: consult the
   target-specific inheritance procedure in the security skill.
6. Do not add the `exec` or `error` promises. Remove them from existing
   policies when an exec-free or separated design can preserve functionality.
   When it cannot, keep the limitation explicit instead of widening the
   policy. `proc` alone never grants execution.
7. Prefer privilege separation and pre-opened resources over granting a
   helper broader access to the same files, network, or credentials.
   Track descriptor ownership and pathname operations separately using the
   security skill's resource-ownership review.
8. Compare with current official ports before editing and preserve justified
   local behavior. Record obsolete local patches instead of copying official
   ones blindly.
9. Regenerate changed patches from pristine sources with `diff -u -p`, one
   target per patch, short comments, and `Index:`. Verify the whole series
   applies to a pristine extraction in a temporary directory.
10. Document the remaining risk, unsupported features, and the checks that
    still require a native OpenBSD host. Static review is not runtime proof.
11. Keep generic `pledge` bindings and custom policy-file parsers free of
    `exec`, `error`, embedded NUL and root-path rules. TLS verification and
    CA/client-identity/cipher failures must fail closed, including autodetect
    or legacy custom-CA fallbacks that might otherwise downgrade to plaintext
    or system roots. Use underscore patch suffixes and verify new-file patch
    headers before replaying the sorted series.
12. On OpenBSD 7.5+ with Go 1.27+, indirect `syscall.Syscall*` calls return
    `ENOSYS` except the platform ioctl/sysctl trampolines. Never call raw
    `SYS_PLEDGE` or `SYS_GETSOCKOPT` numbers from Go; use the libc-backed
    `golang.org/x/sys/unix` wrapper (or another verified libc trampoline)
    and confirm the module version is present in `modules.inc` and `distinfo`,
    recording verified hashes in `go.sum` (adding them by patch when absent)
    before adding a direct requirement.
13. Trace every TLS client that remains reachable after `unveil`, including
    optional resolver, report-webhook and validation paths, and mirror the
    client library's actual trust-store selection (`SSL_CERT_FILE`,
    `SSL_CERT_DIR`, `SYSTEM_CERTIFICATE_PATH` and existing default CA paths,
    with the upstream precedence) in the unveil set. Explicitly configured CA
    paths must be absolute and present or startup must fail closed; do not
    expose CA paths for an HTTP-only endpoint.
14. Require `HOME` and every writable unveil root to be a canonical directory
    owned by the invoking user and not group- or world-writable, and verify a
    newly created private temporary directory is the expected type, owned by
    the user and mode 0700 before unveiling it. Refuse root and `/`.

## Collection-wide static security audits

Use the security skill's collection-audit procedure before modifying source.
Inventory every port from `fetch-ports.ksh --list`, including independent
subports, and compare exact upstream inputs, official `-current` and local
customizations. Keep original, official-patched, local-patched, development,
review and final results in separate `mktemp -d` trees; only reviewed final
integration may write the checkout. Use specialized authors and independent
reviewers for every port, including ports needing no changes.

A static-only audit does not authorize configure, compilation, linking,
project execution, tests, `ktrace`/`kdump` of project binaries, or
installation. Treat tracing and runtime checks as deferred native work.
Preserve upstream versions and reserved generated files unless the task
explicitly changes that scope; do not edit `pkg/PLIST*`, `distinfo`, `*.inc`
or `CVS`, and report omissions with their exact OpenBSD regeneration
targets. Report proposed isolation as a design, not as an implemented
sandbox. New policies must never contain the exact promise tokens `exec` or
`error`, even through configurable strings, macros or `execpromises`;
investigate existing uses and document blocked architectures without
introducing an unrestricted execution broker. `prot_exec` is a distinct
promise for an explicitly reviewed RW-to-RX transition, such as Tor's
compiled HashX path; do not confuse it with `exec`, grant it without
source-level evidence, or use it to permit simultaneous W+X mappings.
The final Markdown report must cover every inventoried port, including
unchanged and blocked ones, using the matrix columns
`Port | LibreSSL | W^X | Syscalls | Sandbox | Parches` and an A–E finding
entry per port for compatibility, security/sandbox, patch disposition,
integration/deferred metadata and native validation. Record prior and final
`exec`/`error` status separately, the immutable official snapshot revision
and date, adopted and declined official changes with reasons, rank
unresolved risks, state the exact static checks run and name deferred
OpenBSD regeneration targets. Static patch-style and replay evidence are
separate from configure, build, package and runtime evidence. The security
skill owns the detailed lifecycle, dependency and review gates.

## Shell and Makefile hygiene

- Do not embed Perl or Python in shell scripts, rc.d scripts, Makefiles or
  configuration (`perl -e`, `python -c`, or heredoc code). Use native shell
  for simple logic and a standalone `files/*.sh` helper for complex logic.
- Keep port Makefiles declarative: variables, dependency and patch lists,
  targets, and short commands. Move loops, conditionals and multi-step
  transformations to a helper; keep version and patch data in the Makefile.
- Invoke build-only helpers as `sh ${FILESDIR}/name.sh` and pass path roots
  through arguments or the environment. Helpers use `set -eu`, quote paths,
  and guard unmatched globs.
- Repository tools stay under `tools/`; port build helpers stay under the
  port's `files/`. Do not add a second copy of data that the Makefile owns.
- Verify with `sh -n`, `shellcheck -s sh`, `perl -c` and the relevant test
  suite. State that OpenBSD `make`, package and runtime checks remain
  outstanding when no matching host was used.

See [Shell and Makefile refactoring](docs/build-script-refactoring.md) for the
helper layout and the current port-specific exceptions.

## Ground rules

1. Prefer the official OpenBSD ports infrastructure, module, and conventions
   over repository-specific inventions. Read the local module source in the
   matching tree before relying on a target or variable.
2. Use OpenBSD `make` in a matching OpenBSD ports tree. `bmake` on another
   system can parse some Makefiles but does not prove that a port builds or
   runs on OpenBSD. Use `ksh`, POSIX shell tools, and native utilities; do not
   introduce GNU make, Bash, or GNU-only behavior when native tools suffice.
3. Use `doas` only for operations that need it and only when the task
   authorizes them. Do not change global package repositories, `/etc/mk.conf`,
   mounts, `wxallowed`, or system services as a shortcut.
4. Treat `CVS/` directories and their metadata as read-only. Never delete them,
   overwrite them, or represent them as ordinary Git content. A Git commit is
   not an OpenBSD submission.
5. Never hand-edit `crates.inc`, `modules.inc`, `cabal.inc`, or `distinfo`.
   Regenerate them with the supported target, write generator output to a
   temporary file, check the exit status and contents, then replace the
   tracked file. Prefer `make update-plist` for `pkg/PLIST*`; a manual PLIST
   edit is acceptable only when the installed layout is unambiguous, and must
   still be followed by `make fake`/`update-plist` validation on OpenBSD.
   Network access is allowed for maintainer regeneration and fetching, not for
   ordinary configure or build.
6. Keep patches minimal, specific, and reviewable. Generate them from a
   clean extraction with `make update-patches`, which uses `diff -u -p` and
   adds the ports `Index:` header. Each patch has one target file, one
   `Index:` line with a relative path, `--- path.orig` / `+++ path`, a short
   comment above the header wrapped to 72 columns, and the repository's
   `patch-...` naming. New files use `--- /dev/null`. Do not add timestamps,
   CRLF endings, CVS keywords, or an SPDX identifier unless the licensing of
   the authored material is established. Keep upstream-ready patches separate
   from ports-only patches, and keep `files/<dependency>/` patches relative to
   that dependency's extraction root. Run the patch style check described in
   the patches skill after editing or rebasing.
   For every version update, first establish the newest stable upstream
   release and inspect the matching port in official OpenBSD `-current`.
   Compare official changes with local changes file by file; preserve local
   behavior unless evidence shows it is obsolete. Regenerate retained patches
   against pristine upstream sources with `diff -u -p`, an `Index:` header,
   and a rationale whose lines are at most 72 columns. Review the port's
   `Makefile` and `README` after the source change. See `docs/UPDATE.md`.
   Outside OpenBSD, do not regenerate `distinfo`, `pkg/PLIST*`, or generated
   `*.inc` files. Record each deferred artifact and the checks still needed.
   For `devel/codex`, use read-only subagents for independent upstream,
   official-port, local-patch, Cargo/V8, and OpenBSD process-security reviews
   when available. Reconcile their evidence before editing. Follow the
   Codex-specific gates in the update, dependency, and security skills; keep
   daemon/package-manager behavior and fail-closed sandbox handling intact.
7. Do not add dependencies, flavors, modules, or custom download mechanisms
   without a demonstrated need. Prefer official binary packages for tools and
   dependencies that do not need to be rebuilt. Use pinned `DIST_TUPLE`
   revisions or normal `distinfo` inputs for everything the build consumes.
8. Preserve user changes. Inspect `git status`, `git diff`, and the destination
   tree before replacing files. Do not clean, reset, or overwrite unrelated
   work.
9. Never claim that a port was fetched, compiled, packaged, installed, or
   tested unless the command was actually run on OpenBSD with the matching
   tree. Static inspection, a successful `bmake -n`, and a green parser test
   are not build or runtime evidence.
10. Do not run destructive or host-wide operations without explicit
    authorization. This includes an explicit host bootstrap or replacement, `clean=all` on user work, package upgrades, `pkg_delete`,
    service activation, and filesystem or firewall changes.

## Working in this repository

- Keep transient analysis, logs, and scratch results in `audit/` or `logs/`;
  both are ignored and must not be committed.
- Do not add ignored audit material to a port. The copy helper excludes
  top-level `audit/` and `logs/` directories, but keep such notes outside port
  directories anyway.
- When a port has an official counterpart, compare against a current official
  checkout instead of assuming the local copy is authoritative. A missing local
  directory does not prove that a port is new.
- For a customized port with an official counterpart, compare effective
  `REVISION` values and set the local value above the official one to avoid
  package-name collisions. An omitted official `REVISION` means zero.
- New ports need a `pkg/DESCR`, a reviewed `pkg/PLIST`, a `distinfo`, and an
  account allocation when they create users or groups. Check the official
  `infrastructure/db/user.list`, not only this repository's snapshot.
- `user.list` is a merged snapshot. Never replace the destination registry
  wholesale; merge only the accounts for the selected ports and preserve
  upstream rows and IDs.
- `fetch-ports.ksh --copy-only TREE [port ...]` is the safe overlay. With no
  port arguments it copies every port. It replaces selected port directories,
  keeps nested CVS metadata, and writes recovery data under `.wip-backups/`
  and `.wip-changes/`. Review the transaction journal, account merge, and
  scope of the CVS change lists before publication or recovery.
- Use subagents for separable analysis (build systems, patches, packaging,
  security, CVS) when they are available. Give each a read-only scope, require
  file/line evidence, and reconcile contradictions before editing.

## LibreSSL-native ports

`lang/node` is intentionally built against the base-system LibreSSL, not
`security/openssl`.  Its LibreSSL patches live in `lang/node/patches/` and
rely on Node's legacy `deps/ncrypto` backend, which is selected because
LibreSSL reports `OPENSSL_VERSION_NUMBER 0x20000000L` and does not define
`OPENSSL_VERSION_MAJOR`.

When changing `lang/node` or a port with a similar LibreSSL adaptation:

1. Preserve the official OpenBSD patches for platform, V8, CET, memory,
   pledge/unveil, W^X and build integration.  Only the `eopenssl` rpath in
   `patch-common_gypi` is OpenSSL-specific.
2. Keep `--shared-openssl` with base paths, `WANTLIB += crypto ssl`, and no
   `security/openssl` dependency unless a new API requirement is demonstrated
   and documented.
3. Rebase compatibility patches against pristine upstream sources with
   `diff -u -p`; never generate a patch from an already-patched tree.
4. Do not emulate OpenSSL 3 providers or fake a version number to make
   configure pass.  Prefer the real LibreSSL primitive, then a guarded
   feature removal, then a small adapter.  Never weaken certificate or key
   validation to obtain a build.
5. Keep `--secure-heap`, `pskCallback`, asynchronous certificate/OCSP
   callbacks and other unavailable features fail-closed.  Document every
   functional loss in the port `README`.
6. Treat `process.versions.openssl` as `LibreSSL <version>`; test helpers and
   JS feature gates must not parse it as an OpenSSL release.
7. A Linux build against Homebrew LibreSSL is compile/runtime evidence only.
   Base-LibreSSL linkage, pledge/unveil, W^X, libc++ and the OpenBSD package
   still require native validation.

## Haskell ports (lang/ghc, devel/cabal-install, devel/cabal-bundler)

The GHC port defines the Haskell package set for cabal-install and
cabal-bundler.  Review all three together before changing a version,
bootstrap plan, or Cabal bound.

1. Keep the OpenBSD bootstrap compiler in `BIN_VER` compatible with the
   selected GHC's `MinBootGhcVersion`.  `hadrian` is bootstrapped from
   `files/plan-openbsd.json` and Hackage sources, not from a stale
   `hadrian-sources` archive whose embedded plan may lack new fields or
   package versions.  List every plan entry's tarball and revision
   `.cabal` file in `DISTFILES.hs`/`distinfo` and stage them under
   `_build/tarballs` with the names `bootstrap.py` expects before
   running it.
2. For `devel/cabal-install`, keep `files/openbsd.json` and `_MANIFEST`
   in plan order and synchronized with the selected source.  A release
   such as 3.18.x builds its matching local `Cabal`, `Cabal-syntax`,
   `Cabal-hooks`, `cabal-install-solver`, `hooks-exe`, and
   `cabal-install` components through upstream's bootstrap plan; verify
   their package bounds against the target `lang/ghc` boot libraries.
   Do not carry forward a prior release's pruned plan or compatibility
   patch series when the source changes.  Older intentional selections
   require `EPOCH` above the official epoch so package ordering does not
   move backwards.
3. For `devel/cabal-bundler`, keep the selected commit and patch its
   `cabal.project` index-state, package bounds, and targeted
   `allow-newer` entries when GHC's boot packages advance.  The
   `cabal.inc` revisions must belong to that index-state, and a package
   such as `cabal-install-parsers` must not require a newer
   `Cabal-syntax` API than `lang/ghc` provides.  Packaging divergence
   from the official port requires a `REVISION` above the official
   effective value.
4. Regenerate every retained GHC, cabal-install, and cabal-bundler
   patch from pristine sources and replay the whole series with zero
   fuzz.  Remove patches whose behaviour is upstream (for example, the
   OpenBSD `Strip.hs` case now in Cabal), and adapt stage0 bootstrap
   patches when the bootstrap compiler and in-tree base diverge.  After
   each upstream refresh, scan the patched modules for newly added `data`
   or `type` namespace import specifiers and adapt them to the repository's
   GHC 9.10-compatible `pattern` imports; a cleanly applying patch does not
   prove new upstream imports still compile with boot GHC.
   Preserve `USE_NOEXECONLY`, `USE_NOBTCFI`, and the GHC linker flags;
   native configure, build, `update-plist`, `WANTLIB`, and runtime
   checks remain pending on a matching OpenBSD host.

## XERJ port (devel/xerj)

`devel/xerj` is a Cargo-workspace port pinned to an upstream prerelease.
Its manifest is `engine/Cargo.toml`, and only the `xerj-server` package
provides the installed `xerj` binary.  Preserve that selection unless a
tested change requires otherwise.

When maintaining it:

1. Check upstream tags, releases and the pinned commit before updating.
2. Read the whole `engine` workspace and `Cargo.lock`; do not assume the
   whole workspace must be built.
3. Review new and removed crates, features and native build scripts.
4. Re-audit OpenBSD cfg branches and Linux-only syscalls/constants.
5. Check target-cpu/ISA requirements and do not use `target-cpu=native`.
6. Keep OpenBSD-specific patches separate, rebase them on pristine
   upstream, and use `diff -u -p` with an `Index:` header and comments
   wrapped to 72 columns.
7. Keep `Makefile` dependencies and feature flags current, including the
   system SQLite/zstd choice and the `OPENSSL_NO_VENDOR` setting.
8. Keep unavailable or unverified features fail-closed; do not disable
   TLS, authentication or validation to make a build pass.  In rc.107,
   keep node TLS verification strict even on loopback by disabling the
   shared loopback-bypass helper rather than reverting per-client TLS
   checks; explicit `--ca-cert`/`XERJ_CA_CERT` trust remains available.
   Document packaging decisions, feature losses and pending OpenBSD
   checks in the port `README` and update report.  Note that upstream's
   default `embedding.mode = "auto"` downloads MiniLM on first use by a
   new `semantic_text` index and falls back to lexical offline; document
   `XERJ_AUTO_NEURAL=0`/`--embed-mode lexical`, the format 3 public
   build versus format 4/5 binary releases, and rollback limits.
9. Never generate `distinfo`, `pkg/PLIST` or a Cargo `*.inc` outside an
   OpenBSD ports tree.  Record their absence and the exact regeneration
   targets.
10. Use independent read-only subagents for upstream, Cargo, native,
    architecture, security and packaging questions.
11. Separate static findings from real OpenBSD build/runtime evidence.
    Compare public source features and on-disk formats with upstream binary
    release notes; private build inputs do not become part of this port.
    Client autostart must not infer `--insecure` from a missing admin key.
12. Run tests package-scoped to `xerj-server` with a writable `HOME`;
    workspace-wide tests also compile `xerj-autoindex` tests that still
    reference the Linux-only `RLIMIT_AS`.

The detailed update checklist is in
`.agents/skills/openbsd-port-update/SKILL.md`.

## Verification and delivery

For updates spanning the collection, follow the repository-wide procedure in
[openbsd-port-update](.agents/skills/openbsd-port-update/SKILL.md). Account
for every port returned by the inventory, including unchanged and blocked
ports, and reconcile independent read-only research before editing. The
delivery table must record local, official and selected upstream versions,
patch dispositions, adopted or declined official changes with reasons,
preserved customizations, deferred generated files and pending checks.
An unresolved row means that the integral update remains incomplete.

Choose the checks that match the change and record the exact commands,
environment, and result. At minimum, inspect `git diff --check`, `git status`,
and the complete diff. When a patch changes, reconstruct the series by applying
every `patches/patch-*` file to a pristine extraction in a `mktemp -d` tree and
compare the result with the edited tree; a patch that only looks correct is not
evidence that the series applies. Run `prove -v tools/t/perl-tools.t` after
changing the Perl tools. If execution is prohibited or the host is not a
matching OpenBSD system, perform static review only and state that build,
package, and runtime validation remain outstanding. Do not run
`bulk-build.pl` or `gen-manifests-and-test.pl` as a substitute for reviewing a
change; they install packages, build ports, and may modify the host.

Commit only the files needed for the task. Use an imperative subject, usually
prefixed with `category/port:` when the change is port-specific. Do not commit
`audit/`, `logs/`, work directories, packages, or downloaded distfiles. Report
what was tested, what was not, and which checks require a real OpenBSD host.

## GitHub repository security

Use `.agents/skills/github-repository-security/SKILL.md` for changes to
`.github/SECURITY.md`, `.github/VULNERABILITY_REPORT.yml`,
`.github/ISSUE_TEMPLATE/`, `.github/dependabot.yml`, `.github/workflows/`,
`.yamllint`, secret-scanning hygiene, or repository protection guidance.
Record maintainer procedures and administrative commands in
[docs/GITHUB-SECURITY.md](docs/GITHUB-SECURITY.md). GitHub Private
Vulnerability Reporting is the preferred vulnerability channel; do not direct
security reports to public issues. Keep the custom reporting form, issue
template contact link, policy, and README/CONTRIBUTING references consistent
without inventing contacts, deadlines, bounties, or supported versions.

The repository maintains these workflows:

- `.github/workflows/agent-knowledge-validation.yml` is manually dispatched
  and validates a selected commit range.
- `.github/workflows/port-metadata.yml` is manual on `main`. Keep its
  OpenBSD release, ports archive and base signing key aligned. The default
  `check` choice only compares metadata. Generate candidates only for one
  explicitly selected recipe in the disposable guest. The Swival candidate
  uses `tools/check-swival-auth.py` on the patched source in that guest,
  without starting the service or processing a real credential. Follow the
  [review steps](docs/UPDATE.md#manual-metadata-candidates) before applying
  any output. Never upload package contents, logs or the guest workspace.
- `.github/workflows/dependency-review.yml` reviews pull requests targeting
  `main`.
- `.github/workflows/static-analysis.yml` runs YAML, Perl, test, and workflow
  checks on pull requests and pushes to `main`, plus ShellCheck SARIF uploads
  under the independent `shellcheck` category.

Security configuration rules:

- Keep `.github/dependabot.yml` limited to real supported ecosystems. This
  repository uses `github-actions` only. Do not add Cargo version updates for
  port `files/Cargo.lock` inputs whose `crates.inc` and `distinfo` require
  native OpenBSD regeneration, and do not add `ignore` entries that hide
  security updates. Do not configure labels that do not exist in the
  repository.
- Do not enable dependency review license checks without an established
  repository license policy. `fail-on-severity: high` does not make the check
  a required status check until a ruleset requires it.
- CodeQL default setup is configured remotely for `actions`. Do not add an
  advanced CodeQL workflow or `github/codeql-action/analyze` while default
  setup is enabled. To move to advanced setup, disable default setup first.
  CodeQL does not support Perl or shell, so do not invent unsupported language
  matrix entries.
- ShellCheck and actionlint are linters, not specialized security analyzers.
  Keep third-party SARIF in distinct categories, remove ShellCheck converter
  `fixes` entries before upload, and validate generated SARIF. Check every
  tracked `.sh` and `.ksh` script, extensionless sh and ksh launchers under
  `files/`, and `pkg/*.rc` services. Use the static `rc.subr` input under
  `tools/shellcheck/` for service variables on Linux. Only upload complete
  analyses whose diagnostics match the ShellCheck exit status and the
  converted rule IDs and locations. Keep the finding gate after the upload.
  Perl coverage remains syntax checking and repository tests.
- Pin workflow-downloaded tools by version and verified SHA-256:
  `actionlint` 1.7.12 (`8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8`)
  and `shellcheck-sarif` 0.8.0
  (`da936c09925112ba0b96550acfeb8bc439c8780babca87e5ab6091cef3c539b5`).
  Update the URL, version, and checksum together after upstream verification.
- Never expose secrets, commit credential files, or run repository write
  tokens on untrusted fork code. If a credential is found, report its
  location without reproducing its value and recommend revocation; never
  rewrite history or dismiss alerts as remediation.
- Do not claim remote workflow, SARIF upload, Dependabot, advisory, scanning,
  or ruleset success from static validation alone.
- Do not change remote GitHub repository settings, publish advisories, or
  request CVEs without explicit authorization. Keep recommended rulesets
  compatible with single-maintainer work: protect the default branch from
  deletion and force pushes without blocking ordinary direct pushes, and add
  a repository-admin bypass before requiring pull requests or status checks.
- Artifact attestations, SBOM attestations, release provenance, and OIDC are
  not configured because this repository publishes no built artifacts or
  cloud deployments. Keep the GitHub SPDX SBOM export on demand rather than
  committing a stale SBOM. Do not add OpenSSF Scorecard solely to chase scores
  or external telemetry.

## Immutable GitHub Actions pins

External actions stay pinned to immutable full-length commit SHAs, never
floating tags, branches, or short SHAs. The trailing comment records the
reviewed upstream release for human comparison:

| Action | Release | Commit SHA |
| --- | --- | --- |
| `actions/checkout` | `v7.0.1` | `3d3c42e5aac5ba805825da76410c181273ba90b1` |
| `actions/dependency-review-action` | `v5.0.1` | `bbc44d14a204704ccc493733616cd1e93a0321ec` |
| `github/codeql-action/upload-sarif` | `v4.39.7` | `536ab0cf61cdc964bbc218ac93b5274e7c297b2c` |
| `vmactions/openbsd-vm` | `v1.5.0` | `e134fcc94e49365caeaf8934e490b79381d4b1b4` |
| `actions/upload-artifact` | `v7.0.2` | `cf430e030ddbb5b0abf93d22962f4752f3646cd9` |
| `actions/cache` | `v6.1.0` | `55cc8345863c7cc4c66a329aec7e433d2d1c52a9` |

The original checkout, upload-artifact, and cache pins were verified against
upstream stable releases on 2026-11-07; dependency-review-action and
codeql-action pins were verified on 2026-12-19. Use `upload-artifact` only
for validated metadata candidates. Keep the unused `cache` pin for reference.

- Write each pin as `owner/action@<40-hex-sha> # vX.Y.Z`.
- Confirm the stable upstream release and its immutable commit before editing.
  Replace the SHA and the trailing version comment in the same change.
- For pin-only updates, preserve triggers, permissions, job names, concurrency,
  and step behavior. Add automatic triggers only as a reviewed security
  workflow change, not as an unrelated edit.
- Review `git diff --check` and the complete workflow diff, then run
  `yamllint --strict .github`, `actionlint .github/workflows/*.yml`, and
  `zizmor --no-progress .github/workflows .github/dependabot.yml` when
  available. These are static checks, not a workflow run.

## Maintaining these instructions

- Change this file when a repository-wide convention changes.
- Change a `SKILL.md` when its specialized procedure changes.
- Add a skill only for a distinct, recurring workflow; do not create empty or
  overlapping skills.
- Remove instructions for tools or procedures that no longer exist.
- Keep the contribution workflow, validation commands, and local links in
  [CONTRIBUTING.md](CONTRIBUTING.md) aligned with this file,
  [README.md](README.md), [docs/BUILDING.md](docs/BUILDING.md),
  [docs/UPDATE.md](docs/UPDATE.md), [docs/GITHUB-SECURITY.md](docs/GITHUB-SECURITY.md),
  and the skills; keep [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) consistent
  with repository policy and [.github/SECURITY.md](.github/SECURITY.md)
  aligned with vulnerability reporting practice.
- Keep this documentation out of release tracking and version inventories.
  Update it as part of the change that alters the convention, without
  rewriting unaffected sections.

## Continuous Agent & Skills Maintenance

Agent instructions and skills are living repository artifacts.

Every repository modification MUST include an agent/skills synchronization step.

Before completing any task, inspect the applicable AGENTS.md and SKILL.md files, update the affected instructions, and validate their consistency with the implementation.

A code change without the corresponding agent knowledge maintenance is considered incomplete.

Never claim completion when the synchronization step has been skipped or has failed.

This applies to source, port metadata, dependencies, patches, tests, tools,
workflows, and documentation, including changes to this policy itself. At the
end of each task, inspect all tracked `AGENTS.md`, `.agents/skills/**/SKILL.md`,
and any tool-specific agent/skill files present in the repository. Map changed
paths to the nearest owning instructions and the skills table above; review
cross-cutting skills when the workflow or shared tooling changed.

Update an existing skill when a reusable procedure, assumption, command,
configuration, or validation step changed or was learned. Create a skill only
for a distinct recurring workflow not covered by an existing skill; otherwise
extend the closest skill. Keep specialized agent instructions aligned with
their linked skills. There are currently no checked-in specialized agent files.
Never add cosmetic edits, timestamps, or empty changes to satisfy enforcement.

After editing instructions, verify frontmatter and required headings, inspect
local Markdown links and referenced paths, run
`perl scripts/validate-agent-knowledge.pl --scope worktree`, and review `git diff --check`, status, and the
complete diff. The validator checks changed paths, substantive instruction
diffs, basic skill structure, and resolvable local Markdown links; it cannot
judge semantic relevance, which requires human review. Its default comparison
is against `HEAD`; use `--scope range --base BASE_REF --head HEAD_REF` for
branch review. The agent knowledge validation workflow runs only on manual
`workflow_dispatch`. It requires a base ref, validates the resolved commit
range and runs the contract and tooling suites. Security workflows also run
on their documented pull request and default-branch triggers. Use worktree
mode for the current checkout; range mode reads the requested head tree
independently of that checkout.

Tasks that modify repository files are blocked from completion until changes include at
least one relevant, substantive instruction or skill update, the validator
passes, references are reviewed, and semantic relevance is confirmed. If
these conditions cannot be met, explain why and report the task as incomplete.
When the instructions themselves change, perform one complete consistency
review at the end; repeat validation only after correcting a detected error.

### Shared Agent Knowledge Validation Contract

Use `perl scripts/validate-agent-knowledge.pl --scope worktree` for local
changes and `prove -v tests/agent_knowledge_validator`
for its contract tests. The validator requires Perl 5.36+ and Git, uses only
core Perl modules, and publishes contract version `2.0.0`. All
adopting repositories share the same CLI, AK001-AK006 identifiers, output
schema, and exit codes (`0` pass, `1` policy failure, `2` execution/configuration
error). For a pull request, pass both revisions with
`--scope range --base BASE_REF --head HEAD_REF`; compare from their merge base.

For validator output changes, check both the human and machine formats.
Keep control characters in file names escaped in terminal output and
preserve the original paths in decoded JSON. Neither rendering mode changes
the status or exit code. Include Unicode separators as well as ASCII
controls when checking this distinction.

Read [Agent Knowledge Validation Contract](docs/agent-knowledge-validation.md)
for the complete rules, JSON schema, optional repository configuration,
warning semantics, and extension process. The migration record is
[Python tooling migration](docs/python-migration.md). AK004 and AK006 can require human
review; their warnings do not prove or disprove semantic correctness. Keep the
canonical Perl validator and its black-box `Test::More` suite equivalent across
adopting repositories. Repository-specific requirements belong in the
documented TOML configuration or a stable `AKX...` extension, never in a
private fork of the shared rules. Do not reintroduce Python for project
tooling: `lang/python` and the `py-*` ports are upstream port content, not
repository scripts. The manually dispatched agent knowledge workflow checks a
selected commit range and runs the contract and tooling suites with
read-only repository permissions; the dependency review and static analysis
workflows use their own minimal permissions.

### Mandatory Definition of Done

- [ ] Repository changes implemented.
- [ ] Relevant agent instructions reviewed.
- [ ] Relevant skills reviewed.
- [ ] Affected AGENTS.md / SKILL.md files updated.
- [ ] Obsolete knowledge removed.
- [ ] New reusable knowledge incorporated.
- [ ] Agent and skill references validated.
- [ ] Automated maintenance checks passed.
- [ ] Final synchronization status reported.

Final reports must include **Agent & Skills Synchronization** with agents and
skills reviewed, instruction files updated, knowledge added or corrected,
validations run, and PASS / FAIL. Never report an unrun check as passed.

### LibreSSL and Codex audit follow-through

For LibreSSL-sensitive ports such as `www/lynx`, inspect the actual base
LibreSSL headers for the target release, preserve certificate-chain and
identity validation, and review any explicit user override separately from
default rejection. When unveil is active, include only the configured CA and
client identity files actually read. For `devel/codex`, compare the exact
upstream tag and lockfile with official `-current` and local generated Cargo
metadata; do not hand-edit reserved generated files outside OpenBSD. Trace
shell, daemon and sandbox policy through process launch, and never imply that
pledge/unveil confines exec children without verified exec restrictions.

### Port description style

Keep port `COMMENT` values concise and follow the packaging skill: no package
name and no trailing period. Keep `pkg/DESCR` concise, with ordinary prose
wrapped to 80 columns; preserve indivisible URLs, command examples and
meaningful list structure. Start every installed `pkg/README` with the
canonical `${PKGSTEM}` OpenBSD banner. Wrap ordinary prose consistently, but
preserve code blocks, tables, paths and command arguments. Maintainer READMEs
remain separate from installed package instructions.
