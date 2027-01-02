COMMENT = Private and encrypted chat platform (terminal client)

DEBUG ?= 0

GH_ACCOUNT = simplex-chat
GH_PROJECT = simplex-chat
# Upstream master snapshot.
GH_COMMIT = e34dc95a4b37c62f7766f13c6cef7d532eca2e28

V = 7.2.0.1
REVISION = 0
EPOCH = 0
DISTNAME = ${GH_PROJECT}-${V}
DISTFILES = ${GH_DISTFILE}
SITES = ${SITES_GITHUB}
WRKDIST = ${WRKDIR}/${GH_PROJECT}-${GH_COMMIT}
WRKSRC = ${WRKDIST}
ONLY_FOR_ARCHS = amd64 arm64

# Use Chat's exact upstream Cabal pin; standalone MQ tracks its own snapshot.
DIST_TUPLE += github simplex-chat simplexmq \
		3c607d362bc8b0734799a92773ae1adf83e2565d ../simplexmq
DIST_TUPLE += github supranational blst \
		db3defd0d501cc2bb1cdd59cb955d1a421821441 ../simplexmq/cbits/blst
DIST_TUPLE += github simplex-chat libbbs \
		5a51a4307e7983d76165e654f34507def5ed409f ../simplexmq/cbits/libbbs
DIST_TUPLE += github simplex-chat libntruprime \
		bf8c0b1015e2c1bde7a35c910e32917ed85cbe1f ../simplexmq/cbits/libntruprime
DIST_TUPLE += github simplex-chat hs-socks \
		d57ec13063c7542d46eaeb85be40d05989a2155b ../hs-socks
DIST_TUPLE += github simplex-chat direct-sqlcipher \
		2330df3dc8c4b660674d3c02d76bb86f66c2abee ../direct-sqlcipher
DIST_TUPLE += github simplex-chat sqlcipher-simple \
		6bf2796de625dca678c70e98560010c6ec7ed635 ../sqlcipher-simple
DIST_TUPLE += github simplex-chat aeson \
		ffd6c0d89ab02b06991d8157724ba95885a72b34 ../aeson
DIST_TUPLE += github simplex-chat haskell-terminal \
		f708b00009b54890172068f168bf98508ffcd495 ../haskell-terminal
DIST_TUPLE += github simplex-chat hs-jpeg-turbo \
		d0a4d954038ee5bcb5c4dc9372a6fb0b05fed77c ../hs-jpeg-turbo
DIST_TUPLE += github simplex-chat JuicyPixels-stbir \
		e0090e14f6348a33b53c11b377cb69df766b02b4 ../JuicyPixels-stbir
DIST_TUPLE += github mozilla mozjpeg \
		08265790774cd0714832c9e675522acbe5581437 \
		../hs-jpeg-turbo/jpeg-turbo/cbits/mozjpeg
DIST_TUPLE += github randy408 libspng \
		fb768002d4288590083a476af628e51c3f1d47cd \
		../hs-jpeg-turbo/JuicyPixels-spng/cbits/libspng
DIST_TUPLE += github richgel999 miniz \
		77d0dce8627735138c51770d1799a1ef48f2117d \
		../hs-jpeg-turbo/JuicyPixels-spng/cbits/miniz
DIST_TUPLE += github nothings stb \
		1ee679ca2ef753a528db5ba6801e1067b40481b8 ../JuicyPixels-stbir/cbits/stb

DIST_TUPLE += github simplex-chat wide-word \
	ea975840f57f44d6bd376ce32aa4de2bd1b2ec31 ../wide-word
DIST_TUPLE += github simplex-chat base64-bytestring \
		7d4eb383db1ff7876331e8cc568eee199717429f ../base64-bytestring
DIST_TUPLE += github simplex-chat wai \
	5642f69c9ac59b48af8828c5c48ebf800cb07f72 ../simplex-wai
DIST_TUPLE += github well-typed cborg \
	60b6b2fe5a0277d03cf48c0d18fc8dcc09c3fb72 ../cborg
