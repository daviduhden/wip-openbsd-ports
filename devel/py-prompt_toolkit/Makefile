COMMENT =	Python library for building powerful interactive CLI

# devel/ipython requires prompt_toolkit <3.1.
PORTROACH =	limit:^3\.0\.
MODPY_DISTV =	3.0.53
DISTNAME =	prompt_toolkit-${MODPY_DISTV}
PKGNAME =	py-${DISTNAME}
REVISION =       0
EPOCH =		1

CATEGORIES =	devel

HOMEPAGE =	https://github.com/prompt-toolkit/python-prompt-toolkit

# BSD
PERMIT_PACKAGE =	Yes

MODULES =	lang/python
MODPY_PYBUILD =	setuptools
MODPY_PI =	Yes

PORTHOME =	${WRKDIR}

RUN_DEPENDS =	devel/py-wcwidth>=0.1.4 \
		textproc/py-pygments

.include <bsd.port.mk>
