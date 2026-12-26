COMMENT =	Utilities for Google Media Downloads and Resumable Uploads

MODPY_DISTV =	2.11.1
DISTNAME =	google_resumable_media-${MODPY_DISTV}
REVISION = 0
EPOCH = 0
PKGNAME =	py-${DISTNAME:S/_/-/g}

CATEGORIES =	devel

# Apache 2.0
PERMIT_PACKAGE =	Yes

MODULES =	lang/python
MODPY_PI =	Yes
MODPY_PYBUILD =	setuptools

RUN_DEPENDS =	devel/py-google-crc32c>=1.0.0,<2.0.0

MODPY_PYTEST_ARGS =	tests/unit

.include <bsd.port.mk>
