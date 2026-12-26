COMMENT =		lightweight ASGI library

MODPY_DISTV =	1.11.2

DISTNAME =	starlette-${MODPY_DISTV}
PKGNAME =		py-${DISTNAME}

REVISION =	0
EPOCH =	0

CATEGORIES =		www

HOMEPAGE =		https://starlette.dev/

# BSD
PERMIT_PACKAGE =	Yes

MODULES =		lang/python

MODPY_PI =		Yes
MODPY_PYBUILD =	hatchling

TEST_DEPENDS =		devel/py-trio \
			textproc/py-yaml \
			www/py-httpx \
			www/py-itsdangerous \
			www/py-jinja2 \
			www/py-python-multipart

RUN_DEPENDS =	net/py-anyio>=4.0.0,<5 \
		www/py-httpx2>=2.0.0

TEST_DEPENDS += devel/py-blockbuster
# The optional OpenTelemetry SDK is not ported.
MODPY_PYTEST_ARGS = --ignore=tests/middleware/test_opentelemetry.py

.include <bsd.port.mk>