DIST_TUPLE += github bitcoin-core secp256k1 \
	6e2c8bc4ecdc6e71dbe7a368f360d8d453ce435d ../simplexmq/cbits/libsecp256k1

CATEGORIES = net
HOMEPAGE = https://simplex.chat/

MAINTAINER = David Uhden Collado <daviduhden@gmail.com>

# GNU Affero General Public License v3.0 only (AGPL-3.0-only)
PERMIT_PACKAGE = Yes

WANTLIB = c crypto ffi gmp iconv m pthread sqlcipher util z zstd

MODULES = devel/cabal
MODCABAL_STEM = simplex-chat
MODCABAL_VERSION = 7.2.0.1
MODCABAL_EXECUTABLES = simplex-chat

.if ${DEBUG} == 1
MODCABAL_BUILD_ARGS = -v2
.endif

CABAL_INC_HOME ?= ${WRKDIR}/.cabal-inc-home
CABAL_INC_ENV = \
	CABAL_INC_HOME=${CABAL_INC_HOME} LOCALBASE=${LOCALBASE} \
	WRKDIR=${WRKDIR} WRKBUILD=${WRKBUILD} PORTDIR=${.CURDIR} \
	FILESDIR=${FILESDIR} \
	MODCABAL_STEM=${MODCABAL_STEM} \
	MODCABAL_VERSION=${MODCABAL_VERSION} \
	CHAT_CABAL_PACKAGE_PATHS='${CHAT_CABAL_PACKAGE_PATHS}' \
	CABAL_INC_SKIP='${CABAL_INC_SKIP}' \
	CABAL_INC_EXTRA='${CABAL_INC_EXTRA}' \
	INSTALL_DATA_DIR="${INSTALL_DATA_DIR}"
CABAL_INC_SKIP = simplexmq,aeson,socks,direct-sqlcipher,sqlcipher-simple,terminal,jpeg-turbo,JuicyPixels-jpeg-turbo,JuicyPixels-spng,JuicyPixels-stbir,wide-word,warp,cborg,serialise,witherable,base64-bytestring
# The test plan enables the vendored server, which needs wai-app-static <3.2.
# Keep the solver and the extra local source on the same release.
WAI_APP_STATIC_V = 3.1.9.1
CABAL_INC_EXTRA = wai-app-static:${WAI_APP_STATIC_V}:0,wai-extra:3.1.18:0,yaml:0.11.11.2:0
NETWORK_V = 3.2.16.0
UNIX_TIME_V = 0.6.0
ENTROPY_V = 0.4.1.11
WITHERABLE_V = 0.5
WITHERABLE_TARBALL = ${DISTDIR}/hackage/witherable-${WITHERABLE_V}.tar.gz
WITHERABLE_DIR = ${WRKDIR}/witherable-${WITHERABLE_V}
DISTFILES.hs += {witherable-${WITHERABLE_V}/}witherable-${WITHERABLE_V}.tar.gz
CHAT_CABAL_PACKAGES = \
	'packages: ${WRKDIR}/simplexmq/simplexmq.cabal' \
	'packages: ${WRKDIR}/base64-bytestring/base64-bytestring.cabal' \
	'packages: ${WRKDIR}/hs-socks/socks.cabal' \
	'packages: ${WRKDIR}/direct-sqlcipher/direct-sqlcipher.cabal' \
	'packages: ${WRKDIR}/sqlcipher-simple/sqlcipher-simple.cabal' \
	'packages: ${WRKDIR}/aeson/aeson.cabal' \
	'packages: ${WRKDIR}/simplex-wai/warp/warp.cabal' \
	'packages: ${WRKDIR}/cborg/cborg/cborg.cabal' \
	'packages: ${WRKDIR}/cborg/serialise/serialise.cabal' \
	'packages: ${WRKDIR}/wide-word/wide-word.cabal' \
	'packages: ${WRKDIR}/witherable-${WITHERABLE_V}/witherable.cabal' \
	'packages: ${WRKDIR}/haskell-terminal/terminal.cabal' \
	'packages: ${WRKDIR}/hs-jpeg-turbo/JuicyPixels-jpeg-turbo/JuicyPixels-jpeg-turbo.cabal' \
	'packages: ${WRKDIR}/hs-jpeg-turbo/JuicyPixels-spng/JuicyPixels-spng.cabal' \
	'packages: ${WRKDIR}/hs-jpeg-turbo/jpeg-turbo/jpeg-turbo.cabal' \
	'packages: ${WRKDIR}/JuicyPixels-stbir/JuicyPixels-stbir.cabal'
