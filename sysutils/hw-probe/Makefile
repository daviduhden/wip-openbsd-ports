COMMENT =	hardware probe tool
CATEGORIES =	sysutils
HOMEPAGE =	https://github.com/linuxhw/hw-probe

GH_ACCOUNT =	linuxhw
GH_PROJECT =	hw-probe
GH_TAGNAME =	1.6.6
REVISION =	1
EPOCH =	0

MAINTAINER =	David Uhden Collado <daviduhden@gmail.com>

# BSD-4 or LGPLv2.1+
PERMIT_PACKAGE =	Yes

RUN_DEPENDS =	net/curl \
		sysutils/lscpu \
		sysutils/pciutils \
		sysutils/smartmontools \
		sysutils/usbutil \
		sysutils/usbutils \
		www/p5-LWP-Protocol-https \
		www/p5-libwww

.if ${MACHINE_ARCH} == "amd64" || ${MACHINE_ARCH} == "i386"
RUN_DEPENDS +=	sysutils/dmidecode
.endif

FAKE_FLAGS =	prefix=${PREFIX} tool_dir=${DESTDIR}${PREFIX}/sbin

NO_BUILD =	Yes
NO_TEST =	Yes

.include <bsd.port.mk>
