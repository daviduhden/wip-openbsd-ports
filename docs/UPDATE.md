# Updating These Ports on OpenBSD

This document describes how to update a port that uses one of the
dependency-tracking port modules. The generated include is part of the
port, not a fixed property of the module:

| Module | Generated file |
| --- | --- |
| `devel/cargo` | `crates.inc` |
| `lang/go` | `modules.inc` |
| `devel/cabal` | `cabal.inc` |

Find the actual users with `git ls-files '*/crates.inc' '*/modules.inc'
'*/cabal.inc'`; do not rely on a static port list in this document.

The generated file lists every dependency the build is allowed to use.
It is derived from upstream metadata and regenerated with the matching
module. Review the generated include and `distinfo` together. Commit each
changed artifact after confirming that its contents match the selected inputs.

Regenerating the file requires network access. The regular build must
stay offline and must reproduce the build from `distinfo` alone.

## Manual metadata candidates

The [OpenBSD port metadata workflow](../.github/workflows/port-metadata.yml)
runs by manual dispatch on `main`. Leave `candidate` at `check` for the
read-only comparison. For SimpleXMQ and XD this includes the expanded
packing list, registry entries and service settings. It checks the SMP and
XFTP selection and the private XD socket directive without starting either
service. For all five ports the guest expands `pkg/README` and compares
the expected document path with `make print-plist`. Each document must
use package defaults. Verify installed permissions and sockets separately.

Choose `service-tests` for a separate check of the patched hw-probe and XD
sources. The guest verifies the downloads, extracts and patches both ports.
It inspects the probe's arguments as data and tests XD's actual RPC settings
loader with synthetic configuration files. A separate local socket check
verifies the OpenBSD modes without listening or connecting. The guest
neither collects an inventory nor starts a service or exports an artifact.

To regenerate metadata for a reviewed input, select
one of the following recipes per run. Each uses a fresh OpenBSD 8.0 amd64
guest and verifies the signed ports tree before applying the overlay.

| Choice | Reviewed input | Candidate files | Checks after generation |
| --- | --- | --- | --- |
| `swival` | 1.9.4 | `distinfo` | Checksum, standalone patch replay and in-memory A2A requests |
| `soft-serve` | v0.12.4 | `distinfo`, `modules.inc` | Checksum, extract and patch |
| `simplexmq` | 7.2.2.0 at `ad705f55` | `distinfo`, `cabal.inc` | Checksum, extract, patch and SimpleX parity |
| `simplex-chat` | 7.2.0.1 at `e34dc95a` | `distinfo`, `cabal.inc` | Checksum, extract, patch and SimpleX parity |

The guest installs only tools and dependency packages for the selected
recipe. The Go and Cabal generators use the network. Cabal solves both
dry-run plans and records the index digest. Check solver output for an
effective index timestamp. The Go and Cabal ports repeat extraction and patching
in a fresh work directory after generating the include. For Soft Serve
the guest removes the final empty separator emitted by the Go generator
before checking `modules.inc`. Review both module sections. OpenBSD 8.0 has
py3-hatchling 1.32.4 and Swival requires at least 1.33.0. Its source replay
leaves native `make extract` and `make patch` pending on a compatible tree.

The default and both SimpleX choices run the complete parity checker
on the selected commit in an independent job. Generate Chat separately
only when required by shared dependency drift. Preserve its own vendored
MQ revision. Each SimpleX run also checks its candidate against the
unchanged companion in the guest after retaining the files. A mismatch
fails the run. Review both candidates together when either companion is
stale. Require passing parity on the combined revision before building.

Review the SHA of the dispatched revision and the hashes in
[the output checks](../tools/check-candidate.pl) against independent
upstream sources. Unexpected changes to retained distfiles stop generation.
Review new transitive downloads separately. For a version change, review
the source pins in [the guest script](../tools/native-candidate.sh) and the
output checks together before dispatch. Never adjust a hash just to pass.

Download the one-day artifact for the matching recipe and commit into an
empty directory. Inspect each file and its complete diff before replacing
any generated metadata. Repeat the default check on the resulting commit.
Builds, packing lists, package checks and runtime tests remain separate.

