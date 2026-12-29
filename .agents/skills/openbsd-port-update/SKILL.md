---
name: openbsd-port-update
description: Update an existing OpenBSD port to a new upstream release or revision, including versions, patches, generated manifests, checksums, PLIST, ABI, dependencies, and regression checks.
---

# Update an existing OpenBSD port

Use this skill for a new upstream release, a pinned commit change, or a
packaged revision that does not change the upstream source. For a new port use
[openbsd-port-create](../openbsd-port-create/SKILL.md); for a dependency-only
refresh use [openbsd-port-dependencies](../openbsd-port-dependencies/SKILL.md).
Do not use this skill to perform an unauthorized install or a global package
upgrade.

## Prerequisites

Read [UPDATE.md](../../../docs/UPDATE.md), [BUILDING.md](../../../docs/BUILDING.md),
and the port's Makefile, distinfo, generated includes, patches, PLIST, and
package files. Record the current version and `REVISION`, the exact upstream
tag or commit, the current work directory, and the installed-package baseline.
Work in a matching OpenBSD tree; a Linux host can inspect files but cannot
establish that the update builds or runs.

Determine every version carrier before editing: `V`, `GH_TAGNAME`, `DISTNAME`,
`PKGNAME`, `MODPY_DISTV`, `MODGO_VERSION`, `MODCABAL_VERSION`, `VERSION`, a
pinned `*_COMMIT`, `DIST_TUPLE` hashes, `MODGO_LDFLAGS`, or a version embedded
in `SUBST_VARS`. A port can use several at once.

## Procedure

1. Record the baseline:

   ```sh
   make show=PKGNAME
   make show=PKGNAMES
   make show=REVISION
   git status --short
   git diff --stat
   ```

   Note any uncommitted user changes and preserve them. Do not run `git reset`,
   `git clean`, or `make clean=all` over work you have not inspected.

2. Read upstream release notes and the full source diff for the new version.
   Always establish the newest stable upstream release and the official
   OpenBSD `-current` version, even when neither appears newer locally.
   Cross-check release listings with tags and the project's changelog or
   download page: a latest-release endpoint can omit newer stable tags.
   Conversely, a numeric tag alone does not establish release stability.
   A release API's `prerelease: false` is also insufficient when its name
   contains an alpha, beta or release-candidate suffix. Check the documented
   channel and exclude development releases unless that port intentionally
   follows one. Recheck tags previously marked as prereleases: upstream may
   promote the same tag, making local warnings obsolete without a version
   change. Compare public source manifests and storage formats with release
   notes describing prebuilt binaries; document private-tree features or
   incompatible formats rather than implying source-package parity.
   When the newest release exceeds a dependency bound, inspect published
   maintenance releases too. A latest-release field can hide a newer patch
   on the compatible branch. Compare each candidate's actual requirements
   with maintained reverse consumers and official external dependencies;
   update coupled exact pins together and record why newer branches remain
   excluded.
   Identify removed or renamed binaries, configuration keys, data formats,
   services, licenses, and dependencies. Check for security fixes that make a
   local patch obsolete. When an official ports update exists, inspect its
   exact CVS/Git commit and compare the port files individually, including
   `Makefile`, `patches/`, dependency subtrees and `pkg/README`/`DESCR`; use
   its generated metadata and patches as reviewed inputs, not as a blind
   directory replacement. Preserve local-only behavior and packaging changes
   unless the new source makes them obsolete. If official `-current` is newer
   than the local port but still older than the selected upstream release,
   record and integrate its valid corrections, then continue to the selected
   upstream release instead of stopping at the official version. Record every
   adopted and declined official change with its reason.

3. Bump the version variables. If the upstream version changes, remove
   `REVISION` or set it to the conventional initial value; a new upstream
   version starts a new package revision. For a customized overlay with an
   official counterpart, compare the official effective `REVISION` and set
   the local value higher to prevent package-name collisions; an omitted
   official value is zero. If only packaging changes and the upstream version
   is unchanged, bump `REVISION` (add `REVISION = 0` when it was absent). Use
   `EPOCH` only when the version ordering genuinely moves backwards, not as a
   substitute for a correct version.

   For an explicit collection-wide request to add `REVISION = 0`, intersect
   the authoritative inventory with the reviewed official tree and initialize
   only missing declarations. Preserve already assigned revisions and leave
   local-only ports alone; adding an initial declaration is not a request to
   reset existing package revisions. Follow an explicit user-selected zero
   even when the usual customized-overlay collision rule would choose a
   higher value, and recheck that rule before packaging. Record the official
   reference and verify every selected Makefile has exactly one declaration.

   For an explicit collection-wide reset to `REVISION = 0` and `EPOCH = 0`,
   update every port in the authoritative inventory, add missing declarations
   when the request covers all ports, preserve the existing operator spacing
   and unrelated lines, and verify every Makefile has exactly one `REVISION`
   and one `EPOCH` declaration with value `0`. Do not interpret the request as
   a version change or as removing local patches. Record the official
   reference and the reset in the handoff.

   When preserving an existing worktree reset to zero, record the affected
   package ordering in the handoff. A lower revision may leave an installed
   higher-revision package ahead of the rebuilt overlay, and an epoch
   decrease affects ordering independently of the revision. With both values
   reset to zero, an installed package carrying a higher revision or epoch
   must be removed or superseded deliberately before publishing; never hide
   that ordering risk by silently restoring a nonzero value.

