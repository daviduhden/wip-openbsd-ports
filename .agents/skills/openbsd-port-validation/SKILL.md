---
name: openbsd-port-validation
description: Validate an OpenBSD port through fetch, checksum, extract, patch, configure, build, fake, PLIST, dependency, package, and functional test stages, with honest evidence of what was actually run.
---

# Validate an OpenBSD port

Use this skill before delivering, synchronizing, or claiming that a port
change works. It applies to new ports, updates, dependency refreshes, patch
rewrites, and packaging changes. Do not use it as a substitute for reading the
change or for an authorized runtime test. A validation run installs
dependencies, writes work directories, and can modify the host; obtain the
needed authorization first.

## Prerequisites

Use a matching OpenBSD base, ports tree, package repository, and architecture.
Confirm `WRKOBJDIR`, `DISTDIR`, `PACKAGE_REPOSITORY`, and the privileged
helper configured for the tree. Read the port's Makefile and generated
includes. Inspect `git status` and preserve uncommitted work before any clean
or replacement.

Choose the smallest validation that answers the question, then state the
limits. The stages below are cumulative; skipping one does not invalidate the
earlier ones, but it must be reported. If execution is prohibited or the host
is not a matching OpenBSD system, stop after the static checks and report the
build, package, and runtime validation as outstanding.

## Procedure

### 1. Static and metadata checks

The manual [OpenBSD port metadata workflow](../../../.github/workflows/port-metadata.yml)
uses `check` by default on `main` against a signed release tree. It runs
the preflight, applies the overlay and checks service script syntax.
For SimpleXMQ and XD inspect the merged account registry and the output of
`make print-plist` with OpenBSD's packing list parser. Verify the supported
executables and services, default file ownership, and explicit ownership and
modes on every service directory. Review build flags, the notification
service scope and the XD socket setting when adding or renaming targets.
The query omits dependency and file checks performed during packaging.
Use `service-tests` to inspect the full patched hw-probe source and test
the XD RPC loader on synthetic files. Confirm the daemon source digest
after reviewing the Unix socket creation sequence. Test both enabled and
disabled RPC. The separate socket mode check exercises the kernel and
does not run the daemon. Keep both checks out of the artifact transfer.
Compare `make show=MAKESUMFILES` with both SHA256 and SIZE file names in
`distinfo`. Report pre-existing mismatches separately from new ones.
A matching list still needs native `make checksum` for the file contents
and the stages below for package and runtime validation.

