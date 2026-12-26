COMMENT = Monero Light Wallet Server

GH_ACCOUNT = vtnerd
GH_PROJECT = monero-lws
GH_TAGNAME = v1.0.6

# Build against the same Monero release as the runtime dependency.
VERSION = 0.18.5.5
DISTNAME = ${GH_PROJECT}-${GH_TAGNAME:S/^v//}
REVISION = 0
EPOCH = 0
PKGNAME = monero-lws-${GH_TAGNAME:S/^v//}

DISTFILES = ${GH_DISTFILE}
MONERO_DIST = monero-source-v${VERSION}.tar.bz2
DISTFILES.monero = ${MONERO_DIST}
SITES = ${SITES_GITHUB}
SITES.monero = https://downloads.getmonero.org/cli/

WRKDIST = ${WRKDIR}/${DISTNAME}
MONERO_WRKSRC = ${WRKDIR}/monero-source-v${VERSION}
MONERO_WRKBUILD = ${WRKDIR}/monero-build
LWS_WRKBUILD = ${WRKDIR}/lws-build

CATEGORIES = net
HOMEPAGE = https://github.com/vtnerd/monero-lws
MAINTAINER = David Uhden Collado <daviduhden@gmail.com>

# BSD 3-Clause "New" or "Revised" License
PERMIT_PACKAGE = Yes
ONLY_FOR_ARCHS = amd64 i386 arm64 armv7 riscv64

WANTLIB += ${COMPILER_LIBCXX} boost_chrono-mt boost_context-mt
WANTLIB += boost_coroutine-mt boost_filesystem-mt boost_program_options-mt
WANTLIB += boost_regex-mt boost_serialization-mt boost_thread-mt
WANTLIB += c crypto hidapi-libusb m sodium ssl unbound usb-1.0 zmq

COMPILER = base-clang
MODULES = devel/cmake
BUILD_DEPENDS = devel/llvm/22 \
		devel/ninja \
		devel/re2c

RUN_DEPENDS = net/monero=${VERSION}

# Boost.Context and Boost.Coroutine are provided by the -md subpackage.
LIB_DEPENDS = devel/boost,-md \
		devel/libusb1 \
		devel/protobuf \
		net/zeromq \
		net/libunbound \
		security/libsodium \
		converters/libiconv \
		comms/libhidapi

# Apply monero patches to the vendored monero source.
MONERO_PATCHES += patch-cmake_FindLibunwind_cmake
MONERO_PATCHES += patch-cmake_FindReadline_cmake
MONERO_PATCHES += patch-cmake_CheckTrezor_cmake
MONERO_PATCHES += patch-CMakeLists_txt
MONERO_PATCHES += patch-contrib_epee_include_net_abstract_tcp_server2_inl
MONERO_PATCHES += patch-contrib_epee_include_net_connection_basic_hpp
MONERO_PATCHES += patch-contrib_epee_include_net_net_helper_h
MONERO_PATCHES += patch-contrib_epee_include_net_net_ssl_h
MONERO_PATCHES += patch-contrib_epee_src_net_ssl_cpp
MONERO_PATCHES += patch-contrib_depends_toolchain_cmake_in
MONERO_PATCHES += patch-contrib_epee_src_CMakeLists_txt
MONERO_PATCHES += patch-contrib_epee_src_readline_buffer_cpp
MONERO_PATCHES += patch-external_db_drivers_liblmdb_mdb_c
MONERO_PATCHES += patch-src_device_device_io_hid_cpp
MONERO_PATCHES += patch-src_crypto_rx-slow-hash_c
MONERO_PATCHES += patch-src_serialization_binary_archive_h

post-patch:
	env MONERO_WRKSRC=${MONERO_WRKSRC} FILESDIR=${FILESDIR} \
		MONERO_PATCHES='${MONERO_PATCHES}' \
		sh ${FILESDIR}/apply-monero-patches.sh

do-configure:
	cd ${MONERO_WRKSRC} && ${SETENV} ${CONFIGURE_ENV} cmake \
		-S ${MONERO_WRKSRC} -B ${MONERO_WRKBUILD} \
		-GNinja \
		-DCMAKE_BUILD_TYPE=Release \
		-Wno-dev \
		-DDEPENDS=ON \
		-DMANUAL_SUBMODULES=ON \
		-DBUILD_DOCUMENTATION=OFF

do-build:
	${SETENV} ${MAKE_ENV} cmake --build ${MONERO_WRKBUILD}
	cd ${WRKSRC} && ${SETENV} ${CONFIGURE_ENV} cmake \
		-S ${WRKSRC} -B ${LWS_WRKBUILD} \
		-GNinja \
		-DCMAKE_BUILD_TYPE=Release \
		-DMONERO_SOURCE_DIR=${MONERO_WRKSRC} \
		-DMONERO_BUILD_DIR=${MONERO_WRKBUILD}
	${SETENV} ${MAKE_ENV} cmake --build ${LWS_WRKBUILD}

do-install:
	${INSTALL_PROGRAM} ${LWS_WRKBUILD}/src/monero-lws-daemon ${PREFIX}/bin/
	${INSTALL_PROGRAM} ${LWS_WRKBUILD}/src/monero-lws-admin ${PREFIX}/bin/
	${INSTALL_PROGRAM} ${LWS_WRKBUILD}/src/monero-lws-client ${PREFIX}/bin/
	${INSTALL_DATA_DIR} ${PREFIX}/share/examples/monero-lws
	${INSTALL_DATA} ${FILESDIR}/monero-lws.conf \
		${PREFIX}/share/examples/monero-lws/monero-lws.conf

.include <bsd.port.mk>