4. Fetch and review the new inputs before extraction:

   ```sh
   make makesum
   make checksum
   make extract
   ```

   `makesum` rewrites `distinfo` and trusts what it downloaded. Inspect the
   diff, the archive names, and the upstream provenance. Never regenerate a
   checksum to conceal a mismatch or an unexpected redirect.
   If metadata regeneration is deferred, skip `makesum` and inspect the
   selected upstream archive in a fresh temporary tree. Apply this gate
   before the manifest and packaging steps too, even on OpenBSD. An old
   `distinfo` cannot verify a new archive. Use a fresh work directory for
   native checks to avoid removing or reusing the user's existing work.

5. Regenerate any dependency manifest with the module's own procedure in
   [openbsd-port-dependencies](../openbsd-port-dependencies/SKILL.md). Write
   generator output to a temporary file, verify exit status and contents, then
   replace the tracked include. Read each `cabal-inc` recipe: the fourmolu
   and SimpleX helpers replace the manifest themselves, so never redirect
   target output over the include. A new upstream `source-repository-package` fork
   needs a `DIST_TUPLE` pin in the port and a local cabal package path; pin
   each git submodule as a separate entry because GitHub archive downloads
   omit them.

6. Rebase or remove every patch with
   [openbsd-port-patches](../openbsd-port-patches/SKILL.md). A patch that still
   applies may no longer be needed. Update `*_V` variables and dependency
   patch paths when a vendored dependency moves. A clean `make patch` from a
   fresh extraction is mandatory. On a release-only update, still regenerate
   the whole series against the new source: unchanged patch bodies are fine,
   but refresh hunk headers and context, and remove a patch only after
   confirming upstream incorporated its change.

7. Update metadata that follows the source: `WANTLIB`, `LIB_DEPENDS`,
   `RUN_DEPENDS`, `TEST_DEPENDS`, `SHARED_LIBS`, `SUBST_VARS`, installed
   manuals, completions, plugins, and service files. Check the shared-library
   ABI:

   ```sh
   make check-shlib-syms
   ```

   This target needs the matching source tree. An empty result does not prove
   ABI compatibility; read the upstream diff and bump the major version when
   the exported interface changed.

8. Rebuild and repackage:

   ```sh
   make extract
   make patch
   make configure
   make build
   make fake
   make update-plist
   make port-lib-depends-check
   make package
   ```

   Review `pkg/PLIST` after `update-plist`; pay attention to new or removed
   files, `@sample` paths, users, rc.d scripts, and `MULTI_PACKAGES` splits.
   A version bump alone does not justify flattening a subpackage.

9. Run the tests and a real smoke test. `make test` uses the framework's test
   setup; `make do-test` calls the port target directly and may skip dependency
   handling. For daemons, test initialization, start, restart, reload, and stop
   on an authorized host. For GUI ports, at least verify startup and shutdown.
   Record network access needed by the test suite.

10. Finish [openbsd-port-validation](../openbsd-port-validation/SKILL.md) and
    synchronize only the tested result with
    [openbsd-ports-sync](../openbsd-ports-sync/SKILL.md).

## Static analysis with explicitly deferred generated files

Compare release changes before adding module-extracted dependencies to the
working layout. Record pristine archive roots and assembled patch roots
separately, including every dependency identity. A file materialized only in
the newer assembly is not evidence of an upstream addition or build script;
compare it with the corresponding declared input in both releases first.

When the task explicitly defers `distinfo`, `pkg/PLIST*`, or generated dependency
includes such as `crates.inc`, `modules.inc`, or `cabal.inc`, do not regenerate
them or copy replacements from the official tree. You may compare the
official metadata to identify expected changes. Still inspect upstream
manifests and source metadata for changed inputs,
record which artifacts remain stale, and report that the update is not yet
package-ready until those files are regenerated and validated on a matching
OpenBSD ports tree. Static patch applicability can be checked against the exact
upstream source archive in a temporary directory with zero fuzz; regenerate
patches that require offsets or fuzz, and remove patches whose upstream change
makes them unnecessary.

