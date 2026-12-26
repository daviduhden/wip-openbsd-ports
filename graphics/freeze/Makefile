COMMENT =		generate images of code and terminal output

MODGO_MODNAME =		github.com/charmbracelet/freeze
MODGO_VERSION =		v0.2.2

DISTNAME =		freeze-${MODGO_VERSION}
WRKDIST =		${WRKDIR}/${MODGO_MODNAME}@${MODGO_VERSION}
# archivers/freeze owns bin/freeze as well, so give this package a
# distinct name and declare the conflict below.
PKGNAME =		charm-freeze-${MODGO_VERSION:S/v//}

REVISION =	0
EPOCH =	0

CATEGORIES =		graphics

HOMEPAGE =		https://github.com/charmbracelet/freeze

MAINTAINER =		David Uhden Collado <daviduhden@gmail.com>

# MIT
PERMIT_PACKAGE =	Yes

WANTLIB +=		c pthread

MODULES =		lang/go

TEST_TARGET =		./...

# freeze rasterises its generated SVG with rsvg-convert when it is
# present, and only falls back to the bundled resvg WebAssembly renderer
# otherwise.  On OpenBSD wazero selects its interpreter backend because
# its compiler backend does not support OpenBSD, so the fallback needs no
# executable mappings; keep librsvg for the preferred rasteriser.
RUN_DEPENDS =		x11/gnome/librsvg

# Upstream release binaries inject the tag version into main.Version.
MODGO_LDFLAGS +=	-X main.Version=${MODGO_VERSION}

.include "modules.inc"

.include <bsd.port.mk>