## Common Steps

### Static preflight for native validation

Run the overlay preflight with Perl 5.36+ and `ksh` before a native build.
Pass zero or more paths from the inventory to select ports. Optionally pass
the matching official tree to compare directly declared Go compiler
minimums with its Go recipe.

```sh
perl tools/port-preflight.pl --official-tree /usr/ports devel/codex devel/crush
```

The tab-separated report marks missing artifacts as `MISSING`, known
toolchain conflicts against the supplied tree as `BLOCKED`, and archive
name or README packing-list candidates as `REVIEW`. It returns status 1
when an artifact is missing or a supported toolchain check is blocked.
`STATIC_OK` means the checks above found no issue. Expanded make variables,
flavors, checksums against archives, dependencies and package contents
require validation with the matching OpenBSD framework. The preflight
reads the overlay and official Makefiles, writes its report to stdout,
and does no regeneration, network access or build.

### Required source and official-port review

Before changing a port, establish its current local version, patches, README,
and other local behavior. Identify the newest stable upstream release from the
project's release source; do not infer it from a port version or select a
development snapshot unless that port intentionally tracks one. Then inspect
the same port in the current official OpenBSD ports tree (prefer `-current`)
and compare its `Makefile`, patches, README, and packaging changes with the
local overlay. Incorporate applicable maintainer fixes while preserving local
changes that remain necessary. Record the upstream version/source, official
version/source, local changes retained or retired, and any official changes
not adopted with a reason. The official port is a reviewed reference, not a
replacement directory. If the official port is newer than the local copy but
older than the selected upstream release, integrate its valid corrections and
continue to the selected upstream release rather than stopping at the official
version.

Review and update the port `Makefile` and `README` after each update. Rebase
every retained patch against pristine sources for the selected upstream
version, one source target per patch, using `diff -u -p`, a relative `Index:`
line, conventional `.orig`/target headers, and a specific rationale above the
header. Every rationale line must be at most 72 columns. Remove obsolete or
empty patches only after confirming the upstream source or another retained
change provides their behavior. Check the patch style and applicability.

Before choosing a version, check the requirements declared by other ports in
this collection. A maintained consumer can cap a dependency major even when a
newer release exists. Select the newest release inside the intersection of all
maintained bounds, keep `PORTROACH` accurate, and record the excluded upstream
release and the port that blocks it. Do not update one port past a sibling's
declared requirement. Check official prerequisites outside the overlay as well:
for example, a new Go release can require a newer official `lang/go`, and a
Python consumer can require a newer official `anyio` or `botocore`. When the
collection-wide request cannot cross that blocker, retain the highest
compatible release and list the exact requirement and prerequisite.

When the task or host defers framework-generated files, do not regenerate
`distinfo`, `pkg/PLIST*`, or any generated `*.inc` outside a matching OpenBSD
ports tree. List each stale/deferred file and the OpenBSD target/check required
to refresh it. When a reserved `distinfo` is stale, derive the selected source
archive from the Makefile version, tag or commit and record its fresh digest
separately; do not treat the old name or hash as the selected input or copy
official metadata. A source update with these files pending is not
package-ready; state that build, package, and runtime checks remain outstanding
unless they were actually run on OpenBSD. `tools/detect-new-versions.pl` is a discovery
aid only: manual ports, lookup failures, rate limits and prereleases need
individual upstream checks, and a registry's latest field is not proof of the
selected stable source. Preserve established patch context widths, including
smaller per-hunk widths that avoid trailing whitespace or repeated source
text, and update only affected hunk headers when upstream line numbers move;
remove obsolete per-file patches when a shared helper takes over their policy.
Every retained patch is regenerated and the complete sorted series replayed
with zero fuzz, including dependency patches under `files/<dependency>/`
against that dependency's exact extraction root; record byte-identical and
changed results separately from a style-only check. The repository
contains both empty-line and single-space blank-context patch styles; detect
and preserve each patch's existing convention rather than normalizing a whole
series. During a collection-wide update, continue through every inventoried
port, record blocked ports with their excluded upstream version and exact
blocker, and report the immutable official `-current` snapshot revision and
date used. Checked-in port inputs such as `files/Cargo.lock` are distinct from
reserved generated outputs: when the selected upstream lockfile and patched
manifests are unchanged, retain the reviewed lock and verify it against the
patched build specification. Keep static patch-style/replay evidence separate
from configure, build, package and runtime checks.