For each deferred update, name every pending `distinfo`, `pkg/PLIST*`, or
generated `*.inc` file and its OpenBSD regeneration target in the handoff.
Never modify those files from a non-OpenBSD host for a task that defers them.
Review the port `Makefile` and `README` even while package metadata remains
pending. The required source comparison in [UPDATE.md](../../../docs/UPDATE.md)
records stable upstream and official `-current` versions, adopted or declined
official changes, and local behavior retained or retired.

When native regeneration can change resolved dependency versions, hand off
the version-specific patch checks alongside the regeneration commands.
Compare the generated manifest with the version and revision expected by
each patch hook before building. For SimpleX, run the parity checker after
regenerating both manifests, then inspect the applied patch logs for each
port. A matching pin in both Makefiles can still point at an obsolete
extraction directory. A checked-in `files/Cargo.lock` is a port input, not
reserved generated metadata: when the selected upstream lockfile and the
patched Cargo manifests are unchanged, retain the reviewed lock and verify
that it still satisfies those manifests instead of replacing it blindly.

Order the native handoff by dependency: regenerate and validate an updated
prerequisite before testing its consumers. For a prerequisite supplied by
the official tree, record its resolved port path, version and package
selection when an exact dependency could prevent installation.

### Codex release and OpenBSD review

For `devel/codex`, compare the exact upstream tag and `Cargo.lock` with the
official current port and every local OpenBSD patch. Trace shell selection,
PTY/process launch, app-server and daemon paths, and fail-closed sandbox
policy before changing patches. Verify `distinfo` and generated Cargo
inventories match that tag; when regeneration is deferred, record the exact
stale artifact and do not call the port package-ready. Preserve explicit
user shell choices and prefer base `/bin/ksh` then `/bin/sh` on OpenBSD.

### Port README placement

Use `pkg/README` for user-facing package notes and begin it with the
standard banner:

```text
+-----------------------------------------------------------------------
| Running ${PKGSTEM} on OpenBSD
+-----------------------------------------------------------------------
```

A top-level `README` is not the OpenBSD convention; keep maintainer-only
build notes in the change handoff or a review artifact, not in an
installed file.  Use the framework variables (`${LOCALBASE}`,
`${SYSCONFDIR}`, `${PKGSTEM}`) rather than hard-coded paths, and keep
service, security and first-run instructions concise.

### Local-only and header-only ports

Some overlay ports have no official `-current` counterpart.  Confirm that
absence from the official tree instead of assuming a local directory is new.
For a single-header port, compare the release tree with the installed file
set, compile one translation unit with the implementation macro enabled, and
keep `pkg/PLIST` unchanged when the header and license are still the only
installed files.

Outside OpenBSD, leave `distinfo`, every packing list and generated `*.inc`
unchanged, including for single-header ports. Record the exact source URL
and pending `make makesum`, `make checksum` and `make update-plist` targets.
An unchanged checksum file after a source bump is deferred metadata, not
evidence that the new source can be fetched through the framework.

### Repository-wide updates

Discover the full selection with `ksh ./fetch-ports.ksh --list` when the
host has no `/bin/ksh`; do not change the script's native shebang to work
around the host. Refresh the official `-current` snapshot to an immutable
commit, diff it against the previous snapshot, and reopen only the affected
ports and shared prerequisites before carrying forward earlier dispositions.
Assign read-only research by disjoint port sets when subagents are
available, require them not to modify the worktree, then reconcile their
source and official-tree evidence before editing. Keep a row for every
inventoried port, including unchanged, pinned, unavailable and blocked
cases. Never infer completion from a registry's latest-version field alone.
`tools/detect-new-versions.pl` is only a candidate discovery aid:
rate-limited or lookup-error GitHub entries, manual ports, prerelease
channels and cross-port caps must be checked against upstream tags/releases
and the official snapshot. For every retained patch, inspect generated
diffs for unintended context-width or blank-context changes, then replay
the complete sorted series against a pristine extraction; do not overwrite
a clean patch representation with formatting-only diff noise. Replay
dependency-subtree patches under `files/<dependency>/` against that
dependency's exact layout, including Hackage revision `.cabal` files and
separate testsuite archives named by `distinfo`.

When a previous deferred pass left a reserved `distinfo` stale, derive the
selected archive name and URL from the Makefile version, tag or commit, fetch
that exact input, and record its fresh digest and extraction root in the
source-identity ledger. Do not use the stale `distinfo` name or hash to
validate the new source, and do not copy regenerated metadata from the
official tree even when that tree carries matching hashes. For a branch
snapshot such as `net/simplex-chat`, also diff the old and new snapshots'
`cabal.project`: when it introduces a new `source-repository-package`, add the
matching `DIST_TUPLE` pin, extraction path, package cwd list, and
`CABAL_INC_SKIP` entry while removing the source pin in the patch so configure
remains offline.

