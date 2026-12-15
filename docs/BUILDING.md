# Building and Testing These Ports on OpenBSD

Ports use the same `category/port` layout as the OpenBSD ports tree,
including nested subports grouped under a shared directory
(`category/group/port`, like `sysutils/uutils/awk`). The installable
paths and their categories are whatever the helper reports; do not rely
on a static category list:

List the installable paths without checking out or changing anything:

```sh
./fetch-ports.ksh --list
```

Ports creating daemon accounts also need their entries from `user.list`.
The copy helper merges the entries for the selected ports into the cloned
tree, preserving upstream entries and refusing conflicting IDs or account
names. Do not overwrite a newer tree's complete registry with this
repository's snapshot.

## Prerequisites

Configure the ports tree in the usual OpenBSD way:

- set `WRKOBJDIR`
- set `DISTDIR`
- set `PACKAGE_REPOSITORY`
- use `doas` or `sudo` as your privilege helper

Use `--copy-only` to install ports into an existing CVS or Git checkout.
It does not check out a tree, create system accounts or change host
configuration. Omit the port arguments to copy all ports:

```sh
doas ./fetch-ports.ksh --copy-only /usr/ports net/simplexmq net/simplex-chat
doas ./fetch-ports.ksh --copy-only /usr/ports
```

The helper stages the complete selection, including shared group files and
the merged account registry, before publishing any port. It serializes copies
to the same tree with `.wip-overlay.lock`. Use a tree on one filesystem and
exclude concurrent updates by CVS, Git or other maintenance tools.

The transaction directory is `TREE/.wip-backups/overlay.XXXXXXXX`.
Its `old/` subtree retains prior files at their tree-relative paths. Nested
CVS metadata is carried forward. The latest CVS change lists remain in
`TREE/.wip-changes/`. They omit CVS metadata and describe each replaced port
relative to its own root. Shared group files are backed up separately from
port contents. The helper preserves unrelated sibling ports and rejects
account conflicts before publication.

On a handled failure the helper attempts to restore the prior tree.
After an abrupt interruption, inspect the transaction's `started`,
`created-dirs`, `old/`, `new/` and `committed` marker. Keep the lock and
transaction until recovery is complete and the other invocation has exited.
Work from the started paths in reverse order. If the new slot is absent,
move the published path back to the new slot, then restore any old slot.
Remove only empty directories listed in `created-dirs`, in reverse order.

The default invocation prints usage. To obtain an official checkout in a
previously unused destination, run `ksh fetch-ports.ksh --bootstrap NEW_TREE`
from a trusted parent directory. Host configuration and accounts are managed
separately. The overlay source is the directory containing the script unless
`WIP_OPENBSD_PORTS_DIR` specifies another directory.

Every patch has one target file, one `Index:` header with a relative
path, and a short comment above the header wrapped to 72 columns. Patches
are generated with `make update-patches`, which uses `diff -u -p`, writes
`--- path.orig` / `+++ path`, and names the file `patch-...`. New files use
`--- /dev/null`. Dependency sources requiring LF conversion are normalized
with `dos2unix` before dependency patches. Check changed patches with
`.agents/skills/openbsd-port-patches/scripts/check-patch-style.ksh` and
apply them with a fresh `make patch`.

## General Workflow

From the port directory:

```sh
make clean
make fetch
make checksum
make extract
make patch
make configure
make build
make fake
make port-lib-depends-check
make package
```

Not every target is always useful for every port, but this is the
standard order when you are validating an existing version. Run
`make update-plist` separately when the staged package inventory has changed
and the packing list is intentionally being regenerated. Use
`make makesum` only when the downloaded inputs changed and the new
checksums have been reviewed; it rewrites `distinfo` instead of
verifying it. `make test` runs the framework test target after preparing
`TEST_DEPENDS`; `make do-test` invokes the port target directly.

## Collection tools

Use an explicitly selected OpenBSD checkout and package environment for
collection verification. A matching base, ports snapshot and package
repository are prerequisites.

```sh
perl tools/port-preflight.pl --official-tree /path/to/ports net/simplexmq
perl tools/bulk-build.pl --ports /path/to/ports --only net/simplexmq
perl tools/gen-manifests-and-test.pl --ports /path/to/ports --only net/simplexmq
```