CHAT_CABAL_PACKAGE_PATHS = \
	${WRKDIR}/simplexmq/simplexmq.cabal \
	${WRKDIR}/base64-bytestring/base64-bytestring.cabal \
	${WRKDIR}/hs-socks/socks.cabal \
	${WRKDIR}/direct-sqlcipher/direct-sqlcipher.cabal \
	${WRKDIR}/sqlcipher-simple/sqlcipher-simple.cabal \
	${WRKDIR}/aeson/aeson.cabal \
	${WRKDIR}/simplex-wai/warp/warp.cabal \
	${WRKDIR}/cborg/cborg/cborg.cabal \
	${WRKDIR}/cborg/serialise/serialise.cabal \
	${WRKDIR}/wide-word/wide-word.cabal \
	${WRKDIR}/witherable-${WITHERABLE_V}/witherable.cabal \
	${WRKDIR}/haskell-terminal/terminal.cabal \
	${WRKDIR}/hs-jpeg-turbo/JuicyPixels-jpeg-turbo/JuicyPixels-jpeg-turbo.cabal \
	${WRKDIR}/hs-jpeg-turbo/JuicyPixels-spng/JuicyPixels-spng.cabal \
	${WRKDIR}/hs-jpeg-turbo/jpeg-turbo/jpeg-turbo.cabal \
	${WRKDIR}/JuicyPixels-stbir/JuicyPixels-stbir.cabal
CHAT_CABAL_COMMON_OPTIONS = \
	'constraints: network ==${NETWORK_V}, http2 ==4.2.2' \
	'constraints: wai-app-static ==${WAI_APP_STATIC_V}' \
	'constraints: tls >=2.6.4 && <2.7, warp-tls ==3.4.19, time-manager ==0.0.*' \
	'package simplex-chat' \
	'    flags: -swift -client_postgres -client_library' \
	'package simplexmq' \
	'    flags: -swift -client_postgres -server_postgres' \
	'package direct-sqlcipher' \
	'    flags: +systemlib' \
	'package zstd' \
	'    flags: -standalone' \
	'package *' \
	'    ghc-options: -w -optP-Wno-expansion-to-defined'
CHAT_CABAL_BUILD_OPTIONS = \
	'package simplexmq' \
	'    flags: +client_library'
CHAT_CABAL_TEST_OPTIONS = \
	'package simplexmq' \
	'    flags: -client_library' \
	'package *' \
	'    tests: False' \
	'package simplex-chat' \
	'    tests: True'