For each row, record local/official/selected versions, exact source
references, retained customizations, adopted and declined official changes,
patch dispositions, deferred generated files and pending native checks.
The final collection report is a table with one row per inventoried port,
including unchanged and blocked rows, and columns for the port, previous
local version/revision, official `-current` version, selected upstream
version and package revision, regenerated/added/removed patches, adopted
official changes, declined official changes with reasons, retained
customizations, deferred generated files with exact native regeneration
targets, README review, and known issues or pending checks. State the
immutable official snapshot revision and date used.
An official update between the local and upstream versions is an input to
the final upstream update, not a reason to stop at the official version.
Do not stop after analysis or after the first port: continue independent
updates while recording any port blocked by an official prerequisite or
maintained consumer bound with its excluded upstream version, exact
requirement and blocker.
Regenerate every retained patch even if the official port has not moved;
use the patch skill's pristine-source and full-series checks. A prior review
does not carry over to a new tag, including a patch release: re-run the
series check against the selected archive. Preserve an established smaller
context width and patch byte representation when only line numbers shifted;
update those headers rather than rewriting unchanged bytes for cosmetic diff
output. The repository contains both empty-line and single-space blank-context
styles; detect and preserve each patch's existing convention instead of
normalizing a whole series, and record byte-identical regenerated patches
separately from changed or removed ones. Do not bump a version before the
selected source and its compatibility changes have been reviewed. Report
unresolved ports as incomplete rather than hiding them behind a
repository-wide success claim. Keep static verification results separate
from native OpenBSD build, package and runtime checks.

A collection-wide latest-stable request supersedes an older local
compatibility selection unless a maintained consumer bound or an official
prerequisite outside this overlay blocks it. Check both kinds of bound in
the same snapshot; for example, a latest Python release may require a
newer official `anyio` or `botocore`, and a latest Go release may require a
newer official `lang/go`. Retain the highest compatible release, record the
excluded version and blocker, and update exact consumer pins together with
the selected dependency.

### Upstream selection under cross-port constraints

The newest registry or tag release is not automatically the selected update.
Before bumping a Python, Rust or Haskell port, read the declared requirements
of every port in this collection that consumes it. A maintained dependent can
cap a major version even when the dependency itself has moved on.

- Record the exact requirement (for example `importlib-metadata<9`,
  `filelock<5`, `huggingface-hub<2`, `google-genai<3`, `websockets<18`) and
  select the newest release inside the intersection of all maintained bounds.
- Keep `PORTROACH` aligned with the selected major and cite the limiting port
  in a short comment.
- When a bound is obsolete because the consumer raised it, update both sides
  in the same change and regenerate the consumer's generated metadata on
  OpenBSD.
- When the newest upstream release cannot be selected, list it, the blocking
  requirement and the source of that requirement in the final report. Do not
  silently pin an old version and call the collection current.
- Recheck official prerequisites outside the overlay at the pinned
  `-current` revision. A dependency can move between collection updates even
  if the consumer's upstream release is unchanged. Record the prerequisite's
  port path, available version and the exact bound from the candidate
  manifest. Reopen a previously blocked selection when the new version
  satisfies that bound.
- Re-check optional extras separately from runtime requirements; an upper
  bound that appears only in an extra does not block a runtime update.
- When a port pins a commit, check whether upstream has published a stable
  tag. Switch to the tag or its commit, follow the manifest version, and
  drop patches that the new release incorporated.
- When a sibling declares an exact pin, update it in the same change. Prefer
  the packaged patch release over upstream's tested pin and record the
  deviation in the port comment or handoff. Check every version carrier,
  including a patch that rewrites a PEP 517 `requires = ["tool==X"]` line
  alongside a Makefile `BUILD_DEPENDS` pin and the sibling recipe version.
  An explicit request to match the consumer's exact upstream input overrides
  that preference.