1. Copy the port into the ports tree if it is not there yet:

   ```sh
   doas ./fetch-ports.ksh --copy-only /usr/ports category/port
   ```

2. Bump the version variables in the `Makefile`. Do not touch the
   generated dependency file in this step.
3. For a changed upstream release, record and review the new inputs
   before extracting:

   ```sh
   make clean=all
   make makesum
   make checksum
   ```

   `make makesum` rewrites `distinfo`; `make checksum` verifies it. Do not
   use `makesum` to hide an unexplained mismatch.
4. Regenerate the dependency file with the module target described
   below. The per-module section shows where `make makesum` sits in
   the sequence.
5. Make sure `distinfo` covers every new file. Compare both files with the
   baseline. A regenerated artifact can be byte-identical.
6. Refresh the patches under `patches/` and, for the cabal ports, the
   dependency patches under `files/`. Keep the repository convention:
   one target file per patch, `diff -u -p` output, an `Index:` header,
   and a comment above it wrapped to 72 columns. Add an SPDX identifier
   only when the licensing of the authored material is established.
7. Run the full validation workflow:

   ```sh
   make clean=all
   make checksum
   make extract
   make patch
   make configure
   make build
   make fake
   make update-plist
   make port-lib-depends-check
   make package
   ```

8. Run the test suite where the port provides one (`make test`, or the
   documented `make do-test` target) and smoke-test the installed
   binaries.
9. Keep this repository in sync with what was tested: it is the source
   that `fetch-ports.ksh` installs, and `Makefile`, `distinfo`, the
   generated file, patches and `pkg/PLIST` must match the ports tree.

A `make clean` between regeneration and build avoids stale work
directories.

## Cargo Ports

Example: `editors/msedit`.

`crates.inc` records every crate in `MODCARGO_CRATES`. Bump
`GH_TAGNAME`, `PKGNAME` and any version variables derived from them in
the `Makefile` first.

Regenerate the crate list:

```sh
cd /usr/ports/editors/msedit
make clean=all
make makesum
make extract
make patch
make modcargo-gen-crates > /tmp/crates.inc
# Inspect /tmp/crates.inc, then install the candidate.
mv /tmp/crates.inc crates.inc
make clean=all
make makesum
make extract
make patch
make configure
make modcargo-gen-crates-licenses > /tmp/crates.inc
# Inspect licenses and versions, then install the candidate.
mv /tmp/crates.inc crates.inc
make clean=all
```

Notes:

- `make modcargo-gen-crates` reads upstream `Cargo.lock` and prints
  one `MODCARGO_CRATES` line per registry crate, without license
  comments. It needs the new upstream distfile, hence the first
  `make makesum` and `make extract`.
- `make modcargo-gen-crates-licenses` prints the same list annotated
  with the license found in each vendored `Cargo.toml`. It depends on
  the crates being downloaded and configured, hence the second
  `make makesum` after the first candidate is installed. Fix any
  `XXX missing license` entry by checking the crate tarball; do not
  accept it as complete.
- Write to a temporary file first: redirecting into `crates.inc`
  truncates a file that `make` is reading. Check the generator's exit
  status and output before moving the file into place.
- `make modcargo-metadata` regenerates the vendored crate metadata
  after manual crate changes; the wrapper target runs it as the build
  user.
- `sysutils/uutils` is a group of subports, each building one uutils
  project from a single `Cargo.lock`, so the `make modcargo-gen-crates`
  sequence above applies inside each subport directory.  Also refresh
  the pinned revision in the subport `Makefile`: `GH_TAGNAME` for the
  released projects, and `AWK_COMMIT`/`INDEXMAP_COMMIT` or
  `TAR_COMMIT`/`UUCORE_COMMIT` plus the matching `DIST_TUPLE` entries
  for the unreleased ones.
