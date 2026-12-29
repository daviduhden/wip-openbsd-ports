---
name: openbsd-port-patches
description: Create, refresh, review, or remove OpenBSD port source and dependency patches, including upstream backports and obsolete patches.
---

# Port patches

Use this skill for changes under a port's `patches/` or dependency patches under `files/`. For dependency selection or generated manifests, use [openbsd-port-dependencies](../openbsd-port-dependencies/SKILL.md). Do not use patch files to replace a supported ports variable or module feature. An upstream contribution requires a separate diff against upstream sources.

## Prerequisites

Read [UPDATE.md](../../../docs/UPDATE.md) and the port's Makefile, existing patches, and relevant module. Establish the exact distfile, working source root, patch application order, and upstream license. Work in a matching OpenBSD ports tree; inspect `make show=WRKSRC` and `make show=PATCHDIR`. Save unrelated working changes before regenerating anything.

## Procedure

1. Explain each patch's purpose and check upstream history for an equivalent fix. A patch can still apply after its underlying problem has been fixed; successful application alone does not justify retaining it.
   For zero-context hunks, reconstruct the intended function and statement
   from the previous pristine source. Locate that operation in the selected
   source before inserting the change. Old line numbers can apply cleanly
   inside another function or a method chain, even with zero fuzz and no
   offset. Inspect the surrounding syntax and ownership before regenerating;
   replay against an equally misplaced edited tree cannot detect this error.
2. Prefer a supported Makefile setting for paths, flags, dependencies, and installation. Keep necessary source changes small and specific. Separate portability fixes from packaging policy so the former can be proposed upstream.
3. On OpenBSD, run `make extract` and `make patch` for a fresh working source tree. A failed patch may leave a partially modified tree: inspect rejects and logs before retrying. Preserve needed source edits before any scoped `make clean`; never delete CVS metadata.
4. Edit the intended source file and preserve the original as required by `make update-patches`; check the matching `bsd.port.mk(5)` target before using options. Run `make update-patches` and inspect every output file, including unexpected changes and deleted patches. Do not generate patches from an already patched file as if it were upstream's original.
5. Generate the patch with the ports tooling from a clean extraction:
   `make update-patches` uses `diff -u -p` and writes `Index:` headers and
   `patch-*` names. Do not hand-assemble a new patch from Git output. When
   editing a patch by hand, preserve the same format exactly. Follow the
   style contract below.
6. Style contract for every patch:
   - Put a short rationale (and upstream commit/issue when it exists) above
     the header, wrapped to at most 72 columns. Keep the comment separate from
     the diff by one blank line.
   - Use exactly one `Index:` line with a path relative to the patched source
     root. Do not use an absolute path or `..`.
   - Follow it with `--- path.orig` and `+++ path` for the same target. Use
     `--- /dev/null` for a new file. Do not emit `+++ /dev/null`.
   - Keep one target file per patch. Multiple hunks for that target are fine.
     If a target already has a patch, merge the new change into that file;
     do not add a second patch file for the same `Index:` path. Regenerate the
     combined patch from a clean source tree with `make update-patches`.
   - Use unified `diff -u -p` output. Do not use `git diff` headers, context
     diffs, timestamps, CRLF, or CVS keywords such as `$OpenBSD$`.
   - Dependency patches under `files/<dependency>/` follow the same format but
     their `Index:` paths are relative to that dependency's extraction root.
   - Add an SPDX identifier only when the licensing of the authored material
     is established; existing upstream notices stay intact.