- For SimpleX Chat and SimpleXMQ, classify published tags without a
  `-beta` qualifier as stable regardless of GitHub's prerelease flag.
  Tags such as `v7.1.0-beta.4` are beta releases. Record any discrepancy
  between the tag convention and GitHub's flag.
  When updating Chat, always read its selected tag's `cabal.project` and
  use the exact SimpleXMQ commit it pins, even if a newer standalone
  SimpleXMQ release exists. Use that commit for both the standalone port
  and Chat's vendored dependency unless the user explicitly selects a
  separate standalone version. For that override, set
  `SIMPLEXMQ_INDEPENDENT = Yes` in the standalone port, keep Chat at its
  upstream pin, and replay both series independently. A port that
  intentionally tracks a documented development branch, such as Chat's
  master snapshot, advances its pinned commit to the reviewed branch tip
  and takes its coupled MQ pin from that tip's `cabal.project`; record the
  newer stable channel separately and never downgrade it to an older stable
  tag. The parity checker
  compares dependency patch sets and static headers present in both ports,
  allows independent fork pins and dependency versions in the standalone
  port, and verifies each port's own manifest against its Makefile.
  Remove the marker when realigning the ports. Set the SimpleXMQ version from
  `simplexmq.cabal` at that commit. If both sources already match, record
  the verified no-op without changing the version or package revision.
  When asked for both master tips, resolve each branch independently and
  compare the resulting MQ tip with Chat's Cabal pin. If Chat already pins
  that tip, reuse the reviewed MQ compatibility patches for its vendored
  library and check the remaining Chat-specific patches separately. If the
  pins differ, keep Chat at its Cabal pin and mark standalone MQ independent.
  When either SimpleXMQ pin changes, compare its pinned submodule object
  IDs with the corresponding port's `DIST_TUPLE` entries. With independent
  pins, check each project's resolver constraints and fork revisions before
  rebasing shared patches against each pristine source. A matching Cabal
  version does not imply matching MQ sources or dependency patch targets.
  If upstream moves an operation into a store transaction, preserve that
  transaction while adapting local guards and worker notification behavior.
- When a port vendors a sibling's upstream through `DIST_TUPLE` and its own
  `files/<dependency>/` patches, advance both pins in the same change and
  copy the sibling's rebased patches back into the vendored directory. Drop
  patches that the new release incorporated from both copies, confirm the
  consumer's manifest still accepts the version, and bump the consumer's
  `REVISION` when only the bundled source changed.

### Official tree access and comparison

Use an official `-current` checkout when one is available. A read-only CVSweb
endpoint or a current Git mirror is acceptable for inspection, but record
which one was used and its revision or date. Fetch the official `Makefile`,
`patches/`, `pkg/README` and `pkg/DESCR`; compare them individually with the
local files instead of replacing a directory. Official ports may be behind
the overlay, so a missing official patch is not evidence that a local patch
is unnecessary. When official `-current` matches the local version, compare
the files anyway and adopt new maintainer fixes without changing the version;
a matching version does not mean the official port is unchanged.

For a repeated update, compare the two pinned official snapshots at the
resolved counterpart paths, shared port files and prerequisites used in
the selection. Record which paths changed. An official revision can
advance because of unrelated ports. When it changes none of those paths,
record the no-op comparison and carry forward the prior dispositions with
that evidence. Carry forward a prior file disposition only when its official
and local inputs still match and the selected upstream source is the same.

When the official port uses a repository archive and the overlay uses a
published sdist, check the selected sdist's build metadata and test files
before adopting official patches or test targets. Record which official
changes depend on the repository layout and which also apply to the sdist.

### Changed targets and GHC 9.10 compatibility refresh

When an update changes both upstream and local patch targets, merge the
local patched tree against the new pristine source with a three-way merge,
resolve overlapping hunks by retaining both behaviours, and regenerate only
the changed target patches from the pristine and merged files. Keep
byte-identical unchanged patches byte-for-byte, record them as
regenerated-identical, and replay the complete series with zero fuzz. For
GHC 9.10 overlay ports (`lang/ghc`, Cabal ports, `net/simplex-chat` and
`net/simplexmq`), scan every patched module in the new source for fresh
`data`/`type` namespace import specifiers and extend the existing
`pattern` compatibility patches; otherwise the series can apply cleanly yet
fail with boot GHC. For independent SimpleX pins, rebase the vendored
`files/simplexmq` patch copies against Chat's exact MQ commit rather than
copying the standalone tag's patches blindly.

### Required collection record

Maintain one row per inventoried port for the whole task. The row records the
local version, official version, selected upstream version, patch
dispositions, adopted official changes, declined official changes with
reasons, retained local customizations, deferred generated files and pending
native checks. Unchanged and blocked ports stay in the table. A port with an
unresolved row makes the integral update incomplete; report it as such rather
than claiming collection-wide success.

Keep a source-identity ledger alongside that table: record the official
checkout commit or CVS revisions, the exact selected archive URL, its
extraction root, and any pinned dependency inputs used by patches. Resolve a
mutable mirror branch to an immutable revision before final reconciliation.
If a release tag, manifest version and package version differ, record all
three and explain the selection rather than making the strings agree by
editing upstream metadata. In particular, a Cabal release tag can advance
while its `.cabal` version remains unchanged; `MODCABAL_VERSION` follows the
reviewed manifest, not a version inferred from the tag.

