---
name: openbsd-port-dependencies
description: Analyze or refresh OpenBSD port dependencies, including generated Cargo, Go, Cabal, and Python metadata in this repository.
---

# OpenBSD Port Dependencies

## Scope and prerequisites

For a compatibility-capped update, inspect published maintenance releases
instead of freezing the installed version after rejecting the latest branch.
Check external dependency versions against the same official snapshot used
for the port comparison; an unmaintained dependency cannot be assumed newer.
Follow the source-selection procedure in
[openbsd-port-update](../openbsd-port-update/SKILL.md).

Use for missing dependencies, version constraints, native library linkage, or regenerated dependency manifests. For a release update, coordinate with [openbsd-port-update](../openbsd-port-update/SKILL.md). This skill does not authorize installing packages, changing system configuration, or changing unrelated ports. Do not use it for ordinary application dependency installation outside ports.

Read the target Makefile, inherited `Makefile.inc`, generated includes, upstream lockfiles and build metadata. Use a matching OpenBSD base system, ports tree, and package repository for execution; a foreign host supports static inspection only. Read [module procedures](references/modules.md) for the ecosystem involved and the installed module source before running its targets.

## Workflow

When one port builds a sibling's sources and also pins the sibling package
at runtime, compare the upstream submodule commit, the archive used for the
build, and the package version required at run time. Record evidence that
upstream supports the selected release branch when the archive differs from
the submodule. Reapply both copies of the patch series to that archive and
compare their resulting source files.

For a Rust-backed Python sdist that omits its lockfile, check where both
the build backend and `modcargo-gen-crates` read it after extraction.
A reviewed `files/Cargo.lock` must reach the selected Cargo workspace
before either operation. Check its root package and registry entries
against the selected release and the port's generated include.

1. Separate direct build, library, runtime, and test requirements from vendored source dependencies. Trace transitives and reverse consumers before widening constraints. From the port directory, use documented queries as needed:

   ```sh
   make show=BUILD_DEPENDS
   make show=LIB_DEPENDS
   make show=RUN_DEPENDS
   make show=TEST_DEPENDS
   make build-depends-list
   make run-depends-list
   make full-build-depends
   make full-run-depends
   make full-test-depends
   ```

   Queries evaluate Makefiles; inspect unfamiliar hooks first. Preserve subpackage-specific dependencies (`-main`, `-gui`, `-server`, `-data`) and distinguish independent `sysutils/uutils` children from `MULTI_PACKAGES`.