7. Check the format before building. From the repository root:

   ```sh
   ksh .agents/skills/openbsd-port-patches/scripts/check-patch-style.ksh \
       $(find category/port/patches category/port/files -name 'patch-*' 2>/dev/null)
   ```

   The checker verifies the comment width, single `Index:`, relative path,
   `.orig`/target labels, line endings, and that every hunk count matches its
   header. It does not prove that a patch applies; a fresh `make patch` does
   that. Also confirm that every `Index:` path exists in the pristine
   extraction and that no two patches target the same path. A path that no
   longer exists, or a second patch for an already-patched file, is obsolete
   or duplicated even if its hunks still look plausible.
   Apply an older patch to new sources in forward-only mode. If the tool
   reports that the patch appears reversed or already applied, compare its
   intended edit with upstream before regenerating. When upstream already
   contains the edit, remove the patch and verify the remaining series.

   When a native OpenBSD host is unavailable, reconstruct the whole series in
   a temporary directory: extract the pristine distfile, apply every
   `patches/patch-*` in sorted order with `patch -p0`, and compare the result
   with the edited tree. This checks application and duplicate/hunk conflicts
   statically; it is not a build.
8. SPDX identifiers are optional in this repository. Preserve upstream
   notices and record an accurate SPDX identifier only when the licensing of
   the authored material is established. Do not assign a blanket license,
   treat a context-line identifier as patch metadata, or rewrite unrelated
   patches to normalize headers. Resolve uncertain licensing before
   distribution.
9. For a LibreSSL-native port, keep compatibility patches separate from
   OpenBSD platform patches and identify the LibreSSL primitive used by each
   hunk.  Never fake `OPENSSL_VERSION_NUMBER`/`OPENSSL_VERSION_MAJOR` or add
   empty functions to satisfy the compiler.  When an API cannot be emulated
   safely, guard the call site so the feature fails closed and document the
   loss in the port `README`.  Recheck that `process.versions.openssl` and
   test feature gates do not treat `LibreSSL <version>` as OpenSSL 3.
10. For Cabal dependencies, inspect the existing `DIST_TUPLE` and
    `post-patch` handling in `net/simplexmq` or `net/simplex-chat`. Their
    `files/<dependency>/patch-*` paths are relative to each dependency's
    extraction root; ordinary `update-patches` on the main source does not
    automatically maintain them. Cargo vendored-source patches likewise
    depend on the module's actual extraction layout. Keep dependency versions
    and patch roots aligned.
    Codex V8 patches target
    `codex-rs/modcargo-crates/v8-<version>/...`; obtain that exact crate from
    the Cargo module's extraction and compare it with upstream's V8 source pin
    and official port mapping. Coordinate source selection with
    [openbsd-port-dependencies](../openbsd-port-dependencies/SKILL.md).
11. Regenerate affected manifests through their supported module procedure,
    then verify a fresh `make patch`. Rebuild/test the affected behavior using
    [openbsd-port-validation](../openbsd-port-validation/SKILL.md). Port
    patches and an upstream-ready diff are separate deliverables: upstream
    generally does not need OpenBSD package layout or ports-only dependency
    policy.
12. During patch regeneration, do not expand an established context width or
    normalize blank-context lines; when upstream only shifted line numbers,
    update the affected hunk headers and preserve the remaining patch bytes.
    This repository has both blank-context conventions: some patches write a
    blank context line as an empty line and others keep its single-space
    prefix. Detect the existing convention for each patch before generating
    and preserve it; never apply a global whitespace-stripping rule to an
    entire series. A patch can mix context widths when a smaller hunk avoids
    trailing whitespace or repeated source text; preserve each established
    hunk width and reduce context rather than expanding through such lines.
    When adding a hunk to a single-space blank-context patch, avoid new
    trailing-space context lines that `git diff --check` rejects: reuse an
    existing hunk's context or choose a smaller hunk/zero-context hunk instead
    of normalizing the whole patch. Do not end a regenerated patch with an
    expanded blank context line after the last change; trim that trailing
    context and adjust the hunk counts so `git diff --check` does not report a
    blank line at EOF. Inspect generated diffs for accidental changes, run
    `.agents/skills/openbsd-port-patches/scripts/check-patch-style.ksh` on
    every retained patch, and replay the complete sorted series against a
    pristine extraction with zero fuzz before replacing tracked files. Record
    every patch as regenerated-identical, regenerated-changed, added, removed
    or pending, separately from a style-only check. Include
    dependency-subtree patches under `files/<dependency>/` in the replayed
    series and verify each against that dependency's exact extraction root,
    not only top-level `patches/`.

