COMMENT =		AWS SDK for Python

MODPY_DISTV =	1.45.8
DISTNAME =	boto3-${MODPY_DISTV}
PKGNAME =		py-${DISTNAME}
REVISION =	0
EPOCH =	0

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

# The PyPI sdist contains no tests; keep the explicit local override even
# though the official port dropped NO_TEST.
NO_TEST =	Yes

.include <bsd.port.mk>
