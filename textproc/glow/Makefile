COMMENT =		render markdown on the command line

# go.mod requires Go >=1.27.5; the official lang/go provides 1.27.5.
MODGO_MODNAME =		charm.land/glow/v3
MODGO_VERSION =		v3.1.1

DISTNAME =		glow-${MODGO_VERSION}
REVISION = 0
EPOCH = 0

CATEGORIES =		textproc

HOMEPAGE =		https://github.com/charmbracelet/glow

MAINTAINER =		David Uhden Collado <daviduhden@gmail.com>

# MIT
PERMIT_PACKAGE =	Yes

WANTLIB +=		c pthread

MODULES =		lang/go

TEST_TARGET =		./...

# glow's release build takes main.Version from charmbracelet/meta's
# goreleaser-glow.yaml, which uses {{ .Version }} (the tag without its leading
# "v"), so the published binaries report "3.1.1".  Pass the numeric form.
MODGO_LDFLAGS +=	-X main.Version=${MODGO_VERSION:S/^v//}

.include "modules.inc"

.include <bsd.port.mk>