When the host cannot run OpenBSD `make update-patches`, rebase local-only
changes on a pristine extraction of the exact new upstream sources in a
temporary directory. Save the pristine target, apply the reviewed changes,
then generate each patch with `diff -u -p` and the repository's `Index:` and
`.orig` labels. Do not copy an official patch set over local patches without
comparing their behavior: retain needed local changes, drop fixes superseded
upstream, and update vendor-version paths. This source-level regeneration is
static evidence only; verify the resulting patch set with a fresh OpenBSD
`make patch` before claiming validation.

Use the archive selected by the Makefile: a release asset, PyPI sdist and
repository tag archive can have different generated files and extraction
layouts. If research used another archive for the same tag, compare every
patched target with the actual distfile before accepting its regenerated
series; version equality alone does not establish source equality.

Preserve source whitespace when regenerating patches. Empty context lines
may omit their single-space prefix if the resulting series is rechecked.
The repository's patch-file whitespace attribute disables only Git's
space-before-tab warning: unified context necessarily adds a space before
upstream indentation. Keep trailing-whitespace checks active and inspect
actual added source lines independently; do not reformat upstream code to
silence warnings about patch context.
If regenerated context exposes upstream trailing whitespace or an otherwise
unchanged blank EOF, reduce unified context with `diff -U<n> -p`
instead of changing upstream source formatting. Recheck the complete series
without fuzz and compare the resulting source bytes after this adjustment.
When trimming a hunk manually to avoid trailing whitespace, keep balanced
trailing context or use a zero-context insertion/deletion hunk; some
patch(1) versions reject a hunk with leading context only under `-F0` even
when the context matches. Replay the sorted series with `-F0` to catch this.

During an integral update, this regeneration applies to every retained
patch, including unchanged-version ports and ports whose official counterpart
has not been updated. Record each patch as regenerated, added, removed or
pending; never count a style-only check as source regeneration. Record the
specific upstream change or retained replacement that justifies a removal.

For a backport that protects workspace environment variables, verify each
path in the selected release: creation input, create/list/get responses,
debug logging and client recovery. Retire its regression patch only when
the release tests still cover the protected behavior.

For unchanged-version regeneration, check the actual selected archive too;
an old patch may have been prepared from a different source layout or stale
context. Save generation and full-series replay evidence even when the new
patch is byte-identical to the tracked file. Missing vendored sources or a
new-file target require reconstructing the declared extraction inputs and
`/dev/null` origin, respectively; neither is evidence that the patch is
obsolete. Do not integrate a partly reconstructed series as a verified port.

Preserve an established smaller unified-context width when it still yields
an unambiguous, zero-fuzz replay. Save the fresh generated diff and compare
the resulting source bytes before preserving an equivalent existing patch
representation. Do not expand context, normalize blank context prefixes, or
rewrite unchanged patch files merely to make regeneration visible in Git.

When upstream and local changes touch the same target, reconstruct the
local-patched baseline from the current patch series and merge it against
the selected pristine source (for example with a three-way merge), preserving
both upstream fixes and local behavior. Regenerate changed target patches
from the pristine and merged trees, keep unchanged target patches
byte-identical when their source did not move, and replay the complete
sorted series with zero fuzz. For GHC 9.10 overlay ports, also inspect newly
added upstream `data`/`type` namespace import specifiers and extend the
existing `pattern` compatibility hunks; applying the old series cleanly is
not enough if new upstream code introduces unsupported namespace syntax.

For a security-only audit without a source version change, regenerate only
patches requiring corrections; leave correct unchanged patches intact. This
is distinct from the integral release-update rule above. A changed existing
target must combine its retained local hunks and the reviewed correction in
one diff against pristine upstream. Reconstruct the complete main and pinned
dependency series, including any extraction or line-ending preparation,
without fuzz, then compare each edited target with the reviewed result.
Record the exact inputs and logs; application is static evidence only.