2. Prefer official packages for available tools and dependencies that need no changes. Once installation is within the authorized task, use `doas pkg_add package-name` with a verified package name and matching repository. Build only dependencies requiring new ports or changes. A dependency such as `devel/libev:configure` or `devel/abseil-cpp:patch` requires source-stage work; a binary package alone may not satisfy it. Do not set global package or make configuration for convenience.
3. Select the existing module's mechanism. Regenerate `crates.inc`, `modules.inc`, and `cabal.inc`; do not hand-edit generated lists. Treat generator output as a candidate: check successful completion, unexpected diagnostic text, licenses, replacements, and added or removed dependencies before replacing an include.
   These operations require OpenBSD. During a foreign-host update, inspect
   the new upstream lockfile and direct requirements, but leave all generated
   `*.inc`, `distinfo` and packing lists untouched. List each pending file
   and module target in the update table described by the update skill.
   If the selected recipe has a [manual candidate](../../../docs/UPDATE.md#manual-metadata-candidates),
   verify the native toolchain, index or module source, output checksums and
   the second extraction in a fresh work directory. Treat a solver failure
   or dependency mismatch as a blocker. Keep the reviewed inputs intact.
   For a published Go tag without the module version's required `v` prefix,
   keep the release number in the package name and query the Go proxy
   `.info` endpoint by the exact tag commit. Use its canonical
   pseudo-version for `MODGO_VERSION`, checking the returned origin and
   archive root. Lyrebird uses this layout.
   Compare requirements with reverse consumers before crossing a major
   version; a newer registry release does not supersede a justified pin.
   For Python/Rust bindings, inspect the exact sdist for a lockfile and for
   prebuilt foreign executables. A repository workspace lock cannot simply
   replace the lock of a different sdist layout. Prefer the tagged upstream
   workspace when it provides the reviewed lock and Python sources. Trace
   both the cargo module's manifest path and maturin's pyproject selection:
   an explicit manifest can select workspace metadata instead of the Python
   package metadata. Preserve offline and locked builds, and defer any
   resulting packing-list changes to OpenBSD.
   For Cabal sources, inspect the revision field in the existing manifest
   and the matching module's extraction recipe. Hackage can publish a
   revised `.cabal` file separately from the source tarball; the module
   installs that revision before dependency patches run. Reproduce that
   declared input and the port's line-ending normalization when checking
   patches statically. A tarball-only failure does not justify dropping a
   patch or changing dependency bounds.
4. Keep non-registry dependencies reproducible. Use immutable upstream revisions with `DIST_TUPLE`, appropriate extraction paths, local source replacement patches or module mechanisms, and `distinfo`. Examples are Git Cargo dependencies in uutils and codex, and github-cli's local survey replacement. Do not introduce build-time Git clones, `pip install`, `go get`, or arbitrary package-manager downloads.
   For `devel/codex`, inspect upstream `Cargo.toml`, `Cargo.lock`,
   `rust-toolchain.toml`, `crates.inc`, and official `-current` together.
   Upstream may pin V8 to a Git fork while the port maps it to a matching
   registry crate and carries a targeted V8 backport. Verify the exact source,
   commit, version, and patch paths before changing that mapping. Do not edit
   `crates.inc` or `distinfo` outside OpenBSD. Check the upstream Rust toolchain
   pin against the available OpenBSD ports toolchain.
5. Update `LIB_DEPENDS` for native libraries and `WANTLIB` for actual linkage; language source manifests do not replace either. Preserve compiler modules and justified bundled-library exceptions. Validate from a fresh work directory after generation; ordinary configure/build must use fetched, checksummed inputs without new network dependency resolution.

### SimpleX Chat snapshot dependencies

When selecting a Chat snapshot by its Cabal manifest version, reconcile
every `source-repository-package` in the selected `cabal.project` with
its local archive and package path. Include packages needed by the test
plan even when the terminal build selects `+client_library`. Check the
vendored MQ library's unconditional C sources for new gitlinks, including
secp256k1. When a local fork replaces a Hackage package, confirm that
the regenerated include does not also introduce the registry copy.
Replay the downstream patches on those exact sources. Apply the same
source and patch decisions in a standalone build checkout when the
update covers both trees.
A matching Cabal package version does not prove equal SimpleXMQ source
snapshots. When both master tips are requested and Chat's Cabal pin stays
older, set `SIMPLEXMQ_INDEPENDENT = Yes` only in the standalone port,
keep Chat's vendored pin and `files/simplexmq/` copy, and regenerate the
standalone series against its own commit. Removing a module from
`simplexmq.cabal` can shift the hunk offsets of a bounds patch even when
the patch content is unchanged.
When replaying dependency patches under `files/`, apply the Hackage
revision `.cabal` file that `devel/cabal` installs (for example entropy
0.4.1.11 revision 1), not the tarball's original `.cabal`; a tarball-only
replay can falsely report that a valid patch fails.

### GHC bootstrap plans and Cabal package-set alignment

For `lang/ghc`, compare the chosen release's `MinBootGhcVersion` with
the precompiled OpenBSD `BIN_VER` before changing either value.  Read
the selected source's `hadrian/bootstrap/bootstrap.py` and
`plan-bootstrap-*.json`.  A Hackage dependency with a non-null revision
needs both its tarball and its revision `.cabal` file (including
revision 0), and `bootstrap.py` expects the latter as
`_build/tarballs/<package>.cabal` with the hashes in the plan.  Prefer
`DISTFILES.hs`, `SITES.hs`, and a post-patch staging loop over reusing a
`hadrian-sources` noextract archive whose embedded plan may lack newer
fields or package versions.  Record the plan's untracked/local entries
and verify that every Hackage `distinfo` entry matches the plan order.

For `devel/cabal-install`, `files/openbsd.json` is consumed directly by
its own `bootstrap/bootstrap.py`; keep the plan and `_MANIFEST` in plan
order and synchronized with the selected source.  A release such as
3.18.x builds its matching local `Cabal`, `Cabal-syntax`, `Cabal-hooks`,
`cabal-install-solver`, `hooks-exe`, and `cabal-install` components plus
the Hackage plan dependencies; verify their bounds against `lang/ghc`'s
boot libraries and do not carry a prior release's pruned plan or
compatibility patch series forward.  When a release does consume the
GHC-provided Cabal or semaphore package, prune it only if the versions and
API match; otherwise keep the self-contained local-component bootstrap
plan.  A GHC boot package version or API change may require bounds patches
and a focused source adaptation rather than fetching an incompatible
major version.

Check both bootstrap scripts for an implicit fetch in the default build
path. Verify every staged plan entry before compilation, including revision
zero, and preserve the separate Hadrian fetch subcommand for maintainers.
Test a missing input with network access blocked. Check the compiler from
the bootstrap wrappers against `BIN_VER:R` (the final suffix is a distfile
date) and the bindist compiler against `GHC_VERSION`. When integrating
private toolchain changes, compare the Cabal source tag and Hackage plan
before importing bounds or semaphore API patches.

For `devel/cabal-bundler`, use the `devel/cabal` module and verify that
every `MODCABAL_MANIFEST` revision belongs to the `cabal.project`
`index-state`.  Patch package bounds and only the minimal `allow-newer`
entries after checking the API at each call site; do not select a
newer `cabal-install-parsers` that requires a newer `Cabal-syntax`
than `lang/ghc` provides.  Keep the selected upstream commit and set
`REVISION` above the official effective value when packaging diverges.

For collection-wide updates, check caps and exact pins in both directions:
an upstream consumer's exact pin may force a sibling update, while an
official prerequisite outside this overlay can block it.  For example,
a newer `litellm` can require newer official `anyio`, newer `boto3` can
require newer official `botocore`, and newer Go modules can require a
newer official `lang/go`.  Update matching exact pins in the same change;
otherwise retain the newest release inside the intersection of maintained
bounds and report the excluded version and blocker.

### Go module patch roots

For a patched module fetched from the Go proxy, compare `make show=WRKDIST`
and `make show=WRKSRC` with the module archive. The Go module sets the
source directory, but the ports framework applies patches under `WRKDIST`.
Soft Serve uses `${WRKDIR}/${MODGO_MODNAME}@${MODGO_VERSION}` for both.
Keep `DISTNAME` independent so that the package and archive names are stable.
The Soft Serve candidate checks the directory pair before extraction.
The guest removes one final empty separator from `modgo-gen-modules`
output before checking and reusing it. Preserve both sections, including
the intermediate separator and all module versions. Check both the source
archives and the additional `.mod` inputs against `MAKESUMFILES`. A module
present at one version may still need older metadata for other dependencies.
Review the original release's `go.mod` alongside both generated files.

### Go compiler requirements

When an OpenBSD portability patch adds a direct Go module requirement, verify
the exact version and `go.sum` hashes already present in `modules.inc` and
`distinfo`, and confirm it supplies the libc-backed syscall wrapper required
on current Go/OpenBSD (for example `golang.org/x/sys/unix` for `pledge(2)` or
`SO_PEERCRED`). Do not add a new module solely to avoid raw syscall numbers if
the packaged module set already provides the same trampoline.

Compare the selected source's `go` directive, including its patch component,
with `lang/go` in the same official snapshot. This is a compiler minimum;
the separate `toolchain` directive can express a preferred newer compiler.
Read the module's `GOTOOLCHAIN` setting before judging compatibility. With
`GOTOOLCHAIN=local`, a higher `go` minimum is a real blocker: normally retain
the highest compatible release and record the needed compiler update. When
the user requests preparing the newer release despite that known blocker,
declare its minimum as a versioned build dependency and mark the preparation
as blocked for native build/package validation until that compiler exists.
The module's default unversioned compiler dependency does not encode this
minimum. Never lower the directive or enable an implicit compiler download
to hide the blocker, and do not expand the task into a compiler port update
without reviewing that additional scope.

### Python entry points and optional dependencies

Swival uses a GitHub release archive named for `MODPY_DISTV`. Verify its
size and digest against the reviewed source and the candidate produced by
`make makesum`. Keep the build backend constraint in place when the release
tree can only check the archive and replay its patches.

Read the exact selected source's console entry points as well as its base
requirements. A package may advertise CLI dependencies as an extra while
installing a command that imports them unconditionally; include those runtime
dependencies when that command is packaged. Conversely, a lazy optional
adapter does not justify importing every official optional dependency into a
minimal local package. Record the relevant import paths and preserve declared
version bounds. For HTTP clients, trace the actual CA loader, default peer and
hostname checks, and explicit user overrides before changing a trust-store
dependency by analogy with the official port.

When an official Python port pins a companion package exactly, review the
companion recipe in the same snapshot and compare both versions with the
upstream requirement. Check the release archive's build backend and test
files before adopting official build or test dependencies. Repository
archives can require a generator or include tests that a PyPI sdist has
already generated or omitted.

Treat an exact Python build-backend pin as a version carrier in every file.
When a port uses `BUILD_DEPENDS += devel/maturin=X` or an equivalent tool pin,
keep it synchronized with the consumer's patched PEP 517 requirement
(`requires = ["maturin==X"]`) and the sibling `devel/maturin` recipe version
in the same change. `MODPY_PYBUILD` alone does not remove an explicit pin;
record the checked versions in the handoff when they differ in official
`-current`.

### Strict LibreSSL version metadata

When upstream adds a TLS policy setter behind an OpenSSL version check,
verify the function in the target LibreSSL headers and trace callers
that request an explicit policy. If the setter is unavailable, reject
explicit requests before the handshake. Confirm that the default path
preserves the prior backend policy and certificate verification, and
record both behaviors for native tests.

Inspect the exact cargo module and `openssl-sys` build script before relying
on its unknown-LibreSSL fallback. When the base release is unsupported by the
crate's version table, add only that verified release's metadata mapping and
retain rejection of unknown future versions. Confirm downstream consumers use
the actual numeric version and review their FFI cfg branches. Do not disguise
an unknown release as an older supported profile.

If `MODCARGO_CRATES_KEEP += openssl-sys` prevents a module rewrite, preserve
other KEEP entries and explicitly retain `OPENSSL_NO_VENDOR=1` with the base
include/library paths: the module may otherwise omit its environment setup.
Keep the override effective even when generated includes are deferred. Source
lockfiles, registry crates and stale generated metadata must be distinguished;
never hand-edit reserved manifests to conceal their mismatch.

## Acceptance and diagnosis

Start native handoffs with the static preflight documented in
[UPDATE.md](../../../docs/UPDATE.md#static-preflight-for-native-validation).
Treat archive-name and package README candidates as prompts for native
inspection. Static absence checks alone cannot verify a make-expanded
dependency graph or whether an existing manifest is current.

For SimpleX, use the shared pin and patch parity check described in
[UPDATE.md](../../../docs/UPDATE.md#cabal-ports). Compare common dependency
behavior while keeping the ports independently usable in an official tree.
The manual generator keeps the original parity job independent of candidate
generation and repeats full parity in the guest after retaining the candidate.
Resolve shared drift using separate native outputs. Preserve the vendored
and standalone MQ pins. Check the original manifest job separately
from the companion check in the guest. The latter uses the generated
Chat files with the checked-in MQ pair or vice versa. A passed guest
check alone cannot validate a stale checkout. Run full parity on the
combined revision before building. It compares each versioned dependency
patch path with the selected version in that port's `cabal.inc`, even when
the Makefiles agree with each other. When a version changes, replay the
patch on the selected
archive with its Hackage revision applied and review any accompanying
configuration header against the new source and OpenBSD headers.
The Cabal module treats every manifest row as a local package. A second
version or revision of the same name cannot share that project. Check
`CABAL_INC_EXTRA` against both plans. In Chat the test plan enables the
vendored MQ server. Keep the `wai-app-static` constraint tied to the same
version as the extra source even with `allow-newer`.
When Cabal uses `allow-newer`, check the API and types at every call site
of an updated dependency. A resolved plan can pair old HTTP/2 code with
new flow-control types. Keep overflow checks in the wider counter type
before converting back to the protocol's window type.
When `time-manager` changes its API, review receiver and worker timeouts
alongside thread creation and shutdown. With 0.5.2, the thread manager
owns workers while the separate time manager provides timeout handles.
When an HPKE update makes ECH lengths optional, route unknown algorithms
through TLS's existing HPKE error handlers and check both ClientHello
paths. Derive wire lengths only from supported algorithms.
Use the Hackage package metadata for the tarball digest and size. For
revisions, check the exact numbered Cabal file separately. Git archives
in the Hackage distfiles directory still use their source repository
and commit as the reference. Record the actual solver index-state,
toolchain versions and generated manifest fingerprints on the native
handoff.

The dependency graph resolves for the selected architecture and subpackages, generated manifests match upstream metadata and local replacements, and `distinfo` covers every fetched source. Run the relevant checks in [openbsd-port-validation](../openbsd-port-validation/SKILL.md), including `make port-lib-depends-check` after `fake`. Report what was inspected and executed separately.

- Missing dependency: compare upstream metadata, module-added dependencies, query output, and repository package availability; do not invent a package path.
- Resolver conflict: trace upper and lower bounds and API consumers before relaxing constraints. A successful solve does not prove runtime compatibility.
- Unexpected network access: inspect build scripts, omitted Git sources, stale lockfiles, and test-only plans; declare and fetch inputs through ports.
- Wrong native linkage: inspect configure logs, `pkg-config` selection, compiler paths, and `ldd` on OpenBSD; do not silence the dependency checker.
- Missing tests or licensed crate data: record the limitation and repair the source/generation procedure rather than claiming coverage or permission.

See [BUILDING.md](../../../docs/BUILDING.md), [UPDATE.md](../../../docs/UPDATE.md), [bsd.port.mk(5)](https://man.openbsd.org/bsd.port.mk.5), and [port-modules(5)](https://man.openbsd.org/port-modules.5). The reference contains ecosystem-specific module sources.

## Maintenance & Continuous Learning

When this skill is used to modify the repository, review this skill after the
work. Update it when procedures, tools, configurations, project behavior, or
assumptions have changed, and add reusable knowledge that improves future use.
Correct instructions that proved wrong; keep examples and validation commands
current, and remove obsolete or duplicated guidance. Do not record one-off
execution details. Review linked skills and applicable `AGENTS.md` files for
consistency, validate local references, and run `perl scripts/validate-agent-knowledge.pl --scope worktree` after instruction edits. The automated check covers
structure and change presence; a person must still judge whether the update is
relevant. Include the synchronization result in the final report.