WARP_PATCHES = patch-warp_cabal
SIMPLEXMQ_PATCHES = \
	patch-apps_common_Web_Embedded_hs \
	patch-apps_smp-server_Main_hs \
	patch-apps_xftp-server_Main_hs \
	patch-apps_xftp-server_XFTPWeb_hs \
	patch-simplexmq_cabal \
	patch-src_Simplex_FileTransfer_Agent_hs \
	patch-src_Simplex_FileTransfer_Client_hs \
	patch-src_Simplex_FileTransfer_Description_hs \
	patch-src_Simplex_FileTransfer_Server_hs \
	patch-src_Simplex_FileTransfer_Server_Main_hs \
	patch-src_Simplex_FileTransfer_Transport_hs \
	patch-src_Simplex_Messaging_Agent_Client_hs \
	patch-src_Simplex_Messaging_Agent_Env_SQLite_hs \
	patch-src_Simplex_Messaging_Agent_hs \
	patch-src_Simplex_Messaging_Agent_Protocol_hs \
	patch-src_Simplex_Messaging_Agent_Store_AgentStore_hs \
	patch-src_Simplex_Messaging_Agent_Store_SQLite_Common_hs \
	patch-src_Simplex_Messaging_Agent_Store_SQLite_hs \
	patch-src_Simplex_Messaging_Agent_Store_SQLite_Migrations_agent_schema_sql \
	patch-src_Simplex_Messaging_Client_Agent_hs \
	patch-src_Simplex_Messaging_Client_hs \
	patch-src_Simplex_Messaging_Crypto_hs \
	patch-src_Simplex_Messaging_Crypto_Lazy_hs \
	patch-src_Simplex_Messaging_Crypto_Ratchet_hs \
	patch-src_Simplex_Messaging_Crypto_SNTRUP761_Bindings_hs \
	patch-src_Simplex_Messaging_Notifications_Client_hs \
	patch-src_Simplex_Messaging_Notifications_Server_hs \
	patch-src_Simplex_Messaging_Notifications_Server_Main_hs \
	patch-src_Simplex_Messaging_Notifications_Server_Store_Postgres_hs \
	patch-src_Simplex_Messaging_Notifications_Transport_hs \
	patch-src_Simplex_Messaging_Parsers_hs \
	patch-src_Simplex_Messaging_Protocol_hs \
	patch-src_Simplex_Messaging_Server_CLI_hs \
	patch-src_Simplex_Messaging_Server_Main_hs \
	patch-src_Simplex_Messaging_Server_Stats_hs \
	patch-src_Simplex_Messaging_Transport_Client_hs \
	patch-src_Simplex_Messaging_Transport_HTTP2_Client_hs \
	patch-src_Simplex_Messaging_Transport_hs \
	patch-src_Simplex_Messaging_Transport_KeepAlive_hs \
	patch-src_Simplex_Messaging_Transport_Server_hs \
	patch-src_Simplex_Messaging_Util_hs \
	patch-src_Simplex_Messaging_Version_hs \
	patch-src_Simplex_RemoteControl_Client_hs \
	patch-src_Simplex_RemoteControl_Discovery_hs \
	patch-src_Simplex_RemoteControl_Discovery_Multicast_hsc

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
		lang/ghc>=9.10.3
TEST_DEPENDS = databases/sqlite3

# Hspec selection and diagnostic options for targeted ports test runs.
SIMPLEX_TEST_OPTIONS ?=
SIMPLEX_TEST_OUTPUT ?= 0

post-patch:
	env WRKDIR=${WRKDIR} WRKSRC=${WRKSRC} FILESDIR=${FILESDIR} \
		LOCALBASE=${LOCALBASE} \
		INSTALL_DATA="${INSTALL_DATA}" \
		INSTALL_DATA_DIR="${INSTALL_DATA_DIR}" \
		CHAT_CABAL_PACKAGE_PATHS='${CHAT_CABAL_PACKAGE_PATHS}' \
		SIMPLEXMQ_PATCHES='${SIMPLEXMQ_PATCHES}' \
		WARP_PATCHES='${WARP_PATCHES}' \
		NETWORK_V=${NETWORK_V} UNIX_TIME_V=${UNIX_TIME_V} \
		ENTROPY_V=${ENTROPY_V} \
		WITHERABLE_DIR=${WITHERABLE_DIR} \
		WITHERABLE_TARBALL=${WITHERABLE_TARBALL} \
		TAR=${TAR} \
		sh ${FILESDIR}/post-patch.sh
	printf '%s\n' \
		'allow-newer: *' \
		${CHAT_CABAL_PACKAGES} \
		${CHAT_CABAL_COMMON_OPTIONS} \
		${CHAT_CABAL_BUILD_OPTIONS} \
		>> ${WRKSRC}/cabal.project.local

