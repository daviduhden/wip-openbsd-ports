# Not yet ported to other architectures (i386 bootstrap recipe is broken).
ONLY_FOR_ARCHS =	amd64 arm64

COMMENT =		compiler for the functional language Haskell

DPB_PROPERTIES =	parallel

# ghc hardcodes ${WRKDIR}/bin/gcc when the package is compiled with ccache
NO_CCACHE =		Yes

# Upstream bug: https://gitlab.haskell.org/ghc/ghc/-/issues/22782
USE_NOEXECONLY =	Yes

USE_NOBTCFI =		Yes

GHC_VERSION =		9.14.2
DISTNAME =		ghc-${GHC_VERSION}
REVISION = 0
EPOCH = 0
CATEGORIES =		lang devel
HOMEPAGE =		https://www.haskell.org/ghc/

# Version of the precompiled binaries
BIN_VER =		9.10.3.20260927

# lang/python needed to bootstrap hadrian.
MODULES =		lang/python

MODPY_BUILDDEP =	Yes
MODPY_RUNDEP =		No

# BSD w/o advertising clause.
# Distfile is bundled with other stuff like libffi, mingw
# binaries, with BSD, GPLv2 and Perl artistic license.
PERMIT_PACKAGE =		Yes

WANTLIB += c curses ffi gmp iconv m pthread util

LIB_DEPENDS =		converters/libiconv \
			devel/gmp \
			devel/libffi

BUILD_DEPENDS =		archivers/bzip2 \
			archivers/gtar

TEST_DEPENDS =		shells/bash \
			print/ghostscript/gnu \
			${MODPY_RUN_DEPENDS}

SITES =			https://downloads.haskell.org/ghc/${GHC_VERSION}/
SITES.boot =		https://openbsd.dead-parrot.de/distfiles/
SITES.hs =		https://hackage.haskell.org/package/

DIST_SUBDIR =		ghc

.for m in amd64 aarch64
BINDISTFILE-$m =	ghc-${BIN_VER}-$m.tar.xz \
			ghc-${BIN_VER}-shlibs-$m.tar.gz
SUPDISTFILES.boot +=	${BINDISTFILE-$m}
.endfor

DISTFILES =		ghc-${GHC_VERSION}-src.tar.xz \
			ghc-${GHC_VERSION}-testsuite.tar.xz
DISTFILES.boot = 	${BINDISTFILE-${MACHINE_ARCH}}


EXTRACT_ONLY =		${DISTFILES} ${DISTFILES.boot}

# Hackage dependencies of files/plan-openbsd.json in plan order, as
# package, version and cabal revision.  bootstrap.py consumes the tarballs
# and revision cabal files while building hadrian.
_PLAN_DEPS = \
	file-io	0.1.5	0	\
	directory	1.3.9.0	2	\
	alex	3.5.2.0	0	\
	Cabal-syntax	3.14.1.0	0	\
	process	1.6.25.0	1	\
	Cabal	3.14.1.1	1	\
	base16-bytestring	1.0.2.0	1	\
	clock	0.8.4	0	\
	cryptohash-sha256	0.11.102.1	6	\
	extra	1.8	0	\
	filepattern	0.1.3	0	\
	hashable	1.5.0.0	1	\
	heaps	0.4.1	0	\
	js-dgtable	0.5.2	0	\
	js-flot	0.8.3	0	\
	js-jquery	3.3.1	0	\
	primitive	0.9.0.0	2	\
	splitmix	0.1.1	0	\
	random	1.3.0	0	\
	unordered-containers	0.2.20	4	\
	utf8-string	1.0.2	0	\
	shake	0.19.8	0

.for _package _version _revision in ${_PLAN_DEPS}
DISTFILES.hs += {${_package}-${_version}/}${_package}-${_version}.tar.gz
DISTFILES.hs += ${_package}-${_version}_${_revision}{${_package}-${_version}/revision/${_revision}}.cabal
.endfor

