COMMENT =	Model Context Protocol wire types

MODPY_DISTV =	2.4.1
DISTNAME =	mcp_types-${MODPY_DISTV}
REVISION = 0
EPOCH = 0
PKGNAME =	py-${DISTNAME:S/_/-/}

CATEGORIES =	devel

# MIT
PERMIT_PACKAGE =	Yes

MODULES =	lang/python
MODPY_PI =	Yes
MODPY_PYBUILD =	hatchling

RUN_DEPENDS =	devel/py-pydantic>=2.12.0 \
		devel/py-typing-extensions>=4.13.0

BUILD_DEPENDS +=	devel/py-uv-dynamic-versioning

MAKE_ENV +=	UV_DYNAMIC_VERSIONING_BYPASS=2.4.1

# No tests in the PyPI sdist.
NO_TEST =	Yes

.include <bsd.port.mk>