- If a dependency must stay at a version newer than what upstream
  pins, list it in `MODCARGO_CRATES_UPDATE`; the module runs
  `cargo update --package` for each entry during configure.

Before building, check:

- `WANTLIB`: cargo ports start from `${MODCARGO_WANTLIB}` and add the
  native libraries the crate build links against (for msedit, ICU).
- `LIB_DEPENDS`: native libraries discovered through pkg-config.
- `MODCARGO_FEATURES` and `MODCARGO_NO_DEFAULT_FEATURES` if upstream
  changed its default features.
- Custom targets: msedit sets `MODCARGO_INSTALL = No` and installs
  `${MODCARGO_TARGET_DIR}/release/edit` itself, and defines its own
  `do-test` target.

## Go Ports

Example: `net/xd-torrent`.

`modules.inc` records `MODGO_MODULES` and `MODGO_MODFILES`. Bump
`MODGO_VERSION` in the `Makefile` first. Some ports also carry the
version in `DISTNAME`, `PKGNAME` or `MODGO_LDFLAGS`.

Several Charm ports publish under the `charm.land` namespace with a
major-version suffix. Set `MODGO_MODNAME` to the full module path
(`charm.land/gum/v2`, `charm.land/glow/v3`) and keep `DISTNAME` on the
upstream project name; `lang/go` derives the proxy URL and the extracted
directory from `MODGO_MODNAME`.

Regenerate the module list:

```sh
cd /usr/ports/net/xd-torrent
make clean=all
make makesum
make extract
make patch
make modgo-gen-modules > /tmp/modules.inc
# Inspect /tmp/modules.inc, then install the candidate.
mv /tmp/modules.inc modules.inc
make makesum
```

Notes:

- To find the newest upstream version, run

  ```sh
  make MODGO_VERSION=latest modgo-gen-modules > /tmp/modules.inc
  ```

  The helper resolves the latest version through `proxy.golang.org`
  and prints `MODGO_VERSION = ... # add this to Makefile, not
  modules.inc` on stderr. Put that value in the `Makefile` and rerun
  the target.
- `make makesum` downloads the module `.zip` and `.mod` files listed
  in `modules.inc` into `DISTDIR/go_modules` and updates `distinfo`.
- `MODGO_MODFILES` lists older `.mod` files that are needed to compute
  the build list but are not part of the final module graph. The
  helper fills both lists; do not merge them by hand.
- Update `MODGO_LDFLAGS` when the path of the upstream version
  variable changes. `devel/github-cli`, `devel/crush` and
  `devel/checkmake` inject version and build metadata this way.
- For ports with `DIST_TUPLE` replacements (`devel/github-cli` replaces
  `survey` with a patched fork), refresh the pinned commit and check
  whether the `pre-build` replace is still needed.
- Recheck `WANTLIB` (`c pthread` is typical), `RUN_DEPENDS` (for
  example `net/i2pd` for xd-torrent) and `post-install` hooks such as
  symlinks and generated manual pages.

## Cabal Ports

Examples: `devel/fourmolu`, `net/simplexmq` and `net/simplex-chat`.

`perl tools/check-simplex-parity.pl`, from the overlay root, compares
the shared source pins, patch targets and hunks, and Cabal helper behavior
before either SimpleX port is copied to the official tree. It allows the
Perl::Tidy end-of-block comments in the merge helper. The parity tool
checks shared Warp patches when both ports use the same source. Each
port can carry additional patches for its own applications and tests.

When regenerating the SimpleX manifests on OpenBSD, record the exact
GHC and cabal-install versions used and the effective Hackage index-state
from the solver or configuration. If the solver used the latest index
without a resolved timestamp, record that fact and the observed index
identity separately. A wall-clock timestamp alone is not an index-state.
The following optional report prints this provenance and fingerprints of
the current recipe, manifest, and checksums to standard output. Substitute
the evidence from the actual generation, rather than the current host's
versions if these differ.