For an explicitly requested regeneration, review the
[candidate procedure](../../../docs/UPDATE.md#manual-metadata-candidates).
Confirm the run SHA, port, upstream digest and output names before reviewing
the diff. Record the stages actually reached. In particular, Swival's
standalone patch replay leaves native extraction and patching pending.
The guest also runs `tools/check-swival-auth.py` on the patched request
handler. The fixture checks authorization before body reads and session
creation. Keep the upstream tests for the real HTTP and CLI integration.
SimpleX artifacts are retained before the final companion check. Confirm
both parity results separately and require passing parity with both
manifests in their intended state. Check that each Cabal package name
occurs once. The candidate checker rejects duplicates, including rows
from different plans or extra sources with a different version.

```sh
make show=PKGNAME
make show=PKGNAMES
make show=BUILD_DEPENDS
make show=LIB_DEPENDS
make show=RUN_DEPENDS
make show=TEST_DEPENDS
make show=WRKSRC
make show=PATCHDIR
make checksum
```

Check the repository patch format for every touched patch:

```sh
ksh .agents/skills/openbsd-port-patches/scripts/check-patch-style.ksh \
    $(find category/port/patches category/port/files -name 'patch-*' 2>/dev/null)
```

`make checksum` verifies the recorded `distinfo`; `make makesum` **rewrites**
it. Use `makesum` only when the new inputs were reviewed and the intent is to
update the checksums. Check the diff and the upstream provenance either way.
For a port using generated manifests, confirm the include is present and was
produced by its module target, not hand-edited.

Without a native host, reconstruct a changed patch series in a `mktemp -d`
directory: extract the pristine distfile, apply each `patches/patch-*` in
sorted order with `patch -p0`, and compare the tree with the edited result.
Also confirm that every `Index:` path exists and that no two patches target
the same file. This proves application and duplicate detection statically; it
does not replace `make patch` or a build. For a collection-wide static-only
audit, follow the report contract in
[openbsd-port-security](../openbsd-port-security/SKILL.md); static patch
replay, style checks and parser checks do not satisfy build, package or
runtime validation stages.

For shell or Makefile changes, run `sh -n` on every touched shell helper,
`shellcheck -s sh` when available, and `perl -c` on touched Perl files. Search
the changed files for `perl -e`, `perl -E`, `python -c` and heredoc-embedded
code; build-only helpers belong in `files/` and normal repository tools in
`tools/`. These checks are static and do not prove OpenBSD `make` behaviour.

For a sandbox change, inspect every reconstructed promise string and
`execpromises` argument. Confirm that no new policy contains `exec` or
`error`, that existing uses were removed or explicitly reported as remaining,
and that an executed child is not described as confined by the parent. These
are source checks, not runtime proof.

### 2. Fetch and extract

```sh
make fetch
make checksum
make extract
make show=WRKSRC
```

`fetch` writes to `DISTDIR` and may use the network. `extract` installs ports
dependencies when needed. Inspect the extracted source root and confirm the
port patches will be applied relative to it.

### 3. Patch, configure, and build

```sh
make patch
make configure
make build
```

A failed patch can leave a partially modified work directory. Read rejects and
logs before retrying; do not assume a second `make patch` is meaningful. Read
the configure log for accidentally detected libraries and disabled features.
`build` proves compilation only, not installation or runtime behavior.

### 4. Fake installation and package

```sh
make fake
make update-plist
make port-lib-depends-check
make package
```

`fake` populates `WRKINST`. `update-plist` proposes a packing list from that
tree; review every change instead of accepting it. `port-lib-depends-check`
compares built linkage with `WANTLIB` and `LIB_DEPENDS`; it cannot see
libraries loaded with `dlopen(3)`. `package` proves package assembly, not that
the package installs or that the service works.

For `MULTI_PACKAGES`, check every `PLIST-*` and the subpackage dependencies.
Do not validate only `-main`.

### 5. Package installation and runtime

```sh
doas pkg_add -v /path/to/package.tgz
pkg_info -L pkgname
```

Installation and removal change the host. Use an isolated test host or an
explicitly authorized environment. Verify that files land where the PLIST
says, that samples are created without overwriting user configuration, that
owners and modes are correct, and that `pkg_delete` leaves no unexpected
files. Never install privileged software or enable a service merely to make a
documentation check pass.

For a CLI, test `--help`, `--version`, and a representative non-destructive
operation. For a daemon, test configuration validation, initialization,
`rcctl start`, status, reload if supported, and `rcctl stop`; inspect logs and
the process user. For a GUI, verify that it starts and exits without a missing
library or display error. State which of these were actually run.

### 6. Tests

```sh
make test
```

`make test` is the framework target and prepares `TEST_DEPENDS`. `make do-test`
runs the port's own target and can bypass that setup; use it only when the port
documents the behavior you need. Some suites need network access or a live
service. Record that explicitly. A skipped test, an unsupported exit status,
and a test that only checks compilation are not passes.

### 7. Review the result

```sh
git diff --check
git status --short
git diff --stat
```

Confirm that only intended files changed. Inspect generated includes,
`distinfo`, `pkg/PLIST*`, patches, `pkg/README`, and rc.d scripts together.
Report the exact commands, host/release/architecture, work directory, and
failures. If a stage was not run, say so.

For collection-wide updates, reconcile the final table with the authoritative
inventory from the update skill. Require a source comparison and a patch
disposition for every row; distinguish pending investigation from a port
verified to need no source change. Check that no reserved generated file was
modified when the task defers regeneration, even if an official copy exists.
List pending native targets per port rather than reporting the collection as
package-ready on the strength of static checks.

The canonical agent-knowledge validator discovers instruction files even
inside ignored source extractions. If imported upstream AGENTS/SKILL files
cause unrelated structure/link failures, keep them out of the maintained
instruction review. Validate an isolated local Git clone containing the
exact HEAD baseline, the complete tracked worktree diff and all non-ignored
untracked files. Preserve deletions and file modes, compare that snapshot
with the original, and run the unchanged validator there. Record both the
original failure and the isolated result; do not weaken the shared rules or
rewrite upstream instruction files to make them pass.

### Explicit no-execution audit boundary

When the user prohibits project execution and tests, do not invoke configure,
compiler/linker commands, project help/version probes or test suites. Even
`perl -c` can run upstream `BEGIN` blocks; inspect such project scripts as
text instead. Source extraction, diff generation, patch application, repository
patch-format checks and the unchanged agent-knowledge validator are static
maintenance operations. Record omitted contract tests as not run, rather than
claiming the usual complete maintenance check set passed.

Compare maintained paths against an immutable pre-task worktree hash inventory
so earlier uncommitted changes are not attributed to the audit. Inspect new
untracked files as well as the full Git diff. Check that reserved `distinfo`,
`PLIST*`, `*.inc` and CVS metadata remain byte-identical to that baseline.
A complete individual source review can coexist with unresolved hardening;
report those two conclusions separately and name every remaining blocker.

### Shell and Perl maintenance checks

When the maintainer validators are available, run `validate-shell --check .`
and `validate-perl --check .` from the overlay root. Inspect their reported
logs for formatter differences, linter findings and skipped tools.
Limit formatting changes to repository scripts, then rerun both checks.
When correcting Perl return warnings, check list-context callers for
argument shifting and keep file permission masks explicitly octal.

### Collection tooling and stage evidence

Use an explicitly selected, isolated checkout for collection builds. Start
with the read-only port preflight and account for each reported blocker.
Verification uses the recorded checksums and packages into the selected
build environment. Request dependency regeneration, packing-list updates,
CVS refresh and package installation as distinct operations. Native make
may still prepare dependencies for a package build, so keep the package
environment isolated and record its snapshot.

Report the first failed prerequisite for each blocked port. Treat dry-run
output as a plan. Keep performance measurements comparable by holding the
snapshot, selected ports, cache state and job count constant. See
[BUILDING.md](../../../docs/BUILDING.md) for the measurement procedure.

### Native regeneration backlog

When maintaining `audit/generated-manifests`, reconcile its rows with
`fetch-ports.ksh --list` and the latest update/security handoffs. Replace stale
current-state summaries instead of accumulating contradictory snapshots.
Distinguish absent or empty files, known regeneration pending, and files whose
freshness still needs checking. File existence is not validation; a source
patch alone does not require new checksums or dependency manifests. Preserve
unclosed older work, recognize every MULTI_PACKAGES list and inherited module,
and list native build/package checks separately from regeneration. Record new
installed README entries, blockers and module-specific regeneration targets;
never close a native regeneration or build item without native evidence.
Keep this ignored backlog
as documentation, outside the installable port inventory and Git submissions.

Present the backlog as a manual work queue: group missing files, dependency
regeneration, source/package metadata and verification-only work. Spell out
per-port actions and filenames instead of requiring readers to decode status
letters or wide tables. Include module-specific commands, manual review
checkpoints, prerequisites and completion evidence; keep every inventory row
and its original pending state when reorganizing the document.

When cleaning audit artifacts, preserve explicitly retained handoffs byte for
byte and remove disposable trees without following symlinks outside `audit/`.
Deleting logs or source extractions does not close native validation items;
keep their pending status in the retained backlog.
Before removal, consolidate current versions, exact coupled pins, known
manifest mismatches and outstanding functional/security checks from the
superseded reports into the retained handoff. Remove references to artifacts
being deleted and distinguish historical static results from retained raw
evidence. Verify inventory coverage and pending states before deleting any
source report. If the update has been committed, replace provisional Git
references with the final revision and record the commit range and validation
results. Retain the selected version for every inventory row and the immutable
official reference so the queue stays interpretable without deleted tables.
When later work changes a port's source selection, retain that latest decision
instead of reviving an earlier rejected-candidate status. Record selection
and native readiness separately: preparing a newer source does not resolve
its outstanding compiler, generated-file, build or runtime blockers.
Do not preserve obsolete claims that source archives or logs remain available.
After updating the handoff, record its hash, delete only
non-retained immediate children of the audit root without following symlinks,
and confirm both its unchanged hash and the final directory contents. Keep
cleanup validation logs outside the directory being reduced to one file.

## Evidence levels

| Level | Evidence | What it does not prove |
| --- | --- | --- |
| Static | Makefile parsing, `show=`, `checksum`, diff review, `portcheck` | Build, package, runtime |
| Built | `configure` and `build` succeed | Installation layout, packaging |
| Packaged | `fake`, `update-plist`, `port-lib-depends-check`, `package` succeed | Package installation, service behavior |
| Installed | Package installs and files match PLIST | Functional correctness |
| Functional | CLI/daemon/GUI exercised on OpenBSD | Untested paths and configurations |

## Acceptance and diagnosis

Accept only when the claimed level is supported by captured output. A clean
`git diff --check` is not a build. A successful package is not a working
service.

- **SimpleX build and test logs:** Match the logged version and vendored
  source pins to the checkout before porting a fix. GHC can label a C
  compiler diagnostic as an error even when the underlying message is a
  warning and the component completes. For type errors in tests, check
  both Cabal package identity and the types exposed by locally patched
  modules. Set shared record fields at a named constructor when building
  test parameters. When rebasing cleanup patches, check the selected
  source's imports and exception helpers, including cancellation behavior.
  If `pkg_create` rejects a declared account after linking, check
  the target tree's `infrastructure/db/user.list` and the overlay account
  merge before changing the port.
- **GHC and Cabal bootstrap plans:** A zero-fuzz patch replay proves only
  that the series applies, not that `hadrian` or `bootstrap.py` can build
  the selected plan. A host Cabal dry-run can check package bounds for a
  bootstrap plan, but it is not build or package evidence. On OpenBSD verify
  every Hackage tarball and revision `.cabal` hash, the `BIN_VER`
  `MinBootGhcVersion` match, bootstrap package-db resolution, and the
  resulting `PLIST`, `WANTLIB`, and package contents. A statically derived
  GHC PLIST can miss generated bindist files, RTS headers,
  profiling-dynamic ways, or version-specific docs; regenerate it with
  `make fake` and `make update-plist` before claiming packaging validation.
- **Discovery reports and dependency dry runs:** `tools/detect-new-versions.pl`
  and host Cabal/PyPI metadata queries are static discovery only. Rate-limit
  or lookup-error entries need manual upstream tag/release confirmation, and
  a successful solver dry-run does not prove dependency buildability or
  runtime compatibility on OpenBSD. Record deferred `distinfo`, `*.inc`,
  and packing lists explicitly rather than treating unchanged files as
  validated.
- **Checksum failure:** compare the upstream URL, filename, and recorded
  version. Do not overwrite `distinfo` until the new input is identified.
- **Configure picks up an undeclared library:** add the dependency or disable
  the option; retest in a clean tree. A bulk build on a machine without the
  package is the useful check.
- **`port-lib-depends-check` reports a missing library:** inspect the actual
  linkage and the dependency's package; do not silence it with an unrelated
  `WANTLIB` entry.
- **`update-plist` removes files:** determine whether the build stopped
  installing them or whether the PLIST was wrong. Do not re-add blindly.
- **A service starts manually but not through rcctl:** check `daemon`,
  `daemon_user`, `daemon_execdir`, `rc_bg`, environment handling, ownership,
  and writable state directories.

## References

- [OpenBSD ports testing](https://www.openbsd.org/faq/ports/testing.html)
- [bsd.port.mk(5)](https://man.openbsd.org/bsd.port.mk.5),
  [pkg_create(1)](https://man.openbsd.org/pkg_create.1),
  [pkg_add(1)](https://man.openbsd.org/pkg_add.1),
  [rc.subr(8)](https://man.openbsd.org/rc.subr.8)
- Repository: `docs/BUILDING.md`, `docs/UPDATE.md`, and the port's `pkg/`
  files.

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
