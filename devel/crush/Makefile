COMMENT =		coding agent with a rich terminal UI

MODGO_MODNAME =		github.com/charmbracelet/crush
MODGO_VERSION =		v1.2.1
REVISION =		0
EPOCH =		0

DISTNAME =		crush-${MODGO_VERSION}
WRKDIST = 		${WRKDIR}/${MODGO_MODNAME}@${MODGO_VERSION}

MAINTAINER =		Kirill A. Korinsky <kirill@korins.ky>

CATEGORIES =		devel

HOMEPAGE =		https://github.com/charmbracelet/crush

# FSL-1.1 (no-compete terms), old versions become MIT after 2 years
PERMIT_PACKAGE =	Yes

WANTLIB += c pthread

MODULES =		lang/go

# go.mod declares this compiler minimum; keep GOTOOLCHAIN=local.
BUILD_DEPENDS +=		lang/go>=1.27.5

# The grep and glob agent tools use ripgrep when it is available and fall
# back to a pure-Go implementation otherwise. ripgrep is built with Rust,
# which is unavailable on armv7 and i386, so use the "rust" property.
.include <bsd.port.arch.mk>
.if ${PROPERTIES:Mrust}
RUN_DEPENDS =		textproc/ripgrep
.endif

# goreleaser embeds internal/version.Version from {{.Version}}, which is the
# tag with its leading "v" stripped, so release binaries report the numeric
# form. Strip the prefix the same way here.
MODGO_LDFLAGS +=	-X github.com/charmbracelet/crush/internal/version.Version=${MODGO_VERSION:S/^v//}

.include "modules.inc"
.include <bsd.port.mk>