When generated manifests are deferred, compare the starting and selected
upstream locks with each other, then compare the selected package inputs
with the checked-in include. Record the two differences separately.
For example, a Cargo patch may substitute a published registry crate for a
Git fork. Include that substitution when checking the generated inventory.

List dispositions for individual official files, including shared parent
Makefiles, and distinguish adopted fixes, already-equivalent local behavior,
obsolete fixes, declined changes and unresolved comparisons. Track retained
patch regeneration separately from changes in patch bytes: an identical
regenerated diff still needs the exact input, generation and replay evidence.
A registry discovery result or an unchanged version does not close the
source-review, compatibility or patch-regeneration gates.

If the user requests cleanup of the scratch audit, preserve the evidence
needed for outstanding work in the retained handoff. Include immutable
source references and digests, the official snapshot, patch dispositions
and native checks. Recreate any missing evidence from the exact inputs
before carrying forward a prior decision in a later update.

### Repeated updates and cached evidence

Start each collection update from the current HEAD and worktree, with a new
file/hash inventory. A prior audit may have added security fixes without
changing upstream versions; rebuild the local-patched baseline using the
current patches rather than reusing an older patched tree. Preserve those
fixes explicitly when comparing the next release.
Inventory tracked files and non-ignored untracked port files, including
patches from an earlier pass. Separate the initial worktree changes from
changes made in this pass when reconciling the final diff and report.

Refresh primary release evidence even when cached source archives remain
usable. Cached HTML and search results can lag a newly published release;
reconcile a fresh project feed, the release's own page and the selected
source identity. If a latest-release redirect disagrees with the release
index, inspect the candidate's own publication and stability status before
changing the selection. Follow repository renames to their canonical project
and check that release links belong to it. Release notes can link to versions
published by other projects. For a cached archive, verify its recorded digest
and the immutable selected commit or published artifact hash before
extracting it again. A reserved `distinfo` hash proves only the older
artifact that file names; when it is stale, compute and record the selected
archive digest separately without overwriting the reserved file. Resolve
annotated tags to their commit: a tag-object ID is not the source commit.
Keep pristine extraction and assembled dependencies separate.
Old application logs prove only their recorded source and patch baseline.

For an existing prerelease explicitly selected by the user, record the exact
release and current stable channel separately. A stable version below the
port's current selection is a downgrade. Keep the explicit selection and
its coupled dependency pins during an upgrade-only pass. Recheck the
classification and select a newer stable release when it becomes available.
Apply the same procedure to an explicitly selected development commit.
Compare upstream manifest versions as well as published tags when the
project uses different numbers for its releases and build manifests.
If the publisher promotes the selected tag, record its fresh release status
and re-resolve the tag to its peeled commit. A promotion can leave the
publication date unchanged. When the commit and archive digest still match,
record the new channel in the update ledger without bumping the package
revision or changing its coupled source pins.

Regenerate retained patches for this task even when the selected version is
unchanged. Record fresh generation and complete-series replay separately
from byte changes, so an identical result is distinguishable from a skipped
regeneration. When upstream changes a platform cfg, check every caller of a
retained helper against that new cfg; applying a patch does not establish
that its helper remains defined on every supported target.

For a retained patch, record the original and regenerated patch digests
alongside the full-series replay result. When regeneration is deferred to
OpenBSD, snapshot the paths and digests of reserved build metadata before
editing. Compare the final path set and digests with that snapshot, including
any preexisting untracked metadata. List missing or stale files and the
native targets needed to refresh them in the collection record.

### XERJ (`devel/xerj`)

`devel/xerj` pins a prerelease tag and builds only the `xerj-server`
package from the `engine/` Cargo workspace.  Before any update:

1. Re-check upstream tags, releases, the selected tag's commit and whether
   a stable release now exists.
2. Read `engine/Cargo.toml`, every workspace member reachable from
   `xerj-server`, and the complete `engine/Cargo.lock`.  Confirm which
   package still produces `xerj`.
3. Review added/removed crates, optional features, target-specific
   dependencies and build scripts.  Keep the neural/decide feature
   selection explicit and documented.
4. Re-audit OpenBSD cfg branches, libc/nix/rustix usage and Linux-only
   constants or syscalls.  `RLIMIT_AS` and the Linux errno accessor are
   known non-portable examples; do not add a patch until the exact call
   site is verified.
5. Check target-cpu, ISA and assembly requirements; never add
   `target-cpu=native` to a distributable package.
6. Keep ports patches separate from upstreamable fixes.  Rebase with
   `diff -u -p`, one target per `Index:`, and keep comment lines at most
   72 columns.