### C++ weak-reference captures

When a patch replaces a bound `this` handler with a `weak_ptr` capture, check
the class hierarchy first. If a base already derives from
`std::enable_shared_from_this<Base>`, `shared_from_this()` returns
`shared_ptr<Base>`, which does not convert to `weak_ptr<Derived>`. Recover
the derived object with
`std::static_pointer_cast<Derived> (shared_from_this ())`; do not add a
second `enable_shared_from_this<Derived>` base, which makes
`shared_from_this()` ambiguous and leaves the new base's control block
uninitialized. Use the cast only where every instance is owned as
`shared_ptr<Derived>`, such as `std::make_shared`, and confirm the pattern
with a `-std=c++23` libc++ syntax check. Regenerate the patch from pristine
sources and reapply the whole series.

- Use underscore patch suffixes (`patch-path_file_hs`, not
  `patch-path_file.hs`) so generated dependency patches and local patches
  follow the OpenBSD ports naming convention. For new files use exactly one
  `--- /dev/null` / `+++ path` pair after the `Index:` line; do not paste a
  second header when generating with `diff -u -p`.
- Regenerate patches onto a pristine extraction even when only line offsets
  or comments change. Preserve existing blank-context style where possible,
  keep rationale comments within 72 columns, and run the local style checker
  plus a zero-fuzz replay of the whole sorted series before integration.

## Acceptance and diagnosis

- No unexpected targets, absolute workstation paths, generated build noise, or unrelated changes appear in the diff. Backports identify their upstream commit and retain relevant notices.
- The style checker passes for every touched patch, and each comment stays
  within 72 columns.
- All relevant main-source and dependency patches apply in the real build order. Review offsets/fuzz and rejects; wrong versions, wrong extraction roots, or double application commonly explain failures.
- Remove obsolete patches only after comparing upstream behavior; record what replaced them. Keep regressions for behavior fixes when practical.
- An extracted or patched tree proves neither compilation nor runtime correctness. Record the exact targets run, failures, and untested behavior. Run `git diff --check` before delivery.

## References

- [Porting guide](https://www.openbsd.org/faq/ports/guide.html): updating ports and upstreaming portability changes.
- [update-patches(1)](https://man.openbsd.org/update-patches.1): patch
  generation, `Index:` headers, and the `diff -u -p` format.
- [bsd.port.mk(5)](https://man.openbsd.org/bsd.port.mk.5): patch stages and `update-patches`.
- Repository examples: `net/i2pd/patches/patch-libi2pd_Crypto_cpp` and `net/simplex-chat/files/tls/` for compatibility and documented backports.

### Audited OpenBSD compatibility patches

For ports such as `www/lynx` and `devel/codex`, regenerate a changed patch
against the pristine source for the exact port version, not against an
already patched tree. Include one correct relative `Index:` target, `.orig`
and destination headers, and a concise rationale with each comment line at
most 72 columns. Review all patch targets, including vendored `DIST_TUPLE`
sources, and statically apply the complete patch stack to a fresh extraction.
Preserve unrelated OpenBSD and local patches; remove one only with evidence
that its behavior is upstream or otherwise obsolete.

For `lang/ghc` and the accompanying Cabal ports, an old patch can still
apply with fuzz after upstream moved `openbsd_HOST_OS` branches or
refactored the target. Compare the intended behavior with the selected
source; for example, a Cabal `Strip.hs` OpenBSD case already present
upstream must retire its patch, while a stage0 bootstrap compatibility
polyfill may still need rebasing even though its hunk moved. Regenerate
every retained patch against the exact selected archive and replay the
whole series with zero fuzz before claiming the stack applies.

When upstream moves a local policy into a shared helper, replace the old
per-file hunks with one patch on that helper and delete the obsolete
patches. Preserve an established smaller unified-context width and the
existing blank-context representation when source lines have only shifted;
update only the affected hunk headers and prove the series still applies
without needless byte churn.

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
