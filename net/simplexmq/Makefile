COMMENT = SimpleX messaging protocol server and client library

DEBUG ?= 0

GH_ACCOUNT = simplex-chat
GH_PROJECT = simplexmq
# Standalone stable tag v7.2.2 commit; Chat keeps its upstream MQ pin.
SIMPLEXMQ_INDEPENDENT = Yes
GH_COMMIT = ad705f55510defbded8849c1293cf018285458fb

V = 7.2.2.0
DISTNAME = ${GH_PROJECT}-${V}
REVISION = 0
EPOCH = 0
DISTFILES = ${GH_DISTFILE}
SITES = ${SITES_GITHUB}
WRKSRC = ${WRKDIST}
ONLY_FOR_ARCHS = amd64 arm64

DIST_TUPLE += github simplex-chat aeson \
		ffd6c0d89ab02b06991d8157724ba95885a72b34 ../aeson
DIST_TUPLE += github simplex-chat hs-socks \
		d57ec13063c7542d46eaeb85be40d05989a2155b ../hs-socks
DIST_TUPLE += github simplex-chat direct-sqlcipher \
		2330df3dc8c4b660674d3c02d76bb86f66c2abee ../direct-sqlcipher
DIST_TUPLE += github simplex-chat sqlcipher-simple \
		6bf2796de625dca678c70e98560010c6ec7ed635 ../sqlcipher-simple
DIST_TUPLE += github simplex-chat wide-word \
		ea975840f57f44d6bd376ce32aa4de2bd1b2ec31 ../wide-word
DIST_TUPLE += github simplex-chat wai \
		5642f69c9ac59b48af8828c5c48ebf800cb07f72 ../simplex-wai
DIST_TUPLE += github well-typed cborg \
		60b6b2fe5a0277d03cf48c0d18fc8dcc09c3fb72 ../cborg
DIST_TUPLE += github supranational blst \
		db3defd0d501cc2bb1cdd59cb955d1a421821441 cbits/blst
DIST_TUPLE += github simplex-chat libbbs \
		5a51a4307e7983d76165e654f34507def5ed409f cbits/libbbs
DIST_TUPLE += github simplex-chat libntruprime \
		bf8c0b1015e2c1bde7a35c910e32917ed85cbe1f cbits/libntruprime
DIST_TUPLE += github bitcoin-core secp256k1 \
		6e2c8bc4ecdc6e71dbe7a368f360d8d453ce435d cbits/libsecp256k1

CATEGORIES = net
HOMEPAGE = https://simplex.chat/

MAINTAINER = David Uhden Collado <daviduhden@gmail.com>

# GNU Affero General Public License v3.0 only (AGPL-3.0-only)
PERMIT_PACKAGE = Yes

WANTLIB = c crypto ffi gmp iconv m pthread sqlcipher util z zstd

MODULES = devel/cabal
MODCABAL_STEM = simplexmq
MODCABAL_VERSION = 7.2.2.0
MODCABAL_EXECUTABLES = smp-server xftp-server

.if ${DEBUG} == 1
MODCABAL_BUILD_ARGS = -v2
.endif

NETWORK_V = 3.2.16.0
UNIX_TIME_V = 0.6.0
ENTROPY_V = 0.4.1.11
CABAL_INC_HOME ?= ${WRKDIR}/.cabal-inc-home
CABAL_INC_ENV = \
	CABAL_INC_HOME=${CABAL_INC_HOME} LOCALBASE=${LOCALBASE} \
	WRKDIR=${WRKDIR} WRKBUILD=${WRKBUILD} PORTDIR=${.CURDIR} \
	FILESDIR=${FILESDIR} \
	MODCABAL_STEM=${MODCABAL_STEM} \
	MODCABAL_VERSION=${MODCABAL_VERSION} \
	SIMPLEXMQ_CABAL_PACKAGE_PATHS='${SIMPLEXMQ_CABAL_PACKAGE_PATHS}' \
	CABAL_INC_SKIP='${CABAL_INC_SKIP}' \
	CABAL_INC_EXTRA='${CABAL_INC_EXTRA}' \
	INSTALL_DATA_DIR="${INSTALL_DATA_DIR}"
CABAL_INC_SKIP = aeson,socks,direct-sqlcipher,sqlcipher-simple,wide-word,warp,cborg,serialise
CABAL_INC_EXTRA = wai-app-static:3.1.9.1:0,wai-extra:3.1.18:0,yaml:0.11.11.2:0
SIMPLEXMQ_CABAL_PACKAGES = \
	'packages: ${WRKDIR}/aeson/aeson.cabal' \
	'packages: ${WRKDIR}/hs-socks/socks.cabal' \
	'packages: ${WRKDIR}/direct-sqlcipher/direct-sqlcipher.cabal' \
	'packages: ${WRKDIR}/sqlcipher-simple/sqlcipher-simple.cabal' \
	'packages: ${WRKDIR}/wide-word/wide-word.cabal' \
	'packages: ${WRKDIR}/simplex-wai/warp/warp.cabal' \
	'packages: ${WRKDIR}/cborg/cborg/cborg.cabal' \
	'packages: ${WRKDIR}/cborg/serialise/serialise.cabal'
