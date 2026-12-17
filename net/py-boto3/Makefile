COMMENT =		AWS SDK for Python

# 1.45.x requires py-botocore>=1.45; the official py-botocore is 1.44.23.
MODPY_DISTV =	1.44.23
DISTNAME =	boto3-${MODPY_DISTV}
PKGNAME =		py-${DISTNAME}
REVISION =	0

CATEGORIES =		net devel

HOMEPAGE =		https://github.com/boto/boto3

MAINTAINER =		Antoine Jacoutot <ajacoutot@openbsd.org>

# Apache 2.0
PERMIT_PACKAGE =		Yes

MODULES =		lang/python

MODPY_PI =		Yes
MODPY_PYBUILD =	setuptools

RUN_DEPENDS =	devel/py-jmespath>=0.7.1,<2.0.0 \
		net/py-botocore=${MODPY_DISTV} \
		net/py-s3transfer>=0.19.0,<0.20.0

# No tests in the PyPI sdist.
NO_TEST =	Yes

.include <bsd.port.mk>