7. Re-check system-library decisions: SQLite uses the system library,
   zstd uses `archivers/zstd`, and the Rust `openssl` crate must not
   vendor OpenSSL (`OPENSSL_NO_VENDOR=1`).
8. Keep TLS, authentication and validation enabled by default.  When
   upstream introduces a shared loopback TLS-bypass helper (rc.107's
   `node_tls_bypass_allowed`), disable it in one patch on that helper so
   all clients keep strict verification; keep explicit CA trust via
   `--ca-cert`/`XERJ_CA_CERT` documented.  Do not add a service or user
   until runtime permissions and pledge/unveil behavior have been tested.
   Document feature losses, packaging decisions and pending OpenBSD
   checks in the port `README` and update report.  For rc.107, document
   the default `embedding.mode = "auto"` MiniLM download and offline
   lexical fallback, `XERJ_AUTO_NEURAL=0`/`--embed-mode lexical`, the
   format 3 public build versus format 4/5 binary releases, and rollback
   limits.
9. Enable tests package-scoped to `xerj-server` and give them a writable
   `HOME`.  The integration tests use loopback listeners and temporary
   directories.  Do not run workspace-wide tests until the
   `xerj-autoindex` test module's Linux-only `RLIMIT_AS` references are
   gated.
10. Do not generate `crates.inc`, `distinfo` or `pkg/PLIST` outside
    OpenBSD.  Record `make modcargo-gen-crates`, `make makesum`,
    `make update-plist` and `make port-lib-depends-check` as pending.
11. Use independent read-only subagents for architecture, Cargo graph,
    native dependencies, OpenBSD compatibility and security questions.
12. Report static inspection separately from `make build`, `make test` and
    runtime evidence.

Trace TLS clients reachable through `xerj-server`, including its autoindex,
corpus, and node dispatch paths. Preserve certificate verification for remote
URLs carrying API keys; do not restore upstream's implicit invalid-certificate
acceptance. In rc.107 the implicit bypass moved into the shared
`node_tls_bypass_allowed` helper and is limited to loopback; the port patch
must still force it false, and explicit CA trust is the only local override.
A loopback test alone is insufficient when redirects can leave that host.
Document unsupported OpenBSD memory probes and address-space limits,
distinguishing the worker timeout and CPU limit from a memory sandbox. When
an upstream tag and workspace version differ, preserve the source metadata
and report the package/binary version discrepancy.

### Codex CLI (`devel/codex`)

When subagents are available, delegate read-only reviews in parallel for the
upstream release, official `-current` port, local patch stack, Cargo/native
dependencies, and OpenBSD process/security behavior. Reconcile their evidence
before editing. Compare all three source states; use the official patch set as
a reviewed update, not a replacement for local behavior. Recheck daemon
lifecycle and package-manager ownership, V8 source/version and GN patches,
PTY/exec behavior, and every sandbox fail-closed guard. Recheck every
`DIST_TUPLE` git source, including newly added crates such as sqlx, and
confirm that `Cargo.toml` rewrites each one to its extracted path. The
security skill defines supported sandbox claims; the dependency skill
covers Cargo/V8 source mapping. Review `pkg/README` even when it needs no
edit. Never claim OpenBSD sandboxing works unless a supported
kernel-enforced backend is implemented and tested. Outside OpenBSD, leave
`distinfo`, `pkg/PLIST`, and `crates.inc` to the framework and list each
pending file. When removing a runtime shell
package such as `shells/bash`, trace shell detection, default fallback order,
explicit account-shell handling, remote `ShellInfo` handoffs, and all command
launchers. Separate Rust parser crates and generated completion data from
runtime shell executables; retain them unless they directly invoke the shell.
On OpenBSD, an existing `ksh`-as-`Sh` path can use POSIX `-c`/`-lc` and generic
`Sh` snapshots, but Bash-only command syntax is not translated. Preserve other
platforms' selection order and test shell startup/snapshot behavior natively.

For security revisions without a release change, keep the selected upstream
inputs and bump the package revision once for the coherent patch set. Use the
security skill's collection procedure rather than regenerating unchanged
correct patches. Preserve Codex's OpenBSD interpreter default until every
installed explicit-enable path and V8 allocator has been re-audited. For XERJ,
recheck early native-argument worker dispatch, descriptor/environment cleanup,
exact-file unveil, bounded IPC and the distinction between restricted document
workers and the unrestricted supervisor. Explicit worker executable overrides
remain trusted configuration outside that worker boundary; do not advertise
application-wide confinement.

### LibreSSL-native ports