SIMPLEXMQ_CABAL_PACKAGE_PATHS = \
	${WRKDIR}/aeson/aeson.cabal \
	${WRKDIR}/hs-socks/socks.cabal \
	${WRKDIR}/direct-sqlcipher/direct-sqlcipher.cabal \
	${WRKDIR}/sqlcipher-simple/sqlcipher-simple.cabal \
	${WRKDIR}/wide-word/wide-word.cabal \
	${WRKDIR}/simplex-wai/warp/warp.cabal \
	${WRKDIR}/cborg/cborg/cborg.cabal \
	${WRKDIR}/cborg/serialise/serialise.cabal
SIMPLEXMQ_CABAL_COMMON_OPTIONS = \
	'constraints: network ==${NETWORK_V}' \
	'package simplexmq' \
	'    flags: -swift -client_postgres -server_postgres -client_library' \
	'package direct-sqlcipher' \
	'    flags: +systemlib' \
	'package zstd' \
	'    flags: -standalone' \
	'package *' \
	'    ghc-options: -w -optP-Wno-expansion-to-defined'
SIMPLEXMQ_CABAL_TEST_OPTIONS = \
	'package *' \
	'    tests: False' \
	'package simplexmq' \
	'    tests: True'
WARP_PATCHES = \
	patch-warp_cabal
SIMPLEXMQ_TEST_OPTIONS ?=
LIB_DEPENDS = archivers/zstd \
			converters/libiconv \
			databases/sqlcipher \
			devel/gmp \
			devel/libffi

# ghc and cabal-install also come from devel/cabal, with the same version
# constraints; cabal-bundler generates the dependency manifest from the
# build plan in the cabal-inc target.
BUILD_DEPENDS = converters/dos2unix \
		devel/cabal-bundler \
		devel/cabal-install>=3.12.0.0 \
		lang/ghc>=9.8.3
TEST_DEPENDS = databases/sqlite3

post-patch:
	env WRKDIR=${WRKDIR} WRKSRC=${WRKSRC} FILESDIR=${FILESDIR} \
		LOCALBASE=${LOCALBASE} \
		INSTALL_DATA="${INSTALL_DATA}" \
		INSTALL_DATA_DIR="${INSTALL_DATA_DIR}" \
		SIMPLEXMQ_CABAL_PACKAGE_PATHS='${SIMPLEXMQ_CABAL_PACKAGE_PATHS}' \
		WARP_PATCHES='${WARP_PATCHES}' \
		NETWORK_V=${NETWORK_V} UNIX_TIME_V=${UNIX_TIME_V} \
		ENTROPY_V=${ENTROPY_V} \
		sh ${FILESDIR}/post-patch.sh
	printf '%s\n' \
		${SIMPLEXMQ_CABAL_PACKAGES} \
		${SIMPLEXMQ_CABAL_COMMON_OPTIONS} \
		>> ${WRKSRC}/cabal.project.local

cabal-inc: patch
	printf '%s\n' \
		${SIMPLEXMQ_CABAL_PACKAGES} \
		${SIMPLEXMQ_CABAL_COMMON_OPTIONS} \
		> ${WRKSRC}/cabal.project.local
	env ${CABAL_INC_ENV} sh ${FILESDIR}/cabal-inc.sh build
	printf '%s\n' \
		${SIMPLEXMQ_CABAL_TEST_OPTIONS} \
		>> ${WRKSRC}/cabal.project.local
	env ${CABAL_INC_ENV} sh ${FILESDIR}/cabal-inc.sh test
	env ${CABAL_INC_ENV} sh ${FILESDIR}/cabal-inc.sh merge

post-install:
	${INSTALL_DATA_DIR} ${PREFIX}/share/doc/${PKGSTEM}
	${INSTALL_DATA} ${PKGDIR}/LICENSE \
		${PREFIX}/share/doc/${PKGSTEM}/LICENSE
	${INSTALL_MAN} ${FILESDIR}/smp-server.1 \
		${PREFIX}/man/man1/smp-server.1
	${INSTALL_MAN} ${FILESDIR}/xftp-server.1 \
		${PREFIX}/man/man1/xftp-server.1

do-test:
	# Keep default-temp XFTP probes and capture files inside make clean's scope.
	mkdir -p -m 700 ${WRKDIR}/test-tmp
	sh ${FILESDIR}/check-package-paths.sh ${SIMPLEXMQ_CABAL_PACKAGE_PATHS}
	printf '%s\n' \
		${SIMPLEXMQ_CABAL_PACKAGES} \
		${SIMPLEXMQ_CABAL_COMMON_OPTIONS} \
		${SIMPLEXMQ_CABAL_TEST_OPTIONS} \
		>> ${WRKSRC}/cabal.project.local
	# Invoke Cabal directly so the module wrapper does not reset HOME.
	cd ${WRKBUILD} && exec ${SETENV} ${MAKE_ENV} \
		TMPDIR=${WRKDIR}/test-tmp \
		HOME=${CABAL_INC_HOME} \
		CABAL_DIR=${CABAL_INC_HOME}/.cabal \
		XDG_CACHE_HOME=${CABAL_INC_HOME}/.cache \
		XDG_CONFIG_HOME=${CABAL_INC_HOME}/.config \
		${LOCALBASE}/bin/cabal v2-test --offline --disable-benchmarks \
		--test-show-details=streaming \
		-w ${LOCALBASE}/bin/ghc \
		-j${MAKE_JOBS} \
		--flags="${MODCABAL_FLAGS}" ${MODCABAL_BUILD_ARGS} \
		--test-options=${SIMPLEXMQ_TEST_OPTIONS:Q} \
		test:simplexmq-test

# Keep the local harness entry point used by `make do-tests`.
do-tests: test

.include "cabal.inc"

.include <bsd.port.mk>
