COMMENT =		CLI home video recorder

MODGO_MODNAME =		charm.land/vhs/v2
MODGO_VERSION =		v2.0.1

DISTNAME =		vhs-${MODGO_VERSION}
REVISION =		0
EPOCH =		0

CATEGORIES =		multimedia

HOMEPAGE =		https://github.com/charmbracelet/vhs

MAINTAINER =		David Uhden Collado <daviduhden@gmail.com>

# MIT
PERMIT_PACKAGE =	Yes

WANTLIB +=		c pthread

MODULES =		lang/go

TEST_TARGET =		./...

# VHS uses ffmpeg for encoding and bash as the default recording shell.
RUN_DEPENDS =		graphics/ffmpeg \
			shells/bash

# Upstream release binaries inject the tag version into main.Version.
MODGO_LDFLAGS +=	-X main.Version=${MODGO_VERSION}

.include "modules.inc"

.include <bsd.port.mk>