For a port that deliberately links the base-system LibreSSL, such as
`lang/node`, compare the official port and the local patch stack as usual, but
also verify that the build still selects the supported legacy backend rather
than pretending to be OpenSSL 3.  LibreSSL reports
`OPENSSL_VERSION_NUMBER 0x20000000L` and has no `OPENSSL_VERSION_MAJOR`; do
not define either to a newer value.

- Keep the OpenBSD and V8 patches; only external-OpenSSL paths, rpaths and
  link dependencies are candidates for removal.
- Rebase the LibreSSL compatibility patches against pristine upstream with
  `diff -u -p`, one file per patch, and keep them separate from upstreamable
  fixes.
- Check that unavailable features fail closed and are documented: secure
  heap, PSK, asynchronous certificate/OCSP callbacks, scrypt, XOF, Ed448,
  X448, SM2, OCB and multi-prime RSA.
- Check that `process.versions.openssl` and JS/test feature gates handle a
  `LibreSSL <version>` string without enabling OpenSSL 3 branches.
- Linux results against Homebrew LibreSSL prove only compile/runtime
  behaviour.  Base-LibreSSL linkage, `port-lib-depends-check`, pledge/unveil,
  W^X and libc++ remain OpenBSD checks.

- For base-LibreSSL ports, verify that unavailable autodetect/fallback paths
  do not downgrade TLS to plaintext after a certificate or hostname failure,
  that configured CA/client identity/cipher failures propagate, and that
  legacy `openssl-sys` metadata matches the selected source lockfile and
  recognizes the target LibreSSL minor before native compilation.
- During static-only work, do not edit reserved `distinfo`, `PLIST*`, or
  `*.inc` files. Record stale generated metadata, missing pkg-readme entries,
  and user-list ID collisions with the exact native regeneration command and
  keep them out of hand-edited diffs.

## Checks and acceptance

- Every version carrier agrees, the package name is newer, and `REVISION` /
  `EPOCH` follow the official rules.
- `distinfo` matches the reviewed upstream and every vendored input; generated
  includes and `distinfo` changed together.
- All patches apply from a clean tree; obsolete patches are gone; dependency
  patch versions and extraction roots are aligned.
- `WANTLIB`, `LIB_DEPENDS`, runtime and test dependencies reflect the new
  build, and `port-lib-depends-check` passes.
- `pkg/PLIST` matches the fake installation, packaging succeeds, and the main
  functionality was actually exercised.
- The Git sources match the tree that was tested, and the final diff contains
  no unrelated changes.

## Collection update acceptance gates

For a collection-wide request, keep the mandatory nine-point policy in
[AGENTS.md](../../../AGENTS.md) as the non-negotiable contract. Before
delivery, verify that the final change: checked the newest stable upstream
release for every inventoried port; recorded the immutable official
`-current` snapshot and compared official and local files; reconciled valid
official fixes while retaining justified local behavior; selected the newest
compatible version under maintained consumer and official prerequisite bounds;
regenerated and zero-fuzz replayed every retained patch with `diff -u -p`,
`Index:` and comments of at most 72 columns; reviewed each `Makefile` and
`pkg/README`; left every reserved `distinfo`, `pkg/PLIST*` and `*.inc` file
unchanged outside OpenBSD while naming its exact native regeneration target;
reported blocked or excluded upstream versions with the blocking requirement;
and updated the applicable `AGENTS.md`/`SKILL.md` instructions and validated
them with `perl scripts/validate-agent-knowledge.pl --scope worktree`. Static
patch checks are not configure, build, package or runtime evidence.

## Common failures

- **`extract` fails on a new distfile:** record the checksum first with a
  reviewed `make makesum`; do not force extraction with an old `distinfo`.
- **A patch applies with fuzz:** regenerate it against the new source; fuzz can
  silently put the change in the wrong place.
- **A generated include references a missing tarball:** run `makesum` again in
  the order the module requires, then re-extract and re-patch.
- **The package installs but a service fails:** use the runtime checks in
  [openbsd-port-packaging](../openbsd-port-packaging/SKILL.md); a successful
  `fake` only proves layout.
- **A dependency moved without a WANTLIB change:** confirm the actual linkage
  with `port-lib-depends-check` and the configure log; some libraries are
  loaded with `dlopen(3)` and are invisible to the checker.

## References

- [Updating ports](https://www.openbsd.org/faq/ports/guide.html#Updates)
- [bsd.port.mk(5)](https://man.openbsd.org/bsd.port.mk.5),
  [packages-specs(7)](https://man.openbsd.org/packages-specs.7)
- [OpenBSD porting special topics](https://www.openbsd.org/faq/ports/specialtopics.html)
- Repository: `docs/UPDATE.md`, `docs/BUILDING.md`, and the port's own history.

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