`bulk-build.pl` overlays the selected ports. `gen-manifests-and-test.pl`
expects the overlay to be present already. In a native tree its `--all`
selection means the overlay inventory. Both tools verify the recorded digests
and default to the `package` target. OpenBSD make can install prerequisites
during a build, so use an isolated native package environment.
Select `--regenerate` only after reviewing changed download inputs. Select
`--update-plist` to run fake and regenerate packing lists before packaging.
CVS refresh and installation of the resulting port are explicit actions.
Dry runs write planning logs and label simulated stages.

`detect-new-versions.pl` reports published GitHub releases and eligible
registry versions. A missing in-range candidate or failed lookup needs
manual review. Use the source-selection procedure in [UPDATE.md](UPDATE.md)
before changing a port.

## Updating Ports

Ports that use `devel/cargo`, `lang/go` or `devel/cabal` keep generated
dependency data next to the `Makefile`. The actual set is not fixed; find
it instead of relying on a list here:

```sh
git ls-files '*/crates.inc' '*/modules.inc' '*/cabal.inc'
```

`sysutils/uutils` is a group of subports, each building one project and
keeping its own `crates.inc`. Other ports use `crates.inc`,
`modules.inc`, or `cabal.inc` according to the module present in their
`Makefile`.

Never edit these files by hand. Regenerating them needs network access,
while the regular build must stay offline. Write generator output to a
temporary file and move it into place only after checking the exit status
and contents; redirecting directly into an include can truncate it.
`devel/fourmolu` filters its generator output and replaces `cabal.inc`
itself, while the SimpleX ports merge executable and test plans through
`files/cabal-deps-merge.pl`. The short form for each module:

```sh
# devel/cargo, for example editors/msedit
make clean
make makesum
make extract
make patch
make modcargo-gen-crates > /tmp/crates.inc
mv /tmp/crates.inc crates.inc
make clean
make makesum
make extract
make patch
make configure
make modcargo-gen-crates-licenses > /tmp/crates.inc
mv /tmp/crates.inc crates.inc

# lang/go, for example net/xd-torrent
make clean
make modgo-gen-modules > /tmp/modules.inc
mv /tmp/modules.inc modules.inc
make makesum

# devel/cabal, for example net/simplexmq
make clean
make makesum
make patch
make cabal-inc
make makesum
```

Each `sysutils/uutils` subport builds a single project from a single
`Cargo.lock`, so the regular `make modcargo-gen-crates` sequence above
applies inside its directory.  Refresh the pinned revision in the
subport `Makefile` first: `GH_TAGNAME` for the released projects, and
`AWK_COMMIT`/`INDEXMAP_COMMIT` or `TAR_COMMIT`/`UUCORE_COMMIT` plus the
matching `DIST_TUPLE` entries for the unreleased ones.

[UPDATE.md](UPDATE.md) has the complete procedure: which version
variables to bump, how to refresh patches, and how to validate the
result.

## Monero

The Monero port is a CMake-based C++ port.

Recommended workflow:

```sh
cd /usr/ports/net/monero
make clean
make fetch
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

Notes:

- `make configure` is the first useful gate for CMake dependency
  problems.
- `make port-lib-depends-check` catches missing or extra shared-library
  deps.
- `make update-plist` should be run after `fake` whenever installed
  files change.
- The current OpenBSD port disables Monero stack-trace detection via
  the `DEPENDS` CMake path, so `configure` should not try to resolve a
  standalone `libunwind` package on this tree.

## XD Torrent

The XD torrent port is a Go port and uses `modules.inc` for vendored
module metadata.

Recommended workflow:

```sh
cd /usr/ports/net/xd-torrent
make clean
make fetch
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

When upstream `go.mod` or `go.sum` changes:

```sh
make modgo-gen-modules > /tmp/modules.inc
mv /tmp/modules.inc modules.inc
make makesum
```

Notes:

- `modules.inc` is the file that records the module list and
  replacement module hashes used by the OpenBSD Go ports
  infrastructure.
- `make port-lib-depends-check` is still worth running because the
  final binary may link against native libraries even when the source
  is Go.
- `make update-plist` is needed if the binary set or installed
  symlinks change.
- See [UPDATE.md](UPDATE.md) before bumping the version; it covers the
  full `modules.inc` regeneration and module checksum workflow.