cabal-inc: patch
	printf '%s\n' \
		'allow-newer: *' \
		'packages: .' \
		${CHAT_CABAL_PACKAGES} \
		${CHAT_CABAL_COMMON_OPTIONS} \
		${CHAT_CABAL_BUILD_OPTIONS} \
		> ${WRKSRC}/cabal.project.local
	env ${CABAL_INC_ENV} sh ${FILESDIR}/cabal-inc.sh build
	# Test builds need simplexmq to expose the server modules imported by tests.
	printf '%s\n' \
		'allow-newer: *' \
		'packages: .' \
		${CHAT_CABAL_PACKAGES} \
		${CHAT_CABAL_COMMON_OPTIONS} \
		${CHAT_CABAL_TEST_OPTIONS} \
		> ${WRKSRC}/cabal.project.local
	env ${CABAL_INC_ENV} sh ${FILESDIR}/cabal-inc.sh test
	env ${CABAL_INC_ENV} sh ${FILESDIR}/cabal-inc.sh merge

post-install:
	${INSTALL_DATA_DIR} ${PREFIX}/share/doc/${PKGSTEM}
	${INSTALL_DATA} ${PKGDIR}/LICENSE \
		${PREFIX}/share/doc/${PKGSTEM}/LICENSE
	${INSTALL_MAN} ${FILESDIR}/simplex-chat.1 \
		${PREFIX}/man/man1/simplex-chat.1

do-test:
	# Keep simplexmq unflagged here so the test suite can import its server APIs.
	# Shared XFTP probes must not leave received files in the global /tmp.
	mkdir -p -m 700 ${WRKDIR}/test-tmp
	sh ${FILESDIR}/check-package-paths.sh ${CHAT_CABAL_PACKAGE_PATHS}
	# Cabal keeps the first value of a repeated per-package flag, so rewrite
	# the build-only +client_library stanza instead of appending a new one.
	sed 's/^    flags: +client_library$$/    flags: -client_library/' \
		${WRKSRC}/cabal.project.local > ${WRKSRC}/cabal.project.local.new
	mv ${WRKSRC}/cabal.project.local.new ${WRKSRC}/cabal.project.local
	# Preserve the local dependency paths and options added by devel/cabal.
	printf '%s\n' \
		${CHAT_CABAL_PACKAGES} \
		${CHAT_CABAL_COMMON_OPTIONS} \
		${CHAT_CABAL_TEST_OPTIONS} \
		>> ${WRKSRC}/cabal.project.local
	# Invoke Cabal directly: _MODCABAL_CABAL would reset this environment.
	# SIMPLEX_UPDATE_QUERY_PLANS=1 regenerates the platform-specific query
	# plans instead of asserting them (see tests/SchemaDump.hs); run once and
	# copy the generated files into files/ to enable the assertion on
	# subsequent runs.
	_plans=""; \
	if [ -f ${FILESDIR}/chat_query_plans.txt ] && [ -f ${FILESDIR}/agent_query_plans.txt ]; then \
		_plans=1; \
	fi; \
	cd ${WRKBUILD} && exec ${SETENV} ${MAKE_ENV} \
		SIMPLEX_TEST_OUTPUT=${SIMPLEX_TEST_OUTPUT} \
		SIMPLEX_QUERY_PLANS_PLATFORM=$$_plans \
		SIMPLEX_UPDATE_QUERY_PLANS=${SIMPLEX_UPDATE_QUERY_PLANS} \
		TMPDIR=${WRKDIR}/test-tmp \
		HOME=${WRKDIR} \
		CABAL_DIR=${WRKDIR}/.cabal \
		XDG_CACHE_HOME=${WRKDIR}/.cache \
		XDG_CONFIG_HOME=${WRKDIR}/.config \
		${LOCALBASE}/bin/cabal v2-test --offline --disable-benchmarks \
		--test-show-details=streaming \
		--test-options=${SIMPLEX_TEST_OPTIONS:Q} \
		-w ${LOCALBASE}/bin/ghc \
		-j${MAKE_JOBS} \
		--flags="${MODCABAL_FLAGS}" ${MODCABAL_BUILD_ARGS} \
		test:simplex-chat-test

# Keep the local harness entry point used by `make do-tests`.
do-tests: test

.include "cabal.inc"

.include <bsd.port.mk>