```sh
perl tools/check-simplex-parity.pl \
    --ghc-version "$ghc_version" --cabal-version "$cabal_version" \
    --index-state "$effective_index_state"
```

`cabal.inc` records `MODCABAL_MANIFEST`, the Hackage dependency set.
Each port has its own `cabal-inc` target. `net/simplexmq` and
`net/simplex-chat` merge executables and test plans through
`files/cabal-deps-merge.pl`; `devel/fourmolu` filters the bundler output
and replaces its `cabal.inc`. All three write the manifest themselves.

Bump the following before regenerating:

- `GH_TAGNAME`, `V` and `DISTNAME` for the upstream release.
- `MODCABAL_STEM` and `MODCABAL_VERSION` for the package version on
  Hackage. It can differ from the upstream release version.
- `MODCABAL_EXECUTABLES` if the executable set changed.
- Both ports carry `NETWORK_V`, `UNIX_TIME_V`, and `ENTROPY_V` for their
  version-specific patches. Chat also carries `WITHERABLE_V` for its
  locally extracted package. Check that the selected HTTP/2 and TLS
  versions satisfy the new manifests before regenerating Cabal metadata.
- The `DIST_TUPLE` commit hashes for the vendored GitHub dependencies.
  When upstream adds a `source-repository-package` fork, pin it with
  `DIST_TUPLE` and add its package path instead of allowing a build-time
  Git fetch. Pin every git submodule of that fork as an additional
  `DIST_TUPLE` entry; GitHub archive downloads do not include submodules.
  Use `GH_COMMIT` with the cabal package version when the referenced
  simplexmq commit has no release tag.

Regenerate the manifest:

```sh
cd /usr/ports/net/simplexmq
make clean=all
make makesum
make extract
make patch
make cabal-inc
make clean=all
make makesum
make extract
make patch
```

Notes:

- The first `make makesum` records checksums for the new upstream and
  `DIST_TUPLE` snapshots; `make patch` then prepares the source that
  `cabal-inc` inspects. The second one adds the Hackage tarballs listed
  in the new `cabal.inc` and drops stale entries.
- `make cabal-inc` runs `cabal update`, computes the executable and
  test build plans, and writes `cabal.inc` in the port directory. It
  requires network access, `devel/cabal-install`, `lang/ghc` and
  `cabal-bundler`.
- For `devel/fourmolu`, `cabal-inc` filters the bundler's duplicate
  `MODCABAL_STEM` and `MODCABAL_VERSION` lines and replaces `cabal.inc`
  itself. Inspect the result and run `make makesum`.
- `CABAL_INC_HOME` keeps the temporary cabal home inside `WRKDIR`.
  `CABAL_INC_SKIP` and `CABAL_INC_EXTRA` control which packages are
  replaced by patched sources or forced to a fixed version.
- Dependency patches may be skipped during `cabal-inc` when their
  tarballs are not fetched yet; they are applied by the next clean
  `make patch`, which is part of the validation workflow.
- When a patched dependency moves to a new version, update the
  matching `*_V` variable and refresh the patch files that reference
  its path (`TLS_PATCHES`, `HTTP2_PATCHES`, the cryptostore, aeson,
  network, unix-time and entropy patches). The `find ... -name '*.hs'`
  loop in `post-patch` normalizes line endings before the dependency
  patches are applied.
- Keep the `cabal.project.local` stanzas, any `allow-newer` setting and
  the `*_CABAL_*` option variables consistent; they are assembled in
  `post-patch`, `cabal-inc` and `do-test`.
- When both SimpleX master tips are updated and Chat's Cabal pin remains
  older than standalone `simplexmq`, set `SIMPLEXMQ_INDEPENDENT = Yes`
  only in `net/simplexmq`, keep Chat's vendored commit and
  `files/simplexmq/` patch copy at its own pin, and regenerate the
  standalone patches against its own commit. A module removed from
  `simplexmq.cabal` shifts the hunk offsets of `patch-simplexmq_cabal`
  even when the bounds are unchanged; regenerate it from the new archive.