# Substvars for all libraries, assuming that ghc-boot, ghc-boot-th,
# ghc-heap and ghci will always have the same version number as ghc.
GHC_ITEMS = \
	CABAL	3.16.1.0	\
	ARRAY	0.5.8.0	\
	BASE	4.22.1.0	\
	BINARY	0.8.9.3	\
	BYTESTRING	0.12.2.0	\
	CONTAINERS	0.8.1	\
	DEEPSEQ	1.5.2.0	\
	DIRECTORY	1.3.11.0	\
	EXCEPTIONS	0.10.12	\
	FILE_IO	0.1.6	\
	FILEPATH	1.5.5.0	\
	GHC	9.14.2	\
	GHC_BIGNUM	1.4	\
	GHC_COMPACT	0.1.0.0	\
	GHC_EXPERIMENTAL	9.1402.0	\
	GHC_INTERNAL	9.1402.0	\
	GHC_PRIM	0.13.1	\
	HADDOCK_API	2.33.1	\
	HADDOCK_LIBRARY	1.11.0	\
	HASKELINE	0.8.5.0	\
	HPC	0.7.0.2	\
	INTEGER_GMP	1.1	\
	MTL	2.3.1	\
	OS_STRING	2.0.10	\
	PARSEC	3.1.18.0	\
	PRETTY	1.1.3.6	\
	PROCESS	1.6.30.0	\
	RTS	1.0.3	\
	SEMAPHORE_COMPAT	2.0.1	\
	STM	2.5.3.1	\
	TEMPLATE_HASKELL	2.24.0.0	\
	TEMPLATE_HASKELL_LIFT	0.1.0.0	\
	TEMPLATE_HASKELL_QUASIQUOTER	0.1.0.0	\
	TERMINFO	0.4.1.7	\
	TEXT	2.1.4	\
	TIME	1.15	\
	TRANSFORMERS	0.6.3.0	\
	UNIX	2.8.8.0	\
	XHTML	3000.2.2.1

.for _i _v in ${GHC_ITEMS}
${_i}_VER =	${_v}
SUBST_VARS +=	${_i}_VER
.endfor

# GHC uses unusual platform names
SUB ?=		${MACHINE_ARCH:S/amd64/x86_64/}-openbsd
SUBST_VARS +=	SUB

USE_GMAKE =		Yes
USE_GROFF =		Yes

AUTOCONF_VERSION =	2.71
AUTOMAKE_VERSION =	1.16
CONFIGURE_STYLE =	gnu autoreconf no-autoheader
CONFIGURE_ARGS +=	--with-ffi-includes=${LOCALBASE}/include \
			--with-ffi-libraries=${LOCALBASE}/lib \
			--with-gmp-includes=${LOCALBASE}/include \
			--with-gmp-libraries=${LOCALBASE}/lib \
			--with-iconv-includes=${LOCALBASE}/include \
			--with-iconv-libraries=${LOCALBASE}/lib \
			--with-system-libffi \
			CC="${CC}"

CONFIGURE_ENV += SPHINXBUILD=${LOCALBASE}/bin/sphinx-build

GHC_CC_OPTS =		-Wl,--no-execute-only -Qunused-arguments \
			-Wl,-z,nobtcfi
CONFIGURE_ENV +=	CONF_GCC_LINKER_OPTS_STAGE0="${GHC_CC_OPTS}" \
			CONF_GCC_LINKER_OPTS_STAGE1="${GHC_CC_OPTS}" \
			CONF_GCC_LINKER_OPTS_STAGE2="${GHC_CC_OPTS}" \
			CONF_CC_OPTS_STAGE2="${GHC_CC_OPTS}"

# haddock: ... <stdout>: commitBuffer: invalid argument (invalid character)
MAKE_ENV +=	LC_ALL=en_US.UTF-8


post-extract:
	cd ${WRKSRC} && ${AUTOCONF_ENV} ${MODPY_BIN} ./boot.source

BOOTSTRAP_SHLIBS =	${WRKDIR}/ghc-${BIN_VER}-shlibs-${MACHINE_ARCH}

post-patch:
	cd ${WRKDIR}/ghc-${BIN_VER} && \
	LD_LIBRARY_PATH=${BOOTSTRAP_SHLIBS} \
	CONFIGURE_ENV=${CONFIGURE_ENV} \
	./configure --prefix=${WRKDIR}/bootstrap CC="${CC}" && \
	LD_LIBRARY_PATH=${BOOTSTRAP_SHLIBS} \
	${MAKE_PROGRAM} install
	rm -rf ${WRKDIR}/ghc-${BIN_VER}
# - Create some wrapper scripts setting LD_LIBRARY_PATH
	cd ${WRKDIR}/bin && \
	for f in $$(ls ../bootstrap/bin); do \
		${INSTALL_SCRIPT} /dev/null $$f && \
		exec > $$f && \
		echo '#!/bin/sh' && \
		echo 'LD_LIBRARY_PATH=${BOOTSTRAP_SHLIBS} \' && \
		printf 'exec ${WRKDIR}/bootstrap/bin/%s "$$@"\n' "$$f"; \
	done
	test "$$(${WRKDIR}/bin/ghc --numeric-version)" = "${BIN_VER:R}"
# - Stage the Hackage tarballs and cabal revisions used by bootstrap.py
	mkdir -p ${WRKSRC}/_build/tarballs