## MS Edit (editors/msedit)

The MS Edit port is a Rust port that uses the `devel/cargo` module and
records its crate set in `crates.inc`.

Recommended workflow:

```sh
cd /usr/ports/editors/msedit
make clean
make fetch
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

Notes:

- `crates.inc` is generated with `make modcargo-gen-crates` and
  `make modcargo-gen-crates-licenses`; see [UPDATE.md](UPDATE.md) for
  the update procedure.
- `MODCARGO_INSTALL` is `No`; the `edit` binary and the license file
  are installed by the port's own `do-install` target.
- ICU is loaded with `dlopen()`; `MODCARGO_ENV` pins the library
  sonames and disables upstream's renaming auto-detection.
- The port defines its own `do-test` target that exercises the `edit`,
  `lsh` and `stdext` crates.

## SimpleXMQ (net/simplexmq)

The SimpleXMQ port uses the `devel/cabal` module and builds two
servers as well as a Haskell client library. It pins several vendored
GitHub dependencies via `DIST_TUPLE` and patches them from `files/`.

The `cabal.inc` file is generated by the `cabal-inc` target (run
manually when the port is refreshed). The target uses `cabal-bundler`
from Hackage to produce the `MODCABAL_MANIFEST`.

A dedicated `_simplexmq` user and group are created for running the
servers. See `pkg/README` for server initialization instructions.

### libressl / ED448

XFTP server initialization requires `--sign-algorithm ED25519` because
LibreSSL does not export ED448. The ED448 fallback is documented in
`pkg/README` and in the rc.d scripts.

### cabal-inc regeneration

When upstream releases are updated or `MODCABAL_MANIFEST` drifts:

```sh
cd /usr/ports/net/simplexmq
make clean
make makesum
make patch
make cabal-inc
make makesum
```

The first `make makesum` records the new upstream and `DIST_TUPLE`
checksums; `cabal-inc` then rewrites `cabal.inc`; the second one adds
the Hackage tarballs from the new manifest to `distinfo`. See
[UPDATE.md](UPDATE.md) for the complete version-bump procedure.

### Testing

```sh
cd /usr/ports/net/simplexmq
make do-test
```

This runs the upstream test suite (`simplexmq-test`) using
`cabal v2-test`. The standalone port relaxes the GHC boot-package bounds
in `simplexmq.cabal` and does not use `allow-newer: *`; Chat still keeps
its bound relaxation. Network access is required on the first test run to
download test-only dependencies.

Build time (reference): ~2 hours on amd64 with 4 jobs.

## SimpleX Chat (net/simplex-chat)

The SimpleX Chat port is a client-only build that depends on a
patched, vendored copy of the simplexmq library. It uses the
`devel/cabal` module.

### Relationship to simplexmq

The client port vendors the exact simplexmq commit selected by its
upstream Cabal project through `DIST_TUPLE`. When the standalone port
uses an independent snapshot, verify the two source identities and replay
their patches separately. The standalone port may carry its own dependency
forks, versions, and patch set when its snapshot requires newer
dependencies; the parity checker compares the components still shared.
The terminal build enables `client_library` for the vendored library. The
test plan disables it and uses the pinned Warp sources to exercise server
APIs.

### sqlcipher

The client links against `databases/sqlcipher` at runtime. The build
uses the vendored `direct-sqlcipher` and `sqlcipher-simple` Haskell
bindings. `LIB_DEPENDS` on `sqlcipher` ensures the native library is
available when the binary starts.

### cabal-inc regeneration

```sh
cd /usr/ports/net/simplex-chat
make clean
make makesum
make patch
make cabal-inc
make makesum
```

See [UPDATE.md](UPDATE.md) for the version variables and patch sets to
refresh when upstream moves.

### Testing

```sh
cd /usr/ports/net/simplex-chat
make do-test
```

This runs the upstream test suite (`simplex-chat-test`) using
`cabal v2-test` with `allow-newer: *` bound relaxation.

The suite is run without the `CI` environment variable.  The examples that are
inherently wall-clock sensitive or need an interactive terminal were made
deterministic by the port patches (larger TTLs, synchronous expiry and bounded
polling) or are skipped explicitly; see the comments in
`patches/patch-tests_*`.

### Query plans

`Save query plans` compares the SQLite `EXPLAIN QUERY PLAN` output collected
during the run with the checked-in files, which are platform-specific.  On
OpenBSD they must be regenerated once and installed from `files/`:

```sh
cd /usr/ports/net/simplex-chat
make do-test SIMPLEX_UPDATE_QUERY_PLANS=1
src=$(make show=WRKSRC)
cp "$src"/src/Simplex/Chat/Store/SQLite/Migrations/chat_query_plans.txt files/
cp "$src"/src/Simplex/Chat/Store/SQLite/Migrations/agent_query_plans.txt files/
make clean && make do-test
```

`SIMPLEX_UPDATE_QUERY_PLANS=1` makes the test write the plans without
asserting them.  Until the OpenBSD files are installed from `files/`, the
example only writes the plans and does not assert, so the default
`make do-test` is green.  Once `files/chat_query_plans.txt` and
`files/agent_query_plans.txt` exist, `post-patch` installs them and the
example verifies them (`SIMPLEX_QUERY_PLANS_PLATFORM=1`).

## Node.js and LibreSSL

`lang/node` uses the base-system LibreSSL rather than `security/openssl`.
The port carries a small patch series in `lang/node/patches/` for the
legacy OpenSSL interfaces Node still expects.  Node selects its
`deps/ncrypto` legacy backend because LibreSSL reports
`OPENSSL_VERSION_NUMBER 0x20000000L` and has no `OPENSSL_VERSION_MAJOR`;
do not fake an OpenSSL 3 version to select provider code.

Keep these rules when updating the port:

- Compare against the official `lang/node` port and preserve its OpenBSD,
  V8, CET, pledge/unveil and W^X patches.  Only the eopenssl rpath in
  `patch-common_gypi` is OpenSSL-specific.
- Keep `--shared-openssl`, `WANTLIB += crypto ssl`, and no
  `security/openssl` dependency.  Do not reintroduce `EOPENSSL_*` paths.
- Rebase the LibreSSL patches against pristine upstream sources with
  `diff -u -p`.  Do not patch an already-patched tree.
- `process.versions.openssl` reports `LibreSSL <version>`; test helpers
  must not treat that as an OpenSSL feature level.
- Known unavailable features are documented in `lang/node/README`.
  Do not replace them with permissive stubs.  In particular, keep
  `--secure-heap`, `pskCallback` and asynchronous certificate callbacks
  fail-closed.
- Do not regenerate `distinfo`, `pkg/PLIST`, or generated `*.inc` files
  outside a matching OpenBSD ports tree.

A local Linux build against Homebrew LibreSSL is useful for compile and
runtime work but does not validate OpenBSD linkage, pledge/unveil, W^X,
libc++, or the base LibreSSL ABI.  Repeat `make patch`, `make build`,
`make test`, `make fake`, and `make port-lib-depends-check` on OpenBSD.
The TLS 1.3 first-write retry added for LibreSSL is still unvalidated;
HTTPS must be exercised explicitly before the port is treated as tested.

## Practical Validation

After packaging, the important checks are:

1. `make update-plist` if the installed file list changed.
2. `make port-lib-depends-check` if shared-library dependencies
   changed.
3. `make package` to verify the final package assembly.

For a quick smoke test, install the package and run the main binaries
manually. For Monero, that usually means starting `monerod` or
checking the CLI binaries. For XD, confirm that `XD` and the
`XD-CLI` symlink are present and start with a known config file.

For SimpleXMQ servers, run
`doas -u _simplexmq /usr/local/bin/smp-server init` and then
`doas rcctl start smp_server`. For the SimpleX Chat client, run
`/usr/local/bin/simplex-chat` directly.


## Measuring build performance

Use one OpenBSD snapshot, the matching ports tree and a fixed port selection
covering Cargo, Go, Cabal and C/C++. Record the architecture, memory, CPU,
storage, cache state, source revision and job count. Record native stage
times separately for dependency resolution, fetch, extract/patch, build,
fake and package. Compare a cold run with a warm run on equivalent inputs.
Use native `time -l` for elapsed time, CPU time and peak memory, and compare
the existing serial workflow with the same repeated selection before
changing scheduling. If compilation dominates, evaluate `dpb` on the same
selection in an isolated environment. If discovery dominates, first measure
the effect of sharing inventory and dependency queries.