- Replay the shared `files/entropy/patch-entropy_cabal` against the
  Hackage revision 1 `.cabal` file installed by `devel/cabal`, not the
  original tarball `.cabal`; the patch hunks are relative to that
  revision.

These ports have deep dependency trees, so a clean build takes a long
time (`net/simplexmq` builds two servers and a library and is around
two hours on amd64 with four jobs). Run the test suite with:

```sh
make test
```

The test plan must have been produced by the last `cabal-inc` run; the
first run needs network access for test-only dependencies.

### GHC, cabal-install and cabal-bundler links

Both bootstrap scripts verify staged inputs before compiling. In a
disposable work tree, remove one staged revision symlink and check that
the build fails on that file without downloading it. Restore the link and
repeat with networking disabled. The separate Hadrian `fetch` command
remains available to maintainers preparing a new bootstrap archive.

These three ports share one Haskell package set.  Update `lang/ghc`
first, then align `devel/cabal-install` and `devel/cabal-bundler` with
its boot packages.  Record the bootstrap compiler version
(`BIN_VER`), the selected GHC `MinBootGhcVersion`, and the upstream
`hadrian/bootstrap/plan-bootstrap-*.json` basis.

- `lang/ghc` bootstraps hadrian with `files/plan-openbsd.json`.  For
  every Hackage plan dependency, ship its tarball and revision
  `.cabal` file (revision 0 included) through `DISTFILES.hs`/`distinfo`
  and stage them as `_build/tarballs/<package>.cabal` before running
  `bootstrap.py`.  Do not keep a stale `hadrian-sources` noextract
  archive when the selected source's plan adds fields or package
  versions.  Regenerate the plan and sources archive on OpenBSD if the
  bootstrap target changes.
- `devel/cabal-install` uses its own `bootstrap/bootstrap.py` with
  `files/openbsd.json`.  Keep the plan and `_MANIFEST` in sync with the
  selected source: 3.18.x builds its matching local `Cabal`,
  `Cabal-syntax`, `Cabal-hooks`, `cabal-install-solver`, `hooks-exe`,
  and `cabal-install` components plus the Hackage dependencies from
  upstream's bootstrap plan.  Verify package bounds against `lang/ghc`'s
  boot libraries; do not carry a prior release's pruned plan or
  compatibility patch series forward.  An intentionally selected older
  release needs `EPOCH` above the official epoch.
- `devel/cabal-bundler` uses `devel/cabal` and `cabal.inc`.  Patch its
  `cabal.project` `index-state`, package bounds, and minimal
  `allow-newer` entries; every manifest revision must match that
  index-state.  Do not move to a dependency that requires a newer
  `Cabal-syntax` API than `lang/ghc` supplies.  Keep the selected
  `GH_COMMIT` and bump `REVISION` above the official effective value
  when the local packaging differs.

On a non-OpenBSD host, do not regenerate or hand-edit `distinfo`,
`cabal.inc`, `pkg/PLIST`, or other generated metadata.  Name the exact
OpenBSD targets that must refresh the stale files (`make makesum`,
`make update-plist`, and `make cabal-inc` or the port's documented
manifest regeneration command; `devel/cabal-bundler` uses upstream
`cabal-bundler` over the plan).  Replay all patches on pristine
extractions with zero fuzz and run the style checker; native configure,
build, `port-lib-depends-check`, package, and runtime tests remain
outstanding until run on OpenBSD.

## Validation Checklist

- [ ] Version variables bumped in the `Makefile`.
- [ ] Generated file regenerated with the module target.
- [ ] `make makesum` run in the order the module section describes and
      `make checksum` verified.
- [ ] `make patch` applies cleanly, stale patches dropped.
- [ ] Patches follow the repository format (one target file, `Index:`
      header, `diff -u -p` output, comment at most 72 columns, and an
      SPDX identifier only when established).
- [ ] `make update-plist` run if the installed file set changed.
- [ ] `make port-lib-depends-check` passes.
- [ ] `make package` succeeds.
- [ ] `make test` (or the documented `do-test` target) passes where
      available.
- [ ] Package installs and the main binaries start.