.for _package _version _revision in ${_PLAN_DEPS}
	@ln -sf ${FULLDISTDIR}/${_package}-${_version}.tar.gz ${WRKSRC}/_build/tarballs/
	@ln -sf ${FULLDISTDIR}/${_package}-${_version}_${_revision}.cabal ${WRKSRC}/_build/tarballs/${_package}.cabal
.endfor
# - Build hadrian
	cd ${WRKSRC} && \
	${MODPY_BIN} hadrian/bootstrap/bootstrap.py --no-archive -w ../bin/ghc \
		-d ${FILESDIR}/plan-openbsd.json


HADRIAN = \
	env -i ${AUTOCONF_ENV} ${MAKE_ENV} \
	_build/bin/hadrian '*.*.ghc.link.opts+=-optl-Wl,--no-execute-only' \
	'*.*.ghc.link.opts+=-optl-Qunused-arguments' \
	'*.*.ghc.link.opts+=-L${LOCALBASE}/lib' \
	'*.rts.ghc.c.opts+=-optc-fno-ret-protector' \
	--docs=none \
	--flavour=release${TRANSFORMER} \
	--no-color \
	--jobs=${MAKE_JOBS}

do-build:
	cd ${WRKSRC} && \
	${HADRIAN} binary-dist-dir
	ln -sf ${WRKSRC}/_build/bindist/ghc-${GHC_VERSION}{-*-unknown-openbsd,}
	test "$$(${WRKSRC}/_build/bindist/ghc-${GHC_VERSION}/bin/ghc --numeric-version)" = "${GHC_VERSION}"

do-install:
	cd ${WRKSRC}/_build/bindist/ghc-${GHC_VERSION} && \
	CONFIGURE_ENV=${CONFIGURE_ENV}  ./configure && \
	env -i ${MAKE_ENV} ${FAKE_SETUP} ${MAKE_PROGRAM} ${ALL_FAKE_FLAGS} -f ${MAKE_FILE} ${FAKE_TARGET}

do-test:
	ln -sf /usr/bin/false ${WRKDIR}/bin/git
	cd ${WRKSRC} && \
	ulimit -s 8192 -d 10485760 -n 1024 && env ${HADRIAN} test

# It doesn't matter whether this is the actual date of the bootstrapper
# build. It's just used to get different distfiles whenever new
# bootstrappers have to be built.
BOOTSTRAP_DATE =	20260927

# Create a bootstrapper. This compiles a stripped-down version of ghc
# and creates a `bindist', i.e. a tarball with binaries that can be
# used for bootstrapping. Additionally it builds a bundle of required
# shared libraries and the sources required for building hadrian.
bootstrap:
	$(MAKE) rebuild 'TRANSFORMER=+no_profiled_libs'
	$(_PBUILD) $(MAKE) _bootstrap_finish
	${MODPY_BIN} ${WRKSRC}/hadrian/bootstrap/bootstrap.py -w ${WRKSRC}/_build/stage1/bin/ghc \
		-d ${FILESDIR}/plan-openbsd.json fetch \
		-o hadrian-sources-${GHC_VERSION}.${BOOTSTRAP_DATE}
	ln -sf ${WRKBUILD}/ghc-${GHC_VERSION}.${BOOTSTRAP_DATE}*.?z .
	@sha256 -b *.?z
	sh ${FILESDIR}/print-sizes.sh *.?z

_bootstrap_finish:
	mkdir -p ${WRKBUILD}/ghc-${GHC_VERSION}.${BOOTSTRAP_DATE}-shlibs-$$(arch -s)
	ldd ${WRKSRC}/_build/bindist/ghc-${GHC_VERSION}/bin/ghc | \
		awk '$$NF ~ /^\/usr\/(local\/)?lib\// { print $$NF }' | \
		xargs -J % cp -fp % ${WRKBUILD}/ghc-${GHC_VERSION}.${BOOTSTRAP_DATE}-shlibs-$$(arch -s)
	cd ${WRKBUILD} && \
		pax -wzf ghc-${GHC_VERSION}.${BOOTSTRAP_DATE}-shlibs-$$(arch -s){.tar.gz,}
	cd ${WRKSRC}/_build/bindist && \
		ln -sf ghc-${GHC_VERSION}{,.${BOOTSTRAP_DATE}} && \
		pax -w ghc-${GHC_VERSION}.${BOOTSTRAP_DATE}/* | \
		xz -9 > ${WRKBUILD}/ghc-${GHC_VERSION}.${BOOTSTRAP_DATE}-$$(arch -s).tar.xz

.include <bsd.port.mk>
